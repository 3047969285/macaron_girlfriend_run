import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_mane_cave.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

enum _Path { caveFloor, fallThrough, airDash }

void main() {
  const tile = GameConstants.tileSize;
  const launch = WhiteManeCave.ledge;
  const arrival = WhiteManeCave.alcove;
  const normalHeight = 0.1;
  final chapter = SaveService.toGlobal(1, 1);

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

  test('白鬃台起跳点和落点中间九格净空，下方各缺口均可重新起跳', () {
    final level = LevelCatalog.load(1, 1);
    final base = LevelCatalog.loadBase(1, 1);
    final g = level.height - 3;
    final row = g + 1 - launch.rise;
    expect(level.width, 176);
    expect(
      level.rows[row].substring(launch.start, arrival.end),
      'U' * (launch.end - launch.start) +
          ' ' * 9 +
          'U' * (arrival.end - arrival.start),
    );
    for (var i = 0; i < level.height; i++) {
      expect(level.rows[i].substring(45, 90), base.rows[i].substring(45, 90));
    }
    expect(level.rows[g + 1].substring(60, 83), '#####  ${'#' * 16}');
    expect(level.tileAt(WhiteManeCave.buddyColumn, row - 1), 'N');
  });

  for (final hz in [30, 60, 90, 120]) {
    for (final path in _Path.values) {
      testWidgets('白鬃洞穴 ${path.name} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 1, 1, hz);
        final game = run.game;
        final player = game.player;
        final floor = (game.level.height - 2) * tile;
        final upperY = floor - launch.rise * tile;
        final buddy = game.peaSeeds.single;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.dash);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.trapper,
          EnemyKind.swooper,
          EnemyKind.shell,
          EnemyKind.hopper,
        ]);
        final [walker, trapper, _, shell, hopper] = game.enemies;

        await run.advance(10.9);
        await run.advance(17.9, duck: true);
        await run.advance(23.5);
        expect(game.spawnPoint.x, 23.5 * tile);
        await run.approach(walker, 112);
        await run.cast();
        await run.advance(37.6);
        expect(walker.dead, isTrue);
        await run.advance(44, jump: true, settle: .20);
        if (path != _Path.caveFloor) {
          await run.advance(52.5, jump: true, settle: .01);
          expect(player.y, closeTo(floor - WhiteManeCave.entry.rise * tile, 2));
          await run.advance(60.2, jump: true, settle: .01);
          expect(player.y, closeTo(upperY, 2));
          await run.advance(63.5);
          expect(game.routeCue, '跑到边上，跳起再闪冲');
          await run.advance(67.2, jump: true);
          expect(player.y, lessThan(upperY - 4 * tile));
          if (path == _Path.airDash) {
            await run.cast();
            expect(player.ridingWhiteHorse, isTrue);
          }
          await run.advance(75.3);
          if (path == _Path.airDash) {
            expect(player.y, closeTo(upperY, 2));
            await run.advance(77.1);
            expect(buddy.collected, isTrue);
            expect(game.plantBuddyTimer, greaterThan(0));
            await run.advance(85.8);
            await run.advance(91, jump: true, settle: .22);
          } else {
            expect(player.y, closeTo(floor, normalHeight * tile));
            expect(buddy.collected, isFalse);
            expect(player.dead, isFalse);
          }
        } else {
          await run.advance(63.6);
          await run.advance(71.3, jump: true, settle: .12);
          expect(player.y, closeTo(floor, normalHeight * tile));
        }
        if (path != _Path.airDash) {
          await run.approach(trapper, 110);
          await run.cast();
          await run.advance(86.5);
          expect(trapper.dead, isTrue);
          await run.advance(92, jump: true, settle: .38);
        }
        await run.advance(95.5);
        expect(game.spawnPoint.x, 95.5 * tile);
        expect(player.y, closeTo(floor, normalHeight * tile));

        await run.advance(112);
        await run.advance(136);
        await run.approach(shell, 128);
        await run.cast();
        await run.advance(148.5);
        expect(shell.dead, isTrue);
        await run.advance(155.7, jump: true, settle: .25);
        await run.approach(hopper, 172);
        await run.advance(166.7, jump: true, settle: .3);
        await run.advance(173.1, jump: true, settle: .4);
        expect(player.reachedGoal, isTrue);
        expect(game.lives, 3);
        expect(game.peaSeeds.single.collected, path == _Path.airDash);
        expect(game.gunPickups.single.collected, isFalse);
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), 'U');
        }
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
