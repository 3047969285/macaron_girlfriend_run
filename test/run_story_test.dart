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
  test('旧版已读不会跳过新版，已选分支、星级和钱包不变', _revisedEdition);
  test('最后一章回应第一次选择，兼容未做选择的旧存档', _finale);
  test('同角色同路线重玩少打断，改选、切换角色与旧进度仍能看到新故事', _replay);
  test('选择存档支持跨关、覆盖、隔离、重置和无效输入', _save);
  test('起落和回信各触发一次，暂停冻结，传送和死亡及时清除', _motion);
}

void _arcs() {
  final lines = <String>{};
  var scenes = 0;
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
      final deck = RunStory(w, l);
      expect(deck.nextMark, inInclusiveRange(.22, .49));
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
        expect(cards, hasLength(2));
        expect(cards.last.choice, isNotNull);
        final arc = SideStory.all[l ~/ 4];
        expect(cards.first.speaker, arc.title);
        lines.add(cards.first.text);
      }
      expect(deck.nextMark, isNull);
      expect(deck.take(won: false, caught: false), isNull);
      if (l == 10) {
        final mail = deck.take(won: true, caught: false)!;
        scenes++;
        expect(mail.kind, MemoryKind.letter);
        expect(mail.cards.every((c) => c.text.trim().isNotEmpty), isTrue);
        expect(
          mail.cards.where((c) => c.speaker == '你的回信').map((c) => c.text),
          StoryChapter.chapters[w].replyPages,
        );
      }
      expect(deck.take(won: true, caught: true), isNull);
    }
  }
  expect(scenes, 90);
  expect(lines, hasLength(18));
  expect(SideStory.onRoad(-1, 0), isEmpty);
  expect(SideStory.onRoad(6, 0), isEmpty);
  expect(SideStory.onRoad(0, 11), isEmpty);
}

void _dialogue() {
  final thoughts = <String>{};
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < 11; l++) {
      final normal = RunStory(
        w,
        l,
        previous: l == 0 ? null : true,
        firstChoice: true,
        recognized: w > 0 || l > 6,
      );
      final moment = MemoryMoment.at(w, l);
      final first = normal.take(won: false, caught: true)!.cards;
      expect(first.first.inspect, moment.action);
      expect(first.map((c) => c.text), contains(moment.thought));
      thoughts.add(moment.thought);
      final echo = StoryEcho.forStage(w, l)!;
      final dedication = w == 0 && l == 0;
      expect(first.where((c) => c.text == echo), hasLength(dedication ? 1 : 0));
      expect(normal.heard, dedication, reason: '首张合照有题字，已有对白时纸条留在关底明信片上');
      expect(first.length, lessThanOrEqualTo(normal.shouldUnveil ? 6 : 4));
      final after = normal.take(won: true, caught: true);
      expect(
        after?.cards.map((c) => c.text) ?? <String>[],
        isNot(contains(echo)),
      );
      expect(normal.take(won: true, caught: true), isNull);
    }
  }
  expect(thoughts, hasLength(66));
  final old = RunStory(0, 1);
  final quiet = old.take(won: false, caught: true)!;
  expect(old.heard, isTrue);
  expect(quiet.cards.last.text, StoryEcho.forStage(0, 1));
  final known = RunStory(1, 5, recognized: true);
  final fallback = known.take(won: false, caught: true)!;
  final pair = RoadDialogue.forStage(1, 5)!;
  expect(fallback.cards.reversed.take(2).map((c) => c.text), [
    pair.yours,
    pair.mine,
  ]);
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
    expect(mail, hasLength(answer == null ? 6 : 7));
    expect(mail.last.speaker, '一周后');
    expect(mail.where((c) => c.inspect == '按下快门'), hasLength(1));
    if (answer != null) expect(mail.first.text, contains(answer ? '闹钟' : '原照'));
  }
}

Future<void> _replay() async {
  SharedPreferences.setMockInitialValues({'album.v1.story.read.v2.lumei': 12});
  final save = SaveService.instance;
  await save.init(slot: SaveSlot.album);
  const role = PlayerRole.lumei;
  final original = RunStory(0, 1, previous: true);
  expect(save.lastReadPath(1, role), isNull);
  await save.rememberReadPath(1, role, original.path);
  await save.init(slot: SaveSlot.album);
  final saved = save.lastReadPath(1, role);
  expect(saved, original.path);
  final same = RunStory(0, 1, previous: true, lastRead: saved);
  expect(same.nextMark, isNull);
  expect(same.take(won: true, caught: false), isNull);
  final changed = RunStory(0, 1, previous: false, lastRead: saved);
  expect(changed.nextMark, isNotNull);
  expect(save.lastReadPath(1, PlayerRole.girlfriend), isNull);
  final branch = RunStory(0, 0, lastRead: RunStory(0, 0).path);
  expect(branch.nextMark, .68);
  expect(branch.take(won: true, caught: false)!.cards.single.choice, isNotNull);
  final finalPath = RunStory(5, 10, firstChoice: true, previous: false).path;
  final finale = RunStory(
    5,
    10,
    firstChoice: true,
    previous: false,
    lastRead: finalPath,
    recognized: true,
  );
  expect(finale.take(won: true, caught: false), isNull);
  expect(
    RunStory(5, 10, firstChoice: false, previous: false).path,
    isNot(finalPath),
  );
  await save.rememberReadPath(1, role, 9);
  await save.rememberReadPath(-1, role, 2);
  await save.rememberReadPath(66, role, 2);
  expect(save.lastReadPath(1, role), saved);
  expect(save.lastReadPath(-1, role), isNull);
  expect(save.lastReadPath(66, role), isNull);
  await save.init();
  expect(save.lastReadPath(1, role), isNull);
  await save.init(slot: SaveSlot.album);
  await save.resetProgress();
  expect(save.lastReadPath(1, role), isNull);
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
  p.kill();
  fx.answer();
  fx.catchLetter(p.position.toOffset());
  fx.update(.016);
  expect(fx.together || fx.unfolding, isFalse);
}

Future<void> _revisedEdition() async {
  const legacy = 'album.v1.story.read.v1.lumei';
  const role = PlayerRole.lumei;
  SharedPreferences.setMockInitialValues({
    legacy: '0',
    'album.v1.wallet_coins': 43,
  });
  final save = SaveService.instance;
  await save.init(slot: SaveSlot.album);
  await save.setStars(0, 3);
  await save.keepStoryChoice(0, true, role: role);
  final deck = RunStory(0, 0, role: role, lastRead: save.lastReadPath(0, role));
  expect(deck.nextMark, .22);
  await save.rememberReadPath(0, role, deck.path);
  await save.init(slot: SaveSlot.album);
  final replay = RunStory(0, 0, role: role, lastRead: save.lastReadPath(0, role));
  expect(replay.nextMark, .68);
  expect((await SharedPreferences.getInstance()).getString(legacy), '0');
  expect(save.starsOf(0), 3);
  expect(save.walletCoins, 43);
  expect(save.storyChoice(0, role: role), isTrue);
}
