import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final old in ['gentle', 'system', 'full']) {
    testWidgets('小屏设置移除特效选项，旧值 $old 不影响声音和进度', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(568, 280);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({
        'run_effects': old,
        'music_on': false,
        'unlocked_level': 5,
      });
      final save = SaveService.instance;
      await save.init();
      await t.pumpWidget(const MaterialApp(home: SettingsPage()));
      await t.scrollUntilVisible(find.text('音效音量'), 160);
      expect(find.text('跑酷特效'), findsNothing);
      expect(find.text('轻柔'), findsNothing);
      expect(save.musicEnabled, isFalse);
      expect(save.unlockedGlobalIndex, 5);
      expect(t.takeException(), isNull);
    });
  }
}
