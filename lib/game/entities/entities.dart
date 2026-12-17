import 'package:macaron_girlfriend_run/game/render/dawn_crown_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_snow_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sand_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_meadow_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_beacon_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_hoop_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_slip_art.dart';
import 'package:macaron_girlfriend_run/game/entities/silent_tunnel_membrane.dart';
import 'package:macaron_girlfriend_run/game/render/question_storm_art.dart';
import 'package:macaron_girlfriend_run/game/render/paired_mirror_art.dart';
import 'package:macaron_girlfriend_run/game/render/nameless_tower_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_silver_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_dike_art.dart';
import 'package:macaron_girlfriend_run/game/entities/canyon_mirror_gate.dart';
import 'package:macaron_girlfriend_run/game/render/white_spiral_art.dart';
import 'package:macaron_girlfriend_run/game/entities/petal_bridge_bud.dart';
import 'package:macaron_girlfriend_run/game/render/lamp_steps_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_river_art.dart';
import 'package:macaron_girlfriend_run/game/entities/fog_tower_wind.dart';
import 'package:macaron_girlfriend_run/game/render/shadow_bubble_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_mane_cave_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_alarm_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_tide_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sun_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_dew_art.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_fountain_art.dart';
import 'package:macaron_girlfriend_run/game/render/mist_rail_art.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_bay_art.dart';
import 'package:macaron_girlfriend_run/game/render/pale_photo_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_slope_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_veil_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_dew_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_canyon_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_light_bridge_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_flower_field_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_enemy_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_lantern_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_seam_art.dart';
import 'package:macaron_girlfriend_run/game/render/echo_hall_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_maze_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_wayfinder_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_roof_return_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_last_yard_art.dart';
import 'package:macaron_girlfriend_run/game/render/briar_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_turn_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_rein_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_saddle_art.dart';
import 'package:macaron_girlfriend_run/data/white_saddle_course.dart';
import 'package:macaron_girlfriend_run/game/render/white_horse_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_garden_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_steps_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_cloud_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_moon_bridge_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_hall_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_comet_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_nap_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_whisper_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_star_vault_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_firefly_art.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/game/render/guardian_art.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

import 'dart:math' as math;
import 'dart:ui' show Picture, PictureRecorder;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/suyan_flower_field.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 这些组件都是世界的直接子节点。仅跳过绘制，离屏更新、碰撞和回收保持不变。
mixin _VisibleInWorld on PositionComponent {
  double get renderMargin => 72;
  @override
  void renderTree(Canvas canvas) {
    final view = CameraComponent.currentCamera?.visibleWorldRect;
    if (view != null) {
      final margin = renderMargin;
      if (position.x < view.left - margin ||
          position.x > view.right + margin ||
          position.y < view.top - margin ||
          position.y > view.bottom + margin) {
        return;
      }
    }
    super.renderTree(canvas);
  }
}

/// 马卡龙金币
class MacaronCoin extends PositionComponent with _VisibleInWorld {
  MacaronCoin({
    required Vector2 position,
    this.theme = SongWorldTheme.firstLove,
  }) : super(
         position: position,
         size: Vector2.all(34),
         anchor: Anchor.center,
         priority: 50,
       );

  bool collected = false;
  final SongWorldTheme theme;
  double _bob = 0;

  void removeWithPop() {
    parent?.add(CoinPopVisual(position: position.clone()));
    removeFromParent();
  }

  @override
  void update(double dt) {
    _bob += dt * 6;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    WorldArt.collectible(
      canvas,
      theme,
      Offset(size.x / 2, size.y / 2 + math.sin(_bob) * 2.5),
      phase: _bob + position.x * .013,
    );
  }
}

class CoinPopVisual extends PositionComponent {
  CoinPopVisual({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(34),
        anchor: Anchor.center,
        priority: 50,
      );
  static const duration = 0.3;
  double age = 0;
  double get progress => (age / duration).clamp(0.0, 1.0);
  @override
  void update(double dt) {
    age += dt;
    if (age >= duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = progress;
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2 - 24 * p),
      15 * (1 + 0.3 * p),
      Paint()..color = MacaronColors.lemon.withValues(alpha: 1 - p),
    );
  }
}

/// 问号砖块
class QuestionBlock extends PositionComponent with _VisibleInWorld {
  QuestionBlock({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(48),
        anchor: Anchor.topLeft,
        priority: 20,
      );

  bool used = false;
  double _bounce = 0;

  void hit() {
    if (used) {
      return;
    }
    used = true;
    _bounce = 1;
  }

  @override
  void update(double dt) {
    if (_bounce > 0) {
      _bounce = (_bounce - dt * 4).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    final lift = math.sin(_bounce * math.pi) * 8;
    WorldArt.bonusBox(canvas, used, lift);
  }
}

/// 超级跳道具
class PowerMacaron extends PositionComponent with _VisibleInWorld {
  PowerMacaron({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(36),
        anchor: Anchor.center,
        priority: 55,
      );

  bool collected = false;
  double _spin = 0;

  @override
  void update(double dt) {
    _spin += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2 + math.sin(_spin) * 4);
    if (TreatArt.draw(canvas, Treat.wings, Offset.zero, 43, phase: _spin)) {
      canvas.restore();
      return;
    }
    canvas.drawCircle(Offset.zero, 16, Paint()..color = MacaronColors.lilac);
    canvas.drawCircle(Offset.zero, 10, Paint()..color = Colors.white);
    canvas.drawCircle(Offset.zero, 6, Paint()..color = MacaronColors.rose);
    canvas.restore();
  }
}

/// 生命心
class LifeHeart extends PositionComponent with _VisibleInWorld {
  LifeHeart({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(32),
        anchor: Anchor.center,
        priority: 55,
      );

  bool collected = false;
  double _bob = 0;

  @override
  void update(double dt) {
    _bob += dt * 5;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2 + math.sin(_bob) * 3);
    if (TreatArt.draw(canvas, Treat.heal, Offset.zero, 34, phase: _bob)) {
      canvas.restore();
      return;
    }
    final p = Path()
      ..moveTo(0, 6)
      ..cubicTo(-14, -6, -8, -16, 0, -8)
      ..cubicTo(8, -16, 14, -6, 0, 6);
    canvas.drawPath(p, Paint()..color = MacaronColors.rose);
    canvas.restore();
  }
}

/// 弹簧垫
class SpringPad extends PositionComponent with _VisibleInWorld {
  SpringPad({required Vector2 position})
    : super(
        position: position,
        size: Vector2(48, 20),
        anchor: Anchor.topLeft,
        priority: 25,
      );

  double _squash = 0;
  double get visualHeightFactor =>
      1 - 0.4 * _squash * math.cos((1 - _squash) * math.pi * 2);

  void bounce() {
    _squash = 1;
  }

  @override
  void update(double dt) {
    if (_squash > 0) {
      _squash = (_squash - dt * 3).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    final h = size.y * visualHeightFactor;
    if (TreatArt.draw(
      canvas,
      Treat.spring,
      Offset(size.x / 2, size.y - h * .65),
      size.x,
      height: h * 1.3,
    )) {
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.y - h, size.x, h),
        const Radius.circular(6),
      ),
      Paint()..color = MacaronColors.mint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, size.y - h + 4, size.x - 8, 6),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
  }
}

/// 软萌小怪
class SoftEnemy extends PositionComponent with _VisibleInWorld {
  static const _swoopHeight = 80.0;
  static const _swoopRecoveryDuration = 0.36;

  @override
  double get renderMargin => 340;

  SoftEnemy({
    required Vector2 position,
    required this.leftBound,
    required this.rightBound,
    required this.difficulty,
    this.speed = 88,
    this.worldIndex,
    this.levelIndex,
    this.onSkillCue,
    this.onShoot,
    this.onLayTrap,
    this.onSwoopLand,
    this.canSwoopAt,
    this.onShockwave,
    EnemyKind kind = EnemyKind.walker,
  }) : kind = kind,
       hitPoints = kind == EnemyKind.bruiser || kind == EnemyKind.shell ? 2 : 1,
       _baseY = position.y,
       _hopVy = kind == EnemyKind.hopper ? -320.0 : 0.0,
       super(
         position: position,
         size: _bodySize(kind),
         anchor: Anchor.bottomCenter,
         priority: 40,
       ) {
    _skillCooldown =
        GameConstants.enemySkillCooldownFor(difficulty, kind) * 0.65 +
        position.x.abs() % 80 / 200;
    _justLanded = kind != EnemyKind.hopper;
  }

  final double leftBound;
  final double rightBound;
  final int difficulty;
  final double speed;
  final EnemyKind kind;
  final int? worldIndex;
  final int? levelIndex;
  bool get _suyanArt => SuyanEnemyArt.applies(worldIndex, levelIndex, kind);
  late final _suyanBayArt = SuyanBayArt.applies(worldIndex, levelIndex, kind);
  late final _shadowBubbleArt = ShadowBubbleArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _lostSeamArt = LostSeamArt.applies(worldIndex, levelIndex, kind);
  bool get _lampWatch => worldIndex == 2 && levelIndex == 4;
  bool get _towerGuardian => worldIndex == 5 && levelIndex == 4;
  bool get _canyonGuard => worldIndex == 2 && levelIndex == 5;
  bool get _namedTowerGuest => worldIndex == 2 && levelIndex == 9;
  bool get _pairedGuest => worldIndex == 2 && levelIndex == 8;
  bool get _stormGuest => worldIndex == 2 && levelIndex == 7;
  bool get _tunnelGuest => worldIndex == 2 && levelIndex == 6;
  bool get _mazeGuest => worldIndex == 5 && levelIndex == 7;
  bool get _photoRailGuest => worldIndex == 0 && levelIndex == 8;
  bool get _echoGuest => worldIndex == 5 && levelIndex == 6;
  bool get _petalGuest => worldIndex == 5 && levelIndex == 5;
  late final _briarArt = BriarArt.applies(worldIndex, levelIndex, kind);
  late final _lostArt = worldIndex == 5 && levelIndex == 0;
  late final _dawnArt = DawnArt.applies(worldIndex, levelIndex, kind);
  late final _dawnWorkshop = DawnAlarmArt.applies(worldIndex, levelIndex, kind);
  bool get _crownKeeper => worldIndex == 4 && levelIndex == 9;
  bool get _sandVisitor => worldIndex == 4 && levelIndex == 8;
  bool get _beaconVisitor => worldIndex == 4 && levelIndex == 7;
  bool get _slipVisitor => worldIndex == 4 && levelIndex == 6;
  bool get _dikeVisitor => worldIndex == 4 && levelIndex == 5;
  bool get _dewVisitor => worldIndex == 4 && levelIndex == 4;
  late final _sunVisitor = DawnSunArt.applies(worldIndex, levelIndex, kind);
  late final _dawnHarbor = DawnTideArt.applies(worldIndex, levelIndex, kind);
  late final _saddleVisitor = WhiteSaddleArt.applies(worldIndex, levelIndex, kind);
  bool get _snowSpirit => worldIndex == 1 && levelIndex == 9;
  bool get _meadowVisitor => worldIndex == 1 && levelIndex == 8;
  bool get _hoopVisitor => worldIndex == 1 && levelIndex == 7;
  bool get _silverVisitor => worldIndex == 1 && levelIndex == 6;
  bool get _spiralVisitor => worldIndex == 1 && levelIndex == 5;
  bool get _riverVisitor => worldIndex == 1 && levelIndex == 4;
  late final _whiteReins = WhiteReinArt.applies(worldIndex, levelIndex, kind);
  late final _whiteManeCave = WhiteManeCaveArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _whiteHorseArt = WhiteHorseArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _reflectionArt = ReflectionArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );

