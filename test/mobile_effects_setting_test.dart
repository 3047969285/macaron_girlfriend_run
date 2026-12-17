import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('默认跟随系统，手动选择完整或轻柔时优先使用玩家设置', () async {
    SharedPreferences.setMockInitialValues({'run_effects': 'invalid'});
    final save = SaveService.instance;
    await save.init();
    expect(save.runEffects, RunEffects.system);
    for (final system in [true, false]) {
      expect(save.runEffects.reduced(system), system);
      expect(RunEffects.full.reduced(system), isFalse);
      expect(RunEffects.gentle.reduced(system), isTrue);
    }
  });

  testWidgets('小屏可选择特效，退出设置后仍保存且不修改静音', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(568, 280);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'music_on': false});
    final save = SaveService.instance;
    await save.init();
    await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
    for (final choice in [
      RunEffects.full,
      RunEffects.gentle,
      RunEffects.system,
    ]) {
      await tester.tap(find.byType(DropdownButton<RunEffects>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice.label).hitTestable().last);
      await tester.pumpAndSettle();
      await save.init();
      expect(save.runEffects, choice);
      expect(save.musicEnabled, isFalse);
      expect(tester.takeException(), isNull);
    }
  });
}
