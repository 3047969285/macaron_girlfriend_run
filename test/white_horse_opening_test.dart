import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 123,
      'unlocked_level': 11,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
  });

  test('地图三关、双线与地面托底完整', () {
    final map = LevelCatalog.load(1, 0);
    final g = map.height - 3;
    expect(map.width, 158);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(155, g), 'F');
    for (final (x, marker) in LevelCatalog.whiteHorsePasses) {
      expect(map.tileAt(x, g), marker);
    }
    expect(map.rows[g + 1].substring(37, 72), '#' * 35);
    expect(map.rows[g - 3][44], 'S');
    expect(map.rows[g - 5].substring(49, 55), 'XXXXXX');
    expect(map.rows[g - 6].substring(58, 66), 'UUUUUUUU');
    expect(map.rows[g][71], 'K');
  });

  for (final hz in [30, 60, 120]) {
    for (final upper in [false, true]) {
      testWidgets('白马三关 ${upper ? "弹射抢心" : "马蹄接力"} $hz Hz', (tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: PlayPage(worldIndex: 1, levelIndex: 0)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final game = tester
            .widget<GameWidget<MacaronGame>>(
              find.byType(GameWidget<MacaronGame>),
            )
            .game!;
        expect(game.levelReady, isTrue);
        game.pauseEngine();
        game.update(1 / hz);
        expect(game.role, PlayerRole.lumei);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.roller,
          EnemyKind.shell,
          EnemyKind.popper,
        ]);
        final roller = game.enemies.first;
        final shell = game.enemies[1];
        final ground = (game.level.height - 2) * tile;
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == 60.5 * tile,
        );
        final bridge = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 49 * tile,
        );
        final trail = game.coins.where(
          (c) =>
              c.position.y == ground - tile / 2 &&
              c.position.x > 40 * tile &&
              c.position.x < 55 * tile,
        );
        expect(trail, hasLength(8));

        void advance(
          double column, {
          bool jump = false,
          bool duck = false,
          double settle = 0,
        }) {
          game
            ..rightPressed = true
            ..runPressed = true
            ..setJumpHeld(jump)
            ..setDuckPressed(duck);
          for (
            var i = 0;
            i < hz * 7 &&
                !game.player.reachedGoal &&
                game.player.position.x < column * tile;
            i++
          ) {
            game.update(1 / hz);
            if (game.player.dead) {
              fail('died at ${game.player.position} en route to $column');
            }
          }
          game.rightPressed = false;
          for (var i = 0; i < (settle * hz).round(); i++) {
            game.update(1 / hz);
          }
          game
            ..setJumpHeld(false)
            ..setDuckPressed(false);
          expect(game.player.position.x / tile, closeTo(column, .45));
        }

        void charge() {
          final enemy = game.enemies.first;
          game
            ..rightPressed = true
            ..runPressed = true;
          for (
            var i = 0;
            i < hz * 4 && enemy.position.x - game.player.position.x > 128;
            i++
          ) {
            game.update(1 / hz);
          }
          game.activateSkill(HeroSkill.dash);
          game.update(1 / hz);
          expect(game.player.ridingWhiteHorse, isTrue);
        }

        advance(20);
        expect(game.collected, 8);
        charge();
        advance(38.3);
        expect(roller.dead, isTrue);
        expect(game.player.ridingWhiteHorse, isFalse);
        if (upper) {
          advance(53.2, jump: true);
          expect(bridge.crumbleRatio, greaterThan(0));
          expect(game.player.position.y, closeTo(ground - 6 * tile, 3));
          advance(60.5, jump: true, settle: .24);
          expect(heart.collected, isTrue);
          expect(trail.every((item) => !item.collected), isTrue);
          expect(shell.hitPoints, 2);
        } else {
          advance(52.5);
          expect(game.cooldownRatioOf(HeroSkill.dash), greaterThan(0));
          advance(55);
          expect(trail.every((item) => item.collected), isTrue);
          expect(game.cooldownRatioOf(HeroSkill.dash), 0);
          charge();
        }
        advance(71.5, settle: .16);
        expect(game.spawnPoint.x, 71.5 * tile);
        expect(game.player.position.y, closeTo(ground, 4));
        expect(shell.dead, !upper);
        expect(game.lives, upper ? 4 : 3);
        advance(75.9);
        advance(81.5, jump: true, settle: .37);
        advance(104.8);
        advance(111.9, duck: true);
        advance(120.5);
        game
          ..rightPressed = true
          ..runPressed = true;
        final lamp = game.enemies.last;
        for (
          var i = 0;
          i < hz * 2 && lamp.position.x - game.player.position.x > 180;
          i++
        ) {
          game.update(1 / hz);
        }
        advance(131.5, jump: true, settle: .05);
        advance(135.8);
        advance(140.5, jump: true, settle: .47);
        advance(146.8);
        advance(152, jump: true, settle: .5);
        advance(155.1);
        expect(game.player.reachedGoal, isTrue);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);

        expect(game.lives, upper ? 4 : 3);
        await tester.pump();
        await tester.pump(const Duration(seconds: 7));
        final save = SaveService.instance;
        expect(save.starsOf(0), 3);
        expect(save.starsOf(11), game.starRating());
        expect(save.unlockedGlobalIndex, 12);
        expect(save.walletCoins, 123 + game.collected);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
