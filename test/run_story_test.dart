import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/love_motion.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

void main() {
  test('六首歌每首三次相遇，按通关进度解锁，三条线各有六幕', _arcs);
  test('每关连续两张对白，通关能补读，错过的私信不剧透', _dialogue);
  test('中途接信不拆散问答和三幕，暂停和结算的已读顺序相同', _late);
  test('暂停、高跳、折返不跳字，首领仍在时保留最后一张', _timing);
  test('起落和回信各触发一次，暂停冻结，传送和减少动画及时清除', _motion);
}

RunStory _deck(int w, int l) => RunStory(w, l, LetterStory.forStage(w, l)!);

RunCard? _read(
  RunStory deck,
  double seconds, {
  bool visible = true,
  double fraction = 1,
  bool caught = false,
  bool boss = false,
}) => deck.read(
  elapsed: seconds,
  visible: visible,
  fraction: fraction,
  found: false,
  caught: caught,
  bossAlive: boss,
);

void _arcs() {
  final lines = <String>{};
  for (final (arc, l) in [0, 4, 8].indexed) {
    for (var w = 0; w < 6; w++) {
      final level = w * GameConstants.levelsPerWorld + l;
      final cards = SideStory.onRoad(w, l);
      expect(cards.map((c) => c.part), [1, 2, 3]);
      expect(
        cards.every(
          (c) => c.parts == 3 && c.speaker == SideStory.all[arc].title,
        ),
        isTrue,
      );
      expect(SideStory.unlocked(arc, level), hasLength(w * 3));
      final unlocked = SideStory.unlocked(arc, level + 1);
      expect(unlocked, hasLength((w + 1) * 3));
      final text = cards.map((c) => c.text);
      expect(unlocked.skip(w * 3).map((c) => c.text), text);
      lines.addAll(text);
    }
  }
  expect(lines, hasLength(54));
  expect(SideStory.onRoad(-1, 0), isEmpty);
  expect(SideStory.onRoad(6, 0), isEmpty);
  expect(SideStory.onRoad(0, 11), isEmpty);
}

void _dialogue() {
  var count = 0;
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
      final deck = _deck(w, l);
      final pair = RoadDialogue.forStage(w, l)!;
      final cards = deck.complete(caught: false);
      final index = cards.indexWhere((c) => c.text == pair.mine);
      expect(index, greaterThan(0));
      expect(cards[index + 1].text, pair.yours);
      expect(cards[index + 1].answer, isTrue);
      expect(cards.last.text, LetterStory.forStage(w, l)!.ending);
      expect(
        cards.map((c) => c.text),
        isNot(contains(StoryEcho.forStage(w, l))),
      );
      expect(deck.complete(caught: true), hasLength(cards.length + 1));
      expect(deck.history, isEmpty);
      for (var i = 0; i <= cards.length; i++) {
        _read(deck, 5.0 * i);
      }
      expect(deck.history, cards);
      count += cards.where((c) => c.parts > 1).length;
    }
  }
  expect(count, 186);
}

void _late() {
  for (final start in [3, 5, 6]) {
    final deck = _deck(0, 0);
    final normal = deck.complete(caught: false);
    for (var i = 0; i <= start; i++) {
      _read(deck, i * 5.0);
    }
    expect(deck.resumeIndex, start == 3 ? 3 : 5);
    final receipt = 5.0 * start + 1;
    _read(deck, receipt, caught: true);
    final atGoal = deck.complete(caught: true);
    final end = start == 3 ? 5 : 8;
    expect(atGoal.take(end), normal.take(end));
    expect(atGoal[end].text, StoryEcho.forStage(0, 0));
    expect(deck.history, normal.take(start + 1));
    for (var i = start + 1; i < atGoal.length; i++) {
      _read(deck, i * 5.0);
    }
    expect(deck.history, atGoal);
    expect(deck.resumeIndex, 0);
    expect(deck.complete(caught: true), atGoal);
  }
}

void _timing() {
  final deck = _deck(0, 0);
  final cards = deck.complete(caught: false);
  expect(_read(deck, 0), cards.first);
  expect(_read(deck, 1, visible: false), isNull);
  expect(_read(deck, 50, fraction: 0), cards.first);
  expect(_read(deck, 53, fraction: 0), cards.first);
  for (var i = 1; i < cards.length; i++) {
    _read(deck, 53 + 5.0 * i, fraction: 0, boss: true);
  }
  expect(deck.history, cards.take(cards.length - 1));
  expect(_read(deck, 105), cards.last);
  expect(_read(deck, 110), isNull);
  expect(deck.history, cards);
}

void _motion() {
  final p = GirlfriendPlayer(role: PlayerRole.lumei)..onGround = true;
  final game = MacaronGame(worldIndex: 0, levelIndex: 0, role: PlayerRole.lumei)
    ..player = p;
  final fx = LoveMotion(game)..update(.016);
  expect(fx.landing, isFalse);
  p.onGround = false;
  p.velocity.y = -300;
  fx.update(.016);
  expect(fx.takingOff, isTrue);
  for (var i = 0; i < 16; i++) {
    fx.update(.016);
  }
  p.onGround = true;
  fx.update(.016);
  expect(fx.landing, isTrue);
  fx.catchLetter(p.position.toOffset());
  fx.answer();
  game.userPaused = true;
  for (var i = 0; i < 160; i++) {
    fx.update(.016);
  }
  expect(fx.together && fx.unfolding, isTrue);
  game.userPaused = false;
  for (var i = 0; i < 160; i++) {
    fx.update(.016);
  }
  expect(fx.landing || fx.takingOff || fx.unfolding || fx.together, isFalse);
  fx.answer();
  p.x += 400;
  fx.update(.016);
  expect(fx.together, isFalse);
  fx.reduceMotion = true;
  fx.answer();
  fx.catchLetter(p.position.toOffset());
  expect(fx.together || fx.unfolding, isFalse);
}
