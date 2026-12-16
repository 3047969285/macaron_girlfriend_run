import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/effects/star_effects.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 单颗特效粒子
class _FxParticle {
  _FxParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.life,
  }) : gravity = 520;

  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double life;
  double gravity;
}

/// 马卡龙风格粒子特效层
class FxLayer extends PositionComponent {
  FxLayer() : super(priority: 200);

  Offset Function()? playerCenter;
  final stars = StarEffects();

  final List<_FxParticle> _particles = [];
  final List<_FxParticle> _particlePool = [];
  int _particleAllocations = 0;
  static const int _maxAuxiliaryPerType = 32;
  final List<_FxRing> _rings = [];
  final List<_FxLabel> _labels = [];
  final List<_FxBeam> _beams = [];
  final List<_FxRing> _ringPool = [];
  final List<_FxLabel> _labelPool = [];
  final List<_FxBeam> _beamPool = [];
  int _auxiliaryAllocations = 0;
  final math.Random _rng = math.Random();
  // 每帧复用画笔，避免大量 Paint 分配触发 GC 抖动。
  final Paint _beamGlowPaint = Paint()
    ..strokeWidth = 9
    ..strokeCap = StrokeCap.round;
  final Paint _beamCorePaint = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;
  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;
  final Paint _particlePaint = Paint();

  @visibleForTesting
  int get particleCount => _particles.length;
  @visibleForTesting
  int get particleAllocations => _particleAllocations;
  @visibleForTesting
  int get auxiliaryEffectCount =>
      _rings.length + _labels.length + _beams.length;
  @visibleForTesting
  int get auxiliaryAllocations => _auxiliaryAllocations;

  void _addBounded<T extends Object>(List<T> items, T item) {
    if (items.length >= _maxAuxiliaryPerType) _recycle(items.removeAt(0));
    items.add(item);
  }

  void _recycle(Object item) {
    if (item is _FxLabel) item.dispose();
    if (item is _FxRing && _ringPool.length < _maxAuxiliaryPerType) {
      _ringPool.add(item);
    } else if (item is _FxLabel && _labelPool.length < _maxAuxiliaryPerType) {
      _labelPool.add(item);
    } else if (item is _FxBeam && _beamPool.length < _maxAuxiliaryPerType) {
      _beamPool.add(item);
    }
  }

  _FxRing _makeRing({
    required Vector2 center,
    required double life,
    required double maxRadius,
  }) {
    if (_ringPool.isEmpty) _auxiliaryAllocations++;
    final ring = _ringPool.isEmpty
        ? _FxRing(center: Vector2.zero(), life: life, maxRadius: maxRadius)
        : _ringPool.removeLast();
    ring.center.setFrom(center);
    ring.life = life;
    ring.maxRadius = maxRadius;
    ring.radius = 8;
    return ring;
  }

  _FxLabel _makeLabel({
    required String text,
    required Vector2 position,
    required double life,
    required Color color,
    double size = 28,
  }) {
    if (_labelPool.isEmpty) _auxiliaryAllocations++;
    final label = _labelPool.isEmpty
        ? _FxLabel(
            text: text,
            position: Vector2.zero(),
            life: life,
            color: color,
          )
        : _labelPool.removeLast();
    label.text = text;
    label.position.setFrom(position);
    label.life = life;
    label.color = color;
    label.size = size;
    return label;
  }

  _FxBeam _makeBeam({
    required Vector2 from,
    required Vector2 to,
    required double life,
  }) {
    if (_beamPool.isEmpty) _auxiliaryAllocations++;
    final beam = _beamPool.isEmpty
        ? _FxBeam(from: Vector2.zero(), to: Vector2.zero(), life: life)
        : _beamPool.removeLast();
    beam.from.setFrom(from);
    beam.to.setFrom(to);
    beam.life = life;
    return beam;
  }

