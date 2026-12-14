import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 0);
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
  });

  test('高架站的碎台、站梯、车顶与街巷共享一段安全地面，不被随机砖改写', () {
    final map = LevelCatalog.load(4, 0);
    final base = LevelCatalog.loadBase(4, 0);
    final g = map.height - 3;
    expect(map.width, 212);
    // 站梯最高点再跳并保留三格肖像高度，最高帧仍在地图内部。
    final speed = GameConstants.playerJumpVelocityFor(map.difficulty);
    final rise = speed * speed / (2 * GameConstants.gravity * tile);
    expect(g + 1, greaterThan(7.75 + rise + 3));
    for (var row = 0; row < map.height; row++) {
      expect(
        map.rows[row].substring(48, 101),
        base.rows[row].substring(48, 101),
      );
    }
    expect(map.rows[g + 1].substring(48, 101), '#' * 53);
    expect(map.rows[g - 3].substring(55, 68), 'XXXX UUU   OO');
    expect(map.rows[g - 6].substring(61, 68), 'IIIIIII');
    expect(map.rows[g - 5].substring(71, 84), 'O' * 13);
    expect(map.rows[g - 2].substring(73, 79), 'D' * 6);
    expect(map.tileAt(76, g), 'H');
    expect(map.tileAt(89, g), 'Y');
    for (final offset in [-2, 2]) {
      final car = LevelCatalog.dawnTrain;
      final roof = map.rows[g - car.rise].substring(
        car.start + offset,
        car.start + offset + car.length,
      );
      expect(roof, contains('C' * SongWorldTheme.rewardInterval));
    }
  });

  for (final hz in [30, 60, 120]) {
    for (final upper in [false, true]) {
      testWidgets('破晓海岸 ${upper ? "追晨班车" : "低廊取心"} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 4, 0, hz);
        final game = run.game;
        final ground = (game.level.height - 2) * tile;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.shell,
          EnemyKind.roller,
          EnemyKind.swooper,
          EnemyKind.popper,
          EnemyKind.trapper,
          EnemyKind.hopper,
        ]);
        final [shell, roller, _, popper, trapper, hopper] = game.enemies;
        final lights = game.coins
            .where(
              (c) =>
                  c.position.x >= 73 * tile &&
                  c.position.x < 81 * tile &&
                  c.position.y < ground - 6 * tile,
            )
            .toList();
        expect(lights, hasLength(SongWorldTheme.rewardInterval));
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == 76.5 * tile,
        );
        final entry = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 55 * tile,
        );
        final lift = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 61 * tile,
        );
        final train = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 71 * tile,
        );
        expect(
          game.stagePlatforms.where((p) => p.underlay != null).single,
          same(train),
        );
        expect(train.underlay, same(DawnArt.train));
        final exit = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 86 * tile,
        );

        await run.advance(18.5);
        await run.approach(shell, 74);
        expect(shell.hitPoints, 2);
        await run.cast();
        await run.advance(37.5);
        expect(shell.dead, isTrue);
        await run.advance(44, jump: true, settle: .25);
        await run.advance(50);
        expect(game.spawnPoint.x, 48.5 * tile);
        if (upper) {
          await run.advance(57.4, jump: true);
          expect(entry.crumbleRatio, greaterThan(0));
          await run.advance(65.5, jump: true);
          expect(game.player.y, closeTo(lift.y, 2));
          expect(lift.y, isNot(lift.origin.y));
          final before = game.timeLeft;
          final collected = game.collected;
          await run.advance(74.5, jump: true);
          expect(game.player.y, closeTo(train.y, 2));
          final boarding = train.x;
          await run.advance(80.7);
          expect(game.player.y, closeTo(train.y, 2));
          expect((train.x - boarding).abs(), greaterThan(5));
          expect(lights.every((c) => c.collected), isTrue);
          expect(game.collected - collected, SongWorldTheme.rewardInterval);
          // 跑约两秒，原有的八枚奖励应抵消这两秒，而不是单纯加分。
          expect(game.timeLeft, closeTo(before, .5));
          await run.advance(88.3, jump: true);
          expect(exit.crumbleRatio, greaterThan(0));
        } else {
          await run.advance(72);
          await run.advance(79.9, duck: true);
          expect(heart.collected, isTrue);
          expect(lights.any((c) => c.collected), isFalse);
          await run.advance(82);
          await run.approach(roller, 213);
          await run.advance(game.player.x / tile + 2.3, jump: true);
          expect(game.player.y, lessThan(ground - 3 * tile));
          await run.cast();
          expect(game.player.pounding, isTrue);
        }
        await run.advance(101.5);
        expect(game.spawnPoint.x, 101.5 * tile);
        expect(roller.dead, !upper);
        expect(heart.collected, !upper);
        expect(game.lives, upper ? 4 : 5);

        await run.advance(122);
        await run.advance(134);
        await run.approach(popper, 185);
        await run.advance(147, jump: true, settle: .15);
        await run.advance(155);
        await run.approach(trapper, 74);
        await run.cast();
        await run.advance(168.5);
        await run.advance(175, jump: true, settle: .25);
        await run.approach(hopper, 174);
        await run.advance(188, jump: true, settle: .25);
        await run.advance(197.5);
        await run.advance(204, jump: true, settle: .25);
        await run.advance(209.1);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, upper ? 4 : 5);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), 'U');
        }
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.peaSeeds.single.collected, isFalse);
        expect(game.gunPickups.single.collected, isFalse);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(0), 3);
        expect(save.starsOf(chapter), game.starRating());
        expect(save.unlockedGlobalIndex, chapter + 1);
        expect(save.walletCoins, 123 + game.collected);
      });
    }
  }
}
