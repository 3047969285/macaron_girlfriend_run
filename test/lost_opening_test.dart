import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_opening.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 123,
      'unlocked_level': 55,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
  });

  test('灯指向糖线射程内的实台，亮起的踏板下都是可重新出发的街道', () {
    final map = LevelCatalog.load(5, 0);
    final g = map.height - 3;
    expect(map.width, 230);
    for (final (x, rise, target) in LostOpening.lights) {
      expect(map.tileAt(target, g - rise - 2), '=');
      expect((target - x).abs() * tile, lessThanOrEqualTo(210));
      expect(map.tileAt(x, g + 1), '#');
    }
    expect(map.rows[g + 1].substring(103, 119), '#' * 16);
  });

  for (final hz in [30, 60, 120]) {
    for (final backtrack in [true, false]) {
      testWidgets('Lost ${backtrack ? "糖线折返" : "街道直行"} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 5, 0, hz);
        final game = run.game;
        expect(game.role, PlayerRole.lumei);
        final startingLives = game.lives;
        final enemies = {for (final e in game.enemies) e.kind: e};
        expect(enemies.length, 6);
        final ground = (game.level.height - 2) * tile;
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == 104.5 * tile,
        );
        if (backtrack) {
          await run.advance(12.5);
          await run.cast();
          expect(game.player.position.y, closeTo(ground - 3 * tile, 3));
          await run.advance(22.5);
          expect(game.collected, 8);
          expect(game.cooldownRatioOf(HeroSkill.grapple), 0);
          await run.cast();
          expect(game.player.position.y, closeTo(ground - 6 * tile, 3));
          await run.advance(35.5);
          expect(game.player.position.y, closeTo(ground - 3 * tile, 3));
        } else {
          await run.approach(enemies[EnemyKind.trapper]!, 165);
          await run.advance(38.5, jump: true);
        }
        await run.advance(44.5);
        expect(game.spawnPoint.x, 44.5 * tile);
        await run.advance(54.5);
        await run.advance(64, duck: true);
        await run.approach(enemies[EnemyKind.roller]!, 165);
        await run.advance(79.5, jump: true);
        await run.advance(88.6);
        await run.advance(94, jump: true, settle: .35);
        await run.advance(98.5);
        expect(game.spawnPoint.x, 98.5 * tile);
        if (backtrack) {
          await run.advance(108.7);
          await run.advance(115.5, jump: true);
          expect(game.player.position.y, closeTo(ground - 3 * tile, 3));
          await run.advance(110.5, left: true);
          await run.cast(left: true);
          expect(game.player.position.y, closeTo(ground - 6 * tile, 3));
          await run.advance(104.5, left: true);
          expect(heart.collected, isTrue);
          await run.advance(113);
          expect(game.player.position.y, closeTo(ground - 3 * tile, 3));
        }
        await run.advance(120.5);
        expect(game.spawnPoint.x, 120.5 * tile);
        expect(heart.collected, backtrack);
        expect(game.lives, startingLives + (backtrack ? 1 : 0));
        await run.approach(enemies[EnemyKind.bruiser]!, 172);
        await run.advance(134.8, jump: true);
        await run.advance(143.1);
        await run.advance(149.9, duck: true);
        if (backtrack) {
          await run.advance(154.5);
          await run.cast();
          expect(game.player.position.y, closeTo(ground - 3 * tile, 3));
          final ferry = game.stagePlatforms.singleWhere(
            (p) => p.origin.x == 164 * tile,
          );
          await run.advance(159);
          final previousPosition = ferry.position.x;
          await run.advance(163.3, jump: true, settle: .4);
          expect(ferry.position.x, isNot(previousPosition));
          expect(
            game.player.position.x,
            inInclusiveRange(ferry.rect.left, ferry.rect.right),
          );
          expect(game.player.position.y, closeTo(ground - 4 * tile, 3));
          await run.advance(170.5, jump: true, settle: .18);
          expect(game.player.position.y, closeTo(ground - 4 * tile, 3));
          await run.advance(171.8);
          await run.advance(177, jump: true, settle: .4);
          final exit = game.stagePlatforms.singleWhere(
            (p) => p.origin.x == 175 * tile,
          );
          expect(exit.crumbleRatio, greaterThan(0));
          expect(enemies[EnemyKind.shell]!.hitPoints, 2);
          expect(game.player.position.y, closeTo(ground - 4 * tile, 3));
        } else {
          await run.approach(enemies[EnemyKind.shell]!, 174);
          await run.advance(175.5, jump: true);
        }
        await run.advance(182.5);
        expect(game.spawnPoint.x, 182.5 * tile);
        await run.approach(enemies[EnemyKind.popper]!, 180);
        await run.advance(197, jump: true);
        await run.advance(201.6);
        await run.advance(206.5, jump: true, settle: .48);
        await run.advance(219.8);
        expect(game.spawnPoint.x, 217.5 * tile);
        await run.advance(224.6, jump: true, settle: .5);
        await run.advance(227.1);
        expect(game.player.reachedGoal, isTrue);
        expect(game.bonusPickups, hasLength(3));
        expect(game.peaSeeds.single.collected, isFalse);
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        expect(game.lives, startingLives + (backtrack ? 1 : 0));
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(0), 3);
        expect(save.starsOf(55), game.starRating());
        expect(save.unlockedGlobalIndex, 56);
        expect(save.walletCoins, 123 + game.collected);
      });
    }
  }
}
