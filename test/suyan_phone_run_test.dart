import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  for (final hz in [30, 60, 120]) {
    for (final upper in [false, true]) {
      testWidgets('素颜 ${upper ? "屋顶" : "雨巷"} 双指跑完全程 $hz Hz', (tester) async {
        SharedPreferences.setMockInitialValues({
          'music_on': false,
          'sound_on': false,
          'haptic_on': false,
          'wallet_coins': 88,
          'unlocked_level': 12,
        });
        final save = SaveService.instance;
        await save.init();
        await save.setStars(11, 3);
        final run = await PhoneRun.start(tester, 0, 0, hz);
        final game = run.game;
        const tile = GameConstants.tileSize;
        final heart = game.hearts.singleWhere(
          (item) => item.position.x == 54.5 * tile,
        );
        final raincoat = game.enemies.first;
        final umbrella = game.enemies.last;

        await run.advance(36.05);
        await run.advance(40.3, jump: true, settle: .6);
        if (upper) {
          await run.advance(41.6);
          await run.advance(44.35, jump: true, settle: .55);
          await run.advance(49.35, settle: .2);
          await run.advance(54.55, jump: true, settle: .5);
        } else {
          await run.advance(44.9);
          await run.advance(51.8, duck: true);
        }
        await run.advance(58.5, settle: .6);
        expect(game.spawnPoint.x, 58.5 * tile);
        expect(heart.collected, upper);
        expect(game.lives, upper ? 4 : 3);
        // 蹲身绕过巡街怪，再从舞台越过伞怪。二者都应实际在场。
        await run.advance(64);
        await run.advance(72.5, duck: true);
        expect(raincoat.dead, isFalse);
        await run.advance(79.2);
        await run.advance(85, jump: true, settle: .4);
        expect(umbrella.dead, isFalse);
        await run.advance(91.8, jump: true, settle: .32);
        // 站在第二座舞台下候伞怪回头，再跑出舞台起跳，避免撞到头顶。
        for (var i = 0; i < hz * 5 && umbrella.position.x < 96.8 * tile; i++) {
          game.update(1 / hz);
        }
        expect(umbrella.position.x, greaterThanOrEqualTo(96.8 * tile));
        await run.advance(94.55);
        await run.advance(101.8, jump: true, settle: .3);
        await run.advance(115.6);
        await run.advance(120.6, jump: true, settle: .52);
        await run.advance(137.1);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, upper ? 4 : 3);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        await run.release();
        expect(save.starsOf(11), 3);
        expect(save.starsOf(0), game.starRating());
        expect(save.walletCoins, 88 + game.collected);
        expect(save.unlockedGlobalIndex, 12);
      });
    }
  }
}
