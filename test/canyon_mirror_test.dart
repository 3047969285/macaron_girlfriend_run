import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/canyon_mirror_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 27,
      'wallet_coins': 90,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(26, 3);
  });
  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        final upper = way == 1;
        testWidgets('回眸峡谷 ${upper ? "空中回眸" : "石路直行"} $viewport $hz $way', (
          t,
        ) async {
          final r = await PhoneRun.start(t, 2, 5, hz, viewport: viewport);
          final g = r.game;
          final gate = g.world.children.whereType<CanyonMirrorGate>().single;
          final enemies = List.of(g.enemies);
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          if (way == 2) {
            await r.advance(14.5);
            await r.advance(19.45, jump: true, settle: .45);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[0],
            ]);
            await r.release();
            return;
          }
          await r.approach(enemies[0], 178);
          await r.advance(31.6, jump: true, settle: .4);
          await r.advance(34.8, settle: .31);
          await r.advance(41.4, jump: true, settle: .43);
          await r.approach(enemies[1], 190);
          await r.advance(61.2, jump: true, settle: .38);
          await r.advance(64.6, settle: .3);
          await r.advance(71.1, jump: true, settle: .38);
          if (upper) {
            expect(g.player.position.y, closeTo(floor - 3 * tile, 4));
            await r.advance(73.45);
            await r.advance(77.25, jump: true);
            expect(gate.deck.solid, isFalse);
            await r.advance(76.88, left: true);
            expect(g.player.facingRight, isFalse);
            expect(gate.deck.solid, isTrue);
            await r.advance(82.25, settle: .25);
            expect(g.player.position.y, closeTo(floor - 5 * tile, 4));
            await r.advance(84.1);
            await r.advance(91.5, jump: true, settle: .33);
            expect(g.hearts.single.collected, isTrue);
            await r.advance(109, settle: .4);
          } else {
            await r.advance(74.65, settle: .3);
            await r.advance(81.4, jump: true, settle: .39);
            await r.advance(87.65, settle: .3);
            await r.advance(94.55, jump: true, settle: .41);
            await r.advance(100.8, settle: .3);
            await r.advance(108.6, jump: true, settle: .4);
            expect(gate.deck.solid, isFalse);
          }
          await r.advance(109.6, settle: .42);
          await r.approach(enemies[2], 210);
          await r.advance(124.45, jump: true, settle: .42);
          await r.advance(130.5);
          await r.advance(138.7, duck: true);
          await r.advance(144.8, settle: .3);
          await r.advance(151.9, jump: true, settle: .42);
          await r.advance(158.2, settle: .43);
          await r.approach(enemies[3], 192);
          await r.advance(172.7, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(172.7, jump: true, settle: .55);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(175.65, settle: .3);
          await r.advance(182.5, jump: true, settle: .42);
          await r.approach(enemies[4], 185);
          await r.advance(197.2, jump: true, settle: .38);
          await r.advance(208.75, settle: .3);
          await r.advance(215.9, jump: true, settle: .42);
          await r.advance(221.2, settle: .3);
          await r.approach(enemies[5], 186);
          await r.advance(232.0, jump: true, settle: .41);
          await r.advance(243.7, settle: .3);
          await r.advance(250.7, jump: true);
          await r.advance(256.2, settle: .40);
          if (way == 4) {
            await r.advance(257.05, settle: .23);
            await r.advance(259.48, jump: true, settle: .55);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[2],
            ]);
            await r.release();
            return;
          }
          await r.advance(263.0);
          for (var f = 0; f < hz && !g.player.reachedGoal; f++) {
            g.update(1 / hz);
          }
          expect(
            g.player.reachedGoal,
            isTrue,
            reason: "${g.player.position} / ${g.goal?.position}",
          );
          expect(g.hearts.single.collected, upper);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          await r.release();
          expect(SaveService.instance.starsOf(26), 3);
          expect(SaveService.instance.walletCoins, 90 + g.collected);
          expect(SaveService.instance.unlockedGlobalIndex, 28);
        });
      }
    }
  }
}
