import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_rein_pasture.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

enum _Path { forward, turnBack, ground }

void main() {
  const tile = GameConstants.tileSize;
  const spring = WhiteReinPasture.spring;
  const rear = WhiteReinPasture.back;
  const front = WhiteReinPasture.forward;
  final chapter = SaveService.toGlobal(1, 2);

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

  test('往回的高台比一般起跳高，正反落点都保留地面退路', () {
    final level = LevelCatalog.load(1, 2);
    final base = LevelCatalog.loadBase(1, 2);
    final g = level.height - 3;
    expect(level.width, 194);
    for (var i = 0; i < level.height; i++) {
      expect(level.rows[i].substring(60, 92), base.rows[i].substring(60, 92));
    }
    expect(level.rows[g + 1].substring(60, 92), '#' * 32);
    expect(level.tileAt(spring.col, g - spring.rise), 'S');
    expect(level.tileAt(rear.heart, g - rear.rise), 'H');
    expect(level.tileAt(front.start, g + 1 - front.rise), 'X');
    final velocity = GameConstants.playerJumpVelocityFor(level.difficulty);
    expect(
      velocity * velocity / (2 * GameConstants.gravity * tile),
      lessThan(rear.rise - spring.rise),
    );
  });

  for (final hz in [30, 60, 90, 120]) {
    for (final path in _Path.values) {
      testWidgets('缰绳弹跳 ${path.name} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 1, 2, hz);
        final game = run.game;
        final player = game.player;
        final floor = (game.level.height - 2) * tile;
        final heart = game.hearts.single;
        final forwardTrail = game.coins
            .where(
              (c) =>
                  c.y == floor - (front.rise + .5) * tile &&
                  c.x > front.start * tile &&
                  c.x < front.end * tile,
            )
            .toList();
        expect(forwardTrail, hasLength(3));
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.dash);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.roller,
          EnemyKind.shell,
          EnemyKind.hopper,
          EnemyKind.popper,
          EnemyKind.swooper,
          EnemyKind.trapper,
        ]);
        final [_, roller, shell, hopper, popper, _, trapper] = game.enemies;

        await run.advance(9.7);
        await run.advance(17);
        await run.advance(25.6);
        await run.advance(31.6, duck: true);
        await run.advance(33.6);
        await run.advance(40.7, jump: true, settle: .24);
        await run.approach(roller, 116);
        await run.cast();
        await run.advance(54.6);
        expect(roller.dead, isTrue);
        await run.advance(61.9, jump: true, settle: .26);
        await run.advance(66.9);
        expect(game.spawnPoint.x, 62.5 * tile);
        expect(game.cooldownRatioOf(HeroSkill.dash), 0);
        if (path == _Path.ground) {
          await run.advance(89.5);
          expect(player.y, closeTo(floor, 5));
          expect(forwardTrail.every((c) => !c.collected), isTrue);
        } else {
          await run.advance(73.5, jump: true, settle: .03);
          expect(player.velocity.y, lessThan(-770));
          expect(player.y, lessThan(floor - 4 * tile));
          expect(heart.collected, isFalse);
          if (path == _Path.turnBack) {
            await run.advance(65.8, left: true, settle: .22);
            expect(player.y, closeTo(floor - rear.rise * tile, 2));
            expect(player.facingRight, isFalse);
            expect(game.camera.viewfinder.position.x, greaterThan(player.x));
            expect(heart.collected, isTrue);
            expect(forwardTrail.every((c) => !c.collected), isTrue);
            await run.advance(76.5);
            await run.advance(89.5, settle: .34);
          } else {
            await run.advance(81.2, settle: .10);
            expect(player.y, closeTo(floor - front.rise * tile, 2));
            await run.advance(86.5);
            expect(forwardTrail.every((c) => c.collected), isTrue);
            await run.advance(89.5, settle: .36);
          }
        }
        expect(heart.collected, path == _Path.turnBack);
        expect(game.lives, path == _Path.turnBack ? 5 : 4);
        expect(game.cooldownRatioOf(HeroSkill.dash), 0, reason: '鞍凳不靠空中闪冲');
        await run.approach(shell, 110);
        await run.cast();
        await run.advance(102.6);
        await run.advance(109.3, jump: true, settle: .3);
        await run.approach(hopper, 172);
        await run.advance(132.3, jump: true, settle: .24);
        await run.approach(popper, 181);
        await run.advance(145.6, jump: true, settle: .27);
        await run.advance(152.7, jump: true, settle: .28);
        await run.advance(161.5);
        await run.approach(trapper, 172);
        await run.advance(174.9, jump: true, settle: .44);
        await run.advance(182.2, duck: true);
        await run.advance(185.5);
        await run.advance(191.1, jump: true, settle: .42);
        expect(player.reachedGoal, isTrue);
        expect(game.lives, path == _Path.turnBack ? 5 : 4);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final x = (item.x / tile).floor();
          final y = (item.y / tile).floor();
          expect(game.level.tileAt(x, y), ' ');
          expect(game.level.tileAt(x, y + 1), anyOf('U', 'I', 'X'));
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