  /// 起跳尘土
  void jumpDust(Vector2 at, {Color? tint}) {
    _spawn(
      at + Vector2(0, 4),
      count: 10,
      speed: 140,
      spread: math.pi,
      baseDir: -math.pi / 2,
      colors: [
        tint ?? MacaronColors.blush,
        MacaronColors.cream,
        Colors.white.withValues(alpha: 0.8),
      ],
      sizeMin: 3,
      sizeMax: 7,
      life: 0.45,
      gravity: 680,
    );
  }

  /// 吃金币闪光
  void coinSparkle(Vector2 at) {
    _spawn(
      at,
      count: 14,
      speed: 200,
      spread: math.pi * 2,
      colors: [MacaronColors.lemon, MacaronColors.blush, Colors.white],
      sizeMin: 2,
      sizeMax: 6,
      life: 0.55,
    );
  }

  /// 踩怪击杀：粒子 + 冲击波 + KO 字
  void stompKill(Vector2 at) {
    _spawn(
      at,
      count: 28,
      speed: 320,
      spread: math.pi * 1.6,
      baseDir: -math.pi / 2,
      colors: [
        MacaronColors.mint,
        MacaronColors.rose,
        MacaronColors.lemon,
        Colors.white,
      ],
      sizeMin: 4,
      sizeMax: 12,
      life: 0.75,
      gravity: 620,
    );
    _addBounded(
      _rings,
      _makeRing(center: at.clone(), life: 0.38, maxRadius: 56),
    );
    _addBounded(
      _labels,
      _makeLabel(
        text: 'KO!',
        position: at + Vector2(-18, -36),
        life: 0.85,
        color: MacaronColors.rose,
      ),
    );
    _addBounded(
      _labels,
      _makeLabel(
        text: '★',
        position: at + Vector2(12, -48),
        life: 0.7,
        color: MacaronColors.lemon,
        size: 22,
      ),
    );
  }

  /// 踩怪星星
  void stompBurst(Vector2 at) {
    stompKill(at);
  }

  /// 顶砖碎屑
  void blockBump(Vector2 at) {
    _spawn(
      at + Vector2(0, -8),
      count: 8,
      speed: 120,
      spread: math.pi * 0.8,
      baseDir: -math.pi / 2,
      colors: [MacaronColors.lemon, const Color(0xFFBCAAA4)],
      sizeMin: 4,
      sizeMax: 9,
      life: 0.5,
      gravity: 900,
    );
  }

  /// 道具吸收
  void powerUp(Vector2 at) {
    _spawn(
      at,
      count: 22,
      speed: 180,
      spread: math.pi * 2,
      colors: [MacaronColors.lilac, MacaronColors.rose, Colors.white],
      sizeMin: 3,
      sizeMax: 10,
      life: 0.75,
    );
  }

  /// 棉花糖冲刺：一圈糖霜闪光和轻巧拖尾
  void skillDash(Vector2 at, {required bool facingRight}) {
    _spawn(
      at + Vector2(facingRight ? -16 : 16, -12),
      count: 18,
      speed: 190,
      spread: math.pi * 0.9,
      baseDir: facingRight ? math.pi : 0,
      colors: [
        MacaronColors.blush,
        MacaronColors.lemon,
        MacaronColors.lilac,
        Colors.white,
      ],
      sizeMin: 3,
      sizeMax: 8,
      life: 0.5,
      gravity: 80,
    );
    _addBounded(
      _rings,
      _makeRing(center: at.clone(), life: 0.32, maxRadius: 42),
    );
    _addBounded(
      _labels,
      _makeLabel(
        text: '咻～',
        position: at + Vector2(-18, -42),
        life: 0.55,
        color: MacaronColors.rose,
        size: 20,
      ),
    );
  }

