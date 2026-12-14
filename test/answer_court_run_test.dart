import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/answer_court.dart';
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
    final waitToLand =
        beforeTunnel && !game.player.onGround && !jumpIssued || waitAtGap;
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
    await input.step(
      x < targetX && !waitToLand
          ? 60
          : x > targetX + 20
          ? -60
          : 0,
      jump: jumpHoldFrames > 0,
      duck: ducking,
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
            enemyDistance >= -30 && enemyDistance <= 95) &&
        !game.player.isInvincible &&
        game.cooldownRatioOf(HeroSkill.shield) == 0) {
      await input.shield();
    }
    if (game.player.dead) {
      fail(
        'route death at ${game.player.position}, ${game.lives}, ${game.timeLeft}',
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

  Future<void> shield() async {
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
    for (final (high, withHeart, bypass) in [
      (false, false, false),
      (true, false, false),
      (true, true, false),
      if (hz == 60) (true, false, true),
    ]) {
      testWidgets(
        'answer court ${high ? 'post ledges' : 'direct'} at $hz / $size, bonus $withHeart, bypass $bypass',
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
            const MaterialApp(home: PlayPage(worldIndex: 2, levelIndex: 10)),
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
          expect(boss.attackPattern, BossAttackPattern.volley);
          const tile = GameConstants.tileSize;
          final approach = (AnswerCourt.decks.first.left - .8) * tile;
          await _travel(
            input,
            destinationX: approach,
            isCleared: () => game.player.x >= approach && game.player.onGround,
          );
          if (!high) {
            final lowerEnd = (AnswerCourt.bossColumn - 5) * tile;
            while (game.player.x < lowerEnd) {
              await input.step(60);
            }
          }
          await tester.pump();
          expect(boss.hp, 3);
          expect(game.player.y, closeTo((game.level.height - 2) * tile, 3));
          expect(game.player.reachedGoal, isFalse);
          final optionalHeart = game.hearts.singleWhere(
            (heart) => (heart.x / tile).floor() == AnswerCourt.heartColumn,
          );
          expect(optionalHeart.collected, isFalse);
          final changes = <int>[];
          if (high) {
            for (final deck in [
              AnswerCourt.decks.first,
              if (withHeart) ...[AnswerCourt.alcove, AnswerCourt.decks.first],
              AnswerCourt.decks.last,
            ]) {
              final destination = (deck.left + 1.5) * tile;
              final top = ((game.level.height - 3) - deck.rise) * tile;
              for (var frame = 0; frame < hz * 3; frame++) {
                final dx = destination - game.player.x;
                await input.step(
                  dx.abs() < 12 ? 0 : dx.sign * (dx.abs() < 85 ? 16 : 60),
                  jump: frame < hz * .30,
                );
                if (game.player.onGround && (game.player.y - top).abs() < 3) {
                  break;
                }
              }
              expect(
                game.player.y,
                closeTo(top, 3),
                reason: 'deck at ${deck.left} and ${game.player.position}',
              );
            }
          }
          expect(optionalHeart.collected, withHeart);
          if (bypass) {
            final takeOff = (AnswerCourt.decks.last.right - .7) * tile;
            while (game.player.x < takeOff) {
              await input.step(60);
            }
            final safe = (AnswerCourt.bossColumn + 6.5) * tile;
            for (
              var frame = 0;
              frame < hz * 3 && game.player.x < safe;
              frame++
            ) {
              await input.step(60, jump: frame < hz * .32);
            }
            expect(game.player.x, greaterThanOrEqualTo(safe));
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
            var oldHp = boss.hp;
            var launch = -10000;
            for (var frame = 0; frame < hz * 18 && !boss.dead; frame++) {
              final dx = boss.position.x - game.player.x;
              final height = boss.y - game.player.y;
              final ground = game.player.onGround;
              if (ground && frame > launch + hz * .4 && (!high || oldHp < 3)) {
                launch = frame;
              }
              final commitDrop = high && oldHp == 3 && dx.abs() > 42;
              final move = dx.abs() < (ground && height > 170 ? 6 : 18)
                  ? 0
                  : dx.sign * (commitDrop ? 60 : 16);
              await input.step(
                move.toDouble(),
                jump: frame - launch < hz * .20,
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
          expect(save.walletCoins, bypass ? 79 : 79 + 90 + game.collected);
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
