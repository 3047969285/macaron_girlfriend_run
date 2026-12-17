import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 光迹沿实际飞行位置铺开。收翼后花瓣从心口散开，给独白留出空间。
class LoveAura {
  LoveAura(this.power);
  final LovePower power;
  bool reduceMotion = false;
  PlayerRole get _role => power.game.role;
  late final _tint = switch (_role) {
    PlayerRole.boyfriend => const Color(0xff75dfff),
    PlayerRole.girlfriend => const Color(0xffff7098),
    PlayerRole.lumei => const Color(0xffffb34d),
  };
  static const _pearl = Color(0xfffffaeb);
  static const _gold = Color(0xffffdd84);
  static const _ink = Color(0xcc361d40);
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final _trail = <Offset>[];
  double _sample = 0;
  TextPainter? _caption;
  late final _wash = Paint()
    ..shader = Gradient.linear(
      const Offset(-96, 0),
      const Offset(96, 0),
      const [
        Color(0x00361d40),
        Color(0xb8361d40),
        Color(0xb8361d40),
        Color(0x00361d40),
      ],
      const [0, .25, .75, 1],
    );
  String? _words;

  static final _heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-18, -3, -6, -13, 0, -5)
    ..cubicTo(6, -13, 18, -3, 0, 7);
  static final _paper = Path()
    ..moveTo(-9, -6)
    ..lineTo(11, -2)
    ..lineTo(-5, 7)
    ..lineTo(-3, 0)
    ..close();
  static final _petal = Path()
    ..moveTo(-9, 2)
    ..cubicTo(-2, -9, 7, -8, 6, -3)
    ..cubicTo(13, 1, 4, 7, -9, 2);
  static final _star = Path()
    ..moveTo(0, -10)
    ..lineTo(3, -3)
    ..lineTo(10, -2)
    ..lineTo(5, 3)
    ..lineTo(6, 9)
    ..lineTo(0, 6)
    ..lineTo(-6, 9)
    ..lineTo(-5, 3)
    ..lineTo(-10, -2)
    ..lineTo(-3, -3)
    ..close();
  static final _fold = Path()
    ..lineTo(125, -67)
    ..lineTo(84, -10)
    ..lineTo(58, -16)
    ..lineTo(43, 12)
    ..close();
  static final _crease = Path()
    ..moveTo(43, 12)
    ..lineTo(125, -67)
    ..lineTo(58, -16)
    ..close();
  static final _bloom = Path()
    ..moveTo(0, 0)
    ..cubicTo(14, -22, 101, -77, 93, -40)
    ..cubicTo(127, -34, 61, 10, 0, 0);

  late final _wing = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(105, -33),
      [_tint.withValues(alpha: .38), _pearl, _tint, _pearl],
      const [0, .55, .82, 1],
    );
  late final _light = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [_pearl, _tint.withValues(alpha: .5), _tint.withValues(alpha: 0)],
      const [0, .28, 1],
    );

  void dispose() {
    _caption?.dispose();
    _wash.shader?.dispose();
    _wing.shader?.dispose();
    _light.shader?.dispose();
  }

  void update(double dt) {
    if (power.stage != LoveStage.airborne || reduceMotion) {
      _trail.clear();
      _sample = 0;
      return;
    }
    _sample += dt;
    if (_sample < .023) return;
    _sample %= .023;
    if (_trail.length >= 19) _trail.removeAt(0);
    _trail.add(power.game.player.position.toOffset());
  }

  void paint(Canvas c, Offset at) {
    final stage = power.stage;
    final t = power.age;
    if (stage == LoveStage.running && power.hearts == 0) return;
    if (!reduceMotion && _trail.length > 1) _ribbons(c);
    c.save();
    c.translate(at.dx, at.dy);
    final h = _role == PlayerRole.lumei ? 104.0 : 133.0;
    switch (stage) {
      case LoveStage.running:
        for (var i = 0; i < power.hearts; i++) {
          _symbol(c, Offset(17.0 * (i - 1), -h), 0, .72, _heart, _tint);
        }
      case LoveStage.dance:
        if (!reduceMotion) _orbit(c, t, 58, 10);
        _say(c, '爱的力量', -h - 28);
      case LoveStage.airborne:
        _spread(c, reduceMotion ? .52 : t, h);
        _say(c, power.steeringFlight ? _role.moveName : '贴地展翼', -h - 30);
      case LoveStage.landing:
        if (!reduceMotion && t < .48) _orbit(c, t, 75 + t * 100, 8);
      case LoveStage.longing:
        final drift = reduceMotion ? 0.0 : math.min(1.0, t) * 12;
        _symbol(c, Offset(0, -h - 44 + drift), 0, .75, _heart, _pearl);
        if (!reduceMotion) _scatter(c, t, h);
        _say(c, '恋语花散', -h - 12 + drift);
    }
    c.restore();
  }

  void _scatter(Canvas c, double t, double h) {
    final fade = ((2.55 - t) / .7).clamp(0.0, 1.0);
    for (var i = 0; i < 14; i++) {
      final age = t - (i % 4) * .14;
      if (age <= 0 || fade == 0) continue;
      final direction = i.isEven ? -1 : 1;
      final x = direction * (43 + i * 7) * (1 - math.exp(-age * 3));
      final y = -h - 28 - 32 * math.sin(age * 2.7) + age * (26 + i * 1.6);
      _symbol(
        c,
        Offset(x, y),
        age * direction * 3 + i,
        fade * (.42 + .24 * math.cos(age * 4 + i)),
        _petal,
        i % 3 == 0 ? _tint : const Color(0xffff9caf),
      );
    }
  }

  void _say(Canvas canvas, String words, double y) {
    if (_words != words) {
      _words = words;
      _caption?.dispose();
      _caption = TextPainter(
        text: TextSpan(
          text: words,
          style: const TextStyle(
            color: _pearl,
            fontFamily: MacaronColors.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 2,
            shadows: [Shadow(color: _ink, blurRadius: 3, offset: Offset(0, 2))],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    final label = _caption!;
    canvas.drawRect(Rect.fromLTWH(-96, y - 19, 192, 38), _wash);
    label.paint(canvas, Offset(-label.width / 2, y - label.height / 2));
  }

  void _spread(Canvas c, double t, double h) {
    final unfold = (.22 + math.min(.78, t * 5)) * math.min(1, (1.9 - t) * 4);
    final flutter = math.sin(t * 11);
    c.save();
    c.translate(0, -h * .57);
    c.scale(unfold);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(flutter * .14);
      switch (_role) {
        case PlayerRole.boyfriend:
          c.drawPath(_fold, _wing);
          c.drawPath(_crease, _fill..color = const Color(0xcc4285be));
          c.drawPath(
            _fold,
            _stroke
              ..color = _pearl
              ..strokeWidth = 1.6,
          );
          c.drawLine(const Offset(43, 12), const Offset(125, -67), _stroke);
        case PlayerRole.girlfriend:
          for (var k = -1; k < 2; k++) {
            c.save();
            c.rotate(k * .46);
            c.drawPath(_bloom, _wing);
            c.drawPath(
              _bloom,
              _stroke
                ..color = _pearl
                ..strokeWidth = 1.3,
            );
            c.restore();
          }
        case PlayerRole.lumei:
          for (var k = 0; k < 4; k++) {
            final at = Offset(31 + k * 18.0, -6 - k * k * 4.0 + flutter * 6);
            _symbol(
              c,
              at,
              flutter * .3,
              1.85 - .22 * k,
              _star,
              k.isEven ? _gold : _tint,
            );
          }
      }
      c.restore();
    }
    c.restore();
    if (!reduceMotion) _orbit(c, t, 103, 13);
  }

  void _ribbons(Canvas c) {
    for (var strand = -1; strand <= 1; strand++) {
      final color = strand == 0
          ? _pearl
          : strand == -1
          ? _tint
          : _gold;
      Offset? last;
      for (var i = 0; i < _trail.length; i++) {
        final f = (i + 1) / _trail.length;
        final y = strand * math.sin(i * .48 + power.age * 10) * 16;
        final here = _trail[i].translate(0, y - 29);
        if (last != null) {
          _stroke
            ..strokeWidth = 9 * f
            ..color = color.withValues(alpha: f * .26);
          c.drawLine(last, here, _stroke);
          _stroke
            ..strokeWidth = 3 * f
            ..color = color.withValues(alpha: f * .95);
          c.drawLine(last, here, _stroke);
        }
        last = here;
      }
    }
  }

  void _orbit(Canvas c, double t, double r, int n) {
    final item = switch (_role) {
      PlayerRole.boyfriend => _paper,
      PlayerRole.girlfriend => _petal,
      PlayerRole.lumei => _star,
    };
    for (var i = 0; i < n; i++) {
      final angle = t * 3.4 + i * math.pi * 2 / n;
      final wave = math.cos(angle * 3 + t * 6);
      final at = Offset(
        math.sin(angle) * (r + 11 * wave),
        -63 + math.cos(angle) * 60,
      );
      _symbol(
        c,
        at,
        angle,
        .58 + .26 * wave,
        i % 4 == 0 ? _heart : item,
        i.isEven ? _tint : _gold,
      );
    }
  }

  void _symbol(
    Canvas c,
    Offset at,
    double angle,
    double size,
    Path icon,
    Color tint,
  ) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.scale(size);
    c.save();
    c.scale(18);
    c.drawCircle(Offset.zero, 1, _light);
    c.restore();
    c.drawPath(icon, _fill..color = tint);
    c.drawPath(
      icon,
      _stroke
        ..color = _pearl
        ..strokeWidth = 1.6,
    );
    c.restore();
  }
}
