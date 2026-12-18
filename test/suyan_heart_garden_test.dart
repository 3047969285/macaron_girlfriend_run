import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/dance_button.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_heart_garden.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';

import 'support/boss_touch.dart';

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

class _Fingers extends BossTouch {
  _Fingers(super.tester, super.hz);

  Future<void> returnToArena() async {
    final before = (game.lives, game.score, game.collected, game.timeLeft);
    await tester.tap(find.textContaining('返回首领').hitTestable());
    await tester.pump();
    expect(game.bossShortcut, isNull);
    expect(game.player.x, lessThan(game.boss!.leftBound));
    expect(game.rightPressed, isFalse);
    expect(game.jumpHeld, isFalse);
    expect((game.lives, game.score, game.collected, game.timeLeft), before);
    await action?.up();
    await wheel.up();
    action = null;
    held = null;
    speed = null;
    wheel = await tester.startGesture(origin);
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
  for (final blossom in [false, true]) {
    testWidgets(
      '素颜之心越过首领后可回战，${blossom ? '花开有信' : '跳踩'}击败后回旗',
      (tester) => _recover(tester, blossom),
    );
  }
  testWidgets('回场正面撞首领只扣一命，复活后能再战，未到过终点不能抄近路', _retry);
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
          final input = _Fingers(tester, hz);
          await input.open(size, 0);
          final lives = input.game.lives;
          await _approach(input, high);
          if (bypass) {
            await _tryBypass(input);
          } else {
            if (high) await _climbFlowerbed(input);
            await _battle(input, high);
            expect(input.game.bossShortcut, isNull);
            await _travel(
              input,
              isCleared: () => input.game.player.reachedGoal,
            );
          }
          expect(input.game.lives, lives);
          await input.verifyReward(bypass, 60);
        },
      );
    }
  }
}

Future<void> _recover(WidgetTester tester, bool blossom) async {
  final input = _Fingers(tester, 60);
  await input.open(const Size(844, 390), 0);
  final game = input.game;
  final save = SaveService.instance;
  await _approach(input, true);
  await input.readAtLanding();
  expect(find.textContaining('向左回头踩'), findsOneWidget);
  await _tryBypass(input);
  await input.readAtLanding();
  expect(save.bossClears, 0);
  expect(save.walletCoins, 79);
  await input.returnToArena();
  if (blossom) {
    await _blossom(input);
  } else {
    await _cross(input, false);
    await _battle(input, false);
  }
  for (var i = 0; i < 9; i++) {
    await input.step(0);
  }
  await tester.pump();
  expect(find.textContaining('返回终点'), findsOneWidget);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
  await tester.pump();
  expect(game.bossShortcut, isNull);
  expect(game.player.reachedGoal, isFalse);
  expect(game.player.x, closeTo(game.goal!.x - 2 * GameConstants.tileSize, 1));
  await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
  for (var i = 0; i < input.hz && !game.player.reachedGoal; i++) {
    game.update(1 / input.hz);
  }
  await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
  expect(game.player.reachedGoal, isTrue);
  await input.verifyReward(false, 60);
  expect(save.unlockedGlobalIndex, 11);
}

Future<void> _blossom(_Fingers input) async {
  final game = input.game;
  final boss = game.boss!;
  final power = game.world.children.whereType<HeartDance>().single.power;
  final coins = game.totalCoins;
  final lives = game.lives;
  final kills = game.kills;
  // 按下清屏键后保持移动，不跳也不开枪。
  await input.tester.tap(find.byKey(bloomButtonKey).hitTestable());
  var axis = 60.0;
  for (var i = 0; i < 2 * input.hz && !boss.dead; i++) {
    final col = game.player.x / GameConstants.tileSize;
    if (col >= 155.5) axis = -60;
    if (col <= 152.5) axis = 60;
    expect(boss.hp, 3);
    await input.step(axis);
  }
  expect(boss.dead, isTrue);
  expect(power.stage, LoveStage.longing);
  expect(power.age, closeTo(LovePower.bloomTime, 1 / input.hz));
  expect(game.lives, lives);
  expect(game.kills, greaterThan(kills));
  expect(game.totalCoins, coins + 6);
  expect(game.player.reachedGoal, isFalse);
}

Future<void> _retry(WidgetTester tester) async {
  final input = _Fingers(tester, 60);
  await input.open(const Size(390, 844), 0);
  final game = input.game;
  final boss = game.boss!;
  await _approach(input, true);
  await input.readAtLanding();
  for (var i = 0; i < 20; i++) {
    await input.step(60);
  }
  await tester.pump();
  await input.returnToArena();
  final landing = game.player.x;
  final lives = game.lives;
  for (var i = 0; i < 6 * input.hz && !game.player.dead; i++) {
    await input.step((boss.x - game.player.x).sign * 60);
  }
  expect(game.player.dead, isTrue);
  expect(game.takeBossShortcut(BossShortcut.arena), isFalse);
  for (var i = 0; i < 2 * input.hz && game.player.dead; i++) {
    await input.step(0);
  }
  expect(game.player.dead, isFalse);
  expect(game.player.x, landing);
  expect(game.lives, lives - 1);
  expect(boss.hp, 3);
  await _battle(input, false);
  expect(game.lives, lives - 1);
  expect(game.bossShortcut, isNull);
  expect(game.takeBossShortcut(BossShortcut.flag), isFalse);
  await input.verifyReward(true, 60);
}

Future<void> _approach(_Fingers input, bool high) async {
  final game = input.game;
  final boss = game.boss!;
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

  await _cross(input, high);
}

Future<void> _cross(_Fingers input, bool high) async {
  const tile = GameConstants.tileSize;
  final game = input.game;
  final hz = input.hz;
  final boss = game.boss!;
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
    expect(game.player.x, greaterThan(SuyanHeartGarden.flowerbed * tile));
    expect(game.player.y, closeTo((game.level.height - 2) * tile, 3));
    expect(boss.hp, 3);
  } else {
    final west = (SuyanHeartGarden.bossColumn - 4.5) * tile;
    while (game.player.x < west) {
      await input.step(60);
    }
    expect(game.player.y, closeTo((game.level.height - 2) * tile, 3));
  }
}

Future<void> _climbFlowerbed(_Fingers input) async {
  const tile = GameConstants.tileSize;
  final game = input.game;
  final hz = input.hz;
  final boss = game.boss!;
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

Future<void> _tryBypass(_Fingers input) async {
  const tile = GameConstants.tileSize;
  final game = input.game;
  final boss = game.boss!;
  final flag = game.goal!.x;
  var earlyReturn = false;
  await _travel(
    input,
    destinationX: flag,
    isCleared: () {
      // 不用等到跑完后半关。越过花坛后，在第一个检查点前就能回去。
      if (game.player.x < 175 * tile &&
          game.bossShortcut == BossShortcut.arena) {
        earlyReturn = true;
      }
      return game.player.x >= flag - tile * .18;
    },
  );
  expect(earlyReturn, isTrue);
  expect(boss.hp, 3);
  expect(game.player.reachedGoal, isFalse);
}

Future<void> _battle(_Fingers input, bool high) async {
  final changes = <int>[];
  final game = input.game;
  final hz = input.hz;
  final boss = game.boss!;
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
}
