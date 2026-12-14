import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/mist_rail_art.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_art.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_fountain_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (level, cast, applies) in [
    (
      0,
      {
        EnemyKind.shell: const ui.Size(48, 40),
        EnemyKind.popper: const ui.Size(42, 36),
        EnemyKind.roller: const ui.Size(46, 46),
      },
      ReflectionArt.applies,
    ),
    (
      1,
      {
        EnemyKind.swooper: const ui.Size(42, 36),
        EnemyKind.trapper: const ui.Size(42, 36),
        EnemyKind.bruiser: const ui.Size(52, 44),
      },
      ReflectionFountainArt.applies,
    ),
    (
      2,
      {
        EnemyKind.popper: const ui.Size(42, 36),
        EnemyKind.trapper: const ui.Size(42, 36),
        EnemyKind.roller: const ui.Size(46, 46),
        EnemyKind.shell: const ui.Size(48, 40),
      },
      MistRailArt.applies,
    ),
  ]) {
    test('《谁》第 ${level + 1} 关敌人的动作可辨且轮廓不超出命中区', () async {
      for (final kind in EnemyKind.values) {
        expect(applies(2, level, kind), cast.containsKey(kind));
        for (final other in [0, 1, 2]) {
          if (other != level) {
            expect(applies(2, other, kind), isFalse);
          }
        }
        expect(applies(1, 0, kind), isFalse);
      }
      for (final entry in cast.entries) {
        final kind = entry.key;
        final size = entry.value;
        // 每行依次对照静止、预警、移动、特殊动作、损伤，减少图像回读。
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 55);
        for (int frame = 0; frame < 5; frame++) {
          if (level == 0) {
            ReflectionArt.drawEnemy(
              canvas,
              kind: kind,
              hitSize: size,
              distance: frame == 2 ? 10 : 0,
              warning: frame == 1,
              guarding: frame == 3,
              airborne: frame == 3,
              hitPoints: frame == 4 ? 1 : 2,
            );
          } else if (level == 1) {
            ReflectionFountainArt.drawEnemy(
              canvas,
              kind: kind,
              hitSize: size,
              distance: frame == 2 ? 10 : 0,
              clock: frame == 2 ? .5 : 0,
              warning: frame == 1,
              attacking: frame == 3,
              hitPoints: frame == 4 ? 1 : 2,
            );
          } else {
            MistRailArt.drawEnemy(
              canvas,
              kind: kind,
              hitSize: size,
              distance: frame == 2 ? 10 : 0,
              warning: frame == 1,
              guarding: frame == 3,
              airborne: frame == 3,
              advancing: frame == 3,
              hitPoints: frame == 4 ? 1 : 2,
            );
          }
          canvas.translate(64, 0);
        }
        final picture = recorder.endRecording();
        final image = await picture.toImage(320, 64);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        image.dispose();
        picture.dispose();
        final hit = ui.Rect.fromLTWH(
          32 - size.width / 2,
          55 - size.height,
          size.width,
          size.height,
        );
        final changes = List.filled(5, 0);
        var visible = 0;
        for (int y = 0; y < 64; y++) {
          for (int x = 0; x < 64; x++) {
            final offset = 4 * (y * 320 + x);
            final idle = bytes.getUint32(offset);
            for (int i = 0; i < 5; i++) {
              final pixel = bytes.getUint32(offset + 4 * i * 64);
              if (pixel != idle) changes[i]++;
              if (pixel & 255 == 0) continue;
              if (i == 0) visible++;
              if (!hit.contains(ui.Offset(x.toDouble(), y.toDouble()))) {
                fail('$kind 第 $i 帧在 $x, $y 画出了命中区');
              }
            }
          }
        }
        expect(visible, greaterThan(420), reason: '$kind 主体不可见');
        expect(changes[1], greaterThan(150), reason: '$kind 预警不清晰');
        expect(changes[2], greaterThan(45), reason: '$kind 动作僵硬');
        if ({
          EnemyKind.shell,
          EnemyKind.popper,
          EnemyKind.swooper,
          EnemyKind.bruiser,
        }.contains(kind)) {
          expect(changes[3], greaterThan(280), reason: '$kind 防御或离地状态');
        }
        if (kind == EnemyKind.shell || kind == EnemyKind.bruiser) {
          expect(changes[4], greaterThan(38), reason: '头饰未随生命减少');
        }
      }
    });
  }
}
