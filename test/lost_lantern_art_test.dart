import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_opening.dart';
import 'package:macaron_girlfriend_run/game/render/lost_lantern_art.dart';
import 'package:macaron_girlfriend_run/game/render/terrain_renderer.dart';

Future<List<int>> _pixels(
  int width,
  int height,
  void Function(ui.Canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return List.generate(width * height, (i) => bytes.getUint32(i * 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('猫耳灯指向实台，只有回头灯用粉色；同曲的另一世界不出现指路箭头', () async {
    const tile = GameConstants.tileSize;
    for (final (w, l) in [(5, 0), (5, 1), (6, 0)]) {
      final renderer = TerrainRenderer(
        worldIndex: w,
        solids: const [],
        palette: WorldCatalog.paletteOf(w),
        mapWidth: 230 * tile,
        groundY: 13 * tile,
        sceneSeed: GameConstants.sceneSeedFor(w, l),
      );
      await renderer.onLoad();
      for (final (x, rise, target) in LostOpening.lights) {
        final frame = await _pixels(240, 180, (canvas) {
          canvas.translate(120 - (x + .5) * tile, 180 - (12 - rise) * tile);
          renderer.render(canvas);
        });
        final direction = (target - x).sign;
        final expected = direction > 0 ? 0xffce75ff : 0xff8c9dff;
        final tip = frame[25 * 240 + 120 + direction * 100];
        expect(tip, w == 5 && l == 0 ? expected : 0);
        expect(frame[25 * 240 + 120 - direction * 100], 0);
      }
      renderer.onRemove();
    }
  });

  test('夜行怪的动作、蓄力和护甲可辨，轮廓不超过各自碰撞盒', () async {
    for (final kind in [
      EnemyKind.trapper,
      EnemyKind.walker,
      EnemyKind.roller,
      EnemyKind.bruiser,
      EnemyKind.shell,
      EnemyKind.popper,
    ]) {
      final size = switch (kind) {
        EnemyKind.bruiser => const ui.Size(52, 44),
        EnemyKind.roller => const ui.Size(46, 46),
        EnemyKind.shell => const ui.Size(48, 40),
        _ => const ui.Size(42, 36),
      };
      final hit = ui.Rect.fromLTWH(
        32 - size.width / 2,
        55 - size.height,
        size.width,
        size.height,
      );
      Future<List<int>> frame({
        bool warning = false,
        bool guarding = false,
        bool airborne = false,
        double distance = 0,
        int hp = 2,
      }) async {
        final pix = await _pixels(64, 64, (canvas) {
          canvas.translate(32, 55);
          LostLanternArt.drawEnemy(
            canvas,
            kind: kind,
            hitSize: size,
            distance: distance,
            warning: warning,
            guarding: guarding,
            airborne: airborne,
            hitPoints: hp,
          );
        });
        final visible = [
          for (var i = 0; i < pix.length; i++)
            if ((pix[i] & 255) != 0) i,
        ];
        expect(visible.length, greaterThan(450), reason: '$kind');
        expect(
          visible.every(
            (i) => hit.contains(
              ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble()),
            ),
          ),
          isTrue,
          reason: '$kind',
        );
        return pix;
      }

      final rest = await frame();
      int changed(List<int> next) => [
        for (var i = 0; i < rest.length; i++)
          if (rest[i] != next[i]) i,
      ].length;
      expect(
        changed(await frame(warning: true)),
        greaterThan(160),
        reason: '$kind',
      );
      expect(
        changed(await frame(distance: 8)),
        greaterThan(45),
        reason: '$kind',
      );
      if (kind == EnemyKind.shell) {
        expect(changed(await frame(guarding: true)), greaterThan(130));
        expect(changed(await frame(hp: 1)), greaterThan(30));
      } else if (kind == EnemyKind.popper) {
        expect(changed(await frame(airborne: true)), greaterThan(80));
      }
    }
  });
}
