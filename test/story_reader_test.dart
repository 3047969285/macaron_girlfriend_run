import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/letter_caption.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_reader.dart';
import 'package:macaron_girlfriend_run/ui/story_vignette.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  testWidgets('第一次点经典跑酷立即进关，故事在跑道中开始', _intro);
  testWidgets('进入新曲首关也可直接操作，回看可用键盘退出', _nextSong);
  testWidgets('故事回看只解锁已到达章节，不抢跑、不改关卡记录', _archive);
  testWidgets('刚开局不能从故事提前看回信和后五章', _locked);
  testWidgets('六章都可翻到另一位主角的来信，末章返回首页', _letters);
  testWidgets('回看时手机横竖屏切换保留页码，大字窄屏可正常返回', _rotate);
  testWidgets('暂停只翻已读卡，结算补齐故事，键盘和触屏能接着开跑', _replayRun);
  testWidgets('回看只解锁已通关的三幕，返回时仍在原来的故事页', _sideStories);
  testWidgets('章末在结算中直接收到回信，下一世界立即开跑', _chapterWin);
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

Future<void> _intro(WidgetTester t) async {
  await _show(t);
  await _tap(t, '经典跑酷');
  expect(find.byType(StoryReader), findsNothing);
  expect(find.byType(LetterCaption), findsOneWidget);
  final play = t.widget<PlayPage>(find.byType(PlayPage));
  expect(
    (play.worldIndex, play.levelIndex, play.origin),
    (0, 0, PlayOrigin.home),
  );
  await _close(t);
}

Future<void> _nextSong(WidgetTester t) async {
  await _save.unlockThrough(11);
  await _save.setLastPlayed(1, 0);
  await _show(t);
  await _tap(t, '故事');
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await _settle(t);
  expect(find.text(_first[0].pages[1]), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await _settle(t);
  await _tap(t, '经典跑酷');
  expect(find.byType(StoryReader), findsNothing);
  final play = t.widget<PlayPage>(find.byType(PlayPage));
  expect((play.worldIndex, play.levelIndex), (1, 0));
  await _close(t);
}

Future<void> _chapterWin(WidgetTester t) async {
  await _save.unlockThrough(10);
  await _save.setLastPlayed(0, 10);
  await _show(t, size: const Size(568, 260));
  await _tap(t, '经典跑酷');
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(game.levelIndex, 10);
  game.pauseEngine();
  game.onWin!(
    const LevelResult(
      cleared: true,
      score: 4321,
      coins: 15,
      stars: 2,
      kills: 1,
      timeLeft: 90,
      bossCleared: true,
    ),
  );
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  expect(find.text(_first.first.reply), findsOneWidget);
  expect(find.text('下一世界').hitTestable(), findsOneWidget);
  await _tap(t, '下一世界');
  await _settle(t);
  final play = t.widget<PlayPage>(find.byType(PlayPage));
  expect((play.worldIndex, play.levelIndex), (1, 0));
  expect(find.byType(StoryReader), findsNothing);
  await _close(t);
}

Future<void> _replayRun(WidgetTester t) async {
  await _show(t, size: const Size(844, 390));
  await _tap(t, '经典跑酷');
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  await t.sendKeyEvent(LogicalKeyboardKey.keyP);
  await _settle(t);
  await _tap(t, '回看故事卡');
  expect(find.text('1 / 1'), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.keyP);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await _settle(t);
  expect(game.userPaused, isTrue);
  await _tap(t, '继续');
  expect(game.userPaused, isFalse);
  game.pauseEngine();
  game.onWin!(
    const LevelResult(
      cleared: true,
      score: 1100,
      coins: 15,
      stars: 2,
      kills: 1,
      timeLeft: 90,
      bossCleared: false,
    ),
  );
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  await _tap(t, '接着读故事卡');
  expect(find.text('2 / 9'), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
  await _settle(t);
  expect(find.text('1 / 9'), findsOneWidget);
  await _tap(t, '返回');
  await _tap(t, '下一关');
  await _settle(t);
  expect(t.widget<PlayPage>(find.byType(PlayPage)).levelIndex, 1);
  await _close(t);
}

Future<void> _sideStories(WidgetTester t) async {
  await _save.unlockThrough(1);
  await _show(t, size: const Size(568, 260));
  await _tap(t, '故事');
  await _tap(t, '下一页');
  await _tap(t, '沿途故事');
  final locked = find.widgetWithText(PopupMenuItem<int>, '两张车票');
  expect(t.widget<PopupMenuItem<int>>(locked).enabled, isFalse);
  await _tap(t, '照相馆');
  expect(find.text('1 / 3'), findsOneWidget);
  expect(find.text(SideStory.onRoad(0, 0).first.text), findsOneWidget);
  await _tap(t, '返回');
  expect(find.text(_first.first.pages[1]), findsOneWidget);
  expect(_save.unlockedGlobalIndex, 1);
  await _close(t);
}

Future<void> _archive(WidgetTester t) async {
  await _save.unlockThrough(11);
  await _save.setLastPlayed(0, 8);
  await _save.setSongPosition(0, const Duration(seconds: 54));
  await _show(t);
  await _tap(t, '故事');
  await _tap(t, '下一页');
  await _tap(t, '下一页');
  await _tap(t, '拆开回信');
  expect(find.text(_first[0].reply), findsOneWidget);
  await _tap(t, '下一章');
  expect(find.text(_first[1].pages.first), findsOneWidget);
  expect(
    t
        .widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_right),
        )
        .onPressed,
    isNull,
  );
  await _tap(t, '下一页');
  await _tap(t, '下一页');
  expect(find.text('拆开回信'), findsNothing);
  await _tap(t, '回到首页');
  expect(_save.unlockedGlobalIndex, 11);
  expect(_save.lastLevelIndex, 8);
  expect(_save.songPosition(0), const Duration(seconds: 54));
  await _close(t);
}

