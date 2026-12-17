import 'dart:math' as math;
import 'dart:ui';

/// 花瓣留在拾取位置，舞步留下的光带也留在原地。只有蝴蝶跟着人走。
class PetalLights {
  PetalLights(Color tint)
    : _silk = Color.lerp(tint, const Color(0xffff81a9), .38)!,
      _pearl = Color.lerp(tint, const Color(0xfffff9cc), .63)!;

  final Color _silk;
  final Color _pearl;
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static const _gold = Color(0xffffd982);
  static const _ivory = Color(0xfffffbe6);
  static const _flight = 6.0;
  final _blooms = <({Offset origin, double born, double wind})>[];
  double _clock = 0;
  double _sinceStep = double.infinity;
  double _sinceWin = double.infinity;
  double _sinceRain = double.infinity;
  double get flightLeft => math.max(0, _flight - _sinceWin);
  bool get inBloom => _sinceRain < 2.8;
  Offset _stage = Offset.zero;
  int _beat = 0;

  static final _petal = Path()
    ..moveTo(0, 6)
    ..cubicTo(-5, 0, -5, -8, 0, -4)
    ..cubicTo(5, -8, 6, 0, 0, 6);
  static final _glint = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.05, -.13, .76, 0)
    ..quadraticBezierTo(.08, .13, 0, 1)
    ..quadraticBezierTo(-.08, .13, -.76, 0)
    ..quadraticBezierTo(-.05, -.13, 0, -1);
  static final _wing = Path()
    ..moveTo(0, 0)
    ..cubicTo(9, -16, 24, -20, 15, -3)
    ..quadraticBezierTo(13, 0, 8, 1)
    ..cubicTo(19, 4, 6, 16, 3, 7)
    ..close();
  static final _halfHeart =
      (Path()
            ..moveTo(0, -10)
            ..cubicTo(32, -44, 107, -78, 91, -137)
            ..cubicTo(84, -173, 30, -190, 0, -145))
          .computeMetrics()
          .first;

  void pickup(Offset feet, bool right) {
    if (_blooms.length == 4) _blooms.removeAt(0);
    _blooms.add((
      origin: feet - const Offset(0, 38),
      born: _clock,
      wind: right ? -1.0 : 1.0,
    ));
  }

  void step(Offset feet, int beat) {
    _stage = feet;
    _sinceStep = 0;
    _beat = beat;
    if (beat == 3) _sinceWin = 0;
  }

  void blossom() {
    _sinceRain = 0;
  }

  void clear() {
    _blooms.clear();
    _sinceStep = _sinceWin = _sinceRain = double.infinity;
  }

  void advance(double dt) {
    _clock += dt;
    _sinceStep += dt;
    _sinceWin += dt;
    _sinceRain += dt;
    while (_blooms.isNotEmpty && _clock - _blooms.first.born >= .8) {
      _blooms.removeAt(0);
    }
  }

  void paint(Canvas c, Offset feet, bool right, {bool still = false}) {
    if (!still) _pickupPetals(c);
    if (_sinceStep < 1.36) {
      c.save();
      c.translate(_stage.dx, _stage.dy);
      _ribbons(c, still);
      if (!still && _beat == 3) {
        _shower(c, const Offset(0, -116), _sinceStep / 1.36, 34, 147);
      }
      c.restore();
    }
    // 三拍和追糖仍按游戏时间结算，轻柔模式只保留各阶段的静态构图。
    if (inBloom) {
      _flowerRain(c, feet, still || right, still ? 1.26 : _sinceRain);
    }
    if (flightLeft > 0) _butterflies(c, feet, right, still ? .7 : _sinceWin);
  }

  void _pickupPetals(Canvas c) {
    for (final bloom in _blooms) {
      final t = (_clock - bloom.born) / .8;
      final center = bloom.origin + Offset(34 * t * bloom.wind, -27 * t);
      _shower(c, center, t, 7, 39);
    }
  }

  void _shower(Canvas c, Offset center, double t, int count, double radius) {
    final alpha = (1 - t * t).clamp(0.0, 1.0);
    for (var i = 0; i < count; i++) {
      final angle = i * 2.4 + .25;
      final reach = radius * (.62 + .1 * (i % 5)) * (1 - math.pow(1 - t, 3));
      final point =
          center +
          Offset(
            reach * math.cos(angle) + 8 * math.sin(t * 6 + angle),
            reach * (.63 * math.sin(angle) - .48) + radius * .81 * t * t,
          );
      if (i % 3 == 0) {
        _spark(c, point, 5 + 3 * math.sin(11 * t + i), alpha);
        continue;
      }
      c.save();
      c.translate(point.dx, point.dy);
      c.rotate(angle + 4 * t);
      c.scale(.4 + .8 * math.cos(7 * t + i).abs(), 1.25);
      final color = i.isEven ? _silk : _pearl;
      c.drawPath(_petal, _fill..color = color.withValues(alpha: alpha));
      c.drawOval(
        const Rect.fromLTWH(-2.3, -3.6, 1.9, 3.7),
        _fill..color = _ivory.withValues(alpha: .87 * alpha),
      );
      c.restore();
    }
  }

  void _ribbons(Canvas c, bool still) {
    final t = still ? 1.0 : (_sinceStep / .46).clamp(0.0, 1.0);
    final intensity = still ? 1.0 : (1.36 - _sinceStep).clamp(0.0, .6) / .6;
    final phase = still ? 0.0 : _clock * 10;
    final start = const [0.0, .36, .75][_beat - 1];
    final end = const [.36, .75, 1.0][_beat - 1];
    final progress = start + (end - start) * (1 - (1 - t) * (1 - t));
    final length = progress * _halfHeart.length;
    final arc = _halfHeart.extractPath(0, length);
    final tip = _halfHeart.getTangentForOffset(length)?.position;
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      for (final (width, color, opacity) in [
        (14.0, _silk, .15),
        (6.0, _silk, .67),
        (2.2, _ivory, 1.0),
      ]) {
        _stroke
          ..strokeWidth = width
          ..color = color.withValues(alpha: intensity * opacity);
        c.drawPath(arc, _stroke);
      }
      for (var j = 10.0; j < length; j += 23) {
        final p = _halfHeart.getTangentForOffset(j)!.position;
        _spark(c, p, 4 + 3 * math.sin(j + phase), intensity);
      }
      if (tip != null) _spark(c, tip, 11, intensity);
      c.restore();
    }
  }

  void _spark(Canvas c, Offset at, double size, double light) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    c.drawCircle(
      Offset.zero,
      .84,
      _fill..color = _gold.withValues(alpha: .25 * light),
    );
    c.drawPath(_glint, _fill..color = _ivory.withValues(alpha: light));
    c.restore();
  }

  // 花朵交错飘向身后。靠近脚下的落点留空，最后一朵在计时结束前淡出。
  void _flowerRain(Canvas c, Offset feet, bool right, double age) {
    for (var i = 0; i < 16; i++) {
      final t = (age - i * .09) / 1.45;
      if (t <= 0 || t >= 1) continue;
      final lift = math.sin(math.pi * t);
      final drift = 170 * t + (i * 61 % 158) - 94;
      final x = feet.dx + (right ? -drift : drift) + math.sin(i + 6 * t) * 22;
      final y = feet.dy - 245 + 166 * t - (i % 4) * 18;
      final tint = i.isEven ? _silk : _pearl;
      c.save();
      c.translate(x, y);
      c.scale(lift * (.68 + .24 * (i % 4)));
      c.rotate(i + (i.isEven ? 2 : -2) * t);
      for (var petal = 0; petal < 5; petal++) {
        c.rotate(math.pi * .4);
        c.save();
        c.translate(0, -6);
        c.drawPath(_petal, _fill..color = tint);
        _stroke
          ..color = _ivory
          ..strokeWidth = .9;
        c.drawPath(_petal, _stroke);
        c.restore();
      }
      c.drawCircle(Offset.zero, 3.2, _fill..color = _gold);
      _spark(c, const Offset(-13, -10), 5, 1);
      c.restore();
    }
  }

  void _butterflies(Canvas c, Offset feet, bool right, double age) {
    final fade = math.min(1.0, math.min(age * 5, (_flight - age) * 2));
    final trail = (age - .8).clamp(0.0, 1.0);
    for (final side in [-1.0, 1.0]) {
      final phase = age * 4 + side;
      final spread = side * (76 + 15 * math.sin(phase)) * (1 - trail);
      final follow = trail * (right ? -1 : 1) * (51 + side * 19);
      final p =
          feet +
          Offset(
            spread + follow + 13 * math.sin(phase),
            -125 - 20 * math.cos(phase) + trail * (29 + 9 * side),
          );
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(.46 * math.sin(phase) + (right ? .38 : -.38) * trail);
      c.scale(fade * (side > 0 ? 1.1 : .86));
      final tint = side > 0 ? _gold : _silk;
      for (final wing in [-1.0, 1.0]) {
        c.save();
        c.scale(wing * (.23 + .77 * math.sin(9 * age + side).abs()), 1);
        c.drawPath(_wing, _fill..color = tint);
        _stroke
          ..strokeWidth = 1.4
          ..color = _ivory;
        c.drawPath(_wing, _stroke);
        c.drawCircle(const Offset(11, -8), 2.6, _fill..color = _ivory);
        c.drawCircle(const Offset(7, 5), 1.7, _fill);
        c.restore();
      }
      c.drawOval(const Rect.fromLTWH(-1.4, -5, 2.8, 12), _fill..color = _ivory);
      _spark(c, Offset(10 * side, 16), 3.5 + 2 * math.sin(phase * 4), 1);
      c.restore();
    }
  }
}
