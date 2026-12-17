import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';

export 'package:macaron_girlfriend_run/theme/runner_names.dart';

enum LoveStage { running, dance, airborne, landing, longing }

/// 同一个方向键和跳键，在三段旅程中各有一种用法。
extension RunStyle on PlayerRole {
  String get moveName => switch (this) {
    PlayerRole.boyfriend => '追信滑翔',
    PlayerRole.girlfriend => '花间双跃',
    PlayerRole.lumei => '糖星三连跳',
  };

  String get routeHint => switch (this) {
    PlayerRole.boyfriend => '踩上第一片纸翼，等风把你送到下一封信旁边。',
    PlayerRole.girlfriend => '从第一朵花开始跳，踩过一朵，下一朵就会开。',
    PlayerRole.lumei => '踩住第一颗糖星继续往右跑，就能弹到下一颗。',
  };

  String get flightHint => switch (this) {
    PlayerRole.boyfriend => '按住跳，借风升高',
    PlayerRole.girlfriend => '在花开时按跳，再飞高一点',
    PlayerRole.lumei => '按住跳，让下一颗星弹得更高',
  };

  double get danceLength => switch (this) {
    PlayerRole.boyfriend => .96,
    PlayerRole.girlfriend => 1.08,
    PlayerRole.lumei => .84,
  };
}

/// 心情只在本局生效。先看清前方再离地，水平移动和平台碰撞仍由原控制器处理。
class LovePower {
  LovePower(this.game);

  /// 从收翼台词开始计时，第四个字、花瓣散开和清屏在同一拍触发。
  static const bloomTime = 1.35;

  final MacaronGame game;
  LoveStage stage = LoveStage.running;
  double age = 0;
  int hearts = 0;
  double _window = 0;
  double _run = 0;
  double _cooldown = 0;
  double _ground = 0;
  double _bonus = 0;
  bool liftHeld = false;
  bool _groundedWings = false;

  bool get steeringFlight => stage == LoveStage.airborne && !_groundedWings;

  // 冲刺、逐层下落和已给出落点提示的路段，都需要保留玩家的起跳点。
  bool get _precisionRoute =>
      game.runPressed ||
      game.levelIndex == GameConstants.depthLevelIndex ||
      game.routeCue != null;
  double _nextCheck = 0;
  Offset? _last;

  bool get _busy {
    final p = game.player;
    return p.bridgeHanging ||
        p.pounding ||
        p.ducking ||
        p.isInvincible ||
        p.ridingWhiteHorse ||
        p.isDriving ||
        game.vehicleTimer > 0 ||
        p.flying ||
        game.planeTimer > 0;
  }

  bool get _moving =>
      game.leftPressed != game.rightPressed &&
      game.player.velocity.x.abs() > 40;

  bool get _down => game.downPressed || game.duckPressed;

  void _enter(LoveStage next) {
    stage = next;
    liftHeld = false;
    age = 0;
  }

  void _reset() {
    _run = _window = 0;
    hearts = 0;
    _enter(LoveStage.running);
  }

  void update(double dt, {required int candy, required bool manual}) {
    if (dt <= 0 || game.userPaused) return;
    final p = game.player;
    final last = _last;
    _last = p.position.toOffset();
    _cooldown = math.max(0, _cooldown - dt);
    final moved = last != null && (last - _last!).distanceSquared > 96 * 96;
    if (p.dead || p.reachedGoal || moved) {
      _reset();
      return;
    }
    // 第八颗心会发护盾。交还飞行控制时仍要收翼，已经响起的独白也应画完。
    if (stage != LoveStage.longing && (_busy || manual)) {
      if (stage == LoveStage.airborne) {
        _enter(LoveStage.landing);
        return;
      }
      if (stage != LoveStage.landing) {
        _reset();
        return;
      }
    }
    age += dt;
    switch (stage) {
      case LoveStage.running:
        _charge(dt, candy);
      case LoveStage.dance:
        _prepare(dt);
      case LoveStage.airborne:
        _fly(dt);
      case LoveStage.landing:
        if (p.visuallyGrounded) {
          _enter(LoveStage.longing);
        } else if (age > 3) {
          _reset();
        }
      case LoveStage.longing:
        if (age >= 2.65) _reset();
    }
  }

