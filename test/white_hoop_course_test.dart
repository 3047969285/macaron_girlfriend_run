import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_hoop_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 7);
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

  test('风轮实踏板与地面分开，上弧通向固定岸边', () {
    final map = LevelCatalog.load(1, 7);
    final g = map.height - 3;
    const deck = WhiteHoopCourse.deck;
    expect(
      map.rows[g + 1 - deck.rise].substring(deck.left, deck.right),
      'k' * 6,
    );
    expect(map.rows[g + 1].substring(51, 84), '#' * 33);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final bridge in [false, true]) {
      testWidgets('追风环 ${bridge ? "踏环跳离" : "沿地面跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 1, 7, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.dash);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.swooper,
          EnemyKind.walker,
          EnemyKind.hopper,
          EnemyKind.trapper,
          EnemyKind.roller,
        ]);
        final [_, walker, hopper, trapper, roller] = game.enemies;
        final wheel = game.stagePlatforms.singleWhere(
          (t) => t.origin.x == 58 * tile,
        );
        await run.advance(15.2);
        await run.advance(23.5, duck: true);
        await run.approach(walker, 132);
        await run.cast();
        await run.advance(40.7);
        await run.advance(48.3, jump: true, settle: .28);
        await run.advance(53.3);
        expect(game.routeCue, '跳上风环，或沿地面走');
        if (bridge) {
          await run.advance(60.1, jump: true);
          await run.coast(.29);
          expect(hero.y, closeTo(wheel.y, 3));
          final dx = hero.x - wheel.x;
          final x = wheel.x;
          final y = wheel.y;
          await run.coast(1.91);
          expect(wheel.x - x, greaterThan(5 * tile));
          expect(y - wheel.y, greaterThan(3 * tile));
          expect(hero.x - wheel.x, closeTo(dx, 3));
          expect(hero.y, closeTo(wheel.y, 3));
          expect(game.routeCue, '现在跳向右岸');
          await run.advance(76.5, jump: true, settle: .25);
          expect(hero.y, closeTo(floor - 7 * tile, 4));
          await run.advance(79.6);
          expect(game.hearts.single.collected, isTrue);
          await run.advance(86.2, settle: .78);
        } else {
          await run.advance(86.2);
          expect(hero.y, closeTo(floor, 4));
          expect(wheel.x, wheel.origin.x);
          expect(wheel.y, wheel.origin.y);
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(97.7);
        await run.advance(105.8, jump: true, settle: .29);
        await run.approach(hopper, 162);
        await run.cast();
        await run.advance(123.6);
        await run.advance(131.5, jump: true, settle: .27);
        await run.advance(165.6);
        expect(wheel.x, closeTo(wheel.origin.x, 2));
        expect(wheel.y, closeTo(wheel.origin.y, 2));

        await run.advance(174.2, jump: true, settle: .28);
        await run.advance(191.6);
        await run.advance(199.4, jump: true, settle: .27);
        await run.advance(225.7);
        await run.approach(roller, 192);
        await run.advance(239, jump: true, settle: .27);
        await run.advance(239.8);
        await run.advance(247.8, jump: true, settle: .27);
        await run.advance(262.5);
        await run.advance(270.6, jump: true, settle: .26);
        await run.advance(281);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          bridge ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(item.collected, isFalse);
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), anyOf('U', 'X', 'I'));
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
