import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_spiral_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 5);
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

  test('路线层高交错，地面商道不断', () {
    final map = LevelCatalog.load(1, 5);
    final g = map.height - 3;
    for (final (x, end, rise) in WhiteSpiralCourse.treads) {
      expect(map.rows[g - rise].substring(x, end), 'U' * (end - x));
    }
    expect(map.rows[g + 1].substring(53, 70), '#' * 17);
    expect(map.tileAt(66, g - 10), 'H');
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final bridge in [false, true]) {
      testWidgets('长鞭螺旋 ${bridge ? "折返登高" : "沿商道跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 1, 5, hz, viewport: viewport);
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
        await run.advance(17.1);
        await run.advance(24.4, duck: true);
        await run.approach(walker, 132);
        await run.cast();
        await run.advance(41.4);
        await run.advance(49.3, jump: true, settle: .33);
        if (bridge) {
          await run.advance(56.2, jump: true, settle: .28);
          expect(hero.y, closeTo(floor - 2 * tile, 4));
          await run.advance(62.2, jump: true, settle: .38);
          expect(hero.y, closeTo(floor - 5 * tile, 4));
          expect(game.routeCue, '向左跳上高台');
          await run.advance(56.3, jump: true, left: true, settle: .38);
          expect(hero.y, closeTo(floor - 8 * tile, 4));
          expect(hero.facingRight, isFalse);
          expect(game.routeCue, '再往右跳');
          await run.advance(63.4, jump: true, settle: .44);
          expect(hero.y, closeTo(floor - 10 * tile, 4));
          await run.advance(67.2);
          expect(game.hearts.single.collected, isTrue);
          await run.advance(71.5, settle: .81);

        } else {
          await run.advance(67.2);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(98);
        await run.approach(hopper, 156);
        await run.cast();
        await run.advance(121.8);
        await run.advance(129.5, jump: true, settle: .28);
        await run.advance(163.7);
        await run.advance(171.8, jump: true, settle: .33);
        await run.approach(trapper, 134);
        await run.cast();
        await run.advance(199.5);
        await run.approach(roller, 178);
        await run.advance(215.2, jump: true, settle: .32);
        await run.advance(217.4);
        await run.advance(225.8, jump: true, settle: .24);
        await run.advance(233.6);
        await run.advance(241.9, jump: true, settle: .25);
        await run.advance(245);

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