  late final _mistRailArt = MistRailArt.applies(worldIndex, levelIndex, kind);
  late final _fountainArt = ReflectionFountainArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );

  late final _quietVisitor = QuietGardenArt.applies(
    worldIndex,
    levelIndex,
    kind,
  );

  late final _quietStepVisitor = QuietStepsArt.isVisitor(
    worldIndex,
    levelIndex,
    kind,
  );

  late final _lostCourier = LostTurnArt.isCourier(worldIndex, levelIndex, kind);

  late final _napVisitor = QuietNapArt.isNapVisitor(worldIndex, levelIndex, kind);
  late final _cometVisitor = QuietCometArt.isCometVisitor(worldIndex, levelIndex, kind);
  late final _hallVisitor = QuietHallArt.isHallVisitor(worldIndex, levelIndex, kind);
  late final _fireflyVisitor = QuietFireflyArt.isMarshVisitor(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _cloudMouse =
      worldIndex == 3 && levelIndex == 2 && kind == EnemyKind.walker;
  late final _fieldVisitor = SuyanFlowerFieldArt.isFieldVisitor(worldIndex, levelIndex, kind);
  late final _bridgeVisitor = SuyanLightBridgeArt.isBridgeVisitor(worldIndex, levelIndex, kind);
  late final _canyonVisitor = SuyanCanyonArt.isCanyonVisitor(worldIndex, levelIndex, kind);
  late final _suyanDewVisitor = SuyanDewArt.isDewVisitor(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _veilVisitor = SuyanVeilArt.isBankVisitor(
    worldIndex,
    levelIndex,
    kind,
  );
  late final _slopePeddler = SuyanSlopeArt.isPeddler(
    worldIndex,
    levelIndex,
    kind,
  );

  late final _moonRiver = QuietMoonBridgeArt.isRiverVisitor(
    worldIndex,
    levelIndex,
    kind,
  );

  static Vector2 _bodySize(EnemyKind kind) => switch (kind) {
    EnemyKind.bruiser => Vector2(52, 44),
    EnemyKind.shell => Vector2(48, 40),
    EnemyKind.roller => Vector2(46, 46),
    _ => Vector2(42, 36),
  };
  final double _baseY;
  final void Function(Vector2 at, EnemyKind kind)? onSkillCue;
  final void Function(Vector2 at, double direction)? onShoot;
  final void Function(Vector2 at)? onLayTrap;
  final void Function(Vector2 at)? onShockwave;
  int hitPoints;
  double dir = 1;
  double _wobble = 0;
  double _hopVy = 0;
  double _flash = 0;
  double _skillCooldown = 2;
  double _warningTimer = 0;
  double _chargeTimer = 0;
  double _chargeDir = 1;
  double _guardTimer = 0;
  bool get isTelegraphing => _warningTimer > 0;

  // Cancel an uncommitted flower-field shot. Fired projectiles are independent.
  void dropTelegraph() {
    if (_warningTimer <= 0) return;
    _warningTimer = 0;
    _skillCooldown = math.max(_skillCooldown, .18);
  }

  double? targetX;
  double? targetY;
  double? distractionX;
  bool _justLanded = true;
  bool _pouncing = false;
  bool _popperAirborne = false;
  final void Function(Vector2 landing, double target)? onSwoopLand;
  final bool Function(double x)? canSwoopAt;
  double _swoopTimer = 0;
  double _swoopRecoveryTimer = 0;
  double _swoopTargetX = 0;
  bool dead = false;
  double _walkDistance = 0;
  double? _lastWalkX;
  double _landing = 0;
  @visibleForTesting
  double get visualSquash =>
      1 +
      math.sin(_walkDistance / 24 * math.pi) * 0.035 +
      _landing * 0.12 +
      (_warningTimer > 0 ? 0.09 : 0);

  void removeWithFade({bool blossom = false}) {
    if (dead) parent?.add(EnemyDeathVisual(this, blossom: blossom));
    removeFromParent();
  }

  late final Paint _bodyPaint = Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.lerp(_bodyColor, Colors.white, 0.38)!, _bodyColor],
    ).createShader(Rect.fromLTWH(-size.x / 2, -size.y, size.x, size.y));

  bool get isGuarding => kind == EnemyKind.shell && _guardTimer > 0;

  @visibleForTesting
  double get predictedSwoopLandingX {
    final flightTime = math.min(
      0.44,
      (_baseY - position.y).clamp(0.0, _swoopHeight + 4) /
          GameConstants.enemySwoopSpeedFor(difficulty),
    );
    final reach =
        speed *
        GameConstants.enemySwoopSpeedMultiplierFor(difficulty) *
        flightTime;
    return position.x + (_swoopTargetX - position.x).clamp(-reach, reach);
  }

  /// 镜头外跳过移动，减负长关
  bool simActive = true;

  /// 踩踏一次返回是否击杀
  bool takeStomp() {
    if (dead) {
      return true;
    }
    hitPoints--;
    _flash = 0.35;
    if (hitPoints <= 0) {
      dead = true;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) {
    if (dead || !simActive) {
      return;
    }
    _walkDistance += (position.x - (_lastWalkX ?? position.x)).abs();
    _lastWalkX = position.x;
    _landing = math.max(0, _landing - dt * 5);
    _wobble += dt * 8;
    if (_flash > 0) {
      _flash -= dt;
    }
    if (kind == EnemyKind.swooper &&
        _swoopTimer <= 0 &&
        _swoopRecoveryTimer <= 0) {
      position.y = _baseY - _swoopHeight + math.sin(_wobble * 0.65) * 4;
    }
    _skillCooldown = (_skillCooldown - dt).clamp(0.0, 10.0);

    if (distractionX case final goal?) {
      _warningTimer = 0;
      final remaining = goal - x;
      if (remaining.abs() > .2) {
        dir = remaining.sign;
        final step = 238 * dt;
        x += remaining.clamp(-step, step);
      }
      return;
    }
    if (_warningTimer > 0) {
      _warningTimer = (_warningTimer - dt).clamp(0.0, 2.0);
      if (_warningTimer > 0) {
        return;
      }
      switch (kind) {
        case EnemyKind.walker:
          onShoot?.call(
            position + Vector2(dir * size.x * 0.55, -size.y * 1.65),
            dir,
          );
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.hopper:
          _hopVy = GameConstants.enemyPounceVelocityFor(difficulty);
          _justLanded = false;
          _pouncing = true;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.bruiser:
          _chargeDir = dir;
          _chargeTimer = 0.72;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.trapper:
          onLayTrap?.call(position.clone());
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.swooper:
          _swoopTimer = 0.44;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.shell:
          _guardTimer = 1.15;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.roller:
          _chargeDir = dir;
          _chargeTimer = 0.55;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
        case EnemyKind.popper:
          position.y = _baseY - 28;
          _hopVy = -330;
          _popperAirborne = true;
          _skillCooldown = GameConstants.enemySkillCooldownFor(
            difficulty,
            kind,
          );
      }
      if (kind != EnemyKind.hopper) {
        return;
      }
    }

    if (_guardTimer > 0) {
      _guardTimer = (_guardTimer - dt).clamp(0.0, 1.15);
      if (_guardTimer > 0) {
        return;
      }
    }

    if (_swoopTimer > 0) {
      _swoopTimer = (_swoopTimer - dt).clamp(0.0, 1.0);
      final maxStep =
          speed * GameConstants.enemySwoopSpeedMultiplierFor(difficulty) * dt;
      position.x += (_swoopTargetX - position.x)
          .clamp(-maxStep, maxStep)
          .toDouble();
      position.x = position.x.clamp(leftBound, rightBound).toDouble();
      position.y = math.min(
        _baseY,
        position.y + GameConstants.enemySwoopSpeedFor(difficulty) * dt,
      );
      if (position.y >= _baseY || _swoopTimer <= 0) {
        position.y = _baseY;
        _swoopTimer = 0;
        _swoopRecoveryTimer = _swoopRecoveryDuration;
        onSwoopLand?.call(position, _swoopTargetX);
      }
      return;
    }
    if (_swoopRecoveryTimer > 0) {
      _swoopRecoveryTimer = (_swoopRecoveryTimer - dt).clamp(0.0, 1.0);
      final recovery = 1 - _swoopRecoveryTimer / _swoopRecoveryDuration;
      position.y = _baseY - _swoopHeight * recovery;
      return;
    }

    if (_chargeTimer > 0) {
      _chargeTimer = (_chargeTimer - dt).clamp(0.0, 1.0);
      position.x +=
          _chargeDir *
          speed *
          GameConstants.enemyChargeSpeedMultiplierFor(difficulty) *
          dt;
      if (position.x < leftBound) {
        position.x = leftBound;
        _chargeTimer = 0;
      } else if (position.x > rightBound) {
        position.x = rightBound;
        _chargeTimer = 0;
      }
      return;
    }

    final tx = targetX;
    final ty = targetY;
    if (tx != null &&
        ty != null &&
        _skillCooldown <= 0 &&
        (ty - position.y).abs() < 150) {
      final dx = tx - position.x;
      final distance = dx.abs();
      final canUseSkill = switch (kind) {
        EnemyKind.walker =>
          distance >= 100 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.hopper =>
          _justLanded &&
              distance >= 90 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.bruiser =>
          distance >= 70 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.trapper =>
          distance >= 80 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.swooper =>
          (canSwoopAt?.call(tx) ?? true) &&
              distance >= 90 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.shell =>
          distance >= 70 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.roller =>
          distance >= 80 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
        EnemyKind.popper =>
          distance >= 80 &&
              distance <= GameConstants.enemySkillRangeFor(difficulty, kind),
      };
      if (canUseSkill) {
        dir = dx >= 0 ? 1 : -1;
        if (kind == EnemyKind.swooper) {
          // 前摇开始时锁定目标，玩家看到提示后可以通过移动躲开。
          _swoopTargetX = tx.clamp(leftBound, rightBound).toDouble();
        }
        _warningTimer = GameConstants.enemySkillWarningFor(difficulty, kind);
        onSkillCue?.call(position.clone(), kind);
        return;
      }
    }

    if (kind == EnemyKind.hopper && _justLanded) {
      _hopVy = -420;
      _justLanded = false;
    }
    final move =
        speed *
        (kind == EnemyKind.bruiser
            ? 0.72
            : kind == EnemyKind.roller
            ? 1.28
            : kind == EnemyKind.shell
            ? 0.84
            : 1.0) *
        (_pouncing
            ? GameConstants.enemyPounceSpeedMultiplierFor(difficulty)
            : 1.0);
    position.x += dir * move * dt;
    if (position.x < leftBound) {
      position.x = leftBound;
      dir = 1;
    } else if (position.x > rightBound) {
      position.x = rightBound;
      dir = -1;
    }
    if (kind == EnemyKind.popper && _popperAirborne) {
      _hopVy += 1800 * dt;
      position.y += _hopVy * dt;
      if (_hopVy > 0 && position.y >= _baseY) {
        position.y = _baseY;
        _hopVy = 0;
        _popperAirborne = false;
        onShockwave?.call(position.clone());
      }
    }
    if (kind == EnemyKind.hopper) {
      _hopVy += 1800 * dt;
      position.y += _hopVy * dt;
      if (_hopVy > 0 && position.y >= _baseY) {
        position.y = _baseY;
        _hopVy = 0;
        _justLanded = true;
        _landing = 1;
        _pouncing = false;
      }
    }
  }

  Color get _bodyColor {
    switch (kind) {
      case EnemyKind.hopper:
        return const Color(0xFFFFB74D);
      case EnemyKind.bruiser:
        return const Color(0xFFE57373);
      case EnemyKind.trapper:
        return const Color(0xFF72CDB1);
      case EnemyKind.swooper:
        return const Color(0xFF82B7EC);
      case EnemyKind.shell:
        return const Color(0xFFFFB4C8);
      case EnemyKind.roller:
        return const Color(0xFFFFE082);
      case EnemyKind.popper:
        return const Color(0xFFFF8AD4);
      case EnemyKind.walker:
        return const Color(0xFFFF8A80);
    }
  }

  @override
  void render(Canvas canvas) {
    if (dead) {
      return;
    }
    if (_flash > 0 && (_flash * 18).floor().isOdd) {
      return;
    }
    final squash = GuardianArt.ready ? 1.0 : _fallbackSquash;
    canvas.save();
    canvas.translate(size.x / 2, size.y);
    _drawGroundCue(canvas);
    canvas.scale(dir * squash, 1 / squash);
    if (isGuarding) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -size.y * 0.48),
          width: size.x + 14,
          height: size.y + 12,
        ),
        Paint()
          ..color = const Color(0xFFFFE7A6)
              .withValues(alpha: 0.48 + math.sin(_wobble * 3) * 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    if (_flash > 0) {
      canvas.saveLayer(
        null,
        Paint()
          ..colorFilter = ColorFilter.mode(
            Colors.white.withValues(
              alpha: (_flash / 0.35).clamp(0.0, 1.0) * 0.8,
            ),
            BlendMode.srcATop,
          ),
      );
    }
    _drawAppearance(canvas);
    if (_flash > 0) canvas.restore();
    if (_warningTimer > 0) _drawWarning(canvas);
    canvas.restore();
  }

  double get _fallbackSquash =>
      _suyanArt ||
          _suyanBayArt ||
          _photoRailGuest ||
          _whiteHorseArt ||
          _lostArt ||
          _lostSeamArt ||
          _shadowBubbleArt ||
          _briarArt ||
          _canyonGuard ||
          _petalGuest ||
          _tunnelGuest ||
          _stormGuest ||
          _pairedGuest ||
          _namedTowerGuest ||
          _echoGuest ||
          _mazeGuest ||
          _lampWatch ||
          _towerGuardian ||
          _dawnArt ||
          _reflectionArt ||
          _fountainArt ||
          _mistRailArt ||
          _quietVisitor ||
          _quietStepVisitor ||
          _dawnWorkshop ||
          _dawnHarbor ||
          _sunVisitor ||
          _dewVisitor ||
          _dikeVisitor ||
          _slipVisitor ||
          _beaconVisitor ||
          _sandVisitor ||
          _crownKeeper ||
          _whiteManeCave ||
          _whiteReins ||
          _riverVisitor ||
          _spiralVisitor ||
          _silverVisitor ||
          _hoopVisitor ||
          _meadowVisitor ||
          _snowSpirit ||
          _saddleVisitor ||
          _lostCourier ||
          _cloudMouse ||
          _slopePeddler ||
          _moonRiver
      ? 1.0
      : visualSquash;

  void _drawGroundCue(Canvas canvas) {
    // 落地阴影：飞行、弹跳时留在地面上，和人物的阴影一致。
    final groundGap = (_baseY - position.y).clamp(0.0, 90.0);
    final shadowScale = 1 - groundGap / 160;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, groundGap + 1),
        width: size.x * 0.9 * shadowScale,
        height: 7 * shadowScale,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.18 * shadowScale),
    );
    if (_warningTimer > 0 && kind == EnemyKind.swooper) {
      // 俯冲受下落速度和持续时间限制，标记预计落点而非远处目标。
      final target = Offset(predictedSwoopLandingX - position.x, groundGap);
      canvas.drawOval(
        Rect.fromCenter(center: target, width: 54, height: 14),
        Paint()
          ..color = _bodyColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        target + const Offset(-10, 0),
        target + const Offset(10, 0),
        Paint()
          ..color = _bodyColor
          ..strokeWidth = 2,
      );
    }
    if (_warningTimer > 0 &&
        (kind == EnemyKind.popper ||
            kind == EnemyKind.bruiser ||
            kind == EnemyKind.roller)) {
      // 危险落点始终贴地，帮助玩家区分蓄力与普通巡逻。
      final pulse = 0.5 + 0.5 * math.sin(_wobble * 3);
      final radius = kind == EnemyKind.popper ? 35.0 : 26.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, groundGap),
          width: radius * (1.5 + pulse * 0.2),
          height: 9 + pulse * 3,
        ),
        Paint()
          ..color = _bodyColor.withValues(alpha: 0.45 + pulse * 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawAppearance(Canvas canvas) {
    if (GuardianArt.ready) {
      GuardianArt.enemy(
        canvas,
        kind,
        size.toSize(),
        world: worldIndex,
        clock: _wobble,
        distance: _walkDistance,
        alert: isTelegraphing,
        guarding: isGuarding,
        damaged:
            hitPoints == 1 &&
            (kind == EnemyKind.shell || kind == EnemyKind.bruiser),
      );
      return;
    }
    _drawSilhouette(canvas);
  }

  void _drawWarning(Canvas canvas) {
    final center = Offset(0, -size.y - 15);
    final badge = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 24, height: 24),
      const Radius.circular(8),
    );
    canvas.drawRRect(badge, Paint()..color = Colors.white);
    canvas.drawRRect(
      badge,
      Paint()
        ..color = _bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final cuePaint = Paint()
      ..color = MacaronColors.cocoa
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    _drawIntent(canvas, cuePaint);
    canvas.restore();
  }

  void _drawIntent(Canvas canvas, Paint pen) {
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), pen);
    void shape(List<Offset> vertices, {bool closed = false}) =>
        canvas.drawPath(Path()..addPolygon(vertices, closed), pen);

    switch (kind) {
      case EnemyKind.walker:
        canvas.drawCircle(const Offset(5, 0), 3, Paint()..color = _bodyColor);
        for (var i = -1; i <= 1; i++) {
          line(-7, i * 4.0, -3, i * 4.0);
        }
      case EnemyKind.hopper:
        final arc = Path()
          ..moveTo(-7, 4)
          ..quadraticBezierTo(0, -8, 7, 4);
        canvas.drawPath(arc, pen);
        line(-8, 7, 8, 7);
      case EnemyKind.bruiser:
        shape(const [Offset(-7, -5), Offset(7, 0), Offset(-7, 5)]);
        line(-8, 9, 1, 9);
      case EnemyKind.trapper:
        shape(const [Offset(0, -7), Offset(6, 4), Offset(-6, 4)], closed: true);
        line(-8, 8, 8, 8);
      case EnemyKind.swooper:
        shape(const [Offset(-6, -4), Offset(0, 4), Offset(6, -4)]);
        line(0, -8, 0, 1);
      case EnemyKind.shell:
        shape(const [
          Offset(0, -7),
          Offset(7, -4),
          Offset(5, 3),
          Offset(0, 7),
          Offset(-5, 3),
          Offset(-7, -4),
        ], closed: true);
        line(-3, 0, 3, 0);
      case EnemyKind.roller:
        final rim = Paint()
          ..color = _bodyColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawCircle(Offset.zero, 6, rim);
        line(-5, 0, 5, 0);
        line(0, -5, 0, 5);
      case EnemyKind.popper:
        canvas.drawCircle(const Offset(0, 2), 5, pen);
        line(0, -8, 0, -2);
    }
  }

  void _drawFace(Canvas canvas, Offset center, double eye) {
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(
        center + Offset(side * eye, 0),
        eye * 0.85,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        center + Offset(side * eye, 0),
        eye * 0.38,
        Paint()..color = MacaronColors.cocoa,
      );
    }
  }

  void _drawSilhouette(Canvas canvas) {
    if (_suyanArt) {
      SuyanEnemyArt.draw(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        clock: _wobble,
        warning: _warningTimer > 0,
        airborne: position.y < _baseY - 1,
        landing: _landing,
      );
      return;
    }
    if (_photoRailGuest) {
      PalePhotoArt.drawGuest(
        canvas,
        size.toSize(),
        kind,
        _warningTimer > 0 || _chargeTimer > 0 || isGuarding,
      );
      return;
    }
    if (_suyanBayArt) {
      SuyanBayArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        warning: _warningTimer > 0,
        leaping: position.y < _baseY - 1,
        charging: _chargeTimer > 0,
      );
      return;
    }
    if (_shadowBubbleArt) {
      ShadowBubbleArt.drawEnemy(
        canvas,
        size: size.toSize(),
        kind: kind,
        moved: _walkDistance,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: position.y < _baseY - 1,
        charging: _chargeTimer > 0,
      );
      return;
    }
    if (_lampWatch) {
      LampStepsArt.drawWatcher(
        canvas,
        size.toSize(),
        kind,
        _walkDistance,
        _warningTimer > 0 || _chargeTimer > 0,
      );
      return;
    }
    if (_towerGuardian) {
      FogTowerWind.drawGuardian(
        canvas,
        size.toSize(),
        kind,
        _walkDistance,
        _warningTimer > 0 || _chargeTimer > 0,
      );
      return;
    }
    if (_canyonGuard) {
      CanyonMirrorGate.drawGuard(
        canvas,
        size.toSize(),
        kind,
        _walkDistance,
        _warningTimer > 0 || _chargeTimer > 0,
        isGuarding,
      );
      return;
    }
    if (_namedTowerGuest) {
      NamelessTowerArt.drawGuest(
        canvas,
        size.toSize(),
        kind,
        kind == EnemyKind.walker,
      );
      return;
    }
    if (_pairedGuest) {
      PairedMirrorArt.drawGuest(
        canvas,
        size.toSize(),
        kind,
        _warningTimer > 0 || _chargeTimer > 0 || isGuarding,
      );
      return;
    }
    if (_stormGuest) {
      QuestionStormArt.drawActor(
        canvas,
        size.toSize(),
        kind,
        _warningTimer > 0 || _chargeTimer > 0 || isGuarding,
      );
      return;
    }
    if (_tunnelGuest) {
      SilentTunnelCreature.draw(canvas, size.x, size.y, kind);
      return;
    }
    if (worldIndex == 5 && levelIndex == 10 && kind == EnemyKind.walker) {
      LostLastYardArt.walker(canvas, _walkDistance);
      return;
    }
    if (worldIndex == 5 && levelIndex == 9 && kind == EnemyKind.walker) {
      LostRoofReturnArt.visitor(canvas, _walkDistance);
      return;
    }
    if (worldIndex == 5 && levelIndex == 8 && kind == EnemyKind.walker) {
      LostWayfinderArt.drawVisitor(canvas, _walkDistance);
      return;
    }
    if (_mazeGuest) {
      LostMazeArt.drawWarden(
        canvas,
        size.toSize(),
        kind,
        _warningTimer > 0 || _chargeTimer > 0 || isGuarding,
      );
      return;
    }
    if (_echoGuest) {
      EchoHallArt.drawCreature(
        canvas,
        size.toSize(),
        kind,
        _warningTimer > 0 || _chargeTimer > 0 || isGuarding,
      );
      return;
    }
    if (_petalGuest) {
      PetalBridgeBud.drawGuest(
        canvas,
        size.toSize(),
        kind,
        _walkDistance,
        _warningTimer > 0 || _chargeTimer > 0,
        isGuarding,
      );
      return;
    }
    if (_briarArt) {
      BriarArt.drawEnemy(
        canvas,
        size: size.toSize(),
        kind: kind,
        distance: _walkDistance,
        ready: _warningTimer > 0,
        guarding: isGuarding,
        air: position.y < _baseY - 1,
        charge: _chargeTimer > 0,
      );
      return;
    }
    if (_lostSeamArt) {
      LostSeamArt.drawEnemy(
        canvas,
        kind: kind,
        size: size.toSize(),
        moved: _walkDistance,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: position.y < _baseY - 1,
        charging: _chargeTimer > 0,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_whiteHorseArt || _lostArt) {
      final drawEnemy = _lostArt
          ? LostLanternArt.drawEnemy
          : WhiteHorseArt.drawEnemy;
      drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: _popperAirborne,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_reflectionArt) {
      ReflectionArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: _popperAirborne,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_mistRailArt) {
      MistRailArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: _popperAirborne,
        advancing: _chargeTimer > 0,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_fountainArt) {
      ReflectionFountainArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        clock: _wobble,
        warning: _warningTimer > 0,
        attacking: _swoopTimer > 0 || _chargeTimer > 0,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_quietVisitor) {
      QuietGardenArt.drawVisitor(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        clock: _wobble,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: position.y < _baseY - 1,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_dawnArt) {
      DawnArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        distance: _walkDistance,
        clock: _wobble,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        airborne: position.y < _baseY - 1,
        hitPoints: hitPoints,
      );
      return;
    }
    if (_quietStepVisitor) {
      QuietStepsArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
        position.y < _baseY - 1,
      );
      return;
    }
    if (_dawnWorkshop) {
      DawnAlarmArt.drawWorkshopEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        phase: _wobble,
        warning: _warningTimer > 0,
        airborne: _popperAirborne,
      );
      return;
    }
    if (_whiteManeCave) {
      WhiteManeCaveArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        phase: kind == EnemyKind.swooper ? _wobble : _walkDistance / 6,
        warning: _warningTimer > 0,
        guarding: isGuarding,
        hp: hitPoints,
      );
      return;
    }
    if (_lostCourier) {
      LostTurnArt.drawCourier(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (worldIndex == 3 && levelIndex == 9 && kind == EnemyKind.walker) {
      QuietStarVaultArt.sprite(canvas, _walkDistance);
      return;
    }
    if (worldIndex == 3 && levelIndex == 8 && kind == EnemyKind.walker) {
      QuietWhisperArt.drawVisitor(canvas, dir, math.sin(_walkDistance * .11) * 1.7);
      return;
    }
    if (_napVisitor) {
      QuietNapArt.drawVisitor(
        canvas, kind, size.toSize(), _walkDistance, _warningTimer > 0,
      );
      return;
    }
    if (_cometVisitor) {
      QuietCometArt.drawVisitor(
        canvas, kind, size.toSize(), _walkDistance, _warningTimer > 0,
      );
      return;
    }
    if (_hallVisitor) {
      QuietHallArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        kind == EnemyKind.swooper ? _wobble * 5 : _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_fireflyVisitor) {
      QuietFireflyArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_cloudMouse) {
      QuietCloudArt.drawMouse(
        canvas,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_fieldVisitor) {
      SuyanFlowerFieldArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
        sentry: (leftBound / GameConstants.tileSize).floor() == SuyanFlowerField.watcher,
      );
      return;
    }
    if (_bridgeVisitor) {
      SuyanLightBridgeArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_canyonVisitor) {
      SuyanCanyonArt.drawVisitor(canvas, kind, size.toSize(), _walkDistance, _warningTimer > 0);
      return;
    }
    if (_suyanDewVisitor) {
      SuyanDewArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_veilVisitor) {
      SuyanVeilArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_slopePeddler) {
      SuyanSlopeArt.drawPeddler(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
      );
      return;
    }
    if (_crownKeeper) {
      DawnCrownArt.drawKeeper(canvas, kind, size.toSize(), _wobble, _warningTimer > 0);
      return;
    }
    if (_sandVisitor) {
      DawnSandArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_beaconVisitor) {
      DawnBeaconArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_slipVisitor) {
      DawnSlipArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_dikeVisitor) {
      DawnDikeArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_dewVisitor) {
      DawnDewArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_sunVisitor) {
      DawnSunArt.drawEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        phase: _wobble,
        distance: _walkDistance,
        warned: _warningTimer > 0,
        hp: hitPoints,
      );
      return;
    }
    if (_dawnHarbor) {
      DawnTideArt.drawHarborEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        phase: _wobble,
        distance: _walkDistance,
        warning: _warningTimer > 0,
        airborne: _popperAirborne,
      );
      return;
    }
    if (_saddleVisitor) {
      WhiteSaddleArt.drawVisitor(
        canvas,
        kind,
        size.toSize(),
        suspended:
            kind == EnemyKind.walker &&
            leftBound > WhiteSaddleCourse.hangingFoal * GameConstants.tileSize,
        phase: _wobble,
        distance: _walkDistance,
        warned: _warningTimer > 0,
      );
      return;
    }
    if (_snowSpirit) {
      WhiteSnowArt.drawSpirit(
        canvas, kind, size.toSize(), _wobble, _warningTimer > 0,
      );
      return;
    }
    if (_meadowVisitor) {
      WhiteMeadowArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_hoopVisitor) {
      WhiteHoopArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_silverVisitor) {
      WhiteSilverArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_spiralVisitor) {
      WhiteSpiralArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_riverVisitor) {
      WhiteRiverArt.drawVisitor(canvas, kind, size.toSize(), _wobble);
      return;
    }
    if (_whiteReins) {
      WhiteReinArt.drawFoalYardEnemy(
        canvas,
        kind: kind,
        hitSize: size.toSize(),
        phase: _wobble,
        distance: _walkDistance,
        warning: _warningTimer > 0,
        airborne: position.y < _baseY - 1,
        guarding: isGuarding,
        hp: hitPoints,
      );
      return;
    }
    if (_moonRiver) {
      QuietMoonBridgeArt.drawRiverVisitor(
        canvas,
        kind,
        size.toSize(),
        _walkDistance,
        _warningTimer > 0,
        isGuarding,
      );
      return;
    }
    // 身体由上到下从提亮到本色，带出立体感。
    final body = _bodyPaint;
    final cream = Paint()..color = MacaronColors.cream;
    switch (kind) {
      case EnemyKind.walker:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, -size.y * 0.42),
              width: size.x * 0.92,
              height: size.y * 0.62,
            ),
            const Radius.circular(10),
          ),
          body,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, -size.y * 0.42),
              width: size.x * 0.72,
              height: 7,
            ),
            const Radius.circular(4),
          ),
          cream,
        );
        for (final side in [-1.0, 1.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(side * 8, -6),
                width: 8,
                height: 10,
              ),
              const Radius.circular(3),
            ),
            Paint()..color = const Color(0xFF8D6E63),
          );
        }
        _drawFace(canvas, Offset(0, -size.y * 0.58), 4.2);
        // 顶上一颗樱桃，让行走怪读作纸杯蛋糕而不是一辆小车。
        canvas.drawLine(
          Offset(0, -size.y * 0.42 - 9),
          Offset(2, -size.y * 0.42 - 15),
          Paint()
            ..color = const Color(0xFF8D6E63)
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(0, -size.y * 0.42 - 11),
          4,
          Paint()..color = const Color(0xFFE53950),
        );
      case EnemyKind.hopper:
        final spring = 4 + math.sin(_wobble) * 3;
        for (final side in [-1.0, 1.0]) {
          final leg = Path()
            ..moveTo(side * 6, -size.y * 0.28)
            ..lineTo(side * 10, -14 - spring)
            ..lineTo(side * 4, -8);
          canvas.drawPath(
            leg,
            Paint()
              ..color = const Color(0xFFE65100)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.62),
            width: size.x * 0.72,
            height: size.y * 0.7,
          ),
          body,
        );
        canvas.drawCircle(Offset(-10, -size.y * 0.92), 5, body);
        canvas.drawCircle(Offset(10, -size.y * 0.92), 5, body);
        _drawFace(canvas, Offset(0, -size.y * 0.66), 3.4);
      case EnemyKind.bruiser:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, -size.y * 0.38),
              width: size.x,
              height: size.y * 0.72,
            ),
            const Radius.circular(8),
          ),
          body,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.34),
            width: size.x * 0.86,
            height: 6,
          ),
          cream,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.52),
            width: size.x * 0.7,
            height: 5,
          ),
          Paint()..color = const Color(0xFFFFF59D),
        );
        for (var i = 0; i < hitPoints; i++) {
          canvas.drawCircle(
            Offset(-8 + i * 16.0, -size.y * 0.86),
            4.5,
            Paint()..color = MacaronColors.lemon,
          );
        }
        _drawFace(canvas, Offset(0, -size.y * 0.58), 4.6);
      case EnemyKind.trapper:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(-size.x * 0.38, -size.y * 0.55, size.x * 0.38, -4),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF4E8F86),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.62),
            width: size.x * 0.7,
            height: size.y * 0.36,
          ),
          body,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -8),
            width: size.x * 0.55,
            height: 8,
          ),
          Paint()..color = const Color(0xFFB8F0D8),
        );
        _drawFace(canvas, Offset(0, -size.y * 0.66), 3.2);
      case EnemyKind.swooper:
        final flap = math.sin(_wobble) * 8;
        final wing = Paint()..color = const Color(0xFFD6E8FF);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-size.x * 0.42, -size.y * 0.55 + flap),
            width: 22,
            height: 10,
          ),
          wing,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.x * 0.42, -size.y * 0.55 - flap),
            width: 22,
            height: 10,
          ),
          wing,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.48),
            width: size.x * 0.62,
            height: size.y * 0.48,
          ),
          body,
        );
        final beak = Path()
          ..moveTo(size.x * 0.18, -size.y * 0.5)
          ..lineTo(size.x * 0.48, -size.y * 0.42)
          ..lineTo(size.x * 0.16, -size.y * 0.34)
          ..close();
        canvas.drawPath(beak, Paint()..color = MacaronColors.lemon);
        _drawFace(canvas, Offset(-2, -size.y * 0.56), 3.2);
      case EnemyKind.shell:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.34),
            width: size.x * 0.96,
            height: size.y * 0.42,
          ),
          Paint()..color = const Color(0xFFFF8FB5),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.5),
            width: size.x * 0.7,
            height: 8,
          ),
          cream,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.y * 0.66),
            width: size.x * 0.78,
            height: size.y * 0.36,
          ),
          body,
        );
        for (var i = 0; i < hitPoints; i++) {
          canvas.drawCircle(
            Offset(-6 + i * 12.0, -size.y * 0.9),
            3.5,
            Paint()..color = Colors.white,
          );
        }
        _drawFace(canvas, Offset(0, -size.y * 0.7), 3.6);
      case EnemyKind.roller:
        canvas.save();
        canvas.translate(0, -size.y * 0.48);
        canvas.rotate(_wobble * 0.8);
        canvas.drawCircle(Offset.zero, size.x * 0.42, body);
        // 奶油螺旋随身体一起转动，滚动感比靶心式辐条更清楚。
        final swirl = Paint()
          ..color = MacaronColors.cream
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: size.x * 0.3),
          0,
          math.pi * 1.6,
          false,
          swirl,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: size.x * 0.14),
          math.pi,
          math.pi * 1.3,
          false,
          swirl,
        );
        canvas.restore();
        _drawFace(canvas, Offset(0, -size.y * 0.48), 3.2);
      case EnemyKind.popper:
        // 糖泡：半透明外圈加左上高光，读作气泡而不是骷髅头。
        final puff = position.y < _baseY ? 1.12 : 1.0;
        final bubbleCenter = Offset(0, -size.y * 0.5);
        final radius = size.x * 0.38 * puff;
        canvas.drawCircle(bubbleCenter, radius, body);
        canvas.drawCircle(
          bubbleCenter,
          radius,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        canvas.drawArc(
          Rect.fromCircle(center: bubbleCenter, radius: radius * 0.68),
          math.pi * 1.1,
          math.pi * 0.42,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        _drawFace(canvas, bubbleCenter, 3.4);
    }
  }
}

