import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

/// 近景按实际画布分辨率绘制。坐标以画面高度为准，避免在窄屏拉伸。
/// 只使用游戏时钟，暂停时雨线、灯串和显影动画也一起停下。
class StreetWeather {
  StreetWeather(this.theme);
  final SongWorldTheme theme;
  final _ink = Paint();
  final _line = Paint()
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final _curve = Path();
  double _time = 0;
  double _pulse = 0;
  static const _amber = Color(0xffffd374);
  static const _white = Color(0xfffffbe1);
  static const _blue = Color(0xffcceaff);

  // 固定在屏幕上的明暗过渡，压住路面反光，保持角色、道具和台沿可见。
  static final _contrast = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 540),
      const [
        Color(0x69112431),
        Color(0x00211532),
        Color(0x0c211532),
        Color(0x57211532),
      ],
      const [0, .23, .5, .88],
    );

  void update(double dt) {
    _time += dt;
    _pulse = math.max(0, _pulse - dt / 1.85);
  }

  void illuminate() => _pulse = 1;

  void paint(Canvas canvas, Rect view, double color) {
    final scale = view.height / 540;
    final width = view.width / scale;
    final pan = view.left * .095;
    canvas.save();
    canvas.clipRect(view);
    canvas.translate(view.left, view.top);
    canvas.scale(scale);
    canvas.drawRect(Rect.fromLTWH(0, 0, width, 540), _contrast);
    WinterLights.snow(canvas, Size(width, 540), _time, scroll: view.left);
    switch (theme) {
      case SongWorldTheme.firstLove:
        _shopLights(canvas, width, pan, color);
        _rain(canvas, width, pan, 14);
        _ripples(canvas, width, pan);
      case SongWorldTheme.whiteHorse:
        _wind(canvas, width, pan);
        _alpineFlurry(canvas, width, pan);
      case SongWorldTheme.reflection:
        _rain(canvas, width, pan, 18);
        _drops(canvas, width, pan);
      case SongWorldTheme.quietLove:
        _garland(canvas, width, pan, color);
        _fireflies(canvas, width, pan);
      case SongWorldTheme.dawn:
        _swallows(canvas, width, pan);
      case SongWorldTheme.lost:
        _shopLights(canvas, width, pan, color);
        _fireflies(canvas, width, pan);
        _ripples(canvas, width, pan);
    }
    if (_pulse > 0) _develop(canvas, width);
    canvas.restore();
  }

  // 店檐的微光跟着相机做小幅视差，显影时灯泡一起亮起来。
  void _shopLights(Canvas c, double width, double pan, double color) {
    final sway = 26 * math.sin(pan * .006);
    final span = math.min(width * .68, 800.0);
    final a = Offset(width * .5 - span * .5 + sway, -11);
    final b = a.translate(span, 0);
    WinterLights.garland(
      c,
      a,
      b,
      60,
      (span / 26).round().clamp(5, 34),
      2.6,
      time: _time,
      energy: .76 + .24 * color,
    );
    for (final t in const [.19, .32, .73, .84]) {
      final socket = WinterLights.cable(a, b, 60, t);
      final angle = .14 * math.sin(1.25 * _time + 9 * t);
      final end =
          socket +
          Offset.fromDirection(math.pi / 2 + angle, t < .3 || t > .8 ? 30 : 22);
      c.drawLine(
        socket,
        end,
        _line
          ..color = const Color(0xc477552b)
          ..strokeWidth = 1.05,
      );
      if (t < .3 || t > .8) {
        WinterLights.star(c, end, 7.2);
      } else {
        WinterLights.snowflake(c, end, 7, angle, .95);
      }
    }
  }

  void _rain(Canvas c, double width, double pan, int count) {
    for (var i = 0; i < count; i++) {
      final f = .36 + (i % 7) * .083;
      final y = ((i * 137 + _time * f * 582) % 590) - 34;
      final x = (i * 379 - y * .12 - pan * f) % (width + 40) - 20;
      final p = Offset(x, y);
      _line
        ..strokeWidth = .36 + f * .61
        ..color = _blue.withValues(alpha: .28 * f);
      c.drawLine(p, p + Offset(-3 * f, 25 * f), _line);
      if (i % 4 == 0) {
        c.drawCircle(p, .85 * f, _ink..color = _white.withValues(alpha: .56));
      }
    }
  }

  void _ripples(Canvas c, double width, double pan) {
    for (var i = 0; i < 13; i++) {
      final t = (_time * .88 + i * .38) % 1;
      final x = (i * 291.0 - pan * .4) % width;
      final y = 358.0 + (i * 29) % 134;
      final r = 20 * t + 1;
      _line
        ..strokeWidth = .8
        ..color = _white.withValues(alpha: .66 * (1 - t));
      c.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * .26),
        .1,
        2.4,
        false,
        _line,
      );
      c.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: r * 1.4, height: r * .17),
        3.4,
        2.5,
        false,
        _line,
      );
    }
  }

  void _drops(Canvas c, double width, double pan) {
    for (var i = 0; i < 26; i++) {
      final slide = (_time * .086 + i * .41) % 1;
      final x = (i * 137.0 - pan * .3) % width;
      final y = (i * 57 % 280) + 66 + slide * slide * 92;
      final r = 1.1 + (i % 6) * .54;
      final p = Offset(x, y);
      final alpha = math.sin(slide * math.pi);
      c.drawOval(
        Rect.fromCenter(center: p, width: r * 1.5, height: r * 2),
        _ink..color = _blue.withValues(alpha: .16 * alpha),
      );
      _line
        ..color = _white.withValues(alpha: .78 * alpha)
        ..strokeWidth = .77;
      c.drawArc(
        Rect.fromCenter(center: p, width: r * 1.5, height: r * 2),
        .6,
        1.8,
        false,
        _line,
      );
      c.drawCircle(
        p.translate(-.27 * r, -.59 * r),
        .27 * r,
        _ink..color = _white.withValues(alpha: alpha),
      );
    }
  }

  // 山道有更远的一层细雪，落到台沿前隐去。
  void _alpineFlurry(Canvas canvas, double width, double pan) {
    final count = (width / 48).round().clamp(10, 32);
    for (var i = 0; i < count; i++) {
      final depth = .45 + (i * 7 % 11) * .055;
      final y = (i * 97 + _time * 43 * depth) % 369 - 6;
      final drift = math.sin(_time * .82 + i) * 17;
      final x = (i * 269 + (_time * 14 - pan) * depth + drift) % width;
      final center = Offset(x, y);
      final fade = ((357 - y) / 80).clamp(0.0, 1.0);
      final tint = _white.withValues(alpha: .86 * depth * fade);
      canvas.drawCircle(center, 1.85 * depth, _ink..color = tint);
      if (i % 9 != 0) continue;
      _line
        ..color = tint
        ..strokeWidth = 1.2;
      for (var arm = 0; arm < 3; arm++) {
        final ray = Offset.fromDirection(arm * math.pi / 3 + _time * .4, 4);
        canvas.drawLine(center - ray, center + ray, _line);
      }
    }
  }

  void _wind(Canvas c, double width, double pan) {
    for (var i = 0; i < 24; i++) {
      final d = .29 + i % 8 * .08;
      final x = (i * 181 + _time * 179 * d - pan * d) % (width + 80) - 40;
      final y = 298 + (i * 47 % 115) + math.sin(i + _time * 1.7) * 11;
      c.drawLine(
        Offset(x, y),
        Offset(x + d * (i % 6 == 0 ? 34 : 4), y - d),
        _line
          ..strokeWidth = 1.6 * d
          ..color = _white.withValues(alpha: .63 * d),
      );
    }
    for (var i = 0; i < 4; i++) {
      final x = (i * 370 + _time * 127 - pan) % (width + 340) - 320;
      final y = 286.0 + 27 * i + math.sin(_time + i) * 13;
      _curve
        ..reset()
        ..moveTo(x, y)
        ..relativeCubicTo(90, -34, 165, 22, 316, -6);
      c.drawPath(
        _curve,
        _line
          ..strokeWidth = 1
          ..color = const Color(0x52ffe39d),
      );
    }
  }

  void _swallows(Canvas c, double width, double pan) {
    for (var i = 0; i < 7; i++) {
      final x =
          (_time * 31 + i * 29 - pan * .15 + width * .36) % (width + 50) - 25;
      final y = 120.0 + 11 * (i - 3).abs() + math.sin(i * 3.67 + _time) * 12;
      final wing = math.sin(_time * 6 + i) * 4;
      _curve
        ..reset()
        ..moveTo(x - 9, y - wing)
        ..quadraticBezierTo(x - 4, y - wing - 3, x, y)
        ..quadraticBezierTo(x + 4, y - wing - 3, x + 9, y - wing)
        ..quadraticBezierTo(x + 3, y - wing, x, y + 2.1)
        ..quadraticBezierTo(x - 4, y - wing, x - 9, y - wing);
      c.drawPath(_curve, _ink..color = const Color(0xc53c3952));
    }
  }

  void _fireflies(Canvas c, double width, double pan) {
    for (var i = 0; i < 18; i++) {
      final t = i * 3.87 + _time * (.7 + i % 4 * .23);
      final x = (i * 153.0 + math.sin(t * .6) * 22 - pan * .36) % width;
      final y = 174 + (i * 31) % 225 + math.cos(t) * 18;
      final size = 1.3 + 1.2 * math.sin(t);
      _light(c, Offset(x, y), size, i.isOdd ? _amber : const Color(0xff90fff2));
    }
  }

  void _light(Canvas c, Offset p, double r, Color tint) {
    for (final (size, alpha) in const [(5.2, .065), (3.4, .12), (1.75, .35)]) {
      c.drawCircle(p, size * r, _ink..color = tint.withValues(alpha: alpha));
    }
    c.drawCircle(p, r, _ink..color = _white);
  }

  void _garland(Canvas c, double width, double pan, double color) {
    const span = 370.0;
    final left = width - span * .78 - math.sin(pan * .004) * 40;
    _curve
      ..reset()
      ..moveTo(left, -16)
      ..relativeQuadraticBezierTo(span / 2, 132, span, 0);
    c.drawPath(
      _curve,
      _line
        ..strokeWidth = 2.1
        ..color = const Color(0xe12f2636),
    );
    c.drawPath(
      _curve,
      _line
        ..strokeWidth = .6
        ..color = const Color(0xb0ffc790),
    );
    for (var i = 1; i <= 9; i++) {
      final t = i * .1;
      final x = left + span * t;
      final y = -16 + 264 * t * (1 - t);
      final length = 7.0 + (i % 3) * 5;
      c.save();
      c.translate(x, y);
      c.rotate(.095 * math.sin(_time * 1.82 + i * .39));
      c.drawLine(
        Offset.zero,
        Offset(0, length),
        _line
          ..strokeWidth = 1.2
          ..color = const Color(0xff493445),
      );
      c.drawRect(
        Rect.fromLTWH(-2.3, length, 4.6, 4.8),
        _ink..color = const Color(0xffaa7458),
      );
      c.drawLine(
        Offset(-2, length + 1),
        Offset(1, length + 1),
        _line..color = _amber,
      );
      final pos = Offset(0, length + 9);
      c.drawCircle(pos, 5, _ink..color = const Color(0x91ffae4b));
      _light(c, pos, 1.65 + color * 2 + math.sin(i + _time) * .31, _amber);
      c.drawCircle(pos.translate(-2.5, -2.5), .85, _ink);
      c.restore();
    }
  }

  // 照片完成时的两道光从两端相遇，留出画面下半部给落脚点。
  void _develop(Canvas c, double width) {
    final t = 1 - _pulse;
    final progress = 1 - math.pow(1 - t, 3).toDouble();
    final strength = math.sin(t * math.pi);
    for (final side in const [-1.0, 1.0]) {
      final tint = side < 0 ? _amber : _blue;
      final head = _trailPoint(width, side, progress);
      final fade = math.min(progress, .26) * (1 - t);
      _curve.reset();
      _curve.moveTo(head.dx, head.dy);
      for (var i = 1; i <= 18; i++) {
        final p = _trailPoint(width, side, progress - fade * i / 18);
        _curve.lineTo(p.dx, p.dy);
      }
      final tail = _trailPoint(width, side, progress - fade);
      if (fade > .001) _ribbon(c, head, tail, strength, tint);
      _light(c, head, strength * 2.8, tint);
      for (var i = 0; i < 5; i++) {
        final p = _trailPoint(width, side, progress - fade * i / 5);
        final center = p.translate(0, math.sin(t * 18 + i * 11) * i * 3);
        final r = (4 - i * .55) * strength;
        _line
          ..strokeWidth = 1
          ..color = _white.withValues(alpha: strength * .95);
        c.drawLine(center.translate(-r, 0), center.translate(r, 0), _line);
        c.drawLine(
          center.translate(0, -2 * r),
          center.translate(0, 2 * r),
          _line,
        );
      }
    }
  }

  Offset _trailPoint(double width, double side, double u) {
    final x = width * (.5 + side * (1 - u) * .54);
    final y = 138 + (1 - u) * 87 + side * math.sin(u * math.pi * 2) * 46;
    return Offset(x, y);
  }

  void _ribbon(
    Canvas c,
    Offset head,
    Offset tail,
    double strength,
    Color tint,
  ) {
    final light = Gradient.linear(
      tail,
      head,
      [
        tint.withValues(alpha: 0),
        tint.withValues(alpha: strength * .75),
        _white.withValues(alpha: strength),
      ],
      const [0, .65, 1],
    );
    _line.shader = light;
    for (final (width, opacity) in const [
      (10.0, .13),
      (4.0, .36),
      (1.35, .95),
    ]) {
      _line
        ..color = _white.withValues(alpha: opacity)
        ..strokeWidth = width;
      c.drawPath(_curve, _line);
    }
    _line.shader = null;
    light.dispose();
  }
}
