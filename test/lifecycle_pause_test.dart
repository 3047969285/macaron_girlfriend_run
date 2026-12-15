import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'tutorial_done': true,
    });
    await SaveService.instance.init();
  });

  testWidgets('小屏暂停后横竖屏切换，三个操作都能直接点击', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(
      const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 1)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('暂停'));
    for (final (size, safe) in const [
      (Size(568, 320), FakeViewPadding()),
      (Size(390, 844), FakeViewPadding(top: 59, bottom: 34)),
      (Size(844, 390), FakeViewPadding(left: 49, right: 49, bottom: 21)),
    ]) {
      tester.view.physicalSize = size;
      tester.view.padding = safe;
      await tester.pump();
      for (final label in ['继续', '重试本关', '退出选关']) {
        expect(
          find.text(label).hitTestable(),
          findsOneWidget,
          reason: '$size $label',
        );
      }
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('继续'));
    await tester.pump();
    expect(find.text('退出选关'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a transient inactive state does not pause; going hidden does', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('切到后台啦'), findsNothing);

    // 点技能、跳跃或系统弹层造成的瞬时失焦：不暂停。
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('切到后台啦'), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('切到后台啦'), findsNothing);

    // 真正切到后台：暂停。
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(find.text('切到后台啦'), findsOneWidget);

    // 瞬间离开、马上回来：自动继续，不卡在暂停画面。
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('切到后台啦'), findsNothing);
  });

  testWidgets(
    'a long absence keeps the pause screen until the player returns',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 400);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      expect(find.text('切到后台啦'), findsOneWidget);

      // 真实等待超过“瞬间离开”的阈值（Stopwatch 不受测试假时钟控制）。
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2200)),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('切到后台啦'), findsOneWidget);
    },
  );
}
