import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/loopy_finish.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_run.dart';

final _save = SaveService.instance;
const _first = StoryChapter.chapters;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
      'synced_lyrics_16519941': '[00:00.00]风沙三关',
    });
    await _save.init(slot: SaveSlot.album);
  });
  testWidgets('经典跑酷直接进关，落地冻结，折返不重放，选择带到下一关', _intro);
  testWidgets('切换到新的歌曲世界，第一张在跑动中出现', _nextSong);
  testWidgets('快速冲线仍需完成相遇与选择，退出不结算', _exit);
  testWidgets('冲过首领收齐回信才解锁下一世界', _chapterWin);
  for (final role in PlayerRole.values) {
    testWidgets('实际进关相认，胜利后只保存本局跑者的进度 $role', (t) => _arrival(t, role));
  }
  for (final alternate in [false, true]) {
    testWidgets(
      '结局听见第一关的回应，按下快门才得到合照 $alternate',
      (t) => _shutter(t, alternate),
    );
  }
}

Future<void> _show(WidgetTester t, {Size size = const Size(1020, 1006)}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    MaterialApp(
      theme: MacaronColors.theme,
      builder: macaronAppShell,
      home: const HomePage(),
    ),
  );
  await t.pump(const Duration(milliseconds: 2400));
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 680));
  await t.pump();
  expect(t.takeException(), isNull);
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text).hitTestable());
  await _settle(t);
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 5));
}

MacaronGame get _game => find
    .byType(GameWidget<MacaronGame>)
    .evaluate()
    .map((e) => (e.widget as GameWidget<MacaronGame>).game!)
    .single;

Future<void> _reach(WidgetTester t, double fraction) async {
  final game = _game..pauseEngine();
  game.player.x = game.level.width * GameConstants.tileSize * fraction;
  game.player.onGround = true;
  game.onHudChanged!();
  await _settle(t);
}

void _win({bool boss = false}) {
  _game.pauseEngine();
  _game.onWin!(
    LevelResult(
      cleared: true,
      score: 4321,
      coins: 15,
      stars: 2,
      kills: 1,
      timeLeft: 90,
      bossCleared: boss,
    ),
  );
}

Future<void> _awards(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(seconds: 1));
  }
}

Future<void> _intro(WidgetTester t) async {
  await _show(t, size: const Size(844, 390));
  expect(find.text('故事'), findsNothing);
  await _tap(t, '经典跑酷');
  final game = _game;
  expect(find.byType(MemoryScene), findsNothing);
  expect(game.userPaused, isFalse);
  await _reach(t, .15);
  expect(find.byType(MemoryScene), findsNothing);
  await _reach(t, .31);
  expect(game.userPaused, isTrue);
  final frozen = (game.player.x, game.player.y, game.timeLeft);
  await t.sendKeyEvent(LogicalKeyboardKey.keyP);
  await t.pump(const Duration(seconds: 12));
  expect((game.player.x, game.player.y, game.timeLeft), frozen);
  final first = await readMemories(t);
  expect(first, [..._first[0].pages, StoryEcho.forStage(0, 0)]);
  expect(game.userPaused, isFalse);
  await _reach(t, .05);
  await _reach(t, .4);
  expect(find.byType(MemoryScene), findsNothing);
  await _reach(t, .73);
  final next = await readMemories(t, other: true);
  expect(next.first, allOf(contains('聊天'), contains('半小时'), contains('一直在听')));
  final path = MemoryChoice.at(0, 0)!.second;
  expect(next, [
    SideStory.onRoad(0, 0).single.text,
    MemoryChoice.at(0, 0)!.prompt,
    path.answer,
  ]);
  expect(_save.storyChoice(0), isNull);
  _win();
  await _awards(t);
  expect(_save.storyChoice(0), isTrue);
  expect(_save.starsOf(0), 2);
  expect(_save.lastReadPath(0, PlayerRole.lumei), 0);
  expect(find.text('回看故事卡'), findsNothing);
  await _tap(t, '下一关');
  await _settle(t);
  expect(_game.levelIndex, 1);
  expect(find.byType(MemoryScene), findsNothing);
  await _reach(t, .5);
  expect(await readMemories(t), contains(path.trace));
  await _close(t);
}

