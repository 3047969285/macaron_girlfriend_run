import 'dart:math' as math;
import 'dart:ui';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 一次动作一段短动画。只用游戏时钟，暂停、切关都不会在后台跑计时器。
enum SparkEvent { phrase, combo, finale, leap, flight, shield, bloom, impact }

class StarEffects {
  static const limit = 5;
  final _active = <_SparkEvent>[];
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _trail = Path();
  static final _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.1, -.16, .72, 0)
    ..quadraticBezierTo(.1, .16, 0, 1)
    ..quadraticBezierTo(-.1, .16, -.72, 0)
    ..quadraticBezierTo(-.1, -.16, 0, -1);
  static final _petal = Path()
    ..moveTo(-1, 0)
    ..cubicTo(-.2, -1.4, .8, -.52, .81, -.12)
    ..lineTo(.56, 0)
    ..lineTo(.89, .13)
    ..cubicTo(.54, .64, -.21, .81, -1, 0);
  static final _note = Path()
    ..addOval(const Rect.fromLTWH(-4, -2, 8, 6))
    ..moveTo(2, 1)
    ..lineTo(2, -11)
    ..quadraticBezierTo(11, -10, 9, -4)
    ..quadraticBezierTo(7, -7, 4, -7)
    ..lineTo(4, 1);
  int get count => _active.length;

  void burst(
    SparkEvent kind,
    Offset at,
    Color tint, {
    Offset? to,
    bool right = true,
  }) {
    if (_active.length >= limit) _active.removeAt(0);
    _active.add(_SparkEvent(kind, at, tint, to ?? at, right ? 1 : -1));
  }

  void cast(HeroSkill skill, Offset start, Offset destination, bool right) {
    switch (skill) {
      case HeroSkill.airHop:
        burst(SparkEvent.leap, start, const Color(0xffff7ba3));
      case HeroSkill.petalVolley:
        burst(SparkEvent.bloom, start, const Color(0xfff784ed), right: right);
      case HeroSkill.dash:
        burst(SparkEvent.flight, start, const Color(0xffffac33), right: right);
      case HeroSkill.grapple:
        burst(
          SparkEvent.flight,
          start,
          const Color(0xff58cbff),
          to: destination,
          right: right,
        );
      case HeroSkill.shield:
        burst(SparkEvent.shield, start, const Color(0xff29e6ee));
      case HeroSkill.pound:
        break; // 落地事件触发圆形冲击波。
    }
  }

  void update(double dt, Offset? player) {
    for (final e in _active) {
      e.age += dt;
      if (player == null) continue;
      if (e.kind == SparkEvent.shield) e.start = player;
      if (e.kind == SparkEvent.flight && e.age < .21) e.end = player;
    }
    _active.removeWhere((e) => e.age >= e.duration);
  }

  void _glowingLine(
    Canvas canvas,
    Path path,
    Color tint,
    double alpha,
    double width,
  ) {
    for (final (scale, opacity) in const [(3.6, .12), (1.8, .54), (1.0, .94)]) {
      _stroke
        ..color = (scale == 1 ? const Color(0xfffffcda) : tint).withValues(
          alpha: alpha * opacity,
        )
        ..strokeWidth = scale * width;
      canvas.drawPath(path, _stroke);
    }
  }

  void _spark(Canvas c, Offset p, double size, Color color, double alpha) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(size, size);
    c.drawPath(_star, _fill..color = color.withValues(alpha: alpha));
    c.scale(.52, .74);
    c.drawPath(
      _star,
      _fill..color = const Color(0xfffffdea).withValues(alpha: alpha),
    );
    c.restore();
  }

  void render(Canvas canvas) {
    for (final e in _active) {
      final t = e.age / e.duration;
      final alpha = (1 - t * t).clamp(0.0, 1.0);
      final spread = 1 - math.pow(1 - t, 3).toDouble();
      canvas.save();
      canvas.translate(e.start.dx, e.start.dy);
      switch (e.kind) {
        case SparkEvent.flight:
          _flight(canvas, e, t, spread, alpha);
        case SparkEvent.leap:
          _wings(canvas, e, t, spread, alpha);
        case SparkEvent.impact:
          _impact(canvas, e, t, spread, alpha);
        case SparkEvent.shield:
        case SparkEvent.phrase:
        case SparkEvent.bloom:
        case SparkEvent.combo:
        case SparkEvent.finale:
          _orbit(canvas, e, t, spread, alpha);
      }
      canvas.restore();
    }
  }

  void _flight(
    Canvas canvas,
    _SparkEvent e,
    double t,
    double spread,
    double alpha,
  ) {
    final delta = e.end - e.start;
    final distance = math.max(36.0, delta.distance);
    canvas.rotate(
      delta.distance < 2 ? (e.side > 0 ? 0 : math.pi) : delta.direction,
    );
    // 光带跟随真实位移，收尾从起点回卷。
    final tail = distance * t * t;
    for (var n = -1; n <= 1; n += 2) {
      final h = n * (21 + 12 * spread);
      _trail
        ..reset()
        ..moveTo(tail, h * .17)
        ..cubicTo(
          tail + (distance - tail) * .24,
          h * 1.8,
          distance * .81,
          h * -1.4,
          distance,
          0,
        );
      _glowingLine(canvas, _trail, e.tint, alpha, 1.25);
    }
    for (var i = 0; i < 4; i++) {
      final p = (i * .17 + t * .68) % 1;
      _spark(
        canvas,
        Offset(tail + (distance - tail) * p, math.sin(p * 8 + i) * 19 * alpha),
        (5 + i % 4) * alpha,
        e.tint,
        alpha,
      );
    }
  }

  void _wings(
    Canvas canvas,
    _SparkEvent e,
    double t,
    double spread,
    double alpha,
  ) {
    // 左右两翼分别从足下展开，羽梢向上回勾。
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      for (var i = 0; i < 2; i++) {
        final reach = (45 - i * 9) * spread, rise = (32 - i * 14) * spread;
        _trail
          ..reset()
          ..moveTo(6, 15)
          ..quadraticBezierTo(reach * .67, 26 - i * 3, reach, -rise)
          ..quadraticBezierTo(reach * .57, -rise * .24 - 4, 6, 10);
        canvas.drawPath(
          _trail,
          _fill..color = e.tint.withValues(alpha: alpha * .23),
        );
        _glowingLine(canvas, _trail, e.tint, alpha, 1.45);
        _spark(
          canvas,
          Offset(reach, -rise),
          8 + 3 * math.cos(t * 12 + i),
          e.tint,
          alpha,
        );
      }
      canvas.restore();
    }
  }

  void _impact(
    Canvas canvas,
    _SparkEvent e,
    double t,
    double spread,
    double alpha,
  ) {
    final width = 130 * spread;
    for (var k = 0; k < 2; k++) {
      _trail
        ..reset()
        ..addOval(
          Rect.fromCenter(
            center: Offset(0, -5 - k * 6.0),
            width: width * (2 - k * .4),
            height: width * .29,
          ),
        );
      _glowingLine(canvas, _trail, e.tint, alpha, 2.6 - k);
    }
    for (var i = -6; i <= 6; i++) {
      final x = i * width / 7;
      final y = (24 + i * i % 23) * math.sin(t * math.pi);
      _spark(canvas, Offset(x, -y), alpha * 10, e.tint, alpha);
    }
  }

  void _rings(
    Canvas c,
    _SparkEvent e,
    double radius,
    double phase,
    double alpha,
    double t,
  ) {
    final shield = e.kind == SparkEvent.shield;
    final finale = e.kind == SparkEvent.finale;
    // 环带只有边缘发亮，中央保持透明，留出玩家和怪物的轮廓。
    for (var row = 0; row < (finale ? 2 : 1); row++) {
      c.save();
      c.rotate((row == 0 ? -.38 : .54) + t * .19);
      final ring = Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.3,
        height: radius * (shield ? 1.92 : .88 + row * .15),
      );
      _trail
        ..reset()
        ..addArc(ring, phase * (row.isEven ? 1 : -1), math.pi * 1.62);
      _glowingLine(c, _trail, e.tint, alpha * .84, 1.9);
      c.restore();
    }
  }

  void _ornament(
    Canvas c,
    Offset p,
    bool bloom,
    double angle,
    double t,
    double k,
    double alpha,
  ) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(bloom ? angle + t * 2 : .23);
    c.scale((bloom ? 10.5 : 1.3) * k);
    final icon = bloom ? _petal : _note;
    c.drawPath(
      icon,
      _stroke
        ..color = const Color(0xff643377).withValues(alpha: alpha * .85)
        ..strokeWidth = bloom ? .26 : 2,
    );
    c.drawPath(
      icon,
      _fill
        ..color = (bloom ? const Color(0xffff9cce) : const Color(0xffffe193))
            .withValues(alpha: alpha),
    );
    c.restore();
  }

  void _orbit(Canvas c, _SparkEvent e, double t, double spread, double alpha) {
    final music = e.kind == SparkEvent.phrase;
    final bloom = e.kind == SparkEvent.bloom;
    final shield = e.kind == SparkEvent.shield;
    final finale = e.kind == SparkEvent.finale;
    final radius = switch (e.kind) {
      SparkEvent.shield => 43 + 12 * spread,
      SparkEvent.phrase => 17 + 25 * spread,
      SparkEvent.finale => 32 + 134 * spread,
      SparkEvent.bloom => 18 + 57 * spread,
      _ => 8 + 55 * spread,
    };
    final phase = t * math.pi * 1.62;
    if (bloom) c.translate(e.side * spread * 78, -8);
    if (music || finale) c.translate(0, -spread * 32);
    if (!music) _rings(c, e, radius, phase, alpha, t);
    final count = finale
        ? 16
        : shield
        ? 6
        : music
        ? 3
        : 6;
    for (var i = 0; i < count; i++) {
      final angle = phase + i * math.pi * 2 / count;
      final direction = Offset.fromDirection(angle);
      final p =
          direction *
          (radius * (shield ? 1 : .89 + .24 * math.sin(i * 4 + t * 6)));
      final color = i.isEven ? const Color(0xffffc469) : e.tint;
      if (finale && i.isEven) {
        _ornament(c, p, true, angle, t, 1.35, alpha);
        continue;
      }
      if (finale || e.kind == SparkEvent.combo) {
        final start = p * .58;
        c.drawLine(
          start,
          p,
          _stroke
            ..color = color.withValues(alpha: alpha * .86)
            ..strokeWidth = 1.55,
        );
      }
      final k = 1 + math.sin(i * 4 + t * 11) * .25;
      if (bloom || (music && i % 3 == 1)) {
        _ornament(c, p, bloom, angle, t, k, alpha);
      } else {
        _spark(c, p, (finale ? 17 : 10) * k * alpha, color, alpha);
      }
    }
  }
}

class _SparkEvent {
  _SparkEvent(this.kind, this.start, this.tint, this.end, this.side);
  final SparkEvent kind;
  Offset start, end;
  final Color tint;
  final double side;
  double age = 0;
  double get duration => switch (kind) {
    SparkEvent.finale => .96,
    SparkEvent.phrase => .85,
    SparkEvent.shield => .83,
    SparkEvent.flight => .4,
    _ => .54,
  };
}
