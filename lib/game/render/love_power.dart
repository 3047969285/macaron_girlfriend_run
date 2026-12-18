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
    PlayerRole.boyfriend => '纸翼滑翔',
    PlayerRole.girlfriend => '花间双跃',
    PlayerRole.lumei => '星光三连跳',
  };

  String get routeHint => switch (this) {
    PlayerRole.boyfriend => '踩上第一片纸翼，等风把你送到下一片纸翼旁边。',
    PlayerRole.girlfriend => '从第一朵花开始跳，踩过一朵，下一朵就会开。',
    PlayerRole.lumei => '踩住第一颗星继续往右跑，就能弹到下一颗。',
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

/// 跳舞控制飞行，花开有信单独计时。空中施放时，不能改变上升和落地的轨迹。
class LovePower {
  LovePower(this.game);

  static const bloomTime = 1.35;
  static const cooldownSeconds = 12;
  static const _bloomLength = 2.65;

  final MacaronGame game;
  LoveStage motion = LoveStage.running;
  double motionAge = 0;
  double? _bloomAge;
  double _cooldown = 0;
  double _ground = 0;
  double _bonus = 0;
  bool liftHeld = false;
  bool _groundedWings = false;

  LoveStage get stage => _bloomAge == null ? motion : LoveStage.longing;
  double get age => _bloomAge ?? motionAge;
  double get cooldown => _cooldown;
  bool get steeringFlight => motion == LoveStage.airborne && !_groundedWings;

  bool castBloom() {
    final player = game.player;
    if (game.userPaused || player.dead || player.reachedGoal || cooldown > 0) {
      return false;
    }
    _last = player.position.toOffset();
    _cooldown = cooldownSeconds.toDouble();
    _bloomAge = 0;
    return true;
  }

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
    motion = next;
    liftHeld = false;
    motionAge = 0;
  }

  bool startFlight() {
    final player = game.player;
    if (game.userPaused ||
        player.dead ||
        player.reachedGoal ||
        stage != LoveStage.running ||
        _busy ||
        !_moving ||
        _down ||
        !player.visuallyGrounded ||
        game.jumpHeld ||
        game.jumpPressedEdge) {
      return false;
    }
    _groundedWings = _precisionRoute;
    _nextCheck = 0;
    _enter(LoveStage.dance);
    return true;
  }

  void update(double dt) {
    if (dt <= 0 || !dt.isFinite || game.userPaused) return;
    final p = game.player;
    final last = _last;
    _last = p.position.toOffset();
    _cooldown = math.max(0, _cooldown - dt);
    if (_cooldown < .000001) _cooldown = 0;
    final moved = last != null && (last - _last!).distanceSquared > 96 * 96;
    if (p.dead || p.reachedGoal || moved) {
      _bloomAge = null;
      _enter(LoveStage.running);
      return;
    }
    if (_bloomAge case final elapsed?) {
      _bloomAge = elapsed + dt >= _bloomLength ? null : elapsed + dt;
    }
    motionAge += dt;
    if (motion == LoveStage.airborne) {
      if (_busy) {
        _enter(LoveStage.landing);
      } else {
        _fly(dt);
      }
    } else if (motion == LoveStage.dance) {
      _prepare(dt);
    } else if (motion == LoveStage.landing &&
        (p.visuallyGrounded || motionAge > 3)) {
      _enter(LoveStage.running);
    }
  }

  void _prepare(double dt) {
    final p = game.player;
    final wait = motionAge - game.role.danceLength;
    // 跳跃、刹车或走到边缘时交还控制。
    if (_busy ||
        !_moving ||
        _down ||
        game.jumpPressedEdge ||
        game.jumpHeld ||
        !p.visuallyGrounded ||
        wait > 1) {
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
      if (motionAge >= 1.8 ||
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
        motionAge >= 1.8 ||
        (motionAge > 0 &&
            (p.onGround ||
                p.velocity.y < -550 ||
                p.velocity.y == 0 && motionAge < .32))) {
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
        final rise = math.min(1.0, (motionAge + dt) / .48);
        return 148 * math.sin(rise * math.pi * .5) - motionAge * 13 + _bonus;
      case PlayerRole.girlfriend:
        if (motionAge >= .55 && motionAge <= 1.02 && holding) _bonus = 60;
        if (motionAge < .88) {
          return 40 + 97 * math.sin(motionAge * math.pi / .88);
        }
        return 40 +
            (137 + _bonus) * math.sin((motionAge - .88) * math.pi / .92);
      case PlayerRole.lumei:
        final hop = (motionAge / .6).floor();
        final progress = motionAge / .6 - hop;
        if (progress < .1) _bonus = holding ? 45 : 0;
        return 22 + (83 + 18 * hop + _bonus) * 4 * progress * (1 - progress);
    }
  }
}
