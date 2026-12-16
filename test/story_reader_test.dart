import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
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
    });
    await _save.init(slot: SaveSlot.album);
  });
  testWidgets('从首页开场，等待读完才进关，重玩直接出发', _intro);
  testWidgets('退出未读完的序章不算已读，跳过后不再强制播放', _skip);
  testWidgets('故事回看只解锁已到达章节，不抢跑、不改关卡记录', _archive);
  testWidgets('刚开局不能从故事提前看回信和后五章', _locked);
  testWidgets('六章都可翻到另一位主角的来信，末章返回首页', _letters);
  testWidgets('手机横竖屏切换保留页码，大字窄屏可以点出发', _rotate);
  test('每章新起点才显示序章，存档隔离并随本地重置清除', _entry);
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
  expect(find.text(_first[0].pages.first), findsOneWidget);
  await t.pump(const Duration(seconds: 24));
  expect(find.byType(PlayPage), findsNothing);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await _settle(t);
  expect(find.text(_first[0].pages[1]), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
  await _settle(t);
  expect(find.text(_first[0].pages[0]), findsOneWidget);
  await _tap(t, '下一页');
  await _tap(t, '下一页');
  expect(find.text(_first[0].pages.last), findsOneWidget);
  await _tap(t, '出发');
  final play = t.widget<PlayPage>(find.byType(PlayPage));
  expect(
    (play.worldIndex, play.levelIndex, play.origin),
    (0, 0, PlayOrigin.home),
  );
  expect(_save.introSeen(0), isTrue);
  expect(PlayPage.entry(worldIndex: 0, levelIndex: 0), isA<PlayPage>());
  await _close(t);
}

Future<void> _skip(WidgetTester t) async {
  await _show(t);
  await _tap(t, '经典跑酷');
  await t.tap(find.byTooltip('返回'));
  await _settle(t);
  expect(_save.introSeen(0), isFalse);
  await _tap(t, '经典跑酷');
  await _tap(t, '跳过');
  expect(_save.introSeen(0), isTrue);
  expect(find.byType(StoryReader), findsNothing);
  expect(find.byType(PlayPage), findsOneWidget);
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
  expect(_save.introSeen(1), isTrue);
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
  await _tap(t, '经典跑酷');
  await t.fling(find.byType(StoryVignette), const Offset(-115, 0), 660);
  await _settle(t);
  t.view.physicalSize = const Size(390, 844);
  await _settle(t);
  expect(find.text(_first[0].pages[1]), findsOneWidget);
  await _tap(t, '下一页');
  await _tap(t, '出发');
  expect(find.byType(PlayPage), findsOneWidget);
  await _close(t);
}

Future<void> _entry() async {
  for (var world = 0; world < 6; world++) {
    await _save.unlockThrough(world * GameConstants.levelsPerWorld);
    expect(
      PlayPage.entry(worldIndex: world, levelIndex: 0),
      isA<ChapterEntry>(),
    );
    for (final level in [1, GameConstants.depthLevelIndex]) {
      expect(
        PlayPage.entry(worldIndex: world, levelIndex: level),
        isA<PlayPage>(),
      );
    }
    await _save.markIntroSeen(world);
    expect(PlayPage.entry(worldIndex: world, levelIndex: 0), isA<PlayPage>());
  }
  await _save.init(slot: SaveSlot.classic);
  expect(_save.introSeen(0), isFalse);
  await _save.init(slot: SaveSlot.album);
  expect(_save.introSeen(0), isTrue);
  await _save.resetProgress();
  expect(_save.introSeen(0), isFalse);
}
