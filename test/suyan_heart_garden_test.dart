import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_heart_garden.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';

/// Mirrors the existing non-teleporting route pilot, but issues PlayPage pointers.
class _RoutePilot {
  _RoutePilot(this.game) {
    final ground = game.level.height - 3;
    gaps = [];
    for (var x = 2; x <= game.level.width - 3;) {
      if (game.level.tileAt(x, ground + 1) != ' ' ||
          game.level.tileAt(x, ground + 2) != ' ') {
        x++;
        continue;
      }
      final start = x;
      while (x <= game.level.width - 3 &&
          game.level.tileAt(x, ground + 1) == ' ' &&
          game.level.tileAt(x, ground + 2) == ' ') {
        x++;
      }
      gaps.add((start, x - start));
    }
  }

  final MacaronGame game;
  late final List<(int, int)> gaps;
}

Future<void> _travel(
  _Fingers input, {
  required bool Function() isCleared,
  double? destinationX,
}) async {
  final game = input.game;

  final gaps = _RoutePilot(game).gaps;
  final targetX = destinationX ?? game.goal!.position.x;
  var gapIndex = 0;
  var jumpIssued = false;
  var jumpHoldFrames = 0;
  final ground = game.level.height - 3;
  final tunnel = [
    for (var x = 0; x < game.level.width; x++)
      if (game.level.tileAt(x, ground - 2) == 'D') x,
  ];
  final tunnelStart = tunnel.isEmpty
      ? double.infinity
      : tunnel.first * GameConstants.tileSize;
  final tunnelEnd = tunnel.isEmpty
      ? double.negativeInfinity
      : (tunnel.last + 1) * GameConstants.tileSize;
  final maxFrames =
      (GameConstants.timeLimitFor(
            game.level.difficulty,
            mapWidth: game.level.width,
          ) +
          120) *
      input.hz;

  for (var frame = 0; frame < maxFrames && !isCleared(); frame++) {
    final x = game.player.position.x;
    while (gapIndex > 0) {
      final (start, length) = gaps[gapIndex - 1];
      final landingX =
          (start + length) * GameConstants.tileSize +
          GirlfriendPlayer.standWidth * 0.325;
      if (x >= landingX) {
        break;
      }
      gapIndex--;
      jumpIssued = false;
    }
    while (gapIndex < gaps.length) {
      final (start, length) = gaps[gapIndex];
      final landingX =
          (start + length) * GameConstants.tileSize +
          GirlfriendPlayer.standWidth * 0.325;
      if (x < landingX) {
        break;
      }
      gapIndex++;
      jumpIssued = false;
    }
    final gap = gapIndex < gaps.length ? gaps[gapIndex] : null;
    final gapDistance = gap == null
        ? double.infinity
        : gap.$1 * GameConstants.tileSize - x;
    final gapStartX = gap == null
        ? double.infinity
        : gap.$1 * GameConstants.tileSize;
    final playerTopTile =
        ((game.player.position.y - game.player.hitHeight) /
                GameConstants.tileSize)
            .floor()
            .clamp(0, game.level.height - 1);
    final playerBottomTile =
        ((game.player.position.y - 1) / GameConstants.tileSize).floor().clamp(
          0,
          game.level.height - 1,
        );
    final firstFrontTile =
        ((x + GirlfriendPlayer.standWidth / 2) / GameConstants.tileSize)
            .floor();
    int? firstObstacleTile;
    for (
      var tileX = firstFrontTile;
      tileX <= firstFrontTile + 8 && firstObstacleTile == null;
      tileX++
    ) {
      for (var tileY = playerTopTile; tileY <= playerBottomTile; tileY++) {
        if (tileX >= 0 &&
            tileX < game.level.width &&
            '#=?'.contains(game.level.tileAt(tileX, tileY))) {
          firstObstacleTile = tileX;
          break;
        }
      }
    }
    final obstacleDistance = firstObstacleTile == null
        ? double.infinity
        : (firstObstacleTile - firstFrontTile) * GameConstants.tileSize;
    final obstacleAhead =
        game.player.onGround && obstacleDistance <= GameConstants.tileSize * 4;
    final obstacleSoon =
        game.player.onGround && obstacleDistance <= GameConstants.tileSize * 8;
    final nextEnemy = game.enemies
        .where(
          (enemy) =>
              !enemy.dead &&
              enemy.position.x + enemy.size.x / 2 >
                  x - GirlfriendPlayer.standWidth / 2,
        )
        .fold<SoftEnemy?>(
          null,
          (nearest, enemy) =>
              nearest == null || enemy.position.x < nearest.position.x
              ? enemy
              : nearest,
        );
    final enemyDistance = nextEnemy == null
        ? double.infinity
        : nextEnemy.position.x - x;
    const gapJumpWindow = 160.0;
    const gapTakeoffDistance = 80.0;
    final duckForWalker =
        nextEnemy?.kind == EnemyKind.walker &&
        enemyDistance >=
            -(nextEnemy!.size.x / 2 + GirlfriendPlayer.standWidth / 2) &&
        enemyDistance <= 220;
    final duckForShot = game.world.children.whereType<EnemyCandyShot>().any((
      shot,
    ) {
      final shotOffset = shot.position.x - x;
      return !shot.spent &&
          shotOffset.abs() <= 110 &&
          shot.position.y >=
              game.player.position.y - GirlfriendPlayer.standHeight - 12 &&
          shot.position.y <= game.player.position.y + 8;
    });
    final gapTakeoff = gapDistance >= 0 && gapDistance <= gapTakeoffDistance;
    final ducking =
        x + GirlfriendPlayer.standWidth >= tunnelStart - 48 &&
            x <= tunnelEnd + GirlfriendPlayer.standWidth ||
        !gapTakeoff && !obstacleAhead && (duckForWalker || duckForShot);
    final beforeTunnel =
        x + GirlfriendPlayer.standWidth >= tunnelStart - 160 &&
        x < tunnelStart - 48;
    final springCarriesToGap = game.springs.any(
      (spring) =>
          spring.position.x <= gapStartX &&
          gapStartX - spring.position.x <= 5 * GameConstants.tileSize,
    );
    final waitAtGap =
        !game.player.onGround &&
        gapDistance >= 0 &&
        gapDistance <= gapJumpWindow &&
        !springCarriesToGap &&
        !jumpIssued;
    final earlyWalkers =
        x > 41 * GameConstants.tileSize && x < 52 * GameConstants.tileSize;
    final steadyBeforeWalker =
        earlyWalkers &&
        game.player.y < (game.level.height - 2) * GameConstants.tileSize - 4 &&
        game.player.velocity.y >= 0;
    final waitToLand =
        beforeTunnel && !game.player.onGround && !jumpIssued ||
        waitAtGap ||
        steadyBeforeWalker;
    final jumpForGap = gapTakeoff;
    final enemyJumpWindow = switch (nextEnemy?.kind) {
      EnemyKind.shell =>
        GameConstants.enemySkillRangeFor(
              game.level.difficulty,
              EnemyKind.shell,
            ) +
            GameConstants.tileSize,
      EnemyKind.roller =>
        GameConstants.enemySkillRangeFor(
              game.level.difficulty,
              EnemyKind.roller,
            ) +
            GameConstants.tileSize * 1.5,
      EnemyKind.popper =>
        GameConstants.enemySkillRangeFor(
              game.level.difficulty,
              EnemyKind.popper,
            ) +
            GameConstants.tileSize,
      _ => 240.0,
    };
    final jumpForEnemy =
        nextEnemy != null &&
        nextEnemy.kind != EnemyKind.walker &&
        nextEnemy.kind != EnemyKind.swooper &&
        enemyDistance >= GirlfriendPlayer.standWidth &&
        enemyDistance <= enemyJumpWindow &&
        gapDistance > 440 &&
        !obstacleSoon;
    final jumpForObstacle = obstacleAhead;
    if (game.player.onGround) {
      jumpIssued = false;
    }
    final jumpNow =
        game.player.onGround &&
        !ducking &&
        !waitToLand &&
        !jumpIssued &&
        jumpHoldFrames == 0 &&
        !game.jumpHeld &&
        (jumpForGap || jumpForEnemy || jumpForObstacle);
    if (jumpNow) {
      jumpIssued = true;
      jumpHoldFrames = (input.hz * .3).round();
    }
    final chargingAcrossGuardPair =
        game.vehicleTimer > 0 &&
        x >= 230.5 * GameConstants.tileSize &&
        x < 234.6 * GameConstants.tileSize;
    await input.step(
      x < targetX && !waitToLand
          ? 60
          : x > targetX + 20
          ? -60
          : 0,
      jump: jumpHoldFrames > 0 && !chargingAcrossGuardPair,
      duck: ducking || earlyWalkers || chargingAcrossGuardPair,
    );
    if (jumpHoldFrames > 0) jumpHoldFrames--;
    final approachingShotDistance = game.world.children
        .whereType<EnemyCandyShot>()
        .where((shot) {
          final shotOffset = shot.position.x - x;
          return !shot.spent &&
              shotOffset * shot.direction < 0 &&
              shotOffset.abs() <= 280;
        })
        .map((shot) => (shot.position.x - x).abs())
        .fold<double>(
          double.infinity,
          (nearest, distance) => math.min(nearest, distance),
        );
    if ((approachingShotDistance <= 105 ||
            enemyDistance >= 24 && enemyDistance <= 115) &&
        !earlyWalkers &&
        !chargingAcrossGuardPair &&
        !game.player.onGround &&
        game.player.velocity.y > 10 &&
        game.cooldownRatioOf(HeroSkill.airHop) == 0) {
      await input.airHop();
    }
    if (game.player.dead) {
      fail(
        'route death at ${game.player.position}, ${game.lives}, ${game.timeLeft}; enemy=${nextEnemy?.kind}/${nextEnemy?.position} near=${game.enemies.where((e) => (e.x - x).abs() < 300).map((e) => (e.kind, e.x, e.y))} gap=$gap duck=$ducking shielded=${game.player.isInvincible} hop=${game.cooldownRatioOf(HeroSkill.airHop)} vx=${game.player.velocity} ground=${game.player.onGround} weapon=${game.weaponVisible}',
      );
    }
  }
  expect(
    isCleared(),
    isTrue,
    reason: 'route stopped at ${game.player.position}',
  );
}

