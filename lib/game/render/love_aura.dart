import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/love_crescendo.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 光迹沿实际飞行位置铺开。收翼时两束烟火在镜头中合成心形。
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
  static final _foil = Path()
    ..lineTo(38, -25)
    ..lineTo(157, -62)
    ..lineTo(86, -6)
    ..lineTo(78, -11)
    ..lineTo(48, 11)
    ..close();
  static final _crease = Path()
    ..moveTo(19, 0)
    ..lineTo(157, -62)
    ..lineTo(78, -11)
    ..lineTo(48, 11)
    ..close();
  static final _fold = Path()
    ..moveTo(48, 11)
    ..lineTo(157, -62)
    ..lineTo(63, -9)
    ..lineTo(19, 0);
  static final _blossom = Path()
    ..cubicTo(18, -34, 70, -82, 120, -74)
    ..cubicTo(137, -70, 143, -61, 132, -52)
    ..cubicTo(154, -52, 147, -27, 119, -17)
    ..cubicTo(90, -4, 72, 13, 0, 0);
  static final _veins = Path()
    ..moveTo(13, -3)
    ..quadraticBezierTo(68, -9, 132, -52)
    ..moveTo(44, -10)
    ..quadraticBezierTo(68, -45, 105, -58)
    ..moveTo(70, -22)
    ..quadraticBezierTo(97, -17, 124, -33);
  static final _plume = Path()
    ..cubicTo(36, -56, 84, -16, 152, -63)
    ..quadraticBezierTo(144, -27, 96, -14)
    ..quadraticBezierTo(112, -16, 128, -24)
    ..cubicTo(111, 3, 39, 22, 0, 0);
  static final _filament = Path()
    ..moveTo(11, -2)
    ..cubicTo(47, -16, 97, -9, 144, -52)
    ..moveTo(54, -13)
    ..lineTo(68, -25)
    ..moveTo(72, -18)
    ..lineTo(98, -11);
  static final _curl = Path()
    ..moveTo(24, -4)
    ..cubicTo(63, -3, 109, 47, 151, 19)
    ..cubicTo(176, 1, 151, -15, 142, 1)
    ..quadraticBezierTo(137, 10, 150, 9);
  late final _shade = switch (_role) {
    PlayerRole.boyfriend => const Color(0xff2c579d),
    PlayerRole.girlfriend => const Color(0xffab225f),
    PlayerRole.lumei => const Color(0xffed5579),
  };
  late final _crescendo = LoveCrescendo(_role);
  late final _wing = Paint()
    ..shader = Gradient.linear(
      const Offset(12, 4),
      const Offset(146, -40),
      [_shade, _tint, _pearl, _tint, _pearl],
      const [0, .26, .63, .89, 1],
    );
  late final _light = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [_pearl, _tint.withValues(alpha: .5), _tint.withValues(alpha: 0)],
      const [0, .28, 1],
    );

  void dispose() {
    _crescendo.dispose();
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
    if (stage == LoveStage.longing) {
      final camera =
          CameraComponent.currentCamera ??
          (power.game.levelReady ? power.game.camera : null);
      final view = camera?.visibleWorldRect;
      if (view != null && view.isFinite && !view.isEmpty) {
        // 心形已闭合、花瓣尚未飞散，轻柔模式下镜头移动也不改变形状。
        _crescendo.paintFinale(c, view, reduceMotion ? 1.12 : t);
        return;
      }
    }
    c.save();
    c.translate(at.dx, at.dy);
    final h = _role == PlayerRole.lumei ? 104.0 : 133.0;
    switch (stage) {
      case LoveStage.running:
        for (var i = 0; i < power.hearts; i++) {
          _symbol(c, Offset(17.0 * (i - 1), -h), 0, .72, _heart, _tint);
        }
      case LoveStage.dance:
        _crescendo.dance(c, reduceMotion ? .52 : t / _role.danceLength);
        if (!reduceMotion) _orbit(c, t, 79, 10);
        _say(c, '爱的力量', -h - 28);
      case LoveStage.airborne:
        _spread(c, reduceMotion ? .52 : t, h);
        _say(c, power.steeringFlight ? _role.moveName : '贴地展翼', -h - 30);
      case LoveStage.landing:
        if (!reduceMotion && t < .48) _orbit(c, t, 75 + t * 100, 8);
      case LoveStage.longing:
        _symbol(c, Offset(0, -h - 44), 0, .75, _heart, _pearl);
        _say(c, '恋语花散', -h - 12);
    }
    c.restore();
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
    final opening = (t * 4.2).clamp(0.0, 1.0);
    final unfold =
        (1 - .76 * (1 - opening) * (1 - opening)) *
        (1 - .65 * ((t - 1.56) / .24).clamp(0.0, 1.0));
    final flutter = math.sin(t * 9);
    c.save();
    c.translate(0, -h * .56);
    c.scale(unfold, .55 + unfold * .45);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(-.04 + flutter * .12);
      c.save();
      c.translate(70, -22);
      c.scale(117, 81);
      c.drawCircle(Offset.zero, 1, _light);
      c.restore();
      switch (_role) {
        case PlayerRole.boyfriend:
          _glider(c, flutter);
        case PlayerRole.girlfriend:
          _butterfly(c, flutter);
        case PlayerRole.lumei:
          _angel(c, flutter);
      }
      if (!reduceMotion) _wingDust(c, t, side);
      c.restore();
    }
    c.restore();
    if (!reduceMotion) _orbit(c, t, 117, 13);
  }

  /// 蓝色折翼以三道金色折痕分层，尖端有飞离羽翼的菱光。
  void _glider(Canvas c, double flutter) {
    for (var i = 2; i >= 0; i--) {
      c.save();
      c.rotate(-.24 + i * (.3 + .035 * flutter));
      c.scale(1.14 - i * .19, 1.05 - i * .08);
      _edge(c, _foil);
      c.drawPath(_crease, _fill..color = const Color(0x8a277bc4));
      _stroke.color = _gold;
      c.drawPath(_fold, _stroke..strokeWidth = 1.65);
      _crescendo.ink.spark(c, const Offset(148, -58), 10, 1, 0);
      c.restore();
    }
  }

  /// 外圈蝴蝶花瓣、内圈花蕊。花尖有缺口，转动时能看清前后两片。
  void _butterfly(Canvas c, double flutter) {
    for (var i = 2; i >= 0; i--) {
      c.save();
      c.rotate(-.29 + i * (.475 + .038 * flutter));
      c.scale(1.05 - i * .12, 1.1 - i * .14);
      _edge(c, _blossom);
      _stroke.color = const Color(0xcaff5388);
      c.drawPath(_veins, _stroke..strokeWidth = 1.75);
      _crescendo.ink.spark(c, const Offset(105, -58), 9, 1, 0);
      _crescendo.ink.spark(c, const Offset(124, -33), 6, 1, 0);
      c.restore();
    }
    for (var i = 0; i < 5; i++) {
      final angle = i * .42 - .94;
      final petal = Offset.fromDirection(angle, 52 + 6 * math.cos(2 * i));
      _symbol(c, petal, angle, 1.1, _petal, _gold);
    }
  }

  /// 糖星的羽翼有两层，短羽上镶星，翼尖的卷丝在拍翅时跟着抬起。
  void _angel(Canvas c, double flutter) {
    for (var i = 4; i >= 0; i--) {
      c.save();
      c.rotate(-.38 + i * (.25 + .028 * flutter));
      c.scale(1.04 - i * .105, 1.18 - i * .13);
      _edge(c, _plume);
      _stroke.color = const Color(0xcbff806a);
      c.drawPath(_filament, _stroke..strokeWidth = 1.45);
      c.restore();
    }
    for (var i = 0; i < 3; i++) {
      c.save();
      c.rotate(-.22 + i * .36);
      c.scale(.54 - i * .08, .65);
      _edge(c, _plume);
      c.restore();
    }
    c.drawPath(
      _curl,
      _stroke
        ..strokeWidth = 4.2
        ..color = _shade,
    );
    c.drawPath(
      _curl,
      _stroke
        ..strokeWidth = 2.3
        ..color = _gold,
    );
    for (var i = 0; i < 3; i++) {
      final point = Offset(50 + i * 29.0, -7 - i * i * 10.0);
      final size = 1.56 - i * .28;
      _symbol(c, point, -.26 + .11 * flutter, size, _star, _shade);
      _crescendo.ink.spark(c, point, size * 6, 1, 0);
    }
  }

  void _edge(Canvas c, Path shape) {
    c.drawPath(
      shape,
      _stroke
        ..strokeWidth = 4
        ..color = _shade.withValues(alpha: .82),
    );
    c.drawPath(shape, _wing);
    c.drawPath(
      shape,
      _stroke
        ..strokeWidth = 1.55
        ..color = _pearl,
    );
  }

  void _wingDust(Canvas c, double t, double side) {
    for (var i = 0; i < 10; i++) {
      final drift = (t * 1.1 + i * .618 + side * .14) % 1;
      final light = math.sin(math.pi * drift);
      final point = Offset(
        109 + 12 * math.sin(i * 7) + 81 * drift,
        -65 + (i * 23 % 73) - 46 * drift + 20 * math.cos(i + t * 3),
      );
      _crescendo.ink.spark(c, point, (7 + 4 * (i % 3)) * light, light, 0);
    }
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
