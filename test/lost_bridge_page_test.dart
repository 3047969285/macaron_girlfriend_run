import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/lost_bridge_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
    });
    await SaveService.instance.init();
  });

  for (final size in [const Size(360, 640), const Size(667, 320)]) {
    testWidgets('Disconnected and both distinct endings at ${size.width}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(theme: MacaronColors.theme, home: const LostBridgePage()),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pump();
      }

      final walk = find.text('走这条路');
      await tap(walk);
      expect(find.textContaining('还没接到'), findsOneWidget);
      for (final row in [0, 4]) {
        for (final id in ['1-2', '4-$row', '5-$row']) {
          await tap(find.byKey(ValueKey('lost-$id')));
        }
        expect(find.text('桥板剩 0 / 3'), findsOneWidget);
        await tap(find.byKey(const ValueKey('lost-3-2')));
        expect(find.textContaining('桥板用完了'), findsOneWidget);
        await tap(walk);
        expect(find.byKey(const ValueKey('lost-ending')), findsNothing);
        for (var step = 0; step < 11; step++) {
          await tester.pump(const Duration(milliseconds: 443));
        }
        expect(
          find.textContaining(row == 0 ? '灯下 · 灯还亮着' : '湖边 · 没走回原处'),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('lost-traveller')), findsOneWidget);
        expect(
          find.byKey(
            ValueKey('lost-vignette-${row == 0 ? 'lantern' : 'shore'}'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tap(find.text('试试另一条路'));
        expect(find.text('桥板剩 3 / 3'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
