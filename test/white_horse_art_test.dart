import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/white_horse_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('守关兽只替换指定关卡，护甲、预警和落地状态可辨，不超出命中区', () async {
    const sizes = {
      EnemyKind.roller: ui.Size(46, 46),
      EnemyKind.shell: ui.Size(48, 40),
      EnemyKind.popper: ui.Size(42, 36),
    };
    for (final kind in EnemyKind.values) {
      expect(WhiteHorseArt.applies(1, 0, kind), sizes.containsKey(kind));
      expect(WhiteHorseArt.applies(1, 1, kind), isFalse);
      expect(WhiteHorseArt.applies(0, 0, kind), isFalse);
    }
    for (final (kind, size) in sizes.entries.map((e) => (e.key, e.value))) {
      Future<List<int>> pixels({
        bool warning = false,
        bool guarding = false,
        bool airborne = false,
        int health = 2,
        double distance = 0,
      }) async {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 55);
        WhiteHorseArt.drawEnemy(
          canvas,
          kind: kind,
          hitSize: size,
          distance: distance,
          warning: warning,
          guarding: guarding,
          airborne: airborne,
          hitPoints: health,
        );
        final pic = recorder.endRecording();
        final image = await pic.toImage(64, 64);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final data = List.generate(64 * 64, (i) => bytes.getUint32(i * 4));
        image.dispose();
        pic.dispose();
        final visible = [
          for (var i = 0; i < data.length; i++)
            if (data[i] & 255 != 0) i,
        ];
        expect(visible.length, greaterThan(420), reason: '$kind');
        final hit = ui.Rect.fromLTWH(
          32 - size.width / 2,
          55 - size.height,
          size.width,
          size.height,
        );
        expect(
          visible.every(
            (i) => hit.contains(
              ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble()),
            ),
          ),
          isTrue,
        );
        return data;
      }

      final rest = await pixels();
      int changed(List<int> frame) => [
        for (var i = 0; i < rest.length; i++)
          if (rest[i] != frame[i]) i,
      ].length;
      expect(changed(await pixels(warning: true)), greaterThan(150));
      expect(changed(await pixels(distance: 10)), greaterThan(45));
      if (kind == EnemyKind.shell) {
        expect(changed(await pixels(guarding: true)), greaterThan(340));
        expect(changed(await pixels(health: 1)), greaterThan(38));
      }
      if (kind == EnemyKind.popper) {
        expect(changed(await pixels(airborne: true)), greaterThan(280));
      }
    }
  });
}
