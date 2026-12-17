import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/love_motion.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/memory_moment.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

void main() {
  test('六首歌共有九十幕，三条支线逐章靠近，六封回信只在关底出现', _arcs);
  test('每关调查各自信物，早接和晚接纸鸟都只读一次私信', _dialogue);
  test('十八次选择的两种回答，都会在下一关留下痕迹', _paths);
  test('最后一章回应第一次选择，兼容未做选择的旧存档', _finale);
  test('选择存档支持跨关、覆盖、隔离、重置和无效输入', _save);
  test('起落和回信各触发一次，暂停冻结，传送和减少动画及时清除', _motion);
}

void _arcs() {
  final lines = <String>{};
  var scenes = 0;
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
      final deck = RunStory(w, l);
      expect(deck.nextMark, inInclusiveRange(.22, .45));
      final encounter = deck.take(won: false, caught: false)!;
      scenes++;
      expect(encounter.kind, MemoryKind.encounter);
      if (l == 0) {
        expect(
          encounter.cards.take(3).map((c) => c.text),
          StoryChapter.chapters[w].pages,
        );
      }
      if ([0, 4, 8].contains(l)) {
        expect(deck.nextMark, .68);
        final cards = deck.take(won: false, caught: false)!.cards;
        scenes++;
        expect(cards, hasLength(4));
        expect(cards.last.choice, isNotNull);
        final arc = SideStory.all[l ~/ 4];
        expect(cards.take(3).every((c) => c.speaker == arc.title), isTrue);
        lines.addAll(cards.take(3).map((c) => c.text));
      }
      expect(deck.nextMark, isNull);
      expect(deck.take(won: false, caught: false), isNull);
      if (l == 10) {
        final mail = deck.take(won: true, caught: false)!;
        scenes++;
        expect(mail.kind, MemoryKind.letter);
        expect(mail.cards.every((c) => c.text.trim().isNotEmpty), isTrue);
        expect(
          mail.cards
              .where((c) => c.speaker == '你的回信')
              .map((c) => c.text)
              .join(),
          StoryChapter.chapters[w].reply,
        );
      }
      expect(deck.take(won: true, caught: true), isNull);
    }
  }
  expect(scenes, 90);
  expect(lines, hasLength(54));
  expect(SideStory.onRoad(-1, 0), isEmpty);
  expect(SideStory.onRoad(6, 0), isEmpty);
  expect(SideStory.onRoad(0, 11), isEmpty);
}

void _dialogue() {
  final thoughts = <String>{};
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < 11; l++) {
      final normal = RunStory(w, l);
      final moment = MemoryMoment.at(w, l);
      final first = normal.take(won: false, caught: false)!.cards;
      expect(first.first.inspect, moment.action);
      expect(first.map((c) => c.text), contains(moment.thought));
      thoughts.add(moment.thought);
      final echo = StoryEcho.forStage(w, l)!;
      expect(first.map((c) => c.text), isNot(contains(echo)));
      final next = normal.take(won: true, caught: true);
      if (next != null) expect(next.cards.map((c) => c.text), contains(echo));
      final deck = RunStory(w, l);
      final pair = RoadDialogue.forStage(w, l)!;
      final cards = deck.take(won: true, caught: true)!.cards;
      expect(cards.reversed.take(3).map((c) => c.text), [
        pair.yours,
        pair.mine,
        echo,
      ]);
      expect(deck.heard, isTrue);
      final after = deck.take(won: true, caught: true);
      expect(
        after?.cards.map((c) => c.text) ?? <String>[],
        isNot(contains(echo)),
      );
      expect(deck.take(won: true, caught: true), isNull);
    }
  }
  expect(thoughts, hasLength(66));
}

void _paths() {
  final traces = <String>{};
  for (var w = 0; w < 6; w++) {
    for (final l in [0, 4, 8]) {
      final fork = MemoryChoice.at(w, l)!;
      expect(fork.first.action, isNot(fork.second.action));
      expect(fork.first.answer, isNot(fork.second.answer));
      for (final other in [true, false]) {
        final deck = RunStory(w, l + 1, previous: other);
        final trace = deck.take(won: false, caught: false)!.cards[1].text;
        expect(trace, fork.pick(other).trace);
        traces.add(trace);
      }
    }
  }
  expect(traces, hasLength(36));
}

void _finale() {
  for (final answer in [true, false, null]) {
    final deck = RunStory(5, 10, firstChoice: answer);
    deck.take(won: true, caught: false);
    final mail = deck.take(won: true, caught: false)!.cards;
    expect(mail, hasLength(answer == null ? 5 : 6));
    expect(mail.where((c) => c.inspect == '按下快门'), hasLength(1));
    if (answer != null) expect(mail.first.text, contains(answer ? '闹钟' : '原照'));
  }
}

Future<void> _save() async {
  SharedPreferences.setMockInitialValues({'album.v1.story.paths.v1': 45});
  final save = SaveService.instance;
  await save.init(slot: SaveSlot.album);
  expect(save.storyChoice(0), isNull);
  await save.keepStoryChoice(63, false);
  await save.keepStoryChoice(0, true);
  await save.keepStoryChoice(-1, true);
  await save.keepStoryChoice(66, true);
  await save.init();
  expect(save.storyChoice(0), isNull);
  await save.init(slot: SaveSlot.album);
  expect(save.storyChoice(0), isTrue);
  expect(save.storyChoice(63), isFalse);
  expect(save.storyChoice(1), isNull);
  await save.keepStoryChoice(0, false);
  expect(save.storyChoice(0), isFalse);
  await save.resetProgress();
  expect(save.storyChoice(0), isNull);
  expect(save.storyChoice(63), isNull);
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
