import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/nameless_tower.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 31,
      'wallet_coins': 62,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(30, 3);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('无名高塔 三踩或石岸，自选道具 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 2, 9, hz, viewport: viewport);
          final g = r.game;
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final airborne = [
            for (final (col: col, rise: rise) in NamelessTower.steps)
              g.enemies.singleWhere(
                (x) =>
                    (x.x / tile).floor() == col && x.y == floor - rise * tile,
              ),
          ];
          final walkers = g.enemies
              .where((e) => !airborne.contains(e))
              .toList();
          final heart = g.hearts.singleWhere((h) => (h.x / tile).floor() == 36);
          if (way == 2) {
            await r.advance(6.25);
            await r.advance(10.55, jump: true, settle: .46);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          if (way == 1) {
            await r.advance(14.95, settle: .32);
            await r.advance(18.0, jump: true, settle: .61);
            expect(g.player.y, closeTo(floor - 2 * tile, 4));
            await r.advance(23.45, jump: true, settle: .175);
            expect(
              airborne[0].dead,
              isTrue,
              reason: '${g.player.position} ${airborne[0].position}',
            );
            await r.advance(26.48, settle: .045);
            expect(
              airborne[1].dead,
              isTrue,
              reason: '${g.player.position} ${airborne[1].position}',
            );
            await r.advance(29.47, settle: .045);
            expect(
              airborne[2].dead,
              isTrue,
              reason: '${g.player.position} ${airborne[2].position}',
            );
            await r.advance(32.55, settle: .45);
            expect(g.player.y, closeTo(floor - 7 * tile, 4));
            expect(g.lives, beforeLives);
            await r.advance(37.1);
            expect(heart.collected, isTrue);
            await r.advance(46.15, settle: .66);
          } else {
            await r.advance(34.65, settle: .31);
            expect(airborne.every((e) => !e.dead), isTrue);
            await r.advance(41.45, jump: true, settle: .44);
            await r.advance(46.15, settle: .54);
          }
          await r.approach(walkers[0], 184);
          await r.advance(56.25, jump: true, settle: .45);
          await r.advance(58.65, settle: .31);
          await r.advance(64.6, jump: true, settle: .43);
          await r.advance(68.65, settle: .31);
          await r.advance(75.15, jump: true, settle: .43);
          await r.approach(walkers[1], 189);
          await r.advance(84.65, jump: true, settle: .44);
          await r.advance(89.65, settle: .32);
          await r.advance(96.1, jump: true, settle: .44);
          await r.advance(97.65, settle: .31);
          await r.advance(103.35, jump: true, settle: .43);
          await r.approach(walkers[2], 192);
          await r.advance(117.25, jump: true, settle: .44);
          await r.advance(120.65, settle: .32);
          await r.advance(127.6, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(127.8, settle: .33);
            await r.advance(133.45, jump: true, settle: .48);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(136.65, duck: true, settle: .32);
          await r.advance(143.65, settle: .32);
          await r.advance(149.55, jump: true, settle: .43);
          await r.approach(walkers[3], 189);
          await r.advance(161.25, jump: true, settle: .43);
          await r.advance(162.65, settle: .32);
          await r.advance(169.5, jump: true, settle: .44);
          await r.advance(170.65, settle: .32);
          await r.advance(176.4, jump: true, settle: .43);
          await r.approach(walkers[4], 188);
          await r.advance(187.8, jump: true, settle: .44);
          await r.advance(191.65, settle: .32);
          await r.advance(198.3, jump: true, settle: .44);
          await r.advance(201.65, settle: .32);
          await r.advance(207.8, jump: true, settle: .43);
          await r.approach(walkers[5], 195);
          await r.advance(223.3, jump: true, settle: .45);
          await r.advance(226.65, settle: .32);
          await r.advance(233.5, jump: true, settle: .43);
          if (way == 4) {
            await r.advance(236.4, settle: .33);
            await r.advance(240.5, jump: true, settle: .47);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(245.65, settle: .32);
          await r.advance(252.4, jump: true, settle: .44);
          await r.approach(walkers[6], 202);
          await r.cast();
          await r.advance(265.5, jump: true, settle: .44);
          await r.advance(271.65, settle: .32);
          await r.advance(278.2, jump: true, settle: .44);
          await r.advance(284.65, duck: true, settle: .32);
          await r.advance(291.4, jump: true, settle: .44);
          await r.approach(walkers[7], 194);
          await r.advance(305.1, jump: true, settle: .43);
          await r.approach(walkers[8], 189);
          await r.advance(321.6, jump: true, settle: .43);
          await r.advance(325.65, settle: .32);
          await r.advance(332.1, jump: true, settle: .46);
          await r.advance(335.08, settle: .37);
          expect(g.player.reachedGoal, isTrue);
          expect(heart.collected, way == 1);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(
            g.lives,
            (beforeLives + (way == 1 ? 1 : 0)).clamp(0, GameConstants.maxLives),
          );
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 32);
          expect(SaveService.instance.walletCoins, 62 + g.collected);
          expect(SaveService.instance.starsOf(30), 3);
        });
      }
    }
  }
}
