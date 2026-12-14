import 'dart:ui' show Offset;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_tide_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_tide_surge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

enum _Path { shelter, jump, exposed }

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 2);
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

  test('码头是实地和同高度的挡板，手作跳跃弧不被随机砖改写', () {
    final level = LevelCatalog.load(4, 2);
    final base = LevelCatalog.loadBase(4, 2);
    final g = level.height - 3;
    expect(level.width, 248);
    expect(level.rows[g + 1].substring(48, 89), '#' * 41);
    for (var i = 0; i < level.height; i++) {
      expect(level.rows[i].substring(48, 94), base.rows[i].substring(48, 94));
    }
    expect(level.rows[g - 4].substring(65, 67), '==');
    expect(level.tileAt(68, g - 4), 'C');
    expect(level.tileAt(71, g - 5), 'C');
    expect(level.tileAt(74, g - 3), 'C');
  });

  for (final hz in [30, 60, 90, 120]) {
    for (final path in _Path.values) {
      testWidgets('晨潮平台 ${path.name} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 4, 2, hz);
        final game = run.game;
        final player = game.player;
        final floor = (game.level.height - 2) * tile;
        final tide = game.world.children.whereType<DawnTideSurge>().single;
        final arc = game.coins
            .where(
              (c) =>
                  const [68, 71, 74].contains((c.x / tile).floor()) &&
                  c.y < floor - 3 * tile,
            )
            .toList();
        expect(arc, hasLength(3));
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.roller,
          EnemyKind.popper,
          EnemyKind.swooper,
          EnemyKind.shell,
          EnemyKind.trapper,
          EnemyKind.hopper,
        ]);
        final [walker, roller, popper, _, shell, trapper, hopper] =
            game.enemies;

        await run.advance(13.7);
        await run.advance(20.8, duck: true);
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(37.5);
        expect(walker.dead, isTrue);
        await run.advance(44.4, jump: true, settle: .25);

        await run.advance(49.1);
        expect(tide.started, isFalse);
        expect(game.routeCue, '跳过潮水，或在板后等');
        await run.advance(50.3);
        expect(tide.warning, isTrue);
        expect(
          game.camera.visibleWorldRect.contains(
            Offset(DawnTideCourse.signalColumn * tile, floor - 18),
          ),
          isTrue,
          reason: '起泡预警不能在镜头外',
        );
        if (path == _Path.shelter) {
          await run.advance(66.4);
          final before = game.timeLeft;
          expect(tide.x, greaterThan(player.x + tile));
          await run.advance(66.4, settle: 2.36);
          expect(player.y, closeTo(floor, 4));
          expect(tide.x, lessThan(player.x - tile));
          expect(tide.splashed, isFalse);
          expect(before - game.timeLeft, closeTo(2.36, .045));
          expect(game.routeCue, isNull);
        } else {
          await run.advance(67.3);
          expect(tide.x, greaterThan(player.x + tile));
          if (path == _Path.jump) {
            await run.advance(71.6, jump: true);
            expect(tide.x, lessThan(player.x));
            expect(player.y, lessThan(floor - 4 * tile));
            expect(tide.splashed, isFalse);
          } else {
            final before = game.timeLeft;
            final from = player.x;
            await run.advance(71.7);
            final runTime =
                (player.x - from) /
                GameConstants.playerRunSpeedFor(game.level.difficulty);
            expect(
              before - game.timeLeft,
              closeTo(runTime + DawnTideSurge.penaltySeconds, .06),
            );
            expect(tide.splashed, isTrue);
            // 仍在潮尾的几个更新不能每帧继续扣时间。
            final afterSplash = game.timeLeft;
            await run.advance(72.4);
            expect(afterSplash - game.timeLeft, lessThan(.18));
            expect(game.lives, 4);
          }
        }
        await run.advance(75.8, settle: .18);
        expect(tide.splashed, path == _Path.exposed);
        expect(
          arc.where((c) => c.collected).length,
          path == _Path.jump ? greaterThanOrEqualTo(2) : 0,
        );
        await run.advance(87.5);
        await run.advance(94.7, jump: true, settle: .24);
        await run.advance(97.2);
        expect(tide.finished, isTrue);
        expect(game.spawnPoint.x, 95.5 * tile);

        await run.approach(roller, 185);
        await run.advance(110.8, jump: true, settle: .16);
        await run.advance(114.7);
        await run.advance(121.3, jump: true, settle: .25);
        await run.approach(popper, 219);
        await run.advance(player.x / tile + 2.8, jump: true);
        await run.cast();
        await run.advance(137.5);
        await run.advance(153.5);
        await run.advance(162, jump: true, settle: .23);
        await run.advance(167.5);
        await run.approach(shell, 74);
        await run.cast();
        await run.advance(189.6);
        await run.advance(196, jump: true, settle: .15);
        await run.approach(trapper, 180);
        await run.advance(207.3, jump: true, settle: .25);
        await run.approach(hopper, 180);
        await run.advance(220.1, jump: true, settle: .25);
        await run.advance(232.6);
        await run.advance(240.1, jump: true, settle: .36);
        await run.advance(245);

        expect(player.reachedGoal, isTrue);
        expect(game.lives, 4);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), anyOf('U', 'I'));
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
