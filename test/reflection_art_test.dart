import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('镜甲、涟漪水母、泡泡鱼只出现在首章，动作可辨且轮廓不超出碰撞区域', () async {
    const cast = {
      EnemyKind.shell: ui.Size(48, 40),
      EnemyKind.popper: ui.Size(42, 36),
      EnemyKind.roller: ui.Size(46, 46),
    };
    for (final kind in EnemyKind.values) {
      expect(ReflectionArt.applies(2, 0, kind), cast.containsKey(kind));
      expect(ReflectionArt.applies(2, 1, kind), isFalse);
      expect(ReflectionArt.applies(1, 0, kind), isFalse);
    }
    for (final entry in cast.entries) {
      final kind = entry.key;
      final size = entry.value;
      // 每行依次对照静止、预警、移动、特殊动作、损伤，减少图像回读。
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)..translate(32, 55);
      for (int frame = 0; frame < 5; frame++) {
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
      if (kind != EnemyKind.roller) {
        expect(changes[3], greaterThan(280), reason: '$kind 防御或离地状态');
      }
      if (kind == EnemyKind.shell) {
        expect(changes[4], greaterThan(38), reason: '贝冠珍珠未随护甲减少');
      }
    }
  });
}
