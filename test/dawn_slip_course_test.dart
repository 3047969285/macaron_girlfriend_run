import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_slip_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 6);
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 124,
      'unlocked_level': chapter,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
    await SaveService.instance.setStars(chapter - 1, 2);
  });

  test('风只覆盖实板，下面沙路一直连通', () {
    final map = LevelCatalog.load(4, 6);
    final g = map.height - 3;
    const deck = DawnSlipCourse.deck;
    expect(map.rows[g - deck.rise].substring(deck.left, deck.right), 'j' * 16);
    expect(map.rows[g + 1].substring(deck.left, deck.right), '#' * 16);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final upper in [false, true]) {
      testWidgets('海风滑道 ${upper ? "滑行止滑" : "沿沙路跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 4, 6, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.swooper,
          EnemyKind.walker,
          EnemyKind.hopper,
          EnemyKind.trapper,
          EnemyKind.bruiser,
        ]);
        final [_, walker, hopper, trapper, bruiser] = game.enemies;
        await run.advance(16.1);
        await run.advance(23.5, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(40.9);
        await run.advance(49.2, jump: true, settle: .27);
        await run.advance(53.1);
        expect(game.routeCue, '走沙路，或跳上海风滑道');
        if (upper) {
          await run.advance(60, jump: true);
          await run.coast(.14);
          expect(hero.y, closeTo(floor - 2 * tile, 4));
          final startingX = hero.x;
          await run.coast(.75);
          expect(hero.x - startingX, closeTo(DawnSlipCourse.drift * .75, 7));
          await run.advance(69.2, walk: true);
          final brakeX = hero.x;
          await run.coast(.5, duck: true);
          expect(hero.x, closeTo(brakeX, 3));
          expect(hero.y, closeTo(floor - 2 * tile, 4));
          expect(game.routeCue, '蹲下稳住，再跳上岸');
          await run.advance(76.5, jump: true, settle: .30);
          expect(hero.y, closeTo(floor - 5 * tile, 4));
          await run.advance(81.2);
          expect(game.hearts.single.collected, isTrue);
        } else {
          await run.advance(81.2);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(91.7, settle: .18);
        await run.advance(99.8, jump: true, settle: .25);
        await run.approach(hopper, 196);
        await run.advance(116.2, jump: true, settle: .22);
        await run.advance(127.7);
        await run.advance(135.6, jump: true, settle: .27);
        await run.advance(156.7);
        await run.advance(164.8, jump: true, settle: .28);
        await run.advance(200.9);
        await run.advance(208.7, jump: true, settle: .24);
        await run.approach(trapper, 198);
        await run.advance(223.2, jump: true, settle: .29);
        await run.advance(241.3);
        await run.approach(bruiser, 198);
        await run.advance(256.5, jump: true, settle: .25);
        await run.advance(270.7);
        await run.advance(278.4, jump: true, settle: .25);
        await run.advance(298.7);
        await run.advance(306.4, jump: true, settle: .25);
        await run.advance(317);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          upper ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), anyOf('U', 'X'));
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
        expect(save.walletCoins, 124 + game.collected);
      });
    }
  }
}
