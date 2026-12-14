import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_dike_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 5);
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

  test('双槽之间两格真堤，不是装饰假块', () {
    final map = LevelCatalog.load(4, 5);
    final g = map.height - 3;
    expect(
      map.rows[g + 1].substring(DawnDikeCourse.first, DawnDikeCourse.shore),
      '  ##  ',
    );
    expect(map.tileAt(DawnDikeCourse.middle, g), 'H');
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final upper in [false, true]) {
      testWidgets('早班高堤 ${upper ? "连续短跳" : "长跳过双槽"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 4, 5, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.hopper,
          EnemyKind.trapper,
          EnemyKind.bruiser,
        ]);
        final [walker, hopper, trapper, bruiser] = game.enemies;
        await run.advance(13.4);
        await run.advance(20.9, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(59.5);
        expect(game.routeCue, '短跳落中间，或长按跳过去');
        if (upper) {
          await run.advance(60.5, walk: true);
          await run.advance(60.8, walk: true, jump: true);
          await run.advance(63.45, walk: true, settle: .23);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isTrue);
          await run.advance(64.48, walk: true);
          await run.advance(64.77, walk: true, jump: true);
          await run.advance(68.25, walk: true, settle: .16);
          expect(hero.y, closeTo(floor, 4));
        } else {
          await run.advance(60.8);
          await run.advance(67.1, jump: true);
          expect(hero.y, lessThan(floor - 34));
          await run.advance(68.35, settle: .24);
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(105.5);

        await run.advance(135.3);
        await run.approach(hopper, 197);
        await run.advance(152.4, jump: true, settle: .33);
        await run.advance(160.4, jump: true, settle: .25);
        await run.advance(198.5);
        await run.advance(205.5, jump: true, settle: .25);
        await run.approach(trapper, 74);
        await run.cast();
        await run.advance(228);
        await run.approach(bruiser, 200);
        await run.advance(244.6, jump: true, settle: .30);
        await run.advance(250.4);
        await run.advance(258.7, jump: true, settle: .29);
        await run.advance(281.5);
        await run.advance(289.8, jump: true, settle: .29);
        await run.advance(299);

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
