import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_meadow_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 8);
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

  test('只有画出的低风向右、高风向左，谷底不受力', () {
    final map = LevelCatalog.load(1, 8);
    final g = map.height - 3;
    expect(
      map.rows[g + 1].substring(
        WhiteMeadowCourse.entry,
        WhiteMeadowCourse.exit,
      ),
      '#' * 13,
    );
    expect(WhiteMeadowCourse.crosswind(63, 100), 0);
    expect(WhiteMeadowCourse.crosswind(63, 225), greaterThan(0));
    expect(WhiteMeadowCourse.crosswind(63, 370), lessThan(0));
    expect(WhiteMeadowCourse.crosswind(73, 250), 0);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final path in ['谷底', '低风', '高风']) {
      testWidgets('草原谷 $path $hz Hz $viewport', (tester) async {
        final run = await PhoneRun.start(tester, 1, 8, hz, viewport: viewport);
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
        await run.advance(15.2);
        await run.advance(23.5, duck: true);
        await run.approach(walker, 132);
        await run.cast();
        await run.advance(40.7);
        await run.advance(48.7, jump: true, settle: .31);
        await run.advance(51.7);
        if (path != '谷底') {
          await run.advance(58.8, jump: true, settle: .37);
          expect(hero.y, closeTo(floor - 3 * tile, 4));
          expect(game.routeCue, '轻点跳，贴低风向右');
          await run.advance(60.05);
          if (path == '低风') {
            await run.advance(60.58, jump: true, tolerance: .71);
            await run.advance(70.2, settle: .30, tolerance: .71);
            expect(hero.y, closeTo(floor - 5 * tile, 4));
            await run.advance(76, tolerance: .71);
            expect(game.hearts.single.collected, isTrue);
          } else {
            await run.advance(63.1, jump: true, tolerance: .71);
            final before = hero.x;
            await run.coast(.33, jump: true);
            expect(hero.y, lessThan(floor - WhiteMeadowCourse.divide));
            expect(hero.x, lessThan(before - 24));
            await run.advance(76);
            expect(game.hearts.single.collected, isFalse);
            expect(hero.y, closeTo(floor, 4));
          }
        } else {
          await run.advance(76);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(89.6);
        await run.advance(97.7, jump: true, settle: .27);
        await run.approach(hopper, 168);
        await run.cast();
        await run.advance(121.7);
        await run.advance(129.9, jump: true, settle: .28);
        await run.advance(161.6);
        await run.advance(170.2, jump: true, settle: .28);
        await run.advance(199.8);
        await run.advance(206.1, jump: true, settle: .11);
        await run.approach(trapper, 140);
        await run.cast();
        await run.advance(237.6);
        await run.advance(245.6, jump: true, settle: .27);
        await run.advance(262.5);
        await run.advance(271.5, jump: true, settle: .27);
        await run.advance(289.7);
        await run.advance(298.1, jump: true, settle: .25);
        await run.advance(299);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          path == '低风' ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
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
