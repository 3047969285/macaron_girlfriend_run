import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/rendering.dart' show CustomPainter;
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/ui/paper_route.dart';

/// 只读飞行数据。金线始终贴着手绘轨迹，羽光则跟随纸鸟的实际飞行位置。
class FlightPicture extends CustomPainter {
  FlightPicture(this.route, this.theme) : super(repaint: route);

  final PaperRoute route;
  final SongWorldTheme theme;
  late Size _size;
  late double _unit;
  double get _time => route.clock;

  static const _white = Color(0xfffffff5);
  static const _gold = Color(0xffffbf48);
  static const _rim = Color(0xffffeb9d);
  static const _wine = Color(0xff701839);
  static const _ink = Color(0xff22182f);
  static const _red = Color(0xffff3c56);
  final _fill = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final _path = Path();
  final _light = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      const [Color(0xffffffff), Color(0xffffd584), Color(0x00ffad42)],
      const [0, .24, 1],
    );
  late final _paper = Paint()
    ..shader = Gradient.linear(
      const Offset(-24, -44),
      const Offset(6, 8),
      [_white, _rim, _white, Color.lerp(theme.light, _white, .39)!],
      const [0, .43, .64, 1],
    );
  final _ruby = Paint()
    ..shader = Gradient.linear(
      const Offset(-20, -30),
      const Offset(3, 29),
      const [Color(0xffffadc6), Color(0xffff3362), Color(0xffa5084b)],
      const [0, .48, 1],
    );

  static Path _fold(List<(double, double)> points) {
    final path = Path()..moveTo(points.first.$1, points.first.$2);
    for (final (x, y) in points.skip(1)) {
      path.lineTo(x, y);
    }
    return path..close();
  }

  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.1, -.09, .76, 0)
    ..quadraticBezierTo(.1, .09, 0, 1)
    ..quadraticBezierTo(-.1, .09, -.76, 0)
    ..quadraticBezierTo(-.1, -.09, 0, -1);
  static final _body = _fold([
    (-52, -12),
    (-9, -2),
    (14, -4),
    (30, -26),
    (39, -24),
    (50, -14),
    (34, -17),
    (23, 8),
    (2, 19),
    (-14, 11),
  ]);
  static final _foldedTail = _fold([(-52, -12), (-15, 0), (0, 14), (-15, 8)]);
  static final _neck = _fold([(14, -4), (30, -26), (23, 8), (2, 19)]);
  static final _wing = _fold([
    (-14, 6),
    (-41, -47),
    (-16, -39),
    (12, -16),
    (15, 7),
  ]);
  static final _pleat = _fold([(-41, -47), (0, -8), (-14, 6)]);
  static final _flap = _fold([(-20, 0), (20, 2), (2, 15)]);
  static final _heart = Path()
    ..moveTo(0, -19)
    ..cubicTo(-14, -43, -46, -28, -35, -1)
    ..quadraticBezierTo(-29, 13, 0, 34)
    ..lineTo(-7, 13)
    ..lineTo(1, 5)
    ..lineTo(-7, -5)
    ..close();
  static final _facet = _fold([(-34, -12), (-9, -7), (-2, -19), (-16, -28)]);
  static final _rubyEdge = _fold([(-32, 0), (-7, 13), (-2, 30), (-24, 11)]);
  static final _star = _fold([
    (0, -23),
    (7, -9),
    (23, -6),
    (11, 5),
    (14, 21),
    (0, 13),
    (-14, 21),
    (-11, 5),
    (-23, -6),
    (-7, -9),
  ]);
  static final _ray = _fold([(0, -23), (7, -9), (0, 0)]);
  static final _thorn = _fold([(-9, -20), (5, -38), (7, -19)]);
  static final _eye = Path()
    ..moveTo(3, -2)
    ..lineTo(17, -10)
    ..quadraticBezierTo(15, 7, 3, -2);
  static final _smear = Path()
    ..moveTo(-8, 7)
    ..quadraticBezierTo(-37, 11, -70, 25)
    ..quadraticBezierTo(-36, 15, -6, 12)
    ..moveTo(-7, 13)
    ..quadraticBezierTo(-34, 18, -54, 28)
    ..quadraticBezierTo(-27, 19, -8, 17);
  static final _feather = Path()
    ..moveTo(-15, 7)
    ..cubicTo(-8, 0, -8, -8, 13, -7)
    ..lineTo(5, -2)
    ..lineTo(9, -2)
    ..quadraticBezierTo(5, 5, -15, 7);

  @override
  bool shouldRepaint(FlightPicture oldDelegate) =>
      oldDelegate.route != route || oldDelegate.theme != theme;

  Offset _point(Offset at) => Offset(at.dx * _size.width, at.dy * _size.height);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _size = size;
    _unit = (size.shortestSide * .0013).clamp(.3, 1.03);
    _waterline(canvas);
    final bird = _point(route.bird);
    if (!route.finished) _reflection(canvas, bird);
    _trace(canvas, route.path, false);
    _trace(canvas, route.trail, true);
    for (final mark in route.marks) {
      if (!mark.taken) _mark(canvas, mark);
    }
    canvas.save();
    canvas.translate(bird.dx, bird.dy);
    canvas.scale(_unit);
    if (route.flash > 0) _burst(canvas);
    _crane(canvas);
    canvas.restore();
  }

  void _waterline(Canvas canvas) {
    final middle = _size.height * .5;
    final spacing = _size.width / 17;
    for (var i = 0; i < 17; i++) {
      final p = (_time * .23 + i * .417) % 1;
      final wave = math.sin(p * math.pi);
      final x = spacing * (i + .3 + p * .3);
      final y = middle + 6 * _unit * math.sin(i * 4.5 + _time);
      final w = spacing * .35 * wave;
      _line
        ..color = _rim.withValues(alpha: .63 * wave)
        ..strokeWidth = .8 + _unit;
      canvas.drawLine(Offset(x - w, y), Offset(x + w, y), _line);
    }
  }

  void _trace(Canvas canvas, List<Offset> points, bool flying) {
    if (points.length < 2) return;
    final first = _point(points.first);
    _path
      ..reset()
      ..moveTo(first.dx, first.dy);
    for (var i = 1; i < points.length; i++) {
      final p = _point(points[i]);
      _path.lineTo(p.dx, p.dy);
    }
    final glow = flying ? theme.light : _gold;
    final width = flying ? 8.0 : 3.6;
    final strength = flying || !route.flying ? 1.0 : .53;
    final scale = math.max(.55, _unit);
    _stroke(
      canvas,
      _path,
      glow.withValues(alpha: .27 * strength),
      width * scale * 3,
    );
    _stroke(
      canvas,
      _path,
      glow.withValues(alpha: .94 * strength),
      width * scale,
    );
    _stroke(
      canvas,
      _path,
      _white.withValues(alpha: strength),
      width * scale * .43,
    );
    if (!flying) {
      _glint(canvas, _point(points.last), 13 * _unit);
      return;
    }
    _wake(canvas, points);
  }

  // 羽毛随尾迹散开，两束细光沿实际航迹交错，急转时也跟得上。
  void _wake(Canvas c, List<Offset> trail) {
    for (final sign in const [-1.0, 1.0]) {
      _path.reset();
      for (var i = 0; i < trail.length; i++) {
        final fraction = i / (trail.length - 1);
        final wave =
            math.sin(5 * _time + fraction * 8) * math.sin(fraction * math.pi);
        final p = _point(trail[i]).translate(0, sign * _unit * 22 * wave);
        if (i == 0) {
          _path.moveTo(p.dx, p.dy);
        } else {
          _path.lineTo(p.dx, p.dy);
        }
      }
      _stroke(c, _path, sign < 0 ? _rim : _white, math.max(.9, 1.6 * _unit));
    }
    for (var i = 0; i < trail.length; i += 3) {
      final age = 1 - i / trail.length;
      final dy = math.sin(5 * _time + i * 1.6) * 53 * age;
      final p = _point(trail[i]) + Offset(-7 * age, dy) * _unit;
      if (i % 9 == 3) {
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(.85 * math.cos(_time * 5 + i));
        c.scale(_unit * (.58 + .57 * age));
        c.drawPath(
          _feather,
          _fill..color = _white.withValues(alpha: 1 - age * age),
        );
        c.restore();
      } else {
        _glint(c, p, math.sin(math.pi * age) * 10 * _unit);
      }
    }
  }

  void _stroke(Canvas c, Path p, Color color, double width) {
    _line
      ..strokeWidth = width
      ..color = color;
    c.drawPath(p, _line);
  }

  void _glint(Canvas c, Offset at, double radius) {
    if (radius < .4) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(radius);
    c.drawCircle(Offset.zero, 1, _light..color = _white);
    c.drawPath(_spark, _fill..color = _white);
    c.restore();
  }

  void _aura(Canvas c, double radius, double intensity) {
    c.save();
    c.scale(radius);
    c.drawCircle(
      Offset.zero,
      1,
      _light..color = _white.withValues(alpha: intensity),
    );
    c.restore();
  }

  double get _pitch {
    final flight = route.trail;
    if (flight.length < 2 || !route.flying) return 0;
    final delta = _point(flight.last) - _point(flight[flight.length - 2]);
    return delta.direction.clamp(-.62, .62);
  }

  double get _lift => math.sin(_time * (route.flying ? 16 : 6));

  // 倒影只留冷色折线，靠近水面时淡出，不覆盖实际拾取目标。
  void _reflection(Canvas c, Offset bird) {
    final y = _size.height - bird.dy;
    final fade = ((y - bird.dy).abs() / (_unit * 120)).clamp(0.0, 1.0);
    if (fade <= .02) return;
    final outline = const Color(0xffb5f8ff).withValues(alpha: .88 * fade);
    _fill.color = const Color(0xff32cff8).withValues(alpha: .32 * fade);
    c.save();
    c.translate(bird.dx, y);
    c.scale(.90 * _unit, -.90 * _unit);
    c.rotate(_pitch);
    c.drawPath(_body, _fill);
    _stroke(c, _body, outline, 3);
    c.scale(1, .83 + .46 * _lift);
    c.drawPath(_wing, _fill);
    _stroke(c, _wing, outline, 3);
    c.restore();
  }

  void _crane(Canvas c) {
    c.rotate(_pitch);
    final lift = _lift;
    _aura(c, 74, .76);
    _paperWing(c, lift, true);
    _stroke(c, _body, _ink, 6);
    c.drawPath(_body, _paper);
    c.drawPath(_foldedTail, _fill..color = theme.light);
    c.drawPath(_neck, _fill..color = Color.lerp(_gold, theme.light, .46)!);
    _stroke(c, _body, _white, 2.2);
    c.drawCircle(const Offset(34, -21), 1.8, _fill..color = _wine);
    _paperWing(c, lift, false);
    _stroke(c, _flap, theme.dark, 3.3);
    c.drawPath(_flap, _fill..color = _white);
    const wax = Offset(1, 10);
    c.drawCircle(wax, 8, _fill..color = _gold);
    c.drawCircle(wax, 6.4, _fill..color = _wine);
    c.drawCircle(const Offset(1, 9), 5.5, _fill..color = _red);
    _glint(c, const Offset(0, 8), 4);
    _glint(c, const Offset(-45, -13), 6 + lift * 3);
  }

  void _paperWing(Canvas c, double lift, bool far) {
    c.save();
    if (far) {
      c.translate(6, -5);
      c.rotate(.44);
    }
    c.scale(far ? .8 : 1, .83 + .46 * lift);
    _stroke(c, _wing, theme.dark, 5);
    if (far) {
      c.drawPath(_wing, _fill..color = theme.light);
    } else {
      c.drawPath(_wing, _paper);
      c.drawPath(_pleat, _fill..color = theme.light);
      _stroke(c, _pleat, _rim, 1.6);
    }
    _stroke(c, _wing, _white, 2.4);
    c.restore();
  }

  void _mark(Canvas c, FlightMark mark) {
    final at = _point(mark.at);
    final phase = _time * 3.1 + mark.at.dx * 15;
    final unit = math.max(.41, _unit);
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(unit);
    switch (mark.kind) {
      case MarkKind.ink:
        _blot(c, phase);
      case MarkKind.star:
        c.translate(0, 5 * math.sin(phase));
        _meteor(c, phase);
      case MarkKind.leftHeart:
      case MarkKind.rightHeart:
        c.translate(0, 5 * math.sin(phase));
        if (mark.kind == MarkKind.rightHeart) c.scale(-1, 1);
        _gem(c, phase);
    }
    c.restore();
  }

  void _gem(Canvas c, double phase) {
    _aura(c, 62 + 6 * math.sin(phase), .8);
    c.translate(16, 0);
    c.rotate(.09 * math.sin(phase));
    _stroke(c, _heart, _wine, 10);
    _stroke(c, _heart, _rim, 6);
    c.drawPath(_heart, _ruby);
    c.drawPath(_facet, _fill..color = const Color(0x90ffffff));
    c.drawPath(_rubyEdge, _fill..color = const Color(0x9fff8a9c));
    _stroke(c, _heart, _white, 1.6);
    _glint(c, const Offset(-27, -21), 11 + 4 * math.sin(phase));
    _glint(c, const Offset(7, 13), 6 + 4 * math.cos(phase));
  }

  void _meteor(Canvas c, double phase) {
    c.drawPath(_smear, _fill..color = const Color(0xbaffd583));
    _glint(c, const Offset(-43, 18), 4 + 2 * math.sin(phase));
    _aura(c, 39, .82);
    c.rotate(.2 * math.sin(phase));
    _stroke(c, _star, const Color(0xff9b440c), 7);
    _stroke(c, _star, _white, 4.5);
    c.drawPath(_star, _fill..color = _gold);
    for (var i = 0; i < 5; i++) {
      c.drawPath(_ray, _fill..color = _rim);
      c.rotate(math.pi * .4);
    }
    _glint(c, const Offset(-8, -9), 9 + 4 * math.sin(phase));
  }

  void _blot(Canvas c, double phase) {
    c.save();
    c.rotate(phase * .25);
    for (var i = 0; i < 9; i++) {
      _stroke(c, _thorn, _red, 5);
      c.drawPath(_thorn, _fill..color = _ink);
      if (i % 3 == 0) {
        final drop = Offset(17, -39 + 4 * math.sin(phase * 2 + i));
        c.drawCircle(drop, 5, _fill..color = _ink);
        c.drawCircle(drop, 2, _fill..color = _red);
      }
      c.rotate(2 * math.pi / 9);
    }
    c.restore();
    c.drawCircle(Offset.zero, 26, _fill..color = _ink);
    c.drawCircle(Offset.zero, 23, _fill..color = const Color(0xff492444));
    c.drawCircle(const Offset(2, 4), 20, _fill..color = _ink);
    for (final sign in const [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      _stroke(c, _eye, _red, 5);
      c.drawPath(_eye, _fill..color = _white);
      c.restore();
    }
  }

  void _burst(Canvas c) {
    final alpha = route.flash.clamp(0.0, 1.0);
    final radius = 42 + (1 - alpha * alpha) * 83;
    final tint = route.hurt ? _red : _rim;
    _line
      ..strokeWidth = 6 * alpha
      ..color = tint.withValues(alpha: alpha);
    c.drawCircle(Offset.zero, radius, _line);
    for (var i = 0; i < 14; i++) {
      final p = Offset.fromDirection(
        i * math.pi / 7,
        radius * (i.isEven ? 1 : .73),
      );
      if (route.hurt) {
        c.drawLine(p * .62, p, _line);
      } else {
        _glint(c, p, alpha * (12 + i % 4));
      }
    }
  }
}
