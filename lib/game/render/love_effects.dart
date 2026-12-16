import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

const _white = Color(0xfffffff7);
const _pearl = Color(0xffffe7b1);
const _gold = Color(0xffffb442);
const _rose = Color(0xffff557e);
const _sides = [-1.0, 1.0];

double _ease(double t) {
  final u = t.clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

double _fade(double t) => _ease(t * 9) * _ease((1 - t) * 3);

/// 每关复用一个画笔组。进度由外部事件控制，不保存角色位置或历史帧。
class LoveEffects {
  LoveEffects(int world) : _theme = SongWorldTheme.forWorld(world) {
    _shine.shader = Gradient.radial(
      Offset.zero,
      1,
      [_white, _pearl, _theme.light, _theme.light.withValues(alpha: 0)],
      const [0, .12, .39, 1],
    );
    _silk.shader = Gradient.linear(
      const Offset(-6, -7),
      const Offset(6, 8),
      [_white, _pearl, _theme.light, _theme.dark],
      const [0, .31, .59, 1],
    );
    _tinted.shader = _wingDye(_theme.light, _theme.dark);
    _warm.shader = _wingDye(_gold, _rose);
  }

  final SongWorldTheme _theme;
  final _shine = Paint();
  final _silk = Paint();
  final _tinted = Paint();
  final _warm = Paint();
  final _solid = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final _trace = Path();
  late final _charm = _symbol(_theme);

  static Gradient _wingDye(Color accent, Color rim) => Gradient.linear(
    const Offset(1, 4),
    const Offset(25, -8),
    [_white, _pearl, accent, rim],
    const [0, .29, .68, 1],
  );

  /// 两侧的纸片先扬起再被风带走，闪光停留在起跳点。
  void takeoff(Canvas canvas, Offset feet, double t) {
    if (!(t > 0 && t < 1) || !feet.isFinite) return;
    final a = _fade(t);
    final spread = t * (2 - t);
    canvas.save();
    canvas.translate(feet.dx, feet.dy - 3);
    _glow(canvas, Offset.zero, 58, 11, a * (1 - t));
    for (final side in _sides) {
      canvas.save();
      canvas.scale(side, 1);
      _trace.reset();
      _trace.moveTo(4, -2);
      _trace.quadraticBezierTo(40 * spread, 0, 58 * spread, -62 * spread);
      _thread(canvas, _trace, a * (1 - t));
      for (var i = 0; i < 6; i++) {
        final phase = i * 2.4 + side;
        final u = t + .054 * math.sin(phase);
        final x = 8 + (26 + 13 * i) * spread + 8 * math.sin(7 * u + phase);
        final y = -(218 - 19 * i + 21 * math.cos(phase)) * u + 138 * u * u;
        final at = Offset(x, math.min(y, -6.0));
        if (i == 1) {
          _token(canvas, at, 8, side * .45 * spread, a);
        } else if (i.isEven) {
          _paper(canvas, at, .8 + .1 * i, i + side * 6 * t, a);
        } else {
          _star(canvas, at, 9 - i * .5, a);
        }
        _dot(canvas, at.translate(-11, -8 * math.sin(i + u)), 1.5, _pearl, a);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  /// 落地光环贴着平台，星芒只沿外圈跃起，脚下保持通透。
  void landing(Canvas canvas, Offset feet, double t) {
    if (!(t > 0 && t < 1) || !feet.isFinite) return;
    final a = _fade(t);
    final reach = t * (2 - t);
    final r = 18 + 94 * reach;
    canvas.save();
    canvas.translate(feet.dx, feet.dy - 5);
    _glow(canvas, Offset.zero, r, 18, a * .45);
    _trace.reset();
    _trace.addOval(
      Rect.fromCenter(center: Offset.zero, width: 2 * r, height: r * .26),
    );
    _thread(canvas, _trace, a);
    final wave = _ease((t - .13) * 1.24);
    _trace.reset();
    _trace.addOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 166 * wave,
        height: 19 * wave,
      ),
    );
    _stroke(canvas, _trace, _pearl, 2.4 * (1 - wave), a * _ease(wave * 5));
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 + reach * .58;
      final point = Offset(r * math.cos(angle), r * .13 * math.sin(angle));
      _star(canvas, point, i.isEven ? 7 : 4, a);
    }
    for (final side in _sides) {
      for (var j = 0; j < 3; j++) {
        final at = Offset(
          side * (19 + (34 + 21 * j) * reach),
          -(48 - 11 * j) * math.sin(math.pi * t),
        );
        if (j == 1) {
          _token(canvas, at, 7, side * (t - .5), a);
        } else {
          _star(canvas, at, 8 - j * 1.5, a);
        }
      }
    }
    canvas.restore();
  }

  /// 星光从底端分别向两边书写，在上方汇合。中间留给正在展开的信物。
  void letter(Canvas canvas, Offset center, double t) {
    if (!(t > 0 && t < 1) || !center.isFinite) return;
    final a = _fade(t);
    final travel = (t / .65).clamp(0.0, 1.0);
    final head = travel * (2 - travel);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(.84 + .16 * _ease(t * 2.2));
    for (final side in _sides) {
      canvas.save();
      canvas.scale(side, 1);
      _writeHeart(canvas, head, t, a);
      _petalRain(canvas, side, t, a);
      canvas.restore();
    }
    final crest = _ease((t - .43) * 5);
    _star(canvas, const Offset(0, -62), 24 * crest, a);
    canvas.restore();
  }

  /// 蝴蝶从画幅两侧出发，交错盘旋，再向同一个方向飞起。
  void reunion(Canvas canvas, Offset center, double t) {
    if (!(t > 0 && t < 1) || !center.isFinite) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final alpha = _fade(t);
    for (final side in _sides) {
      _flight(canvas, side, t, alpha);
    }
    final meet = ((t - .5) * 2).clamp(0.0, 1.0);
    if (meet > 0) _answer(canvas, meet, alpha);
    canvas.restore();
  }
}

extension _Light on LoveEffects {
  void _stroke(Canvas c, Path path, Color color, double width, double a) {
    if (a <= .001 || width <= 0) return;
    c.drawPath(
      path,
      _line
        ..color = color.withValues(alpha: a)
        ..strokeWidth = width,
    );
  }

  void _thread(Canvas c, Path path, double a) {
    _stroke(c, path, _theme.dark, 10, .35 * a);
    _stroke(c, path, _theme.light, 7, .8 * a);
    _stroke(c, path, _gold, 3.8, a);
    _stroke(c, path, _white, 1.9, a);
  }

  void _dot(Canvas c, Offset at, double radius, Color color, double a) {
    c.drawCircle(at, radius, _solid..color = color.withValues(alpha: a));
  }

  void _glow(Canvas c, Offset at, double rx, double ry, double a) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(rx, ry);
    c.drawCircle(Offset.zero, 1, _shine..color = _white.withValues(alpha: a));
    c.restore();
  }

  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.07, -.12, .77, 0)
    ..quadraticBezierTo(.07, .12, 0, 1)
    ..quadraticBezierTo(-.07, .12, -.77, 0)
    ..quadraticBezierTo(-.07, -.12, 0, -1);

  void _star(Canvas c, Offset at, double radius, double a) {
    if (radius < .25 || a < .005) return;
    _glow(c, at, radius * 1.55, radius * 1.55, a * .86);
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(radius);
    c.drawPath(_spark, _solid..color = _white.withValues(alpha: a));
    c.restore();
  }

  static final _fold = Path()
    ..moveTo(-8, -5)
    ..lineTo(2, -7)
    ..lineTo(8, 4)
    ..lineTo(-2, 7)
    ..close();
  static final _flap = Path()
    ..moveTo(-8, -5)
    ..lineTo(.5, 2)
    ..lineTo(2, -7)
    ..close();

  void _paper(Canvas c, Offset at, double size, double angle, double a) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.scale(size, size * (.24 + .76 * math.cos(angle).abs()));
    c.drawPath(_fold, _silk..color = _white.withValues(alpha: a));
    _stroke(c, _fold, _white, 1.2, a);
    c.drawPath(_flap, _solid..color = _white.withValues(alpha: a * .75));
    c.restore();
  }

  void _token(Canvas c, Offset at, double radius, double tilt, double a) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(tilt);
    c.scale(radius / 8);
    _stroke(c, _charm, _theme.dark, 3.4, .82 * a);
    _stroke(c, _charm, _white, 2, a);
    c.drawPath(_charm, _silk..color = _white.withValues(alpha: a));
    _dot(c, const Offset(-1, -2), 1.5, _white, a);
    c.restore();
  }
}

