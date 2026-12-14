import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';

/// 从 PlayPage 真实控件落指：左手始终留在摇杆，右手可跳、蹲或放技能。
/// 暂停的是自动时钟，手动逐帧推进。不改玩家状态、敌人、奖励、碰撞或存档。
class PhoneRun {
  const PhoneRun._(this.tester, this.game, this.hz, this._wheel, this._origin);
  final WidgetTester tester;
  final MacaronGame game;
  final int hz;
  final TestGesture _wheel;
  final Offset _origin;

  static Future<PhoneRun> start(
    WidgetTester tester,
    int world,
    int level,
    int hz,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: PlayPage(worldIndex: world, levelIndex: level),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final game = tester
        .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
        .game!;
    expect(game.levelReady, isTrue);
    expect(MacaronGame.spawnBonusPickups, isTrue);
    game.pauseEngine();
    game.update(1 / hz);
    final origin = tester.getCenter(find.byKey(moveWheelKey));
    final wheel = await tester.startGesture(origin);
    return PhoneRun._(tester, game, hz, wheel, origin);
  }

  Future<void> advance(
    double column, {
    bool jump = false,
    bool duck = false,
    double settle = 0,
    bool walk = false,
    bool left = false,
  }) async {
    final reach = walk ? 16.0 : 60.0;
    await _wheel.moveTo(_origin + Offset(left ? -reach : reach, 0));
    expect(left ? game.leftPressed : game.rightPressed, isTrue);
    expect(game.runPressed, !walk);
    final held = (jump || duck)
        ? await tester.startGesture(
            tester.getCenter(find.text(jump ? '跳' : '蹲').hitTestable()),
          )
        : null;
    for (
      var i = 0;
      i < hz * 8 &&
          !game.player.reachedGoal &&
          (left
              ? game.player.position.x > column * GameConstants.tileSize
              : game.player.position.x < column * GameConstants.tileSize);
      i++
    ) {
      game.update(1 / hz);
      if (game.player.dead) {
        fail('前往第 $column 列时失去生命，坐标 ${game.player.position}');
      }
    }
    if (settle > 0) {
      await _wheel.moveTo(_origin);
      for (var i = 0; i < (settle * hz).round(); i++) {
        game.update(1 / hz);
      }
    }
    await held?.up();
    expect(
      game.player.position.x / GameConstants.tileSize,
      closeTo(column, .45),
    );
    await tester.pump();
  }

  Future<void> approach(SoftEnemy enemy, double distance) async {
    await _wheel.moveTo(_origin + const Offset(60, 0));
    for (
      var i = 0;
      i < hz * 5 && enemy.position.x - game.player.position.x > distance;
      i++
    ) {
      game.update(1 / hz);
      if (game.player.dead) fail('接近 ${enemy.kind} 时失去生命');
    }
    expect(
      enemy.position.x - game.player.position.x,
      lessThanOrEqualTo(distance),
    );
  }

  Future<void> cast({bool left = false}) async {
    final skill = game.songTheme.signatureSkill;
    final pointer = await tester.startGesture(
      tester.getCenter(find.text(skill.shortLabel).hitTestable()),
    );
    expect(game.cooldownRatioOf(skill), greaterThan(0));
    expect(left ? game.leftPressed : game.rightPressed, isTrue);
    await pointer.up();
    game.update(1 / hz);
  }

  Future<void> release() async {
    await _wheel.up();
    expect(game.rightPressed, isFalse);
    expect(game.runPressed, isFalse);
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }
}