  void _charge(double dt, int candy) {
    if (_cooldown > 0) return;
    _window -= dt;
    if (_window <= 0) hearts = 0;
    if (!_moving || _down) {
      _run = 0;
      return;
    }
    _run += dt;
    if (candy > 0) {
      hearts = math.min(3, hearts + candy);
      _window = 5;
    }
    if (hearts < 3 && _run < 7) return;
    if (!game.player.visuallyGrounded ||
        game.jumpHeld ||
        game.jumpPressedEdge) {
      return;
    }
    _groundedWings = _precisionRoute;
    _enter(LoveStage.dance);
    hearts = 3;
    _nextCheck = 0;
  }

  void _prepare(double dt) {
    final p = game.player;
    final wait = age - game.role.danceLength;
    // 手动跳、刹车或滑到边缘时先让出控制，保留短时间内攒下的糖。
    if (!_moving ||
        _down ||
        game.jumpPressedEdge ||
        game.jumpHeld ||
        !p.visuallyGrounded ||
        wait > 1) {
      _run = 0;
      _cooldown = .8;
      _enter(LoveStage.running);
      return;
    }
    _nextCheck -= dt;
    if (wait < 0 || _nextCheck > 0) return;
    _nextCheck = .12;
    _groundedWings = _groundedWings || _precisionRoute;
    if (!_groundedWings && !_roomToRise()) return;
    _ground = p.y + p.visualLift;
    _bonus = 0;
    _cooldown = 20;
    _enter(LoveStage.airborne);
    _fly(dt);
  }

  bool _roomToRise() {
    final p = game.player;
    final top = p.y - p.hitHeight;
    final body = Rect.fromLTWH(p.x - p.width / 2, top - 88, p.width, 88);
    final ahead = body.shift(Offset(p.velocity.x * .16, 0));
    final room = body.expandToInclude(ahead);
    return room.top >= 0 &&
        !game.terrain.any((tile) => tile.rect.overlaps(room));
  }

  void _fly(double dt) {
    final p = game.player;
    if (_groundedWings) {
      if (age >= 1.8 ||
          _down ||
          !p.visuallyGrounded ||
          game.jumpHeld ||
          game.jumpPressedEdge) {
        _enter(LoveStage.landing);
      }
      return;
    }
    // 顶到实体、落到高台、用出其他跳跃或主动下压时立即交还控制。
    if (_down ||
        age >= 1.8 ||
        (age > 0 &&
            (p.onGround ||
                p.velocity.y < -550 ||
                p.velocity.y == 0 && age < .32))) {
      _enter(LoveStage.landing);
      return;
    }
    final holding =
        liftHeld || game.jumpHeld || game.upPressed || game.jumpPressedEdge;
    final height = _height(dt, holding);
    final target = math.max(p.hitHeight + 8, _ground - height);
    final vertical = ((target - p.y) * 17).clamp(-465.0, 400.0);
    p.velocity.y = vertical - GameConstants.gravity * dt;
  }

  double _height(double dt, bool holding) {
    switch (game.role) {
      case PlayerRole.boyfriend:
        _bonus = (_bonus + (holding ? 158 : -70) * dt).clamp(0.0, 86.0);
        final rise = math.min(1.0, (age + dt) / .48);
        return 148 * math.sin(rise * math.pi * .5) - age * 13 + _bonus;
      case PlayerRole.girlfriend:
        if (age >= .55 && age <= 1.02 && holding) _bonus = 60;
        if (age < .88) return 40 + 97 * math.sin(age * math.pi / .88);
        return 40 + (137 + _bonus) * math.sin((age - .88) * math.pi / .92);
      case PlayerRole.lumei:
        final hop = (age / .6).floor();
        final progress = age / .6 - hop;
        if (progress < .1) _bonus = holding ? 45 : 0;
        return 22 + (83 + 18 * hop + _bonus) * 4 * progress * (1 - progress);
    }
  }
}
