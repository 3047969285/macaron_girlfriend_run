import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/white_mane_cave_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('洞内有实色岩层，右边走出洞口后完全还原草原原画', () async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(.1);
    WhiteManeCaveArt.drawCave(canvas, 1248, 2400);
    final picture = recorder.endRecording();
    final image = await picture.toImage(700, 125);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    picture.dispose();
    image.dispose();

    int pixel(int x, int y) => bytes.getUint32((y * 700 + x) * 4);
    expect(pixel(280, 85) & 255, 255);
    expect(pixel(385, 85) & 255, 255);
    expect(pixel(280, 85), isNot(pixel(385, 85)));
    expect(pixel(660, 85), 0);
  });

  test('象牙蝠、甜霜虫与晶甲预警清晰，形状不会超出原命中框', () async {
    const sizes = {
      EnemyKind.trapper: Size(42, 36),
      EnemyKind.swooper: Size(42, 36),
      EnemyKind.shell: Size(48, 40),
    };
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const stride = 64;
    for (final kind in EnemyKind.values) {
      expect(WhiteManeCaveArt.applies(1, 1, kind), sizes.containsKey(kind));
      expect(WhiteManeCaveArt.applies(1, 0, kind), isFalse);
      expect(WhiteManeCaveArt.applies(1, 2, kind), isFalse);
      expect(WhiteManeCaveArt.applies(0, 1, kind), isFalse);
    }
    for (final (col, kind) in sizes.keys.indexed) {
      for (var state = 0; state < 5; state++) {
        canvas.save();
        canvas.translate(col * stride + 32, state * stride + 55);
        WhiteManeCaveArt.drawEnemy(
          canvas,
          kind: kind,
          hitSize: sizes[kind]!,
          phase: state == 1 ? 1.3 : 0,
          warning: state == 2,
          guarding: state == 3 && kind == EnemyKind.shell,
          hp: state == 4 ? 1 : 2,
        );
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    final width = stride * sizes.length;
    final image = await picture.toImage(width, stride * 5);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    picture.dispose();
    image.dispose();
    for (final (col, kind) in sizes.keys.indexed) {
      final size = sizes[kind]!;
      final hit = Rect.fromLTWH(
        32 - size.width / 2,
        55 - size.height,
        size.width,
        size.height,
      );
      final changed = List.filled(5, 0);
      var visible = 0;
      for (var y = 0; y < stride; y++) {
        for (var x = 0; x < stride; x++) {
          final pos = col * stride + y * width + x;
          final rest = bytes.getUint32(pos * 4);
          if (rest & 255 != 0) visible++;
          for (var state = 1; state < 5; state++) {
            final next = bytes.getUint32((pos + width * stride * state) * 4);
            if (rest != next) changed[state]++;
            if ((rest | next) & 255 != 0 &&
                !hit.contains(Offset(x.toDouble(), y.toDouble()))) {
              fail('$kind 在 $state 的绘制超出命中框');
            }
          }
        }
      }
      expect(visible, greaterThan(380), reason: kind.name);
      expect(changed[1], greaterThan(55), reason: kind.name);
      expect(changed[2], greaterThan(130), reason: kind.name);
      if (kind == EnemyKind.shell) {
        expect(changed[3], greaterThan(230));
        expect(changed[4], greaterThan(21));
      }
    }
  });
}