  /// 怪物蓄力预警：用短小的糖果粒子提示玩家
  void enemySkill(Vector2 at, EnemyKind kind) {
    final tint = switch (kind) {
      EnemyKind.walker => MacaronColors.rose,
      EnemyKind.hopper => MacaronColors.lemon,
      EnemyKind.bruiser => MacaronColors.lilac,
      EnemyKind.trapper => MacaronColors.mint,
      EnemyKind.swooper => MacaronColors.sky,
      EnemyKind.shell => MacaronColors.blush,
      EnemyKind.roller => MacaronColors.lemon,
      EnemyKind.popper => MacaronColors.rose,
    };
    _spawn(
      at + Vector2(0, -24),
      count: 7,
      speed: 95,
      spread: math.pi * 1.4,
      baseDir: -math.pi / 2,
      colors: [tint, MacaronColors.cream, Colors.white],
      sizeMin: 3,
      sizeMax: 6,
      life: 0.38,
      gravity: 140,
    );
    final label = switch (kind) {
      EnemyKind.walker => '啵!',
      EnemyKind.hopper => '跳!',
      EnemyKind.bruiser => '冲!',
      EnemyKind.trapper => '黏!',
      EnemyKind.swooper => '俯冲!',
      EnemyKind.shell => '壳!',
      EnemyKind.roller => '滚!',
      EnemyKind.popper => '爆!',
    };
    _addBounded(
      _labels,
      _makeLabel(
        text: label,
        position: at + Vector2(-12, -48),
        life: 0.48,
        color: tint,
        size: 16,
      ),
    );
  }

  /// 玩家踩中糖浆陷阱时的减速提示
  void enemyTrapHit(Vector2 at) {
    _spawn(
      at + Vector2(0, -12),
      count: 9,
      speed: 82,
      spread: math.pi * 1.5,
      baseDir: -math.pi / 2,
      colors: [MacaronColors.mint, MacaronColors.cream, Colors.white],
      sizeMin: 3,
      sizeMax: 6,
      life: 0.5,
      gravity: 120,
    );
    _addBounded(
      _labels,
      _makeLabel(
        text: '黏住!',
        position: at + Vector2(-24, -48),
        life: 0.72,
        color: MacaronColors.mint,
        size: 17,
      ),
    );
  }

  /// 原创冒险短句：作为角色提示字幕，不使用其他作品的角色台词。
  void heroCallout(String text, Vector2 at) {
    _addBounded(
      _labels,
      _makeLabel(
        text: text,
        position: at + Vector2(-48, -18),
        life: 1.25,
        color: MacaronColors.rose,
        size: 16,
      ),
    );
  }

  /// 超人模式的眼睛射线：从眼睛到目标的两道红光。
  void eyeBeam(Vector2 from, Vector2 to) {
    _addBounded(
      _beams,
      _makeBeam(from: from.clone(), to: to.clone(), life: 0.18),
    );
    _spawn(
      to,
      count: 8,
      speed: 160,
      spread: math.pi * 2,
      colors: [const Color(0xFFFF5A5A), MacaronColors.lemon, Colors.white],
      sizeMin: 2,
      sizeMax: 5,
      life: 0.3,
      gravity: 120,
    );
  }

  /// 糖豆撞上玩家或地形时变成一小团糖霜
  void enemyCandyPop(Vector2 at) {
    _spawn(
      at,
      count: 7,
      speed: 105,
      spread: math.pi * 2,
      colors: [MacaronColors.rose, MacaronColors.blush, Colors.white],
      sizeMin: 2,
      sizeMax: 5,
      life: 0.3,
      gravity: 220,
    );
  }

  /// 弹簧弹起
  void springPop(Vector2 at) {
    _spawn(
      at,
      count: 12,
      speed: 220,
      spread: math.pi,
      baseDir: -math.pi / 2,
      colors: [MacaronColors.mint, Colors.white],
      sizeMin: 4,
      sizeMax: 8,
      life: 0.5,
    );
  }

  /// 外观跑步拖尾
  void softTrail(Vector2 at, Color color) {
    _spawn(
      at,
      count: 4,
      speed: 40,
      spread: math.pi * 0.6,
      baseDir: math.pi,
      colors: [
        color.withValues(alpha: 0.85),
        Colors.white.withValues(alpha: 0.7),
      ],
      sizeMin: 3,
      sizeMax: 7,
      life: 0.35,
      gravity: 80,
    );
  }