/// 保留最后一帧供击败动效使用。恋语花散由同一段演出接手消散音画。
class EnemyDeathVisual extends PositionComponent {
  EnemyDeathVisual(this.enemy, {this.blossom = false})
    : super(
        position: enemy.position.clone(),
        size: enemy.size.clone(),
        anchor: Anchor.bottomCenter,
        priority: 40,
      );
  final SoftEnemy enemy;
  final bool blossom;
  static const duration = 0.28;
  double age = 0;
  double get progress => (age / duration).clamp(0.0, 1.0);
  @override
  void update(double dt) {
    age += dt;
    if (age >= duration) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final p = progress;
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: 1 - p),
    );
    canvas.translate(size.x / 2, size.y);
    canvas.scale(enemy.dir * (1 - p * 0.5), 1 - p * 0.5);
    enemy._drawAppearance(canvas);
    canvas.restore();
  }
}

class EnemyCandyShot extends PositionComponent {
  EnemyCandyShot({
    required Vector2 position,
    required this.direction,
    required this.speed,
  }) : super(
         position: position,
         size: Vector2.all(24),
         anchor: Anchor.center,
         priority: 42,
       );

  final double direction;
  final double speed;
  double _life = 2.8;
  double _wobble = 0;
  bool spent = false;

  Rect get hitbox => Rect.fromCenter(
    center: Offset(position.x, position.y),
    width: size.x * 0.72,
    height: size.y * 0.72,
  );

