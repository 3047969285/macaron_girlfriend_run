import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Lumei draws the bundled pink heart with a transparent foot anchor',
    () async {
      await LumeiArt.preload();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..translate(60, 100);
      LumeiArt.draw(
        canvas,
        phase: 0,
        running: false,
        airborne: false,
        blink: false,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(120, 110);
      picture.dispose();
      final rgba = (await image.toByteData())!;
      image.dispose();

      int alphaAt(int x, int y) => rgba.getUint8((y * 120 + x) * 4 + 3);
      expect(alphaAt(0, 0), 0);
      expect(alphaAt(60, 103), 0);
      var pink = 0;
      for (var y = 46; y < 77; y++) {
        for (var x = 23; x < 49; x++) {
          final i = (y * 120 + x) * 4;
          final r = rgba.getUint8(i);
          final g = rgba.getUint8(i + 1);
          final b = rgba.getUint8(i + 2);
          if (alphaAt(x, y) > 200 && r > 170 && b > g + 12) pink++;
        }
      }
      expect(pink, greaterThan(230));
    },
  );
}