Future<void> _locked(WidgetTester t) async {
  await _show(t);
  await _tap(t, '故事');
  expect(
    t
        .widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_right),
        )
        .onPressed,
    isNull,
  );
  await _tap(t, '下一页');
  await _tap(t, '下一页');
  expect(find.text('拆开回信'), findsNothing);
  await _tap(t, '回到首页');
  await _tap(t, '经典跑酷');
  expect(find.byType(PlayPage), findsOneWidget);
  await _close(t);
}

Future<void> _letters(WidgetTester t) async {
  await _save.unlockThrough(66);
  await _show(t, size: const Size(568, 260));
  await _tap(t, '故事');
  for (var world = 0; world < 6; world++) {
    final chapter = _first[world];
    for (var page = 0; page < 3; page++) {
      expect(find.text(chapter.pages[page]), findsOneWidget);
      final art = t.widget<StoryVignette>(find.byType(StoryVignette));
      expect((art.world, art.page), (world, page));
      await _tap(t, page == 2 ? '拆开回信' : '下一页');
    }
    expect(find.text(chapter.reply), findsOneWidget);
    await _tap(t, world == 5 ? '回到首页' : '下一章');
  }
  expect(find.byType(StoryReader), findsNothing);
  await _close(t);
}

Future<void> _rotate(WidgetTester t) async {
  t.platformDispatcher.textScaleFactorTestValue = 1.6;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await _show(t, size: const Size(568, 260));
  await _tap(t, '故事');
  await t.fling(find.byType(StoryVignette), const Offset(-115, 0), 660);
  await _settle(t);
  t.view.physicalSize = const Size(390, 844);
  await _settle(t);
  expect(find.text(_first[0].pages[1]), findsOneWidget);
  await _tap(t, '下一页');
  await _tap(t, '回到首页');
  expect(find.byType(StoryReader), findsNothing);
  await _close(t);
}