  void consume() {
    if (spent) {
      return;
    }
    spent = true;
    removeFromParent();
  }

  @override
  void update(double dt) {
    if (spent) {
      return;
    }
    _life -= dt;
    _wobble += dt * 12;
    position.x += direction * speed * dt;
    position.y += math.sin(_wobble) * 16 * dt;
    if (_life <= 0) {
      consume();
    }
  }

  @override
  void render(Canvas canvas) {
    if (spent) {
      return;
    }
    final squash = 1 + math.sin(_wobble) * 0.1;
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(squash, 1 / squash);
    canvas.drawCircle(Offset.zero, 9, Paint()..color = MacaronColors.rose);
    canvas.drawCircle(
      const Offset(-3, -4),
      3,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      const Offset(5, 4),
      1.5,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
    canvas.restore();
  }
}

/// 陷阱怪留下的黏糖地面，踩中会短暂减速，可跳过或用冲刺穿过。
class StickyCandyPatch extends PositionComponent {
  StickyCandyPatch({required Vector2 position})
    : super(
        position: position,
        size: Vector2(112, 28),
        anchor: Anchor.bottomCenter,
        priority: 39,
      );

  double _armingTimer = 0.42;
  double _life = GameConstants.enemyTrapDuration;
  double _pulse = 0;
  bool spent = false;

