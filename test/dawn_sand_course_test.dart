import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_sand_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 8);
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

  test('屋顶、堡心、沙路三层互不误碰', () {
    final map = LevelCatalog.load(4, 8);
    final g = map.height - 3;
    const roof = DawnSandCourse.roof;
    expect(
      map.rows[g + 1 - roof.rise].substring(roof.left, roof.right),
      'l' * 10,
    );
    expect(map.rows[g + 1].substring(roof.left - 1, roof.right + 1), '#' * 12);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final path in ['沙滩', '堡顶', '砸顶']) {
      testWidgets('金色沙堡 $path $hz Hz $viewport', (tester) async {
        final run = await PhoneRun.start(tester, 4, 8, hz, viewport: viewport);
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
        final roof = game.stagePlatforms.singleWhere(
          (t) => t.origin.x == 63 * tile,
        );
        await run.advance(13.3);
        await run.advance(20.9, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(40.7);
        await run.advance(47.2, jump: true, settle: .41);
        if (path != '沙滩') {
          await run.advance(52.6, jump: true, settle: .44);
          expect(hero.y, closeTo(floor - 3 * tile, 4));
          await run.advance(58.1, jump: true, settle: .46);
          expect(hero.y, closeTo(floor - 5 * tile, 4));
          await run.advance(65, jump: true, settle: .34);
          expect(hero.y, closeTo(roof.y, 4));
          expect(roof.solid, isTrue);
          expect(game.routeCue, '下砸进沙堡，或从顶上走');
          if (path == '砸顶') {
            await run.advance(67.4, jump: true);
            await run.cast();
            await run.coast(.87);
            expect(roof.solid, isFalse);
            expect(
              hero.y,
              closeTo(floor - DawnSandCourse.chamberRise * tile, 4),
            );
            expect(game.hearts.single.collected, isTrue);
            await run.advance(69);
            await run.advance(77, jump: true, settle: .64);
          } else {
            await run.advance(77, settle: .65);
            expect(roof.solid, isTrue);
            expect(game.hearts.single.collected, isFalse);
          }
        } else {
          await run.advance(77);
          expect(hero.y, closeTo(floor, 4));
          expect(roof.solid, isTrue);
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(87.8);
        await run.advance(95.7, jump: true, settle: .25);
        await run.approach(hopper, 198);
        await run.advance(124.6, jump: true, settle: .31);
        await run.advance(133.4, jump: true, settle: .27);
        await run.advance(166.7);
        await run.advance(174.8, jump: true, settle: .28);
        await run.advance(203.7);
        await run.advance(211.8, jump: true, settle: .24);
        await run.approach(trapper, 166);
        await run.advance(228.4, jump: true, settle: .24);
        await run.advance(245);
        await run.approach(bruiser, 188);
        await run.advance(257.4, jump: true, settle: .30);
        await run.advance(264.7);
        await run.advance(272.9, jump: true, settle: .31);
        await run.advance(296.7);
        await run.advance(304.9, jump: true, settle: .32);
        await run.advance(330.8);
        await run.advance(339.3, jump: true, settle: .28);
        await run.advance(353);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          path == '砸顶' ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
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
