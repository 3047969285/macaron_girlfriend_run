import 'dart:ui';

import 'package:flame/components.dart' show Vector2, Vector2Extension;
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_sun_mirrors.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sun_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('光线取真实扫过的点，不能站起、落下或同一镜片重复点亮', () {
    const floor = 1248.0;
    final (column, height) = DawnSunCourse.mirrors.first;
    final x = column * GameConstants.tileSize;
    final y = floor - height;
    final mirrors = DawnSunMirrors(floor);
    final below = Rect.fromLTWH(x - 101, y + 8, 32, 56);
    final above = Rect.fromLTWH(x - 21, y - 16, 32, 56);
    expect(mirrors.advance(above, below), isFalse);
    expect(mirrors.advance(below, below.translate(80, -2)), isFalse);
    expect(
      mirrors.advance(
        below,
        Rect.fromLTRB(x - 16, y - 8, x + 16, below.bottom),
      ),
      isFalse,
    );

    const outside = DawnSunCourse.mirrorHalfWidth + 9;
    final before = Rect.fromCenter(
      center: Offset(x + outside - 35, y + 40),
      width: 32,
      height: 56,
    );
    final after = before.translate(47, -46);
    // 本帧结束的位置已在光线外，但角色在跨越光线时还在范围内。
    expect(after.center.dx - x, greaterThan(DawnSunCourse.mirrorHalfWidth));
    expect(mirrors.advance(before, after), isTrue);
    expect(mirrors.advance(before, after), isFalse);
    expect(mirrors.litCount, 1);

    final scene = PictureRecorder();
    final canvas = Canvas(scene)..translate(-x + 100, -y + 137);
    DawnSunArt.drawConservatory(canvas, floor);
    canvas.translate(0, floor);
    mirrors.render(canvas);
    scene.endRecording().dispose();
  });

  test('五种温室访客在原命中轮廓内有明显独立剪影', () async {
    final sizes = {
      for (final kind in [
        EnemyKind.walker,
        EnemyKind.hopper,
        EnemyKind.swooper,
        EnemyKind.trapper,
        EnemyKind.bruiser,
      ])
        kind: SoftEnemy(
          position: Vector2.zero(),
          leftBound: 0,
          rightBound: 100,
          difficulty: 1,
          speed: 50,
          kind: kind,
        ).size.toSize(),
    };
    for (final kind in EnemyKind.values) {
      expect(DawnSunArt.applies(4, 3, kind), sizes.containsKey(kind));
      expect(DawnSunArt.applies(4, 2, kind), isFalse);
      expect(DawnSunArt.applies(2, 3, kind), isFalse);
    }
    const cell = 68;
    final record = PictureRecorder();
    final canvas = Canvas(record);
    for (final (i, enemy) in sizes.entries.indexed) {
      canvas.save();
      canvas.translate(i * cell + cell / 2, 55);
      DawnSunArt.drawEnemy(
        canvas,
        kind: enemy.key,
        hitSize: enemy.value,
        phase: .6,
        distance: 11,
        warned: true,
        hp: enemy.key == EnemyKind.bruiser ? 2 : 1,
      );
      canvas.restore();
    }
    final picture = record.endRecording();
    final width = sizes.length * cell;
    final raster = await picture.toImage(width, cell);
    final bytes = (await raster.toByteData(format: ImageByteFormat.rawRgba))!;
    raster.dispose();
    picture.dispose();

    final distinct = <int>{};
    for (final (i, size) in sizes.values.indexed) {
      var visible = 0;
      var checksum = 0;
      for (var y = 0; y < cell; y++) {
        for (var x = 0; x < cell; x++) {
          final color = bytes.getUint32((x + i * cell + y * width) * 4);
          if (color & 255 == 0) continue;
          visible++;
          checksum = ((checksum * 31) ^ color ^ x ^ (y << 7)) & 0x7fffffff;
          final bounds = Rect.fromLTRB(
            cell / 2 - size.width / 2,
            55 - size.height,
            cell / 2 + size.width / 2,
            55,
          ).inflate(1);
          expect(bounds.contains(Offset(x.toDouble(), y.toDouble())), isTrue);
        }
      }
      expect(visible, greaterThan(340));
      distinct.add(checksum);
    }
    expect(distinct.length, sizes.length);
  });
}
