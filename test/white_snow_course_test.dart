import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_snow_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 9);
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 123,
      'unlocked_level': chapter,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
    await SaveService.instance.setStars(chapter - 1, 2);
  });

  test('雪铃同时要求有效瞄准和实际落点，不是时间自动开门', () {
    expect(WhiteSnowCourse.hitsBell(68.8, 65.7), isTrue);
    expect(WhiteSnowCourse.hitsBell(70.7, 65.7), isFalse);
    expect(WhiteSnowCourse.hitsBell(68, 65), isFalse);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final path in ['雪谷', '雪铃', '只走雪台']) {
      testWidgets('踏雪之巅 $path $hz Hz $viewport', (tester) async {
        final run = await PhoneRun.start(tester, 1, 9, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.dash);
        final enemies = {for (final enemy in game.enemies) enemy.kind: enemy};
        final falcon = enemies[EnemyKind.swooper]!;
        final bridge = game.stagePlatforms.singleWhere(
          (stage) => stage.origin.x == 73 * tile,
        );
        expect(bridge.solid, isFalse);
        await run.advance(13.6);
        await run.advance(22.5, duck: true);
        await run.approach(enemies[EnemyKind.walker]!, 156);
        await run.cast();
        await run.advance(39.7);
        await run.advance(47.5, jump: true, settle: .34);
        await run.advance(52.2);
        if (path != '雪谷') {
          await run.advance(59.1, jump: true, settle: .38);
          expect(hero.y, closeTo(floor - 3 * tile, 4));
          await run.advance(64.35, tolerance: .68);
          if (path == '雪铃') {
            await run.advance(66.9, jump: true, settle: .27, tolerance: .75);
            for (var n = 0; !falcon.isTelegraphing && n < 30; n++) {
              await run.coast(.07);
            }
            expect(
              falcon.isTelegraphing,
              isTrue,
              reason:
                  'at: ${hero.position}, bird: ${falcon.position}, inactive: ${!falcon.simActive}, bridge ${bridge.solid}',
            );
            expect(game.routeCue, '它要飞来了，快跳开');
            await run.advance(
              61,
              left: true,
              jump: true,
              settle: .42,
              tolerance: .8,
            );
            expect(
              bridge.solid,
              isTrue,
              reason:
                  'bird: ${falcon.position} predicted ${falcon.predictedSwoopLandingX / tile}, warning ${falcon.isTelegraphing}',
            );
            await run.advance(66.2, jump: true, settle: .38, tolerance: .85);
            await run.advance(76.2, jump: true, settle: .35, tolerance: .85);
            expect(hero.y, closeTo(bridge.origin.y, 4));
            await run.advance(90.2);
            expect(game.hearts.single.collected, isTrue);
          } else {
            await run.coast(.70);
            expect(bridge.solid, isFalse);
            expect(falcon.isTelegraphing, isFalse);
            await run.advance(92.5);
            expect(game.hearts.single.collected, isFalse);
          }
        }
        await run.advance(92.6);
        await run.advance(100.7, jump: true, settle: .25);
        await run.advance(126.6);
        await run.advance(133.1, jump: true, settle: .21);
        await run.approach(enemies[EnemyKind.hopper]!, 165);
        await run.cast();
        await run.advance(164.6);
        await run.advance(172.4, jump: true, settle: .27);
        await run.advance(181.6);
        await run.advance(189.8, jump: true, settle: .27);
        await run.approach(enemies[EnemyKind.trapper]!, 139);
        await run.cast();
        await run.advance(214.6);
        await run.advance(222.7, jump: true, settle: .27);
        await run.advance(243.6);
        await run.advance(249, jump: true, settle: .20);
        await run.approach(enemies[EnemyKind.roller]!, 154);
        await run.cast();
        await run.advance(272.6);
        await run.advance(280.7, jump: true, settle: .27);
        await run.advance(303.7);
        await run.advance(312.4, jump: true, settle: .43);
        await run.advance(318.2, tolerance: .9);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          path == '雪铃' ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(item.collected, isFalse);
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), 'U');
        }
        expect(game.peaSeeds.single.collected, isFalse);
        expect(game.gunPickups.single.collected, isFalse);
        expect(game.vehiclePickups.single.collected, isFalse);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(0), 3);
        expect(save.starsOf(chapter - 1), 2);
        expect(save.starsOf(chapter), game.starRating());
        expect(save.unlockedGlobalIndex, chapter + 1);
        expect(save.walletCoins, 123 + game.collected);
      });
    }
  }
}