final _heart = Path()
  ..moveTo(0, 7)
  ..cubicTo(-15, -3, -5, -12, 0, -5)
  ..cubicTo(5, -12, 15, -3, 0, 7)
  ..close();

/// 跟随六个世界依次变成心、马铃、镜片、樱花、太阳和街灯。
Path _symbol(SongWorldTheme theme) {
  final path = Path();
  switch (theme) {
    case SongWorldTheme.firstLove:
      return _heart;
    case SongWorldTheme.whiteHorse:
      return path
        ..moveTo(-7, 4)
        ..cubicTo(-3, 0, -7, -7, 0, -7)
        ..cubicTo(7, -7, 3, 0, 7, 4)
        ..lineTo(3, 4)
        ..quadraticBezierTo(0, 11, -3, 4)
        ..close();
    case SongWorldTheme.reflection:
      return path
        ..moveTo(0, -9)
        ..lineTo(6, -1)
        ..lineTo(0, 9)
        ..lineTo(-6, -1)
        ..close();
    case SongWorldTheme.quietLove:
      for (var i = 0; i < 5; i++) {
        final angle = 2 * math.pi * i / 5;
        final left = Offset.fromDirection(angle - .67, 11);
        final right = Offset.fromDirection(angle + .67, 11);
        path.cubicTo(left.dx, left.dy, right.dx, right.dy, 0, 0);
      }
      return path..addOval(Rect.fromCircle(center: Offset.zero, radius: 2.5));
    case SongWorldTheme.dawn:
      for (var i = 0; i < 16; i++) {
        final p = Offset.fromDirection(i * math.pi / 8, i.isEven ? 9 : 5);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      return path..close();
    case SongWorldTheme.lost:
      return path
        ..moveTo(0, -9)
        ..lineTo(7, -4)
        ..lineTo(4, 5)
        ..lineTo(1, 5)
        ..lineTo(0, 9)
        ..lineTo(-1, 5)
        ..lineTo(-4, 5)
        ..lineTo(-7, -4)
        ..close();
  }
}

extension _Letter on LoveEffects {
  // 两段贝塞尔预采样。左右共用一条曲线，不逐帧创建 PathMetric。
  static final _points = List<Offset>.generate(45, (i) {
    final t = i <= 22 ? i / 22 : (i - 22) / 22;
    final u = 1 - t;
    if (i <= 22) {
      return Offset(
        88 * t * u * u + 393 * t * t * u + 131 * t * t * t,
        103 * u * u * u + 210 * t * u * u + 75 * t * t * u - 43 * t * t * t,
      );
    }
    return Offset(
      131 * u * u * u + 393 * t * u * u + 153 * t * t * u,
      -43 * u * u * u - 318 * t * u * u - 405 * t * t * u - 62 * t * t * t,
    );
  }, growable: false);

  void _writeHeart(Canvas c, double head, double t, double a) {
    final length = head * (_points.length - 1);
    final stop = length.floor();
    final end = stop < _points.length - 1
        ? Offset.lerp(_points[stop], _points[stop + 1], length - stop)!
        : _points.last;
    _trace.reset();
    _trace.moveTo(_points.first.dx, _points.first.dy);
    for (var i = 1; i <= stop; i++) {
      final p = _points[i];
      _trace.lineTo(p.dx, p.dy);
    }
    _trace.lineTo(end.dx, end.dy);
    _thread(c, _trace, a);
    c.save();
    c.scale(1.072, 1.082);
    _stroke(c, _trace, _pearl, 1.2, a * .79);
    c.restore();
    for (var i = 3; i <= stop; i += 3) {
      final p = _points[i];
      final brightness = a * _ease((length - i) / 2);
      final pulse = .5 + .5 * math.cos(16 * t - i * .7);
      if (i % 12 == 0) {
        _token(c, p, 7 + 2 * pulse, .38 * math.sin(i + 6 * t), brightness);
      } else {
        _star(c, p, 4 + 6 * pulse, brightness);
      }
    }
    _star(c, end, 18 * (1 - _ease((t - .55) * 6)), a);
  }

  static final _petal = Path()
    ..moveTo(0, 9)
    ..cubicTo(-2, 7, -12, -13, 0, -6)
    ..cubicTo(10, -14, 6, 6, 0, 9);
  static final _vein = Path()
    ..moveTo(0, 7)
    ..quadraticBezierTo(2, 1, 0, -5);

  void _petalRain(Canvas c, double side, double t, double a) {
    for (var i = 0; i < 9; i++) {
      final u = ((t - i * .034) / .73).clamp(0.0, 1.0);
      final phase = i * 4.26 + side;
      final opacity = a * _ease(u * 6) * _ease((1 - u) * 5);
      if (opacity < .01) continue;
      final x = 47 + (i * 47) % 102 + 12 * math.sin(7 * u + phase);
      final y = -107 + (i * 23) % 55 + 168 * u * u;
      final size = .65 + .13 * (i % 4);
      c.save();
      c.translate(x, y);
      c.rotate(phase + 3 * u);
      c.scale(size * (.26 + .74 * math.cos(phase + 5 * u).abs()), size);
      c.drawPath(_petal, _silk..color = _white.withValues(alpha: opacity));
      _stroke(c, _petal, _white, 1.3, opacity);
      _stroke(c, _vein, _rose, 1.5, opacity * .78);
      c.restore();
      _dot(c, Offset(x + 10, y - 7), 2, _pearl, opacity);
    }
  }
}

extension _Butterflies on LoveEffects {
  Offset _position(double side, double t) {
    final u = _ease(t / .56);
    final rise = _ease((t - .59) / .41);
    final x = side * (141 - 119 * u + 11 * rise) + 43 * rise;
    final y = 21 - 36 * u + 41 * math.sin(2 * math.pi * u) * side - 73 * rise;
    return Offset(x, y);
  }

  void _flight(Canvas c, double side, double t, double a) {
    final at = _position(side, t);
    final trail = _ease((1 - t) * 2.1);
    _trace.reset();
    for (var i = 0; i <= 16; i++) {
      final p = _position(side, math.max(0.0, t - .024 * (16 - i)));
      if (i == 0) {
        _trace.moveTo(p.dx, p.dy);
      } else {
        _trace.lineTo(p.dx, p.dy);
      }
      if (i % 3 == 1 && p != at) {
        _star(c, p.translate(0, 9 * math.sin(i + 16 * t)), i * .53, a * trail);
      }
    }
    _thread(c, _trace, a * trail * .78);
    _glow(c, at, 41, 36, a * .76);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(-side * (.52 + .16 * math.sin(t * 23)));
    final flap = .66 + .34 * math.cos(t * 38 + side * .5);
    for (final sign in _sides) {
      c.save();
      c.scale(sign * flap, 1);
      _wing(c, side < 0 ? _tinted : _warm, a);
      c.restore();
    }
    _stroke(c, _body, _theme.dark, 4.2, a);
    _stroke(c, _body, _pearl, 2.1, a);
    _dot(c, const Offset(0, -5), 2.7, _white, a);
    c.restore();
  }

  static final _wingShape = Path()
    ..moveTo(0, 2)
    ..cubicTo(4, -10, 24, -27, 25, -14)
    ..quadraticBezierTo(24, -2, 13, 2)
    ..cubicTo(26, 15, 6, 23, 0, 2)
    ..close();
  static final _veins = Path()
    ..moveTo(0, 2)
    ..quadraticBezierTo(12, -4, 21, -13)
    ..moveTo(0, 2)
    ..quadraticBezierTo(9, 0, 14, 2)
    ..moveTo(0, 2)
    ..quadraticBezierTo(8, 6, 11, 13);
  static final _body = Path()
    ..moveTo(0, -4)
    ..lineTo(0, 9);
  static final _feelers = Path()
    ..moveTo(0, -5)
    ..quadraticBezierTo(0, -13, 6, -14);

  void _wing(Canvas c, Paint dye, double a) {
    _stroke(c, _feelers, _white, 1.2, a);
    _stroke(c, _wingShape, _theme.dark, 3.4, a * .6);
    c.drawPath(_wingShape, dye..color = _white.withValues(alpha: a));
    _stroke(c, _wingShape, _white, 1.5, a);
    _stroke(c, _veins, _pearl, 1.1, a * .87);
    _dot(c, const Offset(19, -11), 2.6, _white, a);
    _dot(c, const Offset(21, -6), 1.2, _pearl, a);
    _dot(c, const Offset(12, 10), 1.8, _white, a);
  }

  void _answer(Canvas c, double t, double a) {
    final spread = t * (2 - t);
    final alpha = a * _ease(t * 7);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 + .45 * t;
      final p = Offset(
        111 * spread * math.cos(angle),
        -12 + 85 * spread * math.sin(angle),
      );
      if (i % 3 == 0) {
        _token(c, p, 8, .5 * math.sin(angle), alpha);
      } else {
        _star(c, p, 14 - 6 * t, alpha);
      }
    }
    c.save();
    c.translate(0, -10 - 19 * t);
    c.scale(.8 + 1.22 * math.sin(math.pi * t));
    _glow(c, Offset.zero, 23, 21, alpha * .85);
    _stroke(c, _heart, _white, 1.9, alpha);
    c.drawPath(_heart, _solid..color = _rose.withValues(alpha: alpha));
    _dot(c, const Offset(-4, -4), 1.65, _white, alpha);
    c.restore();
  }
}
