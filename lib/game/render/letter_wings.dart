import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 纸鸟借给主角的羽翼。起飞跟随背部，落地的花留在原地。
/// 两种动作都由调用方传入进度，绘制不依赖帧率或历史帧。
class LetterWings {
  LetterWings(SongWorldTheme theme) : _tint = theme.light, _shade = theme.dark {
    _feather.shader = Gradient.linear(
      const Offset(10, 11),
      const Offset(95, -24),
      [theme.light, _pearl, Color.lerp(_gold, theme.light, .43)!, _white],
      const [0, .5, .73, 1],
    );
    _glow.shader = Gradient.radial(
      Offset.zero,
      1,
      [
        _pearl,
        _gold.withValues(alpha: .76),
        _tint.withValues(alpha: .5),
        _tint.withValues(alpha: 0),
      ],
      const [0, .23, .57, 1],
    );
  }

  static const _gold = Color(0xffffc362);
  static const _pearl = Color(0xfffff3ce);
  static const _white = Color(0xfffffff9);
  final Color _tint;
  final Color _shade;
  final _glow = Paint();
  final _feather = Paint();
  final _fill = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static final _plume = Path()
    ..moveTo(0, 0)
    ..cubicTo(22, -30, 53, -7, 100, -28)
    ..quadraticBezierTo(86, -5, 62, 2)
    ..lineTo(69, 2)
    ..cubicTo(48, 14, 18, 20, 0, 0);
  static final _vein = Path()
    ..moveTo(10, 2)
    ..quadraticBezierTo(63, -2, 92, -22)
    ..moveTo(47, -3)
    ..lineTo(58, -10)
    ..moveTo(68, -10)
    ..lineTo(77, -10);
  static final _filigree = Path()
    ..moveTo(0, 2)
    ..cubicTo(22, -49, 42, -13, 94, -42)
    ..cubicTo(75, -16, 41, -12, 36, 0)
    ..cubicTo(31, 12, 56, 7, 48, -3);
  static final _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.08, -.08, .79, 0)
    ..quadraticBezierTo(.08, .08, 0, 1)
    ..quadraticBezierTo(-.08, .08, -.79, 0)
    ..quadraticBezierTo(-.08, -.08, 0, -1);
  static final _petal = Path()
    ..moveTo(0, 0)
    ..cubicTo(2, -32, 44, -19, 65, -8)
    ..quadraticBezierTo(72, -4, 62, 0)
    ..quadraticBezierTo(72, 4, 65, 8)
    ..cubicTo(44, 19, 2, 32, 0, 0);

  void unfold(Canvas canvas, Offset feet, double t) {
    if (t <= 0 || t >= 1) return;
    final opening = math.min(1.0, t * 4.5);
    final spread = 1 - (1 - opening) * (1 - opening);
    final alpha = math.min(1.0, math.min(t * 12, (1 - t) * 3.3));
    // 羽根先抬、羽尖稍后下压，末段朝上收拢，让落点显露出来。
    final tilt = -.1 + .22 * math.sin(8 * t - 2.15) - .14 * (1 - spread);
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(feet.dx + 18 * side, feet.dy - 42);
      canvas.scale(side * (.43 + 1.18 * spread), .62 + .77 * spread);
      canvas.rotate(tilt);
      _fan(canvas, t, spread, alpha);
      canvas.restore();
    }
  }

  void _fan(Canvas canvas, double t, double spread, double alpha) {
    canvas.save();
    canvas.translate(54, -21);
    canvas.scale(86, 66);
    canvas.drawCircle(
      Offset.zero,
      1,
      _glow..color = _white.withValues(alpha: .78 * alpha),
    );
    canvas.restore();
    for (var i = 5; i >= 0; i--) {
      canvas.save();
      canvas.rotate(-.32 + .183 * i * spread + .06 * math.sin(t * 11 - i * .5));
      canvas.scale(1.26 - i * i * .027, 1 - i * .044);
      _pinion(canvas, alpha);
      canvas.restore();
    }
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.rotate(-.17 + .28 * i);
      canvas.scale(.74 - i * .13, .81);
      _pinion(canvas, alpha);
      canvas.restore();
    }
    _shine(canvas, _filigree, alpha);
    _glint(canvas, const Offset(44, 1), 8, alpha);
    for (var i = 0; i < 6; i++) {
      final p = (t * 1.8 + i * .38) % 1;
      final phase = math.sin(math.pi * p);
      final point = Offset(
        61 + 13 * i + 18 * p,
        -68 + 15 * ((i * 3) % 7) - 18 * p,
      );
      _glint(canvas, point, (6 + (i % 3) * 3) * phase, alpha * phase);
    }
  }

  void _pinion(Canvas canvas, double alpha) {
    _line
      ..strokeWidth = 3.8
      ..color = _shade.withValues(alpha: alpha * .66);
    canvas.drawPath(_plume, _line);
    canvas.drawPath(_plume, _feather..color = _white.withValues(alpha: alpha));
    _line
      ..strokeWidth = 1.65
      ..color = _white.withValues(alpha: alpha);
    canvas.drawPath(_plume, _line);
    canvas.drawPath(_vein, _line..color = _tint.withValues(alpha: .84 * alpha));
  }

  void _shine(Canvas canvas, Path path, double alpha) {
    for (final (width, tint, opacity) in [
      (8.0, _tint, .28),
      (4.2, _gold, .94),
      (1.8, _white, 1.0),
    ]) {
      _line
        ..strokeWidth = width
        ..color = tint.withValues(alpha: opacity * alpha);
      canvas.drawPath(path, _line);
    }
  }

  void _glint(Canvas canvas, Offset p, double size, double alpha) {
    if (size < .4) return;
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.scale(size);
    canvas.drawCircle(
      Offset.zero,
      1,
      _glow..color = _white.withValues(alpha: alpha),
    );
    canvas.drawPath(_star, _fill..color = _white.withValues(alpha: alpha));
    canvas.restore();
  }

  /// 触地点先开一轮金边花，随后飞羽受重力回落。光环压扁在落脚面上。
  void impact(Canvas canvas, Offset at, double t) {
    if (t <= 0 || t >= 1) return;
    final reach = 1 - (1 - t) * (1 - t) * (1 - t);
    final alpha = math.min(1.0, math.min(t * 20, (1 - t) * 1.6));
    canvas.save();
    canvas.translate(at.dx, at.dy);
    _rosette(canvas, reach, alpha * (1 - t * t));
    for (final sign in const [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(sign, 1);
      for (var i = 0; i < 4; i++) {
        final sway = math.sin(i * 4 + sign + 7 * t);
        final x = (39 + 24 * i + 8 * sway) * reach;
        final y = -(340 - 46 * i + 30 * sway) * t + 226 * t * t;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(-1.2 + .33 * i + 2.3 * t + sway * .63);
        canvas.scale(.26 - .025 * i, .34);
        _pinion(canvas, alpha);
        canvas.restore();
        _glint(canvas, Offset(x - 5, y), 11 - 4 * t, alpha);
        _glint(canvas, Offset(x + 12, y * .8 - 21), 6, alpha);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _rosette(Canvas canvas, double reach, double alpha) {
    canvas.save();
    canvas.scale(.15 + reach, .11 + .36 * reach);
    canvas.save();
    canvas.scale(110);
    canvas.drawCircle(
      Offset.zero,
      1,
      _glow..color = _white.withValues(alpha: alpha),
    );
    canvas.restore();
    for (var i = 0; i < 10; i++) {
      canvas.rotate(math.pi / 5);
      canvas.drawPath(
        _petal,
        _fill..color = _tint.withValues(alpha: alpha * .65),
      );
      _line
        ..color = _pearl.withValues(alpha: alpha)
        ..strokeWidth = 2.6;
      canvas.drawPath(_petal, _line);
      _glint(canvas, const Offset(91, 0), 11, alpha);
    }
    _shine(canvas, _ring, alpha);
    canvas.restore();
    _glint(canvas, Offset.zero, 48 * (1 - reach), alpha);
  }

  static final _ring = Path()
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 79));
}