Future<void> _arrival(WidgetTester t, PlayerRole role) async {
  final alternate = role == PlayerRole.boyfriend;
  final level = alternate ? 6 : 5;
  final partner = Partner.of(role);
  await _save.setPlayerRole(role);
  await _save.unlockThrough(level);
  await _save.keepStoryChoice(0, alternate);
  await _save.setLastPlayed(0, level);
  await _show(t, size: const Size(844, 390));
  await _tap(t, '经典跑酷');
  expect(_game.role, role);
  await _reach(t, .52);
  final read = await readMemories(t);
  expect(read, hasLength(5));
  expect(read.any((text) => text.contains(partner.nickname)), isTrue);
  expect(_save.hasSeenFace(role), isFalse);
  _win();
  await _awards(t);
  final hug = find.byType(LoopyFinish);
  if (role == PlayerRole.lumei) {
    expect(t.widget<LoopyFinish>(hug).masked, isFalse);
  } else {
    expect(hug, findsNothing);
  }
  for (final other in PlayerRole.values) {
    expect(_save.hasSeenFace(other), other == role);
  }
  await _close(t);
}

Future<void> _nextSong(WidgetTester t) async {
  await _save.unlockThrough(11);
  await _save.setLastPlayed(1, 0);
  await _show(t);
  await _tap(t, '经典跑酷');
  expect((_game.worldIndex, _game.levelIndex), (1, 0));
  expect(find.byType(MemoryScene), findsNothing);
  await _reach(t, .33);
  expect(find.text(_first[1].pages.first), findsOneWidget);
  await _close(t);
}

Future<void> _exit(WidgetTester t) async {
  await _show(t);
  await _tap(t, '经典跑酷');
  _win();
  await _settle(t);
  expect(_save.starsOf(0), 0);
  expect(_save.unlockedGlobalIndex, 0);
  expect(find.byType(MemoryScene), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await _settle(t);
  await _tap(t, '离开本关');
  await _settle(t);
  expect(find.byType(PlayPage), findsNothing);
  expect(_save.starsOf(0), 0);
  expect(_save.unlockedGlobalIndex, 0);
  expect(_save.storyChoice(0), isNull);
  expect(_save.lastReadPath(0, PlayerRole.lumei), isNull);
  await _close(t);
}

Future<void> _chapterWin(WidgetTester t) async {
  await _save.unlockThrough(10);
  await _save.setLastPlayed(0, 10);
  await _show(t, size: const Size(568, 260));
  await _tap(t, '经典跑酷');
  expect(_game.levelIndex, 10);
  _win(boss: true);
  await _settle(t);
  expect(_save.unlockedGlobalIndex, 10);
  final text = await readMemories(t);
  expect(text.reversed.take(2).toList().reversed.join(), _first.first.reply);
  await _awards(t);
  expect(_save.unlockedGlobalIndex, 11);
  expect(find.byType(LoopyFinish), findsOneWidget);
  expect(find.text('下一世界').hitTestable(), findsOneWidget);
  await _tap(t, '下一世界');
  await _settle(t);
  expect((_game.worldIndex, _game.levelIndex), (1, 0));
  expect(find.byType(MemoryScene), findsNothing);
  await _close(t);
}

Future<void> _shutter(WidgetTester t, bool other) async {
  await _save.unlockThrough(65);
  await _save.keepStoryChoice(0, other);
  await _save.setLastPlayed(5, 10);
  await _show(t, size: const Size(844, 390));
  await _tap(t, '经典跑酷');
  await _reach(t, .42);
  await readMemories(t);
  _win(boss: true);
  await _settle(t);
  await t.pump(const Duration(seconds: 1));
  expect(find.textContaining(other ? '闹钟' : '原照'), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await _settle(t);
  await t.pump(const Duration(seconds: 4));
  await t.tapAt(const Offset(100, 160));
  await _settle(t);
  expect(find.text('按下快门'), findsOneWidget);
  expect(_save.starsOf(65), 0);
  final end = await readMemories(t);
  expect(end[1], contains('照片右边终于是你'));
  expect(end[end.length - 2], contains('笑得一模一样'));
  expect(end.last, allOf(contains('小蓝打来电话'), contains('晚点下')));
  await _awards(t);
  expect(_save.starsOf(65), 2);
  expect(find.byType(LoopyFinish), findsOneWidget);
  await _close(t);
}
