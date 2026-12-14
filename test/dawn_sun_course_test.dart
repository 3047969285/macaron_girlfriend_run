import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_sun_mirrors.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 3);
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

  test('向日镜下面是一直贯通的玻璃廊，不能让随机砖遮住起跳', () {
    final level = LevelCatalog.load(4, 3);
    final base = LevelCatalog.loadBase(4, 3);
    final g = level.height - 3;
    expect(level.width, 266);
    expect(level.rows[g + 1].substring(50, 100), '#' * 50);
    for (var row = 0; row < level.height; row++) {
      expect(
        level.rows[row].substring(53, 100),
        base.rows[row].substring(53, 100),
      );
    }
    for (final (col, _) in DawnSunCourse.mirrors) {
      for (final x in [col - 2, col - 1, col, col + 1]) {
        expect(level.tileAt(x, g - 3), ' ');
        expect(level.tileAt(x, g - 4), ' ');
      }
    }
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final light in [false, true]) {
      testWidgets('日出跳台 ${light ? "跳亮三镜" : "沿街直跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 4, 3, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final mirrors = game.world.children.whereType<DawnSunMirrors>().single;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.hopper,
          EnemyKind.swooper,
          EnemyKind.trapper,
          EnemyKind.bruiser,
        ]);
        final [walker, hopper, _, trapper, bruiser] = game.enemies;
        await run.advance(12.8);
        await run.advance(19.4, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(40.6);
        expect(walker.dead, isTrue);
        await run.advance(48.5, jump: true, settle: .29);
        await run.advance(56.4);
        expect(game.routeCue, '向上跳，点亮晨光');
        expect(mirrors.litCount, 0);
        if (light) {
          await run.advance(59.1);
          await run.advance(65.7, jump: true, settle: .27);
          expect(mirrors.litCount, 1);
          await run.advance(73.2);
          expect(game.routeCue, '按住跳，高镜才会亮');
          await run.advance(75.6);
          // 短按走过第二面镜，仍是 1/3；回头再用长按补上。
          await run.advance(75.92, jump: true);
          await run.advance(79.8, settle: .4);
          expect(mirrors.litCount, 1);
          await run.advance(74.8, left: true, settle: .12);
          await run.advance(75.6);
          await run.advance(82.7, jump: true, settle: .27);
          expect(mirrors.litCount, 2);
          await run.advance(91.7);
          final before = game.timeLeft;
          final coinsBefore = game.collected;
          final from = hero.x;
          await run.advance(95, jump: true);
          final spent =
              (hero.x - from) /
              GameConstants.playerRunSpeedFor(game.level.difficulty);
          expect(game.collected, coinsBefore);
          expect(
            game.timeLeft + spent - before,
            closeTo(DawnSunCourse.completionSeconds, .08),
          );
          expect(mirrors.litCount, 3);
          // 回到同一片光线下，再次穿越也不能多领时间。
          await run.advance(95.8, settle: .65);
          await run.advance(91.7, left: true, settle: .14);
          final noRepeat = game.timeLeft;
          final beforeRepeat = game.collected;
          await run.advance(95.3, jump: true, settle: .55);
          expect(game.collected, beforeRepeat);
          expect(game.timeLeft, lessThan(noRepeat));
        } else {
          await run.advance(95.3);
          expect(hero.y, closeTo(floor, 4));
          expect(mirrors.litCount, 0);
        }
        await run.advance(102.3);
        expect(game.spawnPoint.x, 100.5 * tile);
        await run.approach(hopper, 210);
        await run.advance(130.1, jump: true, settle: .21);
        await run.advance(132.7);
        await run.advance(140.4, jump: true, settle: .24);
        await run.advance(180.2);
        await run.advance(188.5, jump: true, settle: .32);
        await run.approach(trapper, 184);
        await run.advance(204, jump: true, settle: .24);
        await run.advance(212.3);
        await run.advance(220.6, jump: true, settle: .26);
        await run.approach(bruiser, 205);
        await run.advance(245.8, jump: true, settle: .3);
        await run.advance(248.5);
        await run.advance(256.2, jump: true, settle: .25);
        await run.advance(263);

        expect(hero.reachedGoal, isTrue);
        expect(game.lives, lives);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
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
        expect(save.walletCoins, 124 + game.collected);
      });
    }
  }
}
