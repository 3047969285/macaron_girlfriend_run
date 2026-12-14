import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('黎明只随地图前进：起点蓝调、站前转暖、过站还原原画', () async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(.1);
    DawnArt.drawMorning(canvas, 1248, 0);
    final picture = recorder.endRecording();
    final image = await picture.toImage(600, 128);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    picture.dispose();
    final night = bytes.getUint32(4 * 2);
    final station = bytes.getUint32(4 * 360);
    expect(night & 255, greaterThan(station & 255));
    expect(night >> 8 & 255, greaterThan(night >> 24));
    expect(station >> 24, greaterThan(station >> 8 & 255));
    expect(bytes.getUint32(4 * 550), 0);
  });

  test('六种报站怪保持原判定框：步伐、预警、收铃与离地有可见差异', () async {
    const sizes = {
      EnemyKind.shell: Size(48, 40),
      EnemyKind.roller: Size(46, 46),
      EnemyKind.swooper: Size(42, 36),
      EnemyKind.popper: Size(42, 36),
      EnemyKind.trapper: Size(42, 36),
      EnemyKind.hopper: Size(42, 36),
    };
    for (final kind in EnemyKind.values) {
      expect(DawnArt.applies(4, 0, kind), sizes.containsKey(kind));
      expect(DawnArt.applies(4, 1, kind), isFalse);
      expect(DawnArt.applies(1, 0, kind), isFalse);
    }
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    // 一次光栅化：每列一种敌人，每行一种状态。
    const stride = 64;
    for (final (col, kind) in sizes.keys.indexed) {
      for (var state = 0; state < 6; state++) {
        canvas.save();
        canvas.translate(col * stride + 32, state * stride + 55);
        DawnArt.drawEnemy(
          canvas,
          kind: kind,
          hitSize: sizes[kind]!,
          distance: state == 1 ? 10 : 0,
          clock: state == 1 ? 1 : 0,
          warning: state == 2,
          guarding: state == 3 && kind == EnemyKind.shell,
          airborne: state == 4,
          hitPoints: state == 5 ? 1 : 2,
        );
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    final width = stride * sizes.length;
    final image = await picture.toImage(width, stride * 6);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    picture.dispose();
    for (final (col, kind) in sizes.keys.indexed) {
      final size = sizes[kind]!;
      final box = Rect.fromLTWH(
        32 - size.width / 2,
        55 - size.height,
        size.width,
        size.height,
      );
      final changed = List.filled(6, 0);
      var visible = 0;
      for (var y = 0; y < stride; y++) {
        for (var x = 0; x < stride; x++) {
          final offset = y * width + col * stride + x;
          final idle = bytes.getUint32(offset * 4);
          if (idle & 255 != 0) visible++;
          for (var state = 1; state < 6; state++) {
            final pixel = bytes.getUint32(
              (offset + width * stride * state) * 4,
            );
            if (pixel != idle) changed[state]++;
            if ((pixel | idle) & 255 != 0 &&
                !box.contains(Offset(x.toDouble(), y.toDouble()))) {
              fail('$kind 的状态 $state 超出命中框：$x, $y');
            }
          }
        }
      }
      expect(visible, greaterThan(390), reason: kind.name);
      expect(changed[1], greaterThan(55), reason: kind.name);
      expect(changed[2], greaterThan(180), reason: kind.name);
      if (kind == EnemyKind.shell) {
        expect(changed[3], greaterThan(310));
        expect(changed[5], greaterThan(50));
      }
      if ([
        EnemyKind.swooper,
        EnemyKind.popper,
        EnemyKind.hopper,
      ].contains(kind)) {
        expect(changed[4], greaterThan(38), reason: kind.name);
      }
    }
  });
}
