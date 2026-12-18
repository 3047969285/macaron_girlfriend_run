import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
    });
    await SaveService.instance.init();
  });
  for (final window in const [
    Size(1020, 1006),
    Size(1624, 998),
    Size(568, 260),
    Size(844, 390),
    Size(390, 844),
  ]) {
    testWidgets('封面 $window 保留剧情、角色、相册与所有入口', (t) => _cover(t, window));
  }
  testWidgets('窄屏系统大字下仍能点开全部入口', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.7;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _cover(t, const Size(568, 260));
  });
  testWidgets('从封面打开玩法可查看纸鸟和翻面操作', _instructions);
}

Future<void> _open(WidgetTester t, Size window) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = window;
  if (window == const Size(844, 390)) {
    t.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
  }
  addTearDown(t.view.resetPadding);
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
  expect(t.takeException(), isNull);
}

Future<void> _cover(WidgetTester t, Size window) async {
  await _open(t, window);
  final opening = LetterStory.forStage(0, 0)!.opening;
  for (final label in ['经典跑酷', '选关地图', '玩法', '设置', '任务', '糖果商店']) {
    expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
  }
  expect(find.bySemanticsLabel('查看合照，已找回 0 首歌').hitTestable(), findsOneWidget);
  expect(find.text(opening), findsOneWidget);
  expect(find.text('已通关 0 / 66'), findsOneWidget);
  final title = find.text('心跳频率1-1');
  expect(title, findsOneWidget);
  expect(find.text('Sweet Trek'), findsOneWidget);
  final portrait = find.image(const AssetImage(LumeiArt.asset));
  expect(portrait, findsOneWidget);
  if (window.width > window.height) {
    expect(t.getTopRight(title).dx, lessThan(t.getTopLeft(portrait).dx));
    expect(t.getBottomLeft(portrait).dy, greaterThan(window.height * .7));
    expect(t.getSize(portrait).height, greaterThan(window.height * .44));
  }
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _instructions(WidgetTester t) async {
  await _open(t, const Size(1020, 1006));
  await t.tap(find.text('玩法'));
  await t.pumpAndSettle();
  final instruction = find.textContaining(
    '点「纸鸟」或按 E，画线接住两半心。按空格或点「翻面」切换水面和倒影。',
  );
  expect(find.textContaining('跳起接住跑道上的合照'), findsNothing);
  expect(find.textContaining('走进回忆后'), findsOneWidget);
  await t.scrollUntilVisible(instruction, 100);
  expect(instruction, findsOneWidget);
  expect(t.takeException(), isNull);
  await t.pumpWidget(const SizedBox.shrink());
  // 首次点击触发浏览器音效预热，等素材加载保护计时器结束。
  await t.pump(const Duration(seconds: 4));
}
