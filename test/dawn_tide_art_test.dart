import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_tide_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_tide_surge.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_tide_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('起泡信号与浪头分开绘制，挡板在潮前且不遮住主角', () async {
    const tile = GameConstants.tileSize;
    const floor = 132.0;
    final tide = DawnTideSurge(floor);
    final shelter = DawnTideShelter(floor);
    final player = Rect.fromLTWH(
      DawnTideCourse.trigger * tile,
      floor - 65,
      36,
      65,
    );
    expect(shelter.priority, greaterThan(tide.priority));
    expect(shelter.x, DawnTideCourse.breakwater.left * tile);
    expect(tide.advance(player, 1 / 60), DawnTideEvent.warning);

    // 相隔 26 格的信号和浪头，投影到同一张窄画布确认绘制确实分开。
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(.25);
    final origin = (DawnTideCourse.signalColumn - 1) * tile;
    void stamp(double row) {
      canvas.save();
      canvas.translate(tide.x - origin - tide.width / 2, row * 176);
      tide.render(canvas);
      canvas.restore();
    }

    for (var i = 0; i < 24; i++) {
      tide.advance(player, 1 / 60);
    }
    expect(tide.warning, isTrue);
    stamp(0);
    for (var i = 0; i < 28; i++) {
      tide.advance(player, 1 / 60);
    }
    expect(tide.warning, isFalse);
    final waveMid = ((tide.x - origin) / 4).round();
    stamp(1);
    final picture = recorder.endRecording();
    final image = await picture.toImage(400, 88);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    picture.dispose();

    int painted(int col, int row) {
      var visible = 0;
      for (var y = 14; y < 19; y++) {
        for (var dx = -9; dx <= 9; dx++) {
          final i = (row * 44 + y) * 400 + col + dx;
          if (bytes.getUint32(i * 4) & 255 != 0) visible++;
        }
      }
      return visible;
    }

    expect(painted(12, 0), greaterThan(1));
    expect(painted(waveMid, 0), 0);
    expect(painted(12, 1), 0);
    expect(painted(waveMid, 1), greaterThan(40));
  });

  test('海螺、浮球鱼与紫墨章鱼只在本关替换原皮肤，动作能辨认', () async {
    const sizes = {
      EnemyKind.roller: Size(46, 46),
      EnemyKind.popper: Size(42, 36),
      EnemyKind.trapper: Size(42, 36),
    };
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const step = 64;
    for (final kind in EnemyKind.values) {
      expect(DawnTideArt.applies(4, 2, kind), sizes.containsKey(kind));
      expect(DawnTideArt.applies(4, 1, kind), isFalse);
      expect(DawnTideArt.applies(4, 3, kind), isFalse);
    }
    for (final (col, kind) in sizes.keys.indexed) {
      for (var state = 0; state < 4; state++) {
        canvas.save();
        canvas.translate(col * step + 32, state * step + 55);
        DawnTideArt.drawHarborEnemy(
          canvas,
          kind: kind,
          hitSize: sizes[kind]!,
          phase: state == 1 ? 1.4 : 0,
          distance: state == 1 ? 18 : 0,
          warning: state == 2,
          airborne: state == 3,
        );
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    final width = step * sizes.length;
    final image = await picture.toImage(width, step * 4);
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
      var visible = 0;
      final diff = List.filled(4, 0);
      for (var y = 0; y < step; y++) {
        for (var x = 0; x < step; x++) {
          final i = y * width + col * step + x;
          final rest = bytes.getUint32(i * 4);
          if (rest & 255 != 0) visible++;
          for (var s = 1; s < 4; s++) {
            final pixel = bytes.getUint32((i + width * step * s) * 4);
            if (pixel != rest) diff[s]++;
            if ((pixel | rest) & 255 != 0 &&
                !hit.contains(Offset(x.toDouble(), y.toDouble()))) {
              fail('$kind 的第 $s 个绘制状态超出原命中区');
            }
          }
        }
      }
      expect(visible, greaterThan(420));
      expect(diff[1], greaterThan(20), reason: kind.name);
      expect(diff[2], greaterThan(240), reason: kind.name);
      if (kind == EnemyKind.popper) expect(diff[3], greaterThan(90));
    }
  });
}