  bool get armed => !spent && _armingTimer <= 0;

  Rect get hitbox => Rect.fromLTWH(
    position.x - size.x / 2 + 8,
    position.y - size.y + 6,
    size.x - 16,
    size.y - 7,
  );

  void consume() {
    if (spent) {
      return;
    }
    spent = true;
    removeFromParent();
  }

  @override
  void update(double dt) {
    if (spent) {
      return;
    }
    _pulse += dt * 7;
    _armingTimer = (_armingTimer - dt).clamp(0.0, 1.0);
    _life -= dt;
    if (_life <= 0) {
      consume();
    }
  }

  @override
  void render(Canvas canvas) {
    if (spent) {
      return;
    }
    final alpha = armed ? 0.82 : 0.38 + math.sin(_pulse * 5).abs() * 0.3;
    final puddle = RRect.fromRectAndRadius(
      Rect.fromLTWH(7, size.y - 20, size.x - 14, 15),
      const Radius.circular(10),
    );
    canvas.drawOval(
      Rect.fromLTWH(10, size.y - 8, size.x - 20, 7),
      Paint()..color = const Color(0xFF5F8E7A).withValues(alpha: 0.2),
    );
    canvas.drawRRect(
      puddle,
      Paint()..color = const Color(0xFF7AD9B8).withValues(alpha: alpha),
    );
    canvas.drawRRect(
      puddle,
      Paint()
        ..color = Colors.white.withValues(alpha: armed ? 0.55 : 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = armed ? 1.5 : 2,
    );
    for (var i = 0; i < 3; i++) {
      final x = 25.0 + i * 30;
      final bubbleY = size.y - 17 - math.sin(_pulse + i) * 2;
      canvas.drawCircle(
        Offset(x, bubbleY),
        i == 1 ? 2.5 : 1.8,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }
}

/// 糖泡落地时向两侧滚出的低矮冲击波，可通过起跳躲避。
class CandyShockwave extends PositionComponent {
  CandyShockwave({
    required Vector2 position,
    required this.direction,
    required this.speed,
    required this.range,
    required this.canTravel,
  }) : _previousX = position.x,
       super(
         position: position,
         size: Vector2(42, 24),
         anchor: Anchor.bottomCenter,
         priority: 41,
       );

  final double direction;
  final double speed;
  final double range;
  final bool Function(Rect body, Rect support) canTravel;
  double _previousX;
  double _travelled = 0;
  double _life = 2;
  double _pulse = 0;
  bool spent = false;

  Rect get hitbox => Rect.fromCenter(
    center: Offset(position.x, position.y - size.y * 0.48),
    width: size.x * 0.72,
    height: size.y * 0.42,
  );

  Rect get sweptHitbox =>
      hitbox.expandToInclude(hitbox.shift(Offset(_previousX - position.x, 0)));

  void consume() {
    if (spent) {
      return;
    }
    spent = true;
    removeFromParent();
  }

  @override
  void update(double dt) {
    if (spent) {
      return;
    }
    _previousX = position.x;
    final travel = math.min(speed * dt, range - _travelled);
    _life -= dt;
    _pulse += dt * 12;
    // 分段检查地面，避免低帧率时一步跨过整格坑口或薄墙。
    final steps = math.max(1, (travel / (GameConstants.tileSize / 4)).ceil());
    final step = travel / steps;
    for (var i = 0; i < steps; i++) {
      final nextX = position.x + direction * step;
      final body = hitbox.shift(Offset(direction * step, 0));
      final support = Rect.fromLTWH(nextX - 2, position.y, 4, 4);
      if (!canTravel(body, support)) {
        consume();
        return;
      }
      position.x = nextX;
      _travelled += step;
    }
    if (_travelled >= range || _life <= 0) {
      consume();
    }
  }

  @override
  void render(Canvas canvas) {
    if (spent) {
      return;
    }
    final centerY = size.y - 3;
    final glow = Paint()
      ..color = MacaronColors.blush.withValues(
        alpha: 0.26 + math.sin(_pulse).abs() * 0.18,
      );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, centerY),
        width: size.x * 0.92,
        height: 7,
      ),
      glow,
    );
    final wave = Path()
      ..moveTo(3, centerY)
      ..quadraticBezierTo(size.x * 0.2, 3, size.x * 0.38, centerY - 1)
      ..quadraticBezierTo(size.x * 0.58, 1, size.x * 0.74, centerY - 1)
      ..quadraticBezierTo(size.x * 0.88, 5, size.x - 3, centerY);
    canvas.drawPath(
      wave,
      Paint()
        ..color = MacaronColors.rose
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(size.x * 0.48, centerY - 7 + math.sin(_pulse) * 1.5),
      2,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }
}

/// 限时糖果发射器。糖弹能补掉护甲最后一层，也能打掉飞来的糖豆。
class GunPickup extends PositionComponent with _VisibleInWorld {
  GunPickup({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(42),
        anchor: Anchor.center,
        priority: 48,
      );

  bool collected = false;
  double _bob = 0;

  @override
  void update(double dt) {
    _bob += dt * 4;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    final y = math.sin(_bob) * 3;
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2 + y),
      19,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
    final center = Offset(size.x / 2, size.y / 2 + y);
    if (TreatArt.draw(canvas, Treat.wand, center, 41, phase: _bob)) return;
    canvas.drawLine(
      center.translate(-8, 11),
      center.translate(5, -5),
      Paint()
        ..color = MacaronColors.rose
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      center.translate(5, -5),
      8,
      Paint()..color = MacaronColors.lemon,
    );
  }
}

/// 花园守线道具：拾取后召来短时自动攻击的豌豆伙伴。
class PeaSeed extends PositionComponent with _VisibleInWorld {
  PeaSeed({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(42),
        anchor: Anchor.center,
        priority: 48,
      );

  bool collected = false;
  double _bob = 0;

  @override
  void update(double dt) {
    _bob += dt * 3.8;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    final lift = math.sin(_bob) * 3;
    if (TreatArt.draw(
      canvas,
      Treat.seed,
      Offset(size.x / 2, size.y / 2 + lift),
      40,
      phase: _bob,
    )) {
      return;
    }
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2 + lift),
      19,
      Paint()..color = Colors.white.withValues(alpha: 0.82),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(12, 25 + lift, 19, 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB57A66),
    );
    canvas.drawLine(
      Offset(21, 27 + lift),
      Offset(21, 14 + lift),
      Paint()
        ..color = const Color(0xFF4F9D68)
        ..strokeWidth = 3,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(15, 17 + lift), width: 11, height: 6),
      Paint()..color = MacaronColors.mint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(27, 16 + lift), width: 11, height: 6),
      Paint()..color = const Color(0xFF76C893),
    );
    canvas.drawCircle(
      Offset(21, 11 + lift),
      5,
      Paint()..color = const Color(0xFF83D69B),
    );
    canvas.drawCircle(
      Offset(23, 10 + lift),
      1.2,
      Paint()..color = MacaronColors.cocoa,
    );
  }
}