class _Fingers {
  _Fingers(this.tester, this.game, this.hz, this.wheel, this.origin, this.axis);
  final WidgetTester tester;
  final MacaronGame game;
  final int hz;
  final TestGesture wheel;
  final Offset origin;
  final Offset axis;
  TestGesture? action;
  String? held;
  double? speed;

  Future<void> step(double move, {bool jump = false, bool duck = false}) async {
    final label = jump ? '跳' : (duck ? '蹲' : null);
    if (speed != move) {
      await wheel.moveTo(origin + axis * move);
      speed = move;
    }
    if (label != held) {
      await action?.up();
      action = label == null
          ? null
          : await tester.startGesture(
              tester.getCenter(find.text(label).hitTestable()),
            );
      held = label;
    }
    game.update(1 / hz);
  }

  Future<void> airHop() async {
    await action?.up();
    action = null;
    held = null;
    final button = await tester.startGesture(
      tester.getCenter(
        find.text(game.songTheme.signatureSkill.shortLabel).hitTestable(),
      ),
    );
    await button.up();
  }
}

void main() {
  for (final (hz, size) in [
    (30, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(667, 320)),
  ]) {
    for (final (high, bypass) in [
      (false, false),
      (true, false),
      if (hz == 60) (true, true),
    ]) {
      testWidgets(
        'suyan garden ${high ? 'east flowerbed' : 'direct'} at $hz / $size, bypass $bypass',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            'haptic_on': false,
            'wallet_coins': 79,
          });
          final save = SaveService.instance;
          await save.init();
          await save.setStars(1, 3);
          expect(save.walletCoins, 79);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 10)),
          );
          await tester.pump(const Duration(milliseconds: 100));
          final game = tester
              .widget<GameWidget<MacaronGame>>(
                find.byType(GameWidget<MacaronGame>),
              )
              .game!;
          expect(game.levelReady, isTrue);
          game.pauseEngine();
          final wheelFinder = find.byKey(moveWheelKey);
          final origin = tester.getCenter(wheelFinder);
          final box = tester.renderObject<RenderBox>(wheelFinder);
          final axis =
              box.localToGlobal(const Offset(1, 0)) -
              box.localToGlobal(Offset.zero);
          final input = _Fingers(
            tester,
            game,
            hz,
            await tester.startGesture(origin),
            origin,
            axis,
          );
          final boss = game.boss!;
          final lives = game.lives;
          expect(boss.maxHp, 3);
          expect(boss.attackPattern, BossAttackPattern.slam);
          const tile = GameConstants.tileSize;
          final approach = (SuyanHeartGarden.roofStart - 2.8) * tile;
          await _travel(
            input,
            destinationX: approach,
            isCleared: () => game.player.x >= approach && game.player.onGround,
          );
          expect(boss.hp, 3);
          final changes = <int>[];
          if (high) {
            final roofY = (game.level.height - 6) * tile;
            final landing = (SuyanHeartGarden.roofStart + 2) * tile;
            for (var frame = 0; frame < hz * 3; frame++) {
              final dx = landing - game.player.x;
              await input.step(
                dx.abs() < 13 ? 0 : dx.sign * (dx.abs() < 85 ? 16 : 60),
                jump: frame < hz * .48,
              );
              if (game.player.onGround && (game.player.y - roofY).abs() < 3) {
                break;
              }
            }
            expect(game.player.y, closeTo(roofY, 3));
            final east = (SuyanHeartGarden.flowerbed + 2.9) * tile;
            while (game.player.x < east) {
              await input.step(60);
            }
            for (var n = 0; n < hz; n++) {
              await input.step(0);
              if (game.player.onGround) break;
            }
            expect(
              game.player.x,
              greaterThan(SuyanHeartGarden.flowerbed * tile),
            );
            expect(game.player.y, closeTo((game.level.height - 2) * tile, 3));
            expect(boss.hp, 3);
          } else {
            final west = (SuyanHeartGarden.bossColumn - 4.5) * tile;
            while (game.player.x < west) {
              await input.step(60);
            }
            expect(game.player.y, closeTo((game.level.height - 2) * tile, 3));
          }
          if (bypass) {
            final flag = game.goal!.x;
            await _travel(
              input,
              destinationX: flag,
              isCleared: () => game.player.x >= flag - tile * .18,
            );
            expect(boss.hp, 3);
            expect(game.player.reachedGoal, isFalse);
          }
          if (!bypass) {
            if (high) {
              final lip = (SuyanHeartGarden.flowerbed + 1.7) * tile;
              while (game.player.x > lip) {
                await input.step(-16);
              }
              final center = (SuyanHeartGarden.flowerbed + .34) * tile;
              final plotY = (game.level.height - 3) * tile;
              for (var frame = 0; frame < hz * 2; frame++) {
                final remaining = center - game.player.x;
                await input.step(
                  remaining.abs() < 10 ? 0 : remaining.sign * 16,
                  jump: frame < hz * .13,
                );
                if (game.player.onGround && (game.player.y - plotY).abs() < 3) {
                  break;
                }
              }
              expect(
                game.player.y,
                closeTo(plotY, 3),
                reason: 'garden curb at ${game.player.position}',
              );
              for (var frame = 0; frame < hz * 7; frame++) {
                if (boss.dir > 0 && game.player.x - boss.x < 175) break;
                await input.step(0);
              }
              expect(game.player.x - boss.x, lessThan(175));
            }
            var oldHp = boss.hp;
            var launch = -10000;
            for (var frame = 0; frame < hz * 18 && !boss.dead; frame++) {
              final dx = boss.position.x - game.player.x;
              final height = boss.y - game.player.y;
              final ground = game.player.onGround;
              if (ground && frame > launch + hz * .4) {
                launch = frame;
              }
              final commitDrop = oldHp == 3 && dx.abs() > 54;
              final move = dx.abs() < (ground && height > 170 ? 6 : 15)
                  ? 0
                  : dx.sign * (commitDrop ? 60 : 16);
              await input.step(
                move.toDouble(),
                jump: frame - launch < hz * (high && oldHp == 3 ? .029 : .20),
              );
              if (boss.hp != oldHp) {
                oldHp = boss.hp;
                changes.add(oldHp);
              }
              if (game.player.dead) {
                fail('boss death ${boss.hp} and ${game.player.position}');
              }
            }
            expect(
              changes,
              [2, 1, 0],
              reason:
                  'position ${game.player.position} / ${boss.position} / lives ${game.lives}',
            );
            expect(boss.enraged, isTrue);
            expect(game.player.reachedGoal, isFalse);
            await _travel(input, isCleared: () => game.player.reachedGoal);
          }
          expect(game.lives, lives);
          await tester.pump();
          expect(save.starsOf(1), 3);
          expect(save.bossClears, bypass ? 0 : 1);
          expect(save.walletCoins, bypass ? 79 : 79 + 60 + game.collected);
          await input.action?.up();
          await input.wheel.up();
          await tester.pump();
          await tester.pump(const Duration(seconds: 7));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
