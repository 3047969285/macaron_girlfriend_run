import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 26,
      'wallet_coins': 112,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(25, 3);
  });
  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        final upper = way == 1;
        testWidgets(
          '路灯跳台 ${["走街道", "回头走灯下", "口香糖", "披风", "飞机"][way]} $viewport $hz',
          (t) async {
            final r = await PhoneRun.start(t, 2, 4, hz, viewport: viewport);
            final g = r.game;
            final foes = List.of(g.enemies);
            final floor = (g.level.height - 2) * GameConstants.tileSize;
            const tile = GameConstants.tileSize;
            if (way == 2) {
              await r.advance(14.5);
              await r.advance(19.45, jump: true, settle: .45);
              expect(g.bonusPickups.where((p) => p.collected), [
                g.bonusPickups[0],
              ]);
              await r.release();
              return;
            }
            await r.approach(foes[0], 165);
            await r.advance(30.45, jump: true, settle: .38);
            await r.advance(31.8, settle: .2);
            await r.advance(38.55, jump: true, settle: .43);
            await r.approach(foes[1], 165);
            await r.advance(49.9, jump: true, settle: .38);
            await r.advance(51.6);
            await r.advance(58.45, jump: true, settle: .45);
            if (upper) {
              await r.advance(74.8);
              await r.advance(80.3, jump: true, settle: .38);
              expect(g.player.position.y, closeTo(floor - 2 * tile, 4));
              await r.advance(81.5);
              await r.advance(87.2, jump: true, settle: .36);
              expect(g.player.position.y, closeTo(floor - 4 * tile, 4));
              await r.advance(84.55, left: true);
              await r.advance(77.85, jump: true, left: true, settle: .3);
              expect(g.player.position.y, closeTo(floor - 6 * tile, 4));
              await r.advance(71.5, left: true);
              expect(g.hearts.single.collected, isTrue);
              await r.advance(91, settle: .40);
            }
            await r.advance(92.65);
            await r.advance(99.6, jump: true, settle: .41);
            await r.advance(100.65);
            await r.advance(106.9, jump: true, settle: .43);
            await r.advance(108.75);
            await r.advance(115.8, jump: true, settle: .45);
            await r.advance(118.7, settle: .32);
            await r.approach(foes[2], 229);
            await r.advance(130.4, jump: true, settle: .42);
            await r.advance(132.7);
            await r.advance(139.6, duck: true);
            await r.advance(142.7);
            await r.advance(149.8, jump: true, settle: .4);
            await r.approach(foes[3], 152);
            await r.advance(159.4, jump: true, settle: .45);
            await r.advance(174.55, settle: .3);
            await r.advance(181.4, jump: true, settle: .42);
            await r.approach(foes[4], 169);
            await r.advance(197.8, jump: true, settle: .42);
            if (way == 3) {
              await r.advance(201.45, jump: true, settle: .48);
              expect(g.bonusPickups.where((p) => p.collected), [
                g.bonusPickups[1],
              ]);
              await r.release();
              return;
            }
            await r.advance(216.85);
            await r.approach(foes[5], 170);
            await r.advance(228.65, jump: true, settle: .39);
            if (way == 4) {
              await r.advance(232.55, jump: true, settle: .42);
              expect(g.bonusPickups.where((p) => p.collected), [
                g.bonusPickups[2],
              ]);
              await r.release();
              return;
            }
            await r.advance(234.55, settle: .25);
            await r.advance(241.6, jump: true, settle: .38);
            await r.advance(244.99);
            expect(g.player.reachedGoal, isTrue);
            expect(g.bonusPickups, hasLength(3));
            expect(g.bonusPickups.every((p) => !p.collected), isTrue);
            expect(g.hearts.single.collected, upper);
            expect(SaveService.instance.starsOf(25), 3);
            await r.release();
            expect(SaveService.instance.unlockedGlobalIndex, 27);
            expect(SaveService.instance.walletCoins, 112 + g.collected);
          },
        );
      }
    }
  }
}
