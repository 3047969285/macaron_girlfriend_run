import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/song_landing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('六首歌的首张地图里，落脚面与地面各有一条完整路线', () {
    const spans = [
      (16, 5, 3),
      (7, 7, 2),
      (10, 7, 2),
      (19, 10, 2),
      (7, 9, 2),
      (15, 8, 2),
    ];
    for (final (world, (start, width, rise)) in spans.indexed) {
      final map = LevelCatalog.load(world, 0);
      final ground = map.height - 3;
      expect(
        map.rows[ground - rise].substring(start, start + width),
        (world == 5 ? '=' : 'U') * width,
        reason: '$world',
      );
      expect(map.rows[ground + 1].substring(start, start + width), '#' * width);
    }
    final street = LevelCatalog.load(0, 0);
    final ledge = street.rows[street.height - 6];
    expect(ledge.substring(16, 31), 'UUUUU XXX   OOO');
    expect(ledge.substring(25, 33).replaceAll('O', ' '), ' ' * 8);
  });

  test('六种建筑轮廓可区分，狭小屋顶、碎台、移动台都不遮蔽跳跃缺口', _art);
  for (final hz in [30, 60, 120]) {
    testWidgets('夜庭用摇杆从岸上跳到月桥并回到地面 $hz Hz', (t) async {
      SharedPreferences.setMockInitialValues({
        'sound_on': false,
        'music_on': false,
        'haptic_on': false,
        'unlocked_level': 33,
      });
      await SaveService.instance.init();
      final run = await PhoneRun.start(t, 3, 0, hz);
      const tile = GameConstants.tileSize;
      final floor = (run.game.level.height - 2) * tile;
      await run.advance(16.8);
      await run.advance(24.5, jump: true);
      expect(run.game.player.y, closeTo(floor - 3 * tile, 4));
      expect(run.game.player.onGround, isTrue);
      await run.advance(32.5);
      expect(run.game.player.y, closeTo(floor, 4));
      await run.release();
    });
  }
}

Future<Uint8List> _pixels(
  SongWorldTheme theme,
  Landing kind,
  double width,
) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..translate(8, 0);
  SongLanding(canvas, theme, width, kind).draw();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.round() + 16, 80);
  final raw = await image.toByteData();
  image.dispose();
  picture.dispose();
  return raw!.buffer.asUint8List();
}

Future<void> _art() async {
  final designs = <int>{};
  for (final theme in SongWorldTheme.values) {
    for (final type in Landing.values) {
      final width = type == Landing.open ? 192 : 48;
      final bytes = await _pixels(theme, type, width.toDouble());
      final pitch = width + 16;
      int alpha(int x, int y) => bytes[(pitch * y + x + 8) * 4 + 3];
      for (var x = 1; x < width - 1; x++) {
        expect(alpha(x, 2), greaterThan(200), reason: '$theme $type 顶沿 $x');
      }
      for (var y = 0; y < 80; y++) {
        expect(
          alpha(-6, y) + alpha(width + 5, y),
          0,
          reason: '$theme $type 缺口 $y',
        );
      }
      if (type == Landing.open) {
        expect(alpha(width ~/ 2, 69), 0);
        designs.add(Object.hashAll(bytes));
      }
    }
  }
  expect(designs, hasLength(SongWorldTheme.values.length));
}