  /// 通关彩带
  void winConfetti(Vector2 at) {
    _spawn(
      at,
      count: 36,
      speed: 320,
      spread: math.pi * 2,
      colors: [
        MacaronColors.rose,
        MacaronColors.lemon,
        MacaronColors.lilac,
        MacaronColors.mint,
        MacaronColors.blush,
      ],
      sizeMin: 4,
      sizeMax: 11,
      life: 1.2,
      gravity: 420,
    );
  }

  void _spawn(
    Vector2 origin, {
    required int count,
    required double speed,
    required double spread,
    required List<Color> colors,
    required double sizeMin,
    required double sizeMax,
    required double life,
    double baseDir = 0,
    double gravity = 520,
  }) {
    final room = GameConstants.maxFxParticles - _particles.length;
    if (room <= 0) {
      return;
    }
    final n = count.clamp(0, room);
    for (var i = 0; i < n; i++) {
      final ang = baseDir + (_rng.nextDouble() - 0.5) * spread;
      final spd = speed * (0.45 + _rng.nextDouble() * 0.75);
      final p = _particlePool.isEmpty
          ? _newParticle()
          : _particlePool.removeLast();
      p.position.setFrom(origin);
      p.velocity.setValues(math.cos(ang) * spd, math.sin(ang) * spd);
      p.color = colors[_rng.nextInt(colors.length)];
      p.size = sizeMin + _rng.nextDouble() * (sizeMax - sizeMin);
      p.life = life * (0.7 + _rng.nextDouble() * 0.5);
      p.gravity = gravity;
      _particles.add(p);
    }
  }

  _FxParticle _newParticle() {
    _particleAllocations++;
    return _FxParticle(
      position: Vector2.zero(),
      velocity: Vector2.zero(),
      color: Colors.white,
      size: 0,
      life: 0,
    );
  }

  @override
  void update(double dt) {
    if (stars.count > 0) stars.update(dt, playerCenter?.call());
    for (final p in _particles) {
      p.life -= dt;
      p.velocity.y += p.gravity * dt;
      p.position.x += p.velocity.x * dt;
      p.position.y += p.velocity.y * dt;
    }
    _particles.removeWhere((p) {
      if (p.life > 0) return false;
      _particlePool.add(p);
      return true;
    });
    for (final r in _rings) {
      r.life -= dt;
      r.radius += dt * r.maxRadius * 2.8;
    }
    _rings.removeWhere((r) {
      if (r.life > 0) return false;
      _recycle(r);
      return true;
    });
    for (final l in _labels) {
      l.life -= dt;
      l.position.y -= dt * 72;
    }
    _labels.removeWhere((l) {
      if (l.life > 0) return false;
      _recycle(l);
      return true;
    });
    for (final b in _beams) {
      b.life -= dt;
    }
    _beams.removeWhere((b) {
      if (b.life > 0) return false;
      _recycle(b);
      return true;
    });
  }

  @override
  void render(Canvas canvas) {
    stars.render(canvas);
    for (final b in _beams) {
      final alpha = (b.life / 0.18).clamp(0.0, 1.0);
      final a = Offset(b.from.x, b.from.y);
      final c = Offset(b.to.x, b.to.y);
      canvas.drawLine(
        a,
        c,
        _beamGlowPaint
          ..color = const Color(0xFFFF4040).withValues(alpha: alpha * 0.55),
      );
      canvas.drawLine(
        a,
        c,
        _beamCorePaint..color = Colors.white.withValues(alpha: alpha),
      );
    }
    for (final r in _rings) {
      final alpha = (r.life * 2.8).clamp(0.0, 1.0);
      _ringPaint.color = MacaronColors.rose.withValues(alpha: alpha * 0.55);
      canvas.drawCircle(Offset(r.center.x, r.center.y), r.radius, _ringPaint);
    }
    for (final p in _particles) {
      final alpha = (p.life * 2.5).clamp(0.0, 1.0);
      _particlePaint.color = p.color.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(p.position.x, p.position.y),
        p.size,
        _particlePaint,
      );
    }
    for (final l in _labels) {
      final alpha = (l.life * 1.8).clamp(0.0, 1.0);
      l.paint(canvas, alpha);
    }
  }

  @override
  void onRemove() {
    for (final label in _labels) {
      label.dispose();
    }
    super.onRemove();
  }
}