/// 跑酷路段里的玩具小车。普通撞击只破一层护甲，蓄力加速才能碾过糖壳和红胖，并挡一次伤害。
class VehiclePickup extends PositionComponent with _VisibleInWorld {
  VehiclePickup({required Vector2 position})
    : super(
        position: position,
        size: Vector2(48, 38),
        anchor: Anchor.center,
        priority: 48,
      );

  bool collected = false;
  double _bob = 0;

  @override
  void update(double dt) {
    _bob += dt * 3.5;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    final y = math.sin(_bob) * 2;
    if (TreatArt.draw(
      canvas,
      Treat.car,
      Offset(size.x / 2, size.y / 2 + y),
      48,
      phase: _bob,
    )) {
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 14 + y, 38, 15),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFFF2F4F7),
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 15 + y)
        ..lineTo(16, 7 + y)
        ..lineTo(35, 7 + y)
        ..lineTo(39, 15 + y)
        ..close(),
      Paint()..color = MacaronColors.sky,
    );
    drawCarLabel(canvas, const Offset(24, 21.5), 7.5, y);
    canvas.drawCircle(
      Offset(14, 29 + y),
      5,
      Paint()..color = MacaronColors.cocoa,
    );
    canvas.drawCircle(
      Offset(34, 29 + y),
      5,
      Paint()..color = MacaronColors.cocoa,
    );
    canvas.drawCircle(Offset(14, 29 + y), 2, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(34, 29 + y), 2, Paint()..color = Colors.white);
  }
}

final Map<String, TextPainter> _labelCache = {};

TextPainter _labelPainter(String text, double fontSize, Color color) {
  return _labelCache.putIfAbsent('$text|$fontSize|${color.toARGB32()}', () {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: MacaronColors.fontFamily,
          fontFamilyFallback: MacaronColors.fontFallback,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  });
}

/// 车身上的“理想”字样（居中于 [center]，[dy] 为上下浮动）。
void drawCarLabel(Canvas canvas, Offset center, double fontSize, double dy) {
  final tp = _labelPainter('理想', fontSize, const Color(0xFF3B4A6B));
  tp.paint(
    canvas,
    Offset(center.dx - tp.width / 2, center.dy + dy - tp.height / 2),
  );
}

enum BonusKind { superman, plane, gum }

/// 超人、飞机、口香糖三种限时道具。
class BonusPickup extends PositionComponent with _VisibleInWorld {
  BonusPickup({required Vector2 position, required this.kind})
    : super(
        position: position,
        size: Vector2.all(44),
        anchor: Anchor.center,
        priority: 48,
      );

  final BonusKind kind;
  bool collected = false;
  double _bob = 0;

  @override
  void update(double dt) {
    _bob += dt * 3.6;
  }

  @override
  void render(Canvas canvas) {
    if (collected) {
      return;
    }
    final y = math.sin(_bob) * 3;
    final c = Offset(size.x / 2, size.y / 2 + y);
    final icon = switch (kind) {
      BonusKind.superman => Treat.cape,
      BonusKind.plane => Treat.plane,
      BonusKind.gum => Treat.gum,
    };
    if (TreatArt.draw(canvas, icon, c, 45, phase: _bob)) return;
    canvas.drawCircle(
      c,
      20,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    switch (kind) {
      case BonusKind.superman:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 12, c.dy - 8)
            ..lineTo(c.dx + 12, c.dy - 8)
            ..lineTo(c.dx + 8, c.dy + 14)
            ..lineTo(c.dx - 8, c.dy + 14)
            ..close(),
          Paint()..color = const Color(0xFFE8484F),
        );
        final s = _labelPainter('S', 15, const Color(0xFFFFE066));
        s.paint(canvas, Offset(c.dx - s.width / 2, c.dy - s.height / 2 + 1));
      case BonusKind.plane:
        _drawPlane(canvas, c);
      case BonusKind.gum:
        canvas.drawCircle(
          c,
          13,
          Paint()..color = MacaronColors.rose.withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          c + const Offset(-4, -4),
          4,
          Paint()..color = Colors.white.withValues(alpha: 0.8),
        );
        final s = _labelPainter('糖', 11, Colors.white);
        s.paint(
          canvas,
          Offset(c.dx - s.width / 2 + 2, c.dy - s.height / 2 + 2),
        );
    }
  }

  void _drawPlane(Canvas canvas, Offset c) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 15, c.dy + 2)
        ..lineTo(c.dx + 15, c.dy - 2)
        ..lineTo(c.dx - 15, c.dy - 3)
        ..close(),
      Paint()..color = MacaronColors.sky,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 4, c.dy)
        ..lineTo(c.dx - 12, c.dy + 12)
        ..lineTo(c.dx + 2, c.dy + 1)
        ..close(),
      Paint()..color = const Color(0xFF6FB4E8),
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 4, c.dy - 1)
        ..lineTo(c.dx - 12, c.dy - 13)
        ..lineTo(c.dx + 2, c.dy - 2)
        ..close(),
      Paint()..color = const Color(0xFF6FB4E8),
    );
  }
}

/// 玩家糖枪、花弹和豌豆伙伴发射的糖豆。
/// 豌豆打不穿护甲最后一层；糖枪和花弹可以，并能打掉飞来的糖豆。
class PlayerCandyShot extends PositionComponent {
  static const peaSize = 20.0;
  static const hitboxScale = 0.72;

  PlayerCandyShot({
    required Vector2 position,
    required Vector2 direction,
    this.isPea = false,
    this.fromPlant = false,
    this.fromPetalVolley = false,
    this.speed = 520,
  }) : direction = direction.clone()..normalize(),
       super(
         position: position,
         size: Vector2.all(isPea ? peaSize : 18),
         anchor: Anchor.center,
         priority: 44,
       );

  final Vector2 direction;
  final bool isPea;
  final bool fromPlant;
  final bool fromPetalVolley;
  final double speed;
  double _life = 1.4;
  double _wobble = 0;
  bool spent = false;

  Rect get hitbox => Rect.fromCenter(
    center: Offset(position.x, position.y),
    width: size.x * hitboxScale,
    height: size.y * hitboxScale,
  );

  void consume() {
    if (spent) {
      return;
    }
    spent = true;
    removeFromParent();
  }

  @override
  void update(double dt) {
    if (spent) {
      return;
    }
    _life -= dt;
    _wobble += dt * 13;
    position += direction * (speed * dt);
    if (_life <= 0) {
      consume();
    }
  }

  @override
  void render(Canvas canvas) {
    if (spent) {
      return;
    }
    final center = Offset(size.x / 2, size.y / 2);
    final color = isPea ? MacaronColors.mint : MacaronColors.lemon;
    canvas.drawCircle(
      center,
      size.x * (0.4 + math.sin(_wobble) * 0.025),
      Paint()..color = color,
    );
    canvas.drawCircle(
      center,
      size.x * 0.22,
      Paint()..color = isPea ? const Color(0xFF76C893) : MacaronColors.rose,
    );
    canvas.drawCircle(
      center + const Offset(-3, -4),
      2.5,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }
}

enum BossAttackPattern {
  slam,
  rush,
  volley,
  pounce,
  trap,
  doubleRush,
  slamVolley,
  trapVolley,
  longVolley;

  static BossAttackPattern forWorld(int worldIndex) =>
      values[worldIndex % values.length];
}

/// 世界 Boss（需多次踩踏，半血进入狂暴）
class MacaronBoss extends PositionComponent {
  MacaronBoss({
    required Vector2 position,
    required this.leftBound,
    required this.rightBound,
    required this.worldIndex,
    this.onShoot,
    this.onLayTrap,
    this.maxHp = 3,
  }) : hp = maxHp,
       _baseY = position.y,
       super(
         position: position,
         size: Vector2(86, 72),
         anchor: Anchor.bottomCenter,
         priority: 45,
       );

  final double leftBound;
  final double rightBound;
  final int worldIndex;
  final int maxHp;
  final double _baseY;
  final void Function(Vector2 at, double direction)? onShoot;
  final void Function(Vector2 at)? onLayTrap;
  int hp;
  double dir = -1;
  double _wobble = 0;
  double _flash = 0;
  double? targetX;
  double _attackCooldown = 1.2;
  double _warningTimer = 0;
  bool _projectileDamageUsed = false;
  double _rushTimer = 0;
  double _rushPause = 0;
  int _rushBursts = 0;
  double _attackDirection = 1;
  double _attackTargetX = 0;
  double _volleyTimer = 0;
  int _volleyShots = 0;
  double _vy = 0;
  bool dead = false;
  bool enraged = false;
  bool isSlamming = false;
  bool isPouncing = false;
  bool get isRushing => _rushTimer > 0;

  BossAttackPattern get attackPattern => BossAttackPattern.forWorld(worldIndex);
  bool get isTelegraphing => _warningTimer > 0;
  bool get canReceiveProjectile => isTelegraphing && !_projectileDamageUsed;
  double get projectileWindowRemaining =>
      canReceiveProjectile ? _warningTimer : 0;

