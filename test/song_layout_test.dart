import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/splash_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });

  testWidgets('slow artwork cannot hold the launch screen open', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashPage()));
    await tester.pump(const Duration(milliseconds: 1501));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(SplashPage), findsNothing);
  });

  group('667 × 320', _smallScreenMenus);

  testWidgets('keyboard hides the wheel until a tap on the playfield', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpWidget(
      const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.byIcon(Icons.touch_app_outlined), findsOneWidget);
    expect(find.text('跳').hitTestable(), findsNothing);
    await tester.tapAt(const Offset(420, 180));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.byIcon(Icons.touch_app_outlined), findsNothing);
    expect(find.text('跳').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

void _smallScreenMenus() {
  testWidgets('home shows the retry level and total cleared separately', (
    tester,
  ) async {
    _useSmallScreen(tester);
    await SaveService.instance.unlockThrough(17);
    await SaveService.instance.setLastPlayed(1, 1);
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    expect(find.textContaining('白鬃洞穴'), findsOneWidget);
    expect(find.text('已通关 17 / 66'), findsOneWidget);
    expect(find.text('设置').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'all chapters visible on a small landscape phone and locks respected',
    (tester) async {
      _useSmallScreen(tester);
      await SaveService.instance.unlockThrough(2);
      await SaveService.instance.setStars(0, 3);
      await SaveService.instance.setBestScore(0, 12345);
      await tester.pumpWidget(const MaterialApp(home: WorldMapPage()));
      final levels = tester
          .widgetList<LevelTileFeedback>(find.byType(LevelTileFeedback))
          .toList();
      expect(levels, hasLength(12));
      expect(levels.where((l) => l.onTap != null), hasLength(3));
      expect(find.text('纪录 12345'), findsOneWidget);
      expect(find.text('白纱河堤'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(tester.getBottomRight(find.text('通关 Boss 解锁')).dy, lessThan(320));
      expect(tester.takeException(), isNull);
    },
  );
}

void _useSmallScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(667, 320);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
