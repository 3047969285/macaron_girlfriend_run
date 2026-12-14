import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_silver_course.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 6);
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

  test('双台与高台边缘相接，下面地面一路贯通', () {
    final map = LevelCatalog.load(1, 6);
    final g = map.height - 3;
    for (final span in [WhiteSilverCourse.first, WhiteSilverCourse.next]) {
      expect(
        map.rows[g + 1 - span.rise].substring(span.left, span.right),
        'i' * (span.right - span.left),
      );
    }
    expect(map.rows[g + 1].substring(56, 83), '#' * 27);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final bridge in [false, true]) {
      testWidgets('银蹄高台 ${bridge ? "两台接力" : "沿地面跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 1, 6, hz, viewport: viewport);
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
        final first = game.stagePlatforms.singleWhere(
          (t) => t.origin.x == 56 * tile,
        );
        final second = game.stagePlatforms.singleWhere(
          (t) => t.origin.x == 64 * tile,
        );
        await run.advance(17);
        await run.advance(24.1, duck: true);
        await run.approach(walker, 132);
        await run.cast();
        await run.advance(40.2);
        await run.advance(48.4, jump: true, settle: .28);
        await run.advance(53.1);
        expect(game.routeCue, '跳上银台，或沿地面走');
        if (bridge) {
          await run.advance(60.1, jump: true, settle: .33);
          expect(hero.y, closeTo(first.y, 2));
          expect(first.y, lessThan(first.origin.y));
          expect(second.y, second.origin.y);
          await run.coast(.90);
          expect(first.y, closeTo(second.y, 2));
          expect(game.routeCue, '两台平齐，向右走');
          await run.advance(67.4, walk: true);
          expect(second.y, lessThan(second.origin.y));
          expect(hero.y, closeTo(second.y, 2));
          await run.coast(.94);
          expect(second.y, closeTo(floor - 9 * tile, 2));
          await run.advance(79.3, walk: true);
          expect(game.hearts.single.collected, isTrue);
          await run.advance(84.4, settle: .84);
        } else {
          await run.advance(84.4);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
          expect(first.y, first.origin.y);
          expect(second.y, second.origin.y);
        }
        await run.advance(98.8);
        await run.advance(106.5, jump: true, settle: .25);
        await run.approach(hopper, 167);
        await run.cast();
        await run.advance(120.6);
        await run.advance(128.6, jump: true, settle: .32);
        await run.advance(164.7);
        await run.advance(173.4, jump: true, settle: .26);
        await run.advance(187.6);
        await run.advance(195.4, jump: true, settle: .31);
        await run.approach(trapper, 158);
        await run.advance(206.4, jump: true, settle: .29);
        await run.advance(218.8);
        await run.approach(roller, 174);
        await run.advance(232.7, jump: true, settle: .29);
        await run.advance(233.5);
        await run.advance(242, jump: true, settle: .24);
        await run.advance(247.7);
        await run.advance(255.4, jump: true, settle: .29);
        await run.advance(263);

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
