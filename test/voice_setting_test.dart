import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final sound in [true, false]) {
    testWidgets('音效开启为 $sound 时，人声选择单独保存，试听遵循音效开关', (tester) async {
      SharedPreferences.setMockInitialValues({
        'sound_on': sound,
        'music_on': !sound,
      });
      final save = SaveService.instance;
      await save.init();
      expect(save.loveVoiceEnabled, isTrue);
      await tester.pumpWidget(const MaterialApp(home: SettingsPage()));
      final toggle = find.byKey(const ValueKey('settings.loveVoice'));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      for (final enabled in [true, false, true]) {
        await save.init();
        expect(save.loveVoiceEnabled, enabled);
        expect(save.soundEnabled, sound);
        expect(save.musicEnabled, !sound);
        final label = !sound
            ? '音效已关闭'
            : enabled
            ? '试听人声'
            : '试听琴声';
        final preview = tester.widget<IconButton>(
          find.byWidgetPredicate((w) => w is IconButton && w.tooltip == label),
        );
        expect(preview.onPressed != null, sound);
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
