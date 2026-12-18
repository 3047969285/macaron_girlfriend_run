import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/dance_button.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';

import 'memory_run.dart';

/// 从 PlayPage 真实控件落指：左手始终留在摇杆，右手可跳、蹲或放技能。
/// 暂停的是自动时钟，手动逐帧推进。不改玩家状态、敌人、奖励、碰撞或存档。
class PhoneRun {
  PhoneRun._(
    this.tester,
    this.game,
    this.hz,
    this._wheel,
    this._origin,
    this._right,
  );
  final WidgetTester tester;
  final MacaronGame game;
  final int hz;
  TestGesture _wheel;
  final Offset _origin;
  final Offset _right;

  static Future<PhoneRun> start(
    WidgetTester tester,
    int world,
    int level,
    int hz, {
    Size viewport = const Size(844, 390),
    bool expectBonus = true,
  }) async {
    tester.view.physicalSize = viewport;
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
    expect(MacaronGame.spawnBonusPickups, expectBonus);
    game.pauseEngine();
    game.update(1 / hz);
    final moveWheel = find.byKey(moveWheelKey);
    final origin = tester.getCenter(moveWheel);
    final box = tester.renderObject<RenderBox>(moveWheel);
    // 竖屏浏览器内的横屏游戏会把局部 X 轴旋到屏幕纵向。
    final right =
        box.localToGlobal(const Offset(1, 0)) - box.localToGlobal(Offset.zero);
    final wheel = await tester.startGesture(origin);
    return PhoneRun._(tester, game, hz, wheel, origin, right);
  }

  Future<void> bloom() => tester.tap(find.byKey(bloomButtonKey).hitTestable());

  Future<void> advance(
    double column, {
    bool jump = false,
    bool duck = false,
    double settle = 0,
    bool walk = false,
    bool left = false,
    double tolerance = .45,
  }) async {
    final reach = walk ? 16.0 : 60.0;
    await _wheel.moveTo(_origin + _right * (left ? -reach : reach));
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
      closeTo(column, tolerance),
    );
    await _present();
  }

  Future<void> approach(SoftEnemy enemy, double distance) async {
    await _wheel.moveTo(_origin + _right * 60);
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

  Future<void> coast(
    double seconds, {
    bool duck = false,
    bool jump = false,
  }) async {
    await _wheel.moveTo(_origin);
    expect(game.rightPressed, isFalse);
    expect(game.leftPressed, isFalse);
    final brake = duck || jump
        ? await tester.startGesture(
            tester.getCenter(find.text(jump ? '跳' : '蹲').hitTestable()),
          )
        : null;
    for (var i = 0; i < (seconds * hz).round(); i++) {
      game.update(1 / hz);
      expect(game.player.dead, isFalse);
    }
    await brake?.up();
    await _present();
  }

  /// 双指连续转向。每帧仅通过真实控件发输入，判断条件只读物理和目标状态。
  Future<void> steerUntil({
    required (double, bool) Function() input,
    required bool Function() done,
    required double limit,
  }) async {
    TestGesture? jump;
    double? previous;
    for (var frame = 0; frame < (limit * hz).round() && !done(); frame++) {
      final (axis, wantsJump) = input();
      if (axis != previous) {
        await _wheel.moveTo(_origin + _right * axis);
        previous = axis;
      }
      if (wantsJump && jump == null) {
        jump = await tester.startGesture(
          tester.getCenter(find.text('跳').hitTestable()),
        );
      } else if (!wantsJump && jump != null) {
        await jump.up();
        jump = null;
      }
      game.update(1 / hz);
    }
    await jump?.up();
    await _wheel.moveTo(_origin);
    await _present();
  }

  // 开始阅读时游戏会撤销原触点，返回跑道要重新落指。
  Future<void> _present() async {
    await tester.pump();
    if (!game.userPaused) return;
    final continuing = !game.player.reachedGoal;
    if (continuing) await _wheel.up();
    await readMemories(tester);
    if (continuing) {
      game.pauseEngine();
      _wheel = await tester.startGesture(_origin);
    }
  }

  Future<void> release() async {
    await _wheel.up();
    expect(game.rightPressed, isFalse);
    expect(game.runPressed, isFalse);
    await tester.pump();
    if (game.player.reachedGoal) await readMemories(tester);
    await tester.pump(const Duration(seconds: 7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }
}
