import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_seam.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/render/lost_seam_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 135,
      'unlocked_level': 57,
    });
    final save = SaveService.instance;
    await save.init();
    await save.setStars(55, 3);
    await save.setStars(56, 2);
  });
  test('索台下是旧路而不是致命坑，站久才会露出藏心凹槽', () {
    final level = LevelCatalog.load(5, 2);
    final g = level.height - 3;
    expect(level.width, 266);
    expect(
      level.rows[g - 6].substring(LostSeam.seam.$1, LostSeam.seam.$2),
      'XXXXXXX',
    );
    expect(
      level.rows[g - 2].substring(LostSeam.niche.$1, LostSeam.niche.$2),
      '=' * 11,
    );
    expect(level.tileAt(LostSeam.heartColumn, g - 3), 'H');
    expect(level.rows[g + 1].substring(52, 96), '#' * 44);
  });
  test('断线住客预警、移动、折收和俯冲的外形可分辨', () async {
    final cast = {
      EnemyKind.roller: const Size(46, 46),
      EnemyKind.shell: const Size(48, 40),
      EnemyKind.bruiser: const Size(52, 44),
      EnemyKind.popper: const Size(42, 36),
      EnemyKind.trapper: const Size(42, 36),
      EnemyKind.hopper: const Size(42, 36),
    };
    for (final kind in EnemyKind.values) {
      expect(LostSeamArt.applies(5, 2, kind), cast.containsKey(kind));
      expect(LostSeamArt.applies(5, 0, kind), isFalse);
      expect(LostSeamArt.applies(5, 1, kind), isFalse);
      expect(LostSeamArt.applies(4, 2, kind), isFalse);
    }
    for (final MapEntry(:key, :value) in cast.entries) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..translate(32, 55);
      for (var i = 0; i < 4; i++) {
        LostSeamArt.drawEnemy(
          canvas,
          kind: key,
          size: value,
          moved: i == 2 ? 7.8 : 0,
          warning: i == 1,
          guarding: i == 3,
          airborne: i == 3,
          charging: i == 3,
          hitPoints: i == 3 ? 1 : 2,
        );
        canvas.translate(64, 0);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(256, 64);
      final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      image.dispose();
      picture.dispose();
      final bounds = Rect.fromLTWH(
        32 - value.width / 2,
        55 - value.height,
        value.width,
        value.height,
      );
      var visible = 0;
      final changed = List.filled(4, 0);
      for (var y = 0; y < 64; y++) {
        for (var x = 0; x < 64; x++) {
          final offset = (y * 256 + x) * 4;
          final rest = bytes.getUint32(offset);
          for (var i = 0; i < 4; i++) {
            final pixel = bytes.getUint32(offset + 256 * i);
            if (pixel != rest) changed[i]++;
            if (pixel & 255 == 0) continue;
            if (i == 0) visible++;
            if (!bounds.contains(Offset(x.toDouble(), y.toDouble()))) {
              fail('$key 超出真实边界');
            }
          }
        }
      }
      expect(visible, greaterThan(410), reason: '$key 主体清楚');
      expect(changed[1], greaterThan(115), reason: '$key 预警清楚');
      expect(changed[2], greaterThan(30), reason: '$key 行进有动作');
      if (key != EnemyKind.trapper) {
        expect(changed[3], greaterThan(115), reason: '$key 放招前后的差异');
      }
    }
  });

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    const routes = ['踩索立即跳', '等断索下落', '口香糖', '披风', '飞机'];
    for (
      var route = 0;
      route < (viewport.width == 844 ? routes.length : 2);
      route++
    ) {
      final descend = route == 1;
      testWidgets('断线平台 ${routes[route]} $viewport $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 5, 2, hz, viewport: viewport);
        final game = run.game;
        final floor = (game.level.height - 2) * _tile;
        expect(game.role, PlayerRole.lumei);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.roller,
          EnemyKind.shell,
          EnemyKind.bruiser,
          EnemyKind.popper,
          EnemyKind.trapper,
          EnemyKind.hopper,
        ]);
        final enemies = List.of(game.enemies);
        final bridge = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == LostSeam.seam.$1 * _tile,
        );
        final start = bridge.origin.y;
        if (route == 2) {
          await run.advance(13.6);
          await run.advance(17.42, jump: true, settle: .30);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[0],
          ]);
          await run.release();
          return;
        }
        await run.advance(27.55);
        await run.advance(33.55, jump: true, settle: .37);
        await run.approach(enemies[0], 170);
        await run.advance(44.5, jump: true, settle: .43);
        await run.advance(50.2);
        await run.advance(56.55, jump: true, settle: .29);
        expect(game.player.position.y, closeTo(floor - 3 * _tile, 5));
        await run.advance(57.4);
        await run.advance(64.35, jump: true, settle: .18);
        expect(game.player.position.y, closeTo(floor - 5 * _tile, 3));
        await run.advance(65.55);
        await run.advance(72.95, jump: true, settle: .035);
        expect(game.player.position.y, closeTo(start, 3));
        expect(bridge.solid, isTrue);
        expect(bridge.crumbleRatio, greaterThan(0));
        if (descend) {
          await run.advance(74.38, settle: .85);
          expect(bridge.solid, isFalse);
          expect(bridge.position.y, greaterThan(start));
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 5));
          expect(game.hearts.single.collected, isTrue);
          expect(game.weaponVisible, isFalse);
        } else {
          await run.advance(74.48);
          expect(bridge.solid, isTrue);
          await run.advance(81.65, jump: true, settle: .12);
          expect(game.player.position.y, closeTo(floor - 8 * _tile, 3));
          await run.advance(84.62);
          expect(game.weaponVisible, isTrue);
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(96.58, settle: .37);
        expect(game.spawnPoint.x, 96.5 * _tile);
        expect(game.lives, descend ? 5 : 4);
        await run.approach(enemies[1], 180);
        await run.advance(112.9, jump: true, settle: .4);
        await run.advance(117.6);
        await run.advance(126.1, duck: true);
        if (route == 3) {
          await run.advance(126.45, settle: .15);
          await run.advance(126.45, jump: true, settle: .35);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[1],
          ]);
          await run.release();
          return;
        }
        await run.advance(132.6);
        await run.approach(enemies[2], 168);
        await run.advance(143, jump: true, settle: .29);
        await run.advance(144.45);
        await run.advance(151.65, jump: true, settle: .4);
        await run.advance(165.5);
        await run.approach(enemies[3], 190);
        await run.advance(180.6, jump: true, settle: .36);
        await run.advance(191.6);
        await run.advance(198.8, jump: true, settle: .36);
        if (route == 4) {
          await run.advance(199.6);
          await run.advance(207.3, jump: true, settle: .22);
          await run.advance(208.52);
          await run.advance(217.45, jump: true, settle: .13);
          expect(game.player.position.y, closeTo(floor - 6 * _tile, 3));
          await run.advance(217.58, jump: true, settle: .41);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[2],
          ]);
          await run.release();
          return;
        }
        await run.advance(205.6);
        await run.approach(enemies[4], 185);
        await run.advance(218.4, jump: true, settle: .36);
        await run.advance(229.35);
        await run.advance(236.3, jump: true, settle: .37);
        await run.advance(238.85, settle: .39);
        expect(game.player.position.y, closeTo(floor, 5));
        await run.advance(249.9, jump: true, settle: .43);
        await run.advance(253.45);
        await run.advance(260.35, jump: true, settle: .47);
        await run.advance(262.99);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, descend ? 5 : 4);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(55), 3);
        expect(save.starsOf(56), 2);
        expect(save.starsOf(57), game.starRating());
        expect(save.unlockedGlobalIndex, 58);
        expect(save.walletCoins, 135 + game.collected);
      });
    }
  }
}