  /// 踩踏一次返回是否刚进入狂暴
  bool stompHit() {
    if (dead) {
      return false;
    }
    if (isTelegraphing) {
      _projectileDamageUsed = true;
    }
    return _takeDamage();
  }

  /// 每次攻击预警只允许一发远程反击，避免花弹齐射瞬间跳过 Boss 阶段。
  bool tryProjectileHit() {
    if (dead || !isTelegraphing || _projectileDamageUsed) {
      return false;
    }
    _projectileDamageUsed = true;
    _takeDamage();
    return true;
  }

  bool _takeDamage() {
    hp--;
    _flash = 0.35;
    var justEnraged = false;
    if (!enraged && hp <= (maxHp / 2).ceil()) {
      enraged = true;
      justEnraged = true;
      _attackCooldown = 0.2;
    }
    if (hp <= 0) {
      dead = true;
    }
    return justEnraged;
  }

  @override
  void update(double dt) {
    if (dead) {
      return;
    }
    _wobble +=
        dt *
        (isRushing
            ? 15
            : enraged
            ? 8
            : 5);
    if (_flash > 0) {
      _flash -= dt;
    }
    if (enraged) {
      _attackCooldown = (_attackCooldown - dt).clamp(0.0, 10.0);
      if (_warningTimer > 0) {
        _warningTimer = (_warningTimer - dt).clamp(0.0, 2.0);
        if (_warningTimer <= 0) {
          _beginAttack();
        } else {
          return;
        }
      } else if (_attackCooldown <= 0 &&
          !isSlamming &&
          !isPouncing &&
          !isRushing &&
          _rushPause <= 0 &&
          _rushBursts == 0 &&
          _volleyShots == 0) {
        _attackTargetX = (targetX ?? position.x)
            .clamp(leftBound, rightBound)
            .toDouble();
        _attackDirection = _directionToTarget(_attackTargetX);
        dir = _attackDirection;
        _warningTimer = switch (attackPattern) {
          BossAttackPattern.trap || BossAttackPattern.trapVolley => 1.0,
          BossAttackPattern.pounce || BossAttackPattern.doubleRush => 0.9,
          BossAttackPattern.slamVolley => 0.88,
          _ => 0.78,
        };
        _projectileDamageUsed = false;
        return;
      }

      if (_rushPause > 0) {
        _rushPause = (_rushPause - dt).clamp(0.0, 1.0);
        if (_rushPause <= 0 && _rushBursts > 0) {
          _attackDirection = -_attackDirection;
          dir = _attackDirection;
          _rushTimer = 0.42;
        }
        return;
      }

      if (isRushing) {
        _rushTimer = (_rushTimer - dt).clamp(0.0, 1.0);
        position.x += _attackDirection * 390 * dt;
        if (position.x <= leftBound || position.x >= rightBound) {
          position.x = position.x.clamp(leftBound, rightBound);
          _rushTimer = 0;
          _rushBursts = 0;
          _rushPause = 0;
        } else if (_rushTimer <= 0) {
          _rushBursts--;
          if (_rushBursts > 0) {
            _rushPause = 0.3;
          }
        }
        return;
      }

      if (_volleyShots > 0) {
        _volleyTimer -= dt;
        if (_volleyTimer <= 0) {
          onShoot?.call(
            position +
                Vector2(_attackDirection * size.x * 0.55, -size.y * 0.58),
            _attackDirection,
          );
          _volleyShots--;
          _volleyTimer = 0.28;
        }
      }

      if (isPouncing) {
        _vy += 2200 * dt;
        position.x = (position.x + _attackDirection * 230 * dt)
            .clamp(leftBound, rightBound)
            .toDouble();
        position.y += _vy * dt;
        if (position.y >= _baseY) {
          position.y = _baseY;
          _vy = 0;
          isPouncing = false;
        }
        return;
      }
    }

    final speed = enraged ? 125.0 : 70.0;
    position.x += dir * speed * dt;
    if (position.x < leftBound) {
      position.x = leftBound;
      dir = 1;
    } else if (position.x > rightBound) {
      position.x = rightBound;
      dir = -1;
    }

    if (enraged && isSlamming) {
      _vy += 2400 * dt;
      position.y += _vy * dt;
      if (position.y >= _baseY) {
        position.y = _baseY;
        _vy = 0;
        isSlamming = false;
      }
    } else if (!enraged) {
      position.y = _baseY;
    }
  }

  double _directionToTarget([double? snapshot]) {
    final target = snapshot ?? targetX;
    if (target == null || target == position.x) {
      return dir;
    }
    return target > position.x ? 1 : -1;
  }

  void _beginAttack() {
    switch (attackPattern) {
      case BossAttackPattern.slam:
        isSlamming = true;
        _vy = -780;
        _attackCooldown = 2.6;
      case BossAttackPattern.rush:
        _rushTimer = 0.68;
        _rushBursts = 1;
        _attackCooldown = 3.1;
      case BossAttackPattern.volley:
        _startVolley(3, 0.28);
        _attackCooldown = 3.3;
      case BossAttackPattern.pounce:
        isPouncing = true;
        _vy = -680;
        _attackCooldown = 3.4;
      case BossAttackPattern.trap:
        onLayTrap?.call(Vector2(_attackTargetX, _baseY));
        _attackCooldown = 4.0;
      case BossAttackPattern.doubleRush:
        _rushTimer = 0.42;
        _rushBursts = 2;
        _attackCooldown = 4.3;
      case BossAttackPattern.slamVolley:
        isSlamming = true;
        _vy = -780;
        _startVolley(3, 0.28);
        _attackCooldown = 3.8;
      case BossAttackPattern.trapVolley:
        onLayTrap?.call(Vector2(_attackTargetX, _baseY));
        _startVolley(2, 0.34);
        _attackCooldown = 4.5;
      case BossAttackPattern.longVolley:
        _startVolley(5, 0.3);
        _attackCooldown = 4.4;
    }
  }

  void _startVolley(int shots, double interval) {
    _volleyShots = shots;
    _volleyTimer = interval;
  }

  @override
  void render(Canvas canvas) {
    if (dead) {
      return;
    }
    if (_flash > 0 && (_flash * 20).floor().isOdd) {
      return;
    }
    final squash =
        1 + math.sin(_wobble) * 0.035 + (_warningTimer > 0 ? 0.08 : 0);
    canvas.save();
    canvas.translate(size.x / 2, size.y);
    canvas.scale((dir >= 0 ? 1.0 : -1.0) * squash, 1 / squash);
    if (GuardianArt.ready) {
      GuardianArt.guardian(
        canvas,
        SongWorldTheme.forWorld(worldIndex),
        clock: _wobble,
        enraged: enraged,
        flash: (_flash / .35).clamp(0.0, 1.0) * .8,
        warning: _warningTimer > 0,
      );
    } else {
      _drawFallback(canvas);
    }
    _drawAttack(canvas);
    canvas.restore();
  }

  void _drawFallback(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -size.y * 0.42),
          width: size.x,
          height: size.y * 0.85,
        ),
        const Radius.circular(18),
      ),
      Paint()
        ..color = Color.lerp(
          enraged
              ? MacaronColors.rose
              : SongWorldTheme.forWorld(worldIndex).light,
          Colors.white,
          (_flash / 0.35).clamp(0.0, 1.0) * 0.8,
        )!,
    );
    canvas.drawCircle(
      Offset(-14, -size.y * 0.55),
      8,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(14, -size.y * 0.55),
      8,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(-14, -size.y * 0.55),
      4,
      Paint()..color = MacaronColors.cocoa,
    );
    canvas.drawCircle(
      Offset(14, -size.y * 0.55),
      4,
      Paint()..color = MacaronColors.cocoa,
    );
    canvas.drawCircle(
      Offset(0, -size.y * 0.78),
      10,
      Paint()..color = enraged ? const Color(0xFFFF5252) : MacaronColors.lemon,
    );
  }

  void _drawAttack(Canvas canvas) {
    if (isRushing) {
      final trailPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final y = -size.y * (0.35 + i * 0.16);
        canvas.drawLine(
          Offset(-(size.x * 0.4 + i * 7), y),
          Offset(-(size.x * 0.66 + i * 7), y),
          trailPaint,
        );
      }
    }
    if (_warningTimer > 0) {
      final center = Offset(0, -size.y - 25);
      final badge = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 48, height: 30),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        badge,
        Paint()..color = Colors.white.withValues(alpha: 0.95),
      );
      canvas.drawRRect(
        badge,
        Paint()
          ..color = MacaronColors.rose
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _drawPattern(canvas, center);
    }
    for (var i = 0; i < maxHp; i++) {
      canvas.drawCircle(
        Offset(-18 + i * 18.0, -size.y - 8),
        5,
        Paint()
          ..color = i < hp
              ? MacaronColors.rose
              : Colors.white.withValues(alpha: 0.35),
      );
    }
  }

  void _drawPattern(Canvas canvas, Offset center) {
    final cuePaint = Paint()
      ..color = MacaronColors.cocoa
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    switch (attackPattern) {
      case BossAttackPattern.slam:
        _drawSlamCue(canvas, center, cuePaint);
      case BossAttackPattern.rush:
        _drawRushCue(canvas, center, cuePaint);
      case BossAttackPattern.volley:
        _drawVolleyCue(canvas, center, cuePaint, 3);
      case BossAttackPattern.pounce:
        final arc = Path()
          ..moveTo(center.dx - 8, center.dy + 4)
          ..quadraticBezierTo(
            center.dx,
            center.dy - 10,
            center.dx + 8,
            center.dy + 4,
          );
        canvas.drawPath(arc, cuePaint);
        canvas.drawCircle(center + const Offset(0, 6), 2, cuePaint);
      case BossAttackPattern.trap:
        _drawTrapCue(canvas, center, cuePaint);
      case BossAttackPattern.doubleRush:
        _drawRushCue(canvas, center, cuePaint);
        canvas.drawLine(
          center + const Offset(-8, 10),
          center + const Offset(8, 10),
          cuePaint,
        );
      case BossAttackPattern.slamVolley:
        _drawSlamCue(canvas, center + const Offset(-9, 0), cuePaint);
        _drawVolleyCue(canvas, center + const Offset(9, 0), cuePaint, 3);
      case BossAttackPattern.trapVolley:
        _drawTrapCue(canvas, center + const Offset(-9, 0), cuePaint);
        _drawVolleyCue(canvas, center + const Offset(9, 0), cuePaint, 2);
      case BossAttackPattern.longVolley:
        _drawVolleyCue(canvas, center, cuePaint, 5);
    }
  }

  void _drawSlamCue(Canvas canvas, Offset center, Paint paint) {
    canvas.drawLine(
      center + const Offset(0, -7),
      center + const Offset(0, 3),
      paint,
    );
    canvas.drawCircle(center + const Offset(0, 8), 1.5, paint);
  }

  void _drawRushCue(Canvas canvas, Offset center, Paint paint) {
    final arrow = Path()
      ..moveTo(center.dx - 7, center.dy - 5)
      ..lineTo(center.dx + 7, center.dy)
      ..lineTo(center.dx - 7, center.dy + 5);
    canvas.drawPath(arrow, paint);
  }

  void _drawVolleyCue(Canvas canvas, Offset center, Paint paint, int count) {
    final spacing = count == 5 ? 5.0 : 6.0;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        center + Offset((i - (count - 1) / 2) * spacing, 0),
        2,
        paint,
      );
    }
  }

  void _drawTrapCue(Canvas canvas, Offset center, Paint paint) {
    final trap = Path()
      ..moveTo(center.dx, center.dy - 7)
      ..lineTo(center.dx + 7, center.dy + 5)
      ..lineTo(center.dx - 7, center.dy + 5)
      ..close();
    canvas.drawPath(trap, paint);
    canvas.drawLine(
      center + const Offset(-9, 8),
      center + const Offset(9, 8),
      paint,
    );
  }
}

