import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_beacon_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 7);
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

  test('天井与照明范围共用一个坐标', () {
    final map = LevelCatalog.load(4, 7);
    final g = map.height - 3;
    const room = DawnBeaconCourse.room;
    expect(
      map.rows[g - 3].substring(room.left, room.right),
      '======   =========',
    );
    expect(
      map.rows[g + 1].substring(room.left, room.right),
      '#' * (room.right - room.left),
    );
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final upper in [false, true]) {
      testWidgets('灯塔之桥 ${upper ? "对灯纵跳" : "沿桥下跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 4, 7, hz, viewport: viewport);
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
        await run.advance(14.1);
        await run.advance(22.3, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(40.7);
        await run.advance(48.6, jump: true, settle: .28);
        await run.advance(58.6);
        expect(game.routeCue, '对准灯光，停住再向上跳');
        if (upper) {
          await run.advance(DawnBeaconCourse.beam);
          final launchX = hero.x;
          await run.coast(.43, jump: true);
          expect(hero.x, closeTo(launchX, 3));
          expect(hero.y, lessThan(floor - 4.1 * tile));
          expect(game.routeCue, '向右落到桥上');
          await run.advance(69.3, settle: .18);
          expect(hero.y, closeTo(floor - 4 * tile, 4));
          expect(game.hearts.single.collected, isTrue);
          await run.advance(77.8, jump: true, settle: .68);
        } else {
          await run.coast(.29, jump: true);
          expect(hero.y, greaterThan(floor - 2.1 * tile));
          await run.coast(.39);
          await run.advance(77.8);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(91.6);
        await run.advance(99.1, jump: true, settle: .29);
        await run.approach(hopper, 204);
        await run.advance(118.7, jump: true, settle: .25);
        await run.advance(119.7);
        await run.advance(127.6, jump: true, settle: .26);
        await run.advance(160.6);
        await run.advance(169.3, jump: true, settle: .37);
        await run.advance(198.8);
        await run.advance(206.5, jump: true, settle: .30);
        await run.approach(trapper, 198);
        await run.advance(222.4, jump: true, settle: .28);
        await run.advance(247);
        await run.approach(bruiser, 191);
        await run.advance(260, jump: true, settle: .31);
        await run.advance(267.7);
        await run.advance(275.5, jump: true, settle: .26);
        await run.advance(298.5);
        await run.advance(315.5);
        await run.advance(324.6, jump: true, settle: .27);
        await run.advance(335);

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