class _FxBeam {
  _FxBeam({required this.from, required this.to, required this.life});

  final Vector2 from;
  final Vector2 to;
  double life;
}

class _FxRing {
  _FxRing({required this.center, required this.life, required this.maxRadius})
    : radius = 8;

  final Vector2 center;
  double life;
  double maxRadius;
  double radius;
}

class _FxLabel {
  _FxLabel({
    required this.text,
    required this.position,
    required this.life,
    required this.color,
  }) : size = 28;

  String text;
  Vector2 position;
  double life;
  Color color;
  double size;
  TextPainter? _painter;
  void dispose() {
    _painter?.dispose();
    _painter = null;
  }

  void paint(Canvas canvas, double alpha) {
    final painter = _painter ??= (TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: MacaronColors.fontFamily,
          fontFamilyFallback: MacaronColors.fontFallback,
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: color,
          shadows: const [Shadow(color: Color(0xccffffff), blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout());
    final at = Offset(position.x, position.y);
    if (alpha < 1) {
      // 只在淡出时合成文本所占的局部区域，避免每帧重新排版。
      canvas.saveLayer(
        (at & painter.size).inflate(10),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
    painter.paint(canvas, at);
    if (alpha < 1) canvas.restore();
  }
}

/// 每个世界的氛围粒子：花瓣飘落、气泡上升、萤火虫游走，或默认的漂浮光点。
enum AmbientKind { sparkle, petal, bubble, firefly }

/// 远景漂浮粒子（不参与碰撞）。位置按地面线往上排，高地图的天空层里也有。
class AmbientSparkles extends PositionComponent {
  AmbientSparkles({
    required this.mapWidth,
    required this.tint,
    this.groundY = 640,
    this.kind = AmbientKind.sparkle,
  }) : super(priority: -5);

  final double mapWidth;
  final Color tint;
  final double groundY;
  final AmbientKind kind;
  final List<_Spark> _dots = [];
  final math.Random _rng = math.Random();
  // 氛围粒子每帧重设颜色即可，画笔与模糊滤镜只创建一次。
  final Paint _fillPaint = Paint();
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;
  final Paint _glowPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  double _acc = 0;
  double _viewLeft = 0;
  double _viewRight = 0;
  bool _hasViewport = false;

  /// 在镜头外留缓冲区，让粒子随长地图前进而循环，不在画面中央突然出现。
  void syncViewport(double center, double width) {
    if (width <= 0 || mapWidth <= 0) return;
    final left = (center - width / 2 - 180).clamp(0.0, mapWidth);
    final right = (center + width / 2 + 180).clamp(0.0, mapWidth);
    final jumped = !_hasViewport || left > _viewRight || right < _viewLeft;
    _viewLeft = left;
    _viewRight = right;
    _hasViewport = true;
    for (final d in _dots) {
      if (jumped) {
        d.x = left + _rng.nextDouble() * (right - left);
      } else if (d.x < left) {
        d.x = math.max(left, right - _rng.nextDouble() * 160);
      } else if (d.x > right) {
        d.x = math.min(right, left + _rng.nextDouble() * 160);
      }
    }
  }

  double _randomX() => _hasViewport
      ? _viewLeft + _rng.nextDouble() * (_viewRight - _viewLeft)
      : _rng.nextDouble() * mapWidth;

  @visibleForTesting
  List<double> get debugParticleX => [for (final d in _dots) d.x];

  /// 粒子的高度范围：地面线上方约 480 到 70 像素。
  double get _top => math.max(30, groundY - 480);
  double get _bottom => groundY - 70;

  @override
  Future<void> onLoad() async {
    final count = kind == AmbientKind.sparkle ? 28 : 34;
    for (var i = 0; i < count; i++) {
      _dots.add(_makeSpark());
    }
  }

  _Spark _makeSpark() {
    return _Spark(
      x: _randomX(),
      y: _top + _rng.nextDouble() * (_bottom - _top),
      phase: _rng.nextDouble() * math.pi * 2,
      size: 2 + _rng.nextDouble() * 3,
    );
  }

  @override
  void update(double dt) {
    _acc += dt;
    for (final d in _dots) {
      d.phase += dt * (1.2 + d.size * 0.15);
      switch (kind) {
        case AmbientKind.sparkle:
          d.y += math.sin(d.phase) * dt * 8;
        case AmbientKind.petal:
          // 斜着飘落，左右轻摆；落到地面线以下就回到上方。
          d.y += dt * (16 + d.size * 3);
          d.x += math.sin(d.phase) * dt * 22 + dt * 6;
          if (d.y > _bottom) {
            d.y = _top - 10;
            d.x = _randomX();
          }
        case AmbientKind.bubble:
          d.y -= dt * (12 + d.size * 4);
          d.x += math.sin(d.phase) * dt * 10;
          if (d.y < _top - 10) {
            d.y = _bottom;
            d.x = _randomX();
          }
        case AmbientKind.firefly:
          d.x += math.cos(d.phase * 0.7) * dt * 14;
          d.y += math.sin(d.phase) * dt * 12;
      }
    }
    if (kind == AmbientKind.sparkle && _acc > 2.5) {
      _acc = 0;
      final s = _dots[_rng.nextInt(_dots.length)];
      s.x = _randomX();
      s.y = _top + _rng.nextDouble() * (_bottom - _top);
    }
  }

  @override
  void render(Canvas canvas) {
    final view = CameraComponent.currentCamera?.visibleWorldRect.inflate(20);
    for (final d in _dots) {
      if (view != null &&
          (d.y < view.top ||
              d.y > view.bottom ||
              d.x < view.left ||
              d.x > view.right)) {
        continue;
      }
      final blink = 0.5 + 0.5 * math.sin(d.phase);
      final edgeFade = (math.min(d.y - _top, _bottom - d.y) / 45).clamp(
        0.0,
        1.0,
      );
      switch (kind) {
        case AmbientKind.sparkle:
          _fillPaint.color = tint.withValues(
            alpha: (0.25 + 0.35 * blink) * edgeFade,
          );
          canvas.drawCircle(Offset(d.x, d.y), d.size, _fillPaint);
        case AmbientKind.petal:
          canvas.save();
          canvas.translate(d.x, d.y);
          canvas.rotate(d.phase);
          _fillPaint.color = tint.withValues(alpha: 0.55 * edgeFade);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: d.size * 3.4,
              height: d.size * 1.7,
            ),
            _fillPaint,
          );
          canvas.restore();
        case AmbientKind.bubble:
          _strokePaint.color = Colors.white.withValues(alpha: 0.55 * edgeFade);
          canvas.drawCircle(Offset(d.x, d.y), d.size * 1.6, _strokePaint);
          _fillPaint.color = Colors.white.withValues(alpha: 0.7 * edgeFade);
          canvas.drawCircle(
            Offset(d.x - d.size * 0.5, d.y - d.size * 0.5),
            d.size * 0.35,
            _fillPaint,
          );
        case AmbientKind.firefly:
          final a = (0.2 + 0.7 * blink * blink) * edgeFade;
          _glowPaint.color = const Color(
            0xFFFFE08A,
          ).withValues(alpha: a * 0.28);
          canvas.drawCircle(Offset(d.x, d.y), d.size * 3.2, _glowPaint);
          _fillPaint.color = const Color(0xFFFFF3B0).withValues(alpha: a);
          canvas.drawCircle(Offset(d.x, d.y), d.size * 0.8, _fillPaint);
      }
    }
  }
}

class _Spark {
  _Spark({
    required this.x,
    required this.y,
    required this.phase,
    required this.size,
  });

  double x;
  double y;
  double phase;
  double size;
}
