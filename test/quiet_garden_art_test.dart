import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_garden_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('夜庭访客只在静夜星门出现，脚步、警示与护甲清晰且轮廓不越出命中框', () async {
    const visitors = {
      EnemyKind.walker,
      EnemyKind.shell,
      EnemyKind.trapper,
      EnemyKind.roller,
      EnemyKind.hopper,
      EnemyKind.popper,
    };
    final silhouettes = <int>{};
    for (final kind in EnemyKind.values) {
      expect(QuietGardenArt.applies(3, 0, kind), visitors.contains(kind));
      expect(QuietGardenArt.applies(3, 1, kind), isFalse);
      expect(QuietGardenArt.applies(2, 0, kind), isFalse);
      if (!visitors.contains(kind)) continue;
      final size = switch (kind) {
        EnemyKind.shell => const ui.Size(48, 40),
        EnemyKind.roller => const ui.Size(46, 46),
        _ => const ui.Size(42, 36),
      };
      Future<int> frame({
        bool warning = false,
        bool guarding = false,
        bool airborne = false,
        int hp = 2,
        double distance = 0,
      }) async {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 55);
        QuietGardenArt.drawVisitor(
          canvas,
          kind: kind,
          hitSize: size,
          distance: distance,
          clock: 0,
          warning: warning,
          guarding: guarding,
          airborne: airborne,
          hitPoints: hp,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        picture.dispose();
        image.dispose();
        final visible = <int>[];
        final box = ui.Rect.fromLTWH(
          32 - size.width / 2,
          55 - size.height,
          size.width,
          size.height,
        );
        for (var i = 0; i < 64 * 64; i++) {
          if (bytes.getUint8(i * 4 + 3) == 0) continue;
          if (!box.contains(
            ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble()),
          )) {
            fail('$kind 轮廓超出实际可踩区域');
          }
          visible.add(i);
          visible.add(bytes.getUint32(i * 4));
        }
        expect(visible.length, greaterThan(820));
        return Object.hashAll(visible);
      }

      final rest = await frame();
      expect(silhouettes.add(rest), isTrue);
      expect(await frame(warning: true), isNot(rest));
      expect(await frame(distance: 9), isNot(rest));
      if (kind == EnemyKind.shell) {
        expect(await frame(guarding: true), isNot(rest));
        expect(await frame(hp: 1), isNot(rest));
      }
      if (kind == EnemyKind.hopper || kind == EnemyKind.popper) {
        expect(await frame(airborne: true), isNot(rest));
      }
    }
  });
}