/// 检查点旗
class CheckpointPad extends PositionComponent {
  CheckpointPad({required Vector2 position})
    : super(
        position: position,
        size: Vector2(36, 72),
        anchor: Anchor.bottomCenter,
        priority: 28,
      );

  bool activated = false;
  double _wave = 0;
  @visibleForTesting
  double get waveOffset => math.sin(_wave) * 3;

  void activate() {
    activated = true;
  }

  @override
  void update(double dt) {
    _wave += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.42, 0, 5, size.y),
      Paint()..color = MacaronColors.cocoa,
    );
    final tip = waveOffset;
    canvas.drawPath(
      Path()
        ..moveTo(size.x * 0.5, 8)
        ..lineTo(size.x * 0.95 + tip, 22)
        ..lineTo(size.x * 0.5, 36)
        ..close(),
      Paint()..color = activated ? MacaronColors.mint : MacaronColors.sky,
    );
  }
}

/// 终点旗杆
class GoalFlag extends PositionComponent {
  GoalFlag({required Vector2 position})
    : super(
        position: position,
        size: Vector2(40, 96),
        anchor: Anchor.bottomCenter,
        priority: 30,
      );

  double _wave = 0;

  @override
  void update(double dt) {
    _wave += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.42, 0, 6, size.y),
      Paint()..color = MacaronColors.cocoa,
    );
    final tip = math.sin(_wave) * 4;
    canvas.drawPath(
      Path()
        ..moveTo(size.x * 0.5, 6)
        ..lineTo(size.x * 0.98 + tip, 24)
        ..lineTo(size.x * 0.5, 42)
        ..close(),
      Paint()..color = MacaronColors.rose,
    );
    canvas.drawCircle(
      Offset(size.x * 0.48, size.y - 10),
      12,
      Paint()..color = MacaronColors.lemon,
    );
  }
}

/// 关卡里额外的可踩台。只接脚底，从下面跳可以穿过去。
enum StagePlatformKind { oneWay, crumble, mover, verticalMover, coastCart }

class StagePlatform extends PositionComponent {
  StagePlatform({
    required Vector2 position,
    required this.tiles,
    required this.kind,
    this.underlay,
    this.paintSurface,
    this.pedalTravel = 0,
    this.coastTravel = 0,
    this.oarTravel = 0,
  }) : origin = position.clone(),
       super(
         position: position,
         size: Vector2(tiles * GameConstants.tileSize, 16),
         anchor: Anchor.topLeft,
         priority: 8,
       );

  final int tiles;
  final StagePlatformKind kind;
  final Picture? underlay;
  final void Function(Canvas, Size)? paintSurface;
  final Vector2 origin;
  final double pedalTravel;
  final double coastTravel;
  final double oarTravel;
  bool _rolling = false;

  double _phase = 0;
  double _stand = 0;
  double _respawn = 0;
  bool _touched = false;
  bool solid = true;

  /// 这一帧台面自己挪了多少。站在上面的人要加上同一段位移。
  double carriedDx = 0;
  double carriedDy = 0;

  Rect get rect => Rect.fromLTWH(position.x, position.y, size.x, size.y);

  double get crumbleRatio => (_stand / 0.45).clamp(0.0, 1.0);

  void step(double dt, {bool lowering = false, bool nudge = false, double balance = 0}) {
    carriedDx = 0;
    carriedDy = 0;
    if (oarTravel > 0) {
      final before = position.x;
      position.x = (before + balance * 255 * dt).clamp(origin.x, origin.x + oarTravel);
      carriedDx = position.x - before;
      return;
    }
    if (kind == StagePlatformKind.crumble && solid && !_touched) {
      _stand = math.max(0, _stand - dt);
    }
    _touched = false;
    if ((kind == StagePlatformKind.mover ||
            kind == StagePlatformKind.coastCart) &&
        solid) {
      final before = position.x;
      if (kind == StagePlatformKind.coastCart) {
        _rolling = _rolling || nudge;
        if (_rolling) {
          position.x = math.min(origin.x + coastTravel, position.x + 174 * dt);
        }
      } else {
        _phase += dt;
        position.x =
            origin.x + math.sin(_phase * 1.3) * GameConstants.tileSize * 2;
      }
      carriedDx = position.x - before;
    } else if (kind == StagePlatformKind.verticalMover && solid) {
      final before = position.y;
      if (pedalTravel > 0) {
        final target = origin.y + (lowering ? pedalTravel : 0);
        final speed = 144 * dt;
        position.y += (target - position.y).clamp(-speed, speed);
      } else {
        _phase += dt;
        position.y =
            origin.y + math.sin(_phase * 1.3) * GameConstants.tileSize * 0.75;
      }
      carriedDy = position.y - before;
    } else if (kind == StagePlatformKind.crumble && !solid) {
      position.y += 220 * dt;
      _respawn -= dt;
      if (_respawn <= 0) {
        solid = true;
        position.setFrom(origin);
        _stand = 0;
      }
    }
  }

  void noteLanding(double dt) {
    if (kind != StagePlatformKind.crumble || !solid) {
      return;
    }
    _touched = true;
    _stand += dt;
    if (_stand >= 0.45) {
      solid = false;
      _respawn = 2.4;
    }
  }

  @override
  void render(Canvas canvas) {
    if (underlay case final artwork?) canvas.drawPicture(artwork);
    if (paintSurface case final paint?) {
      paint(canvas, size.toSize());
      return;
    }
    if (!solid) {
      final slab = RRect.fromRectAndRadius(
        Offset.zero & size.toSize(),
        const Radius.circular(7),
      );
      canvas.drawRRect(slab, Paint()..color = _flavor.$1.withValues(alpha: .4));
      return;
    }
    canvas.drawPicture(_surface ??= _recordSurface());
    if (kind == StagePlatformKind.crumble) {
      _drawCracks(canvas);
    } else if (kind != StagePlatformKind.oneWay) {
      _drawDirection(canvas);
    }
  }

  // 同一种机关在六个世界中保留同一种配色。只录制静态糖壳，裂纹与方向随物理状态绘制。
  Picture? _surface;
  (Color, Color) get _flavor => switch (kind) {
    StagePlatformKind.oneWay => (MacaronColors.sky, const Color(0xff43628b)),
    StagePlatformKind.mover => (MacaronColors.lilac, const Color(0xff774d99)),
    StagePlatformKind.verticalMover => (
      MacaronColors.mint,
      const Color(0xff206a70),
    ),
    StagePlatformKind.crumble || StagePlatformKind.coastCart => (
      MacaronColors.lemon,
      const Color(0xffae5630),
    ),
  };

  Picture _recordSurface() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final (shell, rim) = _flavor;
    final slab = Offset.zero & size.toSize();
    final body = RRect.fromRectAndRadius(slab, const Radius.circular(7));
    final paint = Paint();
    canvas.drawRRect(
      body.shift(const Offset(0, 2.4)),
      paint..color = const Color(0x6645273d),
    );
    canvas.drawRRect(body, paint..color = rim);
    final glaze = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.white, shell, rim, rim, shell, rim],
      stops: const [0, .21, .39, .66, .74, 1],
    ).createShader(slab);
    canvas.drawRRect(body.deflate(1), paint..shader = glaze);
    paint.shader = null;
    glaze.dispose();
    canvas.drawRect(
      Rect.fromLTWH(6, 1, size.x - 12, 1.6),
      paint..color = const Color(0xfffff8dd),
    );
    _decorateSurface(canvas, paint, rim);
    return recorder.endRecording();
  }

  void _decorateSurface(Canvas canvas, Paint paint, Color rim) {
    const butter = Color(0xffffe4a9);
    if (kind == StagePlatformKind.oneWay) {
      for (var x = 16.0; x <= size.x - 16; x += 16) {
        if (x % 48 == 0) {
          canvas.save();
          canvas.translate(x, 8);
          canvas.rotate(math.pi / 4);
          canvas.drawRect(
            const Rect.fromLTWH(-2.8, -2.8, 5.6, 5.6),
            paint..color = butter,
          );
          canvas.restore();
        } else {
          canvas.drawRRect(
            RRect.fromLTRBR(x - 5, 7.1, x + 5, 8.9, const Radius.circular(1)),
            paint..color = const Color(0xfffffaf1),
          );
        }
      }
    }
    for (final x in [6.5, size.x - 6.5]) {
      final center = Offset(x, 8);
      canvas.drawCircle(center, 4.6, paint..color = rim);
      canvas.drawCircle(center, 3.6, paint..color = const Color(0xffcc8456));
      canvas.drawCircle(center - const Offset(0, .6), 3, paint..color = butter);
      canvas.drawCircle(
        center - const Offset(1, 1.7),
        1.3,
        paint..color = Colors.white,
      );
    }
  }

  void _drawCracks(Canvas canvas) {
    final x = size.x / 2;
    final gap = 4 + 3 * crumbleRatio;
    final crack = Path()
      ..moveTo(x - gap, 1)
      ..lineTo(x + gap * .4, 7)
      ..lineTo(x - gap * .6, 9)
      ..lineTo(x + gap, size.y - 1);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.5 + crumbleRatio * 2;
    canvas.drawPath(crack, ink..color = MacaronColors.cocoa);
    canvas.drawPath(
      crack,
      ink
        ..color = const Color(0xffffdc82)
        ..strokeWidth = .8,
    );
  }

  void _drawDirection(Canvas canvas) {
    final forward = math.cos(_phase * 1.3) >= 0;
    final horizontal = kind != StagePlatformKind.verticalMover;
    final arrow = Path()
      ..moveTo(-3, -4.5)
      ..lineTo(2, 0)
      ..lineTo(-3, 4.5);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    if (!horizontal) canvas.rotate(math.pi / 2);
    if (!forward && kind != StagePlatformKind.coastCart) canvas.scale(-1, 1);
    canvas.drawPath(arrow, paint);
    canvas.restore();
  }

  @override
  void onRemove() {
    _surface?.dispose();
    _surface = null;
    super.onRemove();
  }
}
