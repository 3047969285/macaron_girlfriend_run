import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';

/// 起舞在脚下展开，收翼时镜头内的两束烟火会合成心形。所有绘制只依赖当前时间。
class LoveCrescendo {
  LoveCrescendo(PlayerRole role) : ink = LightInk(role) {
    _petalPaint.shader = Gradient.linear(
      const Offset(-10, 0),
      const Offset(10, 2),
      [const Color(0xffbd235d), _rose, _cream],
      const [0, .6, 1],
    );
  }

  final LightInk ink;
  final _petalPaint = Paint();
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final _arc = Path();
  final _thread = Path();
  static const _cream = Color(0xfffffff0);
  static const _gold = Color(0xffffd577);
  static const _rose = Color(0xffff588c);
  static const _sides = [-1.0, 1.0];
  static final _petal = Path()
    ..moveTo(-11, 1)
    ..cubicTo(-4, -6, 9, -10, 8, -2)
    ..quadraticBezierTo(15, 4, 6, 6)
    ..quadraticBezierTo(-2, 8, -11, 1);
  static final _vein = Path()
    ..moveTo(-9, 1)
    ..quadraticBezierTo(2, 3, 8, -2);

  void dispose() {
    ink.dispose();
    _petalPaint.shader?.dispose();
  }

  /// 圆环随三拍起伏。两股光带沿各自的轨道从脚边往上盘旋。
  void dance(Canvas c, double phase) {
    final open = 1 - math.pow(1 - (phase * 4).clamp(0.0, 1.0), 3);
    final pulse = math.sin(phase * math.pi * 6);
    final reach = (.3 + .7 * open) * (1 + .045 * pulse);
    c.save();
    c.translate(0, -7);
    c.scale(reach);
    c.save();
    c.scale(1, .21);
    ink.glow(c, Offset.zero, 170, .75);
    c.restore();
    final ring = Rect.fromCenter(center: Offset.zero, width: 281, height: 36);
    _arc.reset();
    _arc.addOval(ring);
    ink.thread(c, _arc, ink.second, 3.4, .95);
    _arc.reset();
    for (var k = 0; k < 8; k++) {
      _arc.addArc(ring.inflate(6), k * math.pi / 4 + phase * 3, .52);
    }
    ink.thread(c, _arc, ink.color, 2.2, .75);
    for (var i = 0; i < 18; i++) {
      final angle = i * math.pi / 9 - phase * math.pi * 2;
      final at = Offset(119 * math.cos(angle), 15 * math.sin(angle));
      ink.spark(c, at, i % 3 == 0 ? 11 : 4, .96, angle);
    }
    for (final side in _sides) {
      c.save();
      c.scale(side, 1);
      _spiral(c, phase);
      c.restore();
    }
    c.restore();
  }

  void _spiral(Canvas c, double phase) {
    _arc.reset();
    final spin = phase * math.pi * 3;
    for (var i = 0; i <= 28; i++) {
      final t = i / 28;
      final angle = spin + t * 4.7;
      final x = math.sin(angle) * (132 - 41 * t);
      final y = 15 * math.cos(angle) - 114 * t;
      if (i == 0) {
        _arc.moveTo(x, y);
      } else {
        _arc.lineTo(x, y);
      }
      if (i % 4 == 0) {
        ink.spark(c, Offset(x, y), 4 + 12 * t * t, .88, 0);
      }
      final drift = (phase * 1.5 + i * .37) % 1;
      final at = Offset(x + 12 * math.cos(i * 7), y - 29 * drift);
      c.drawCircle(
        at,
        2.3 * math.sin(drift * math.pi),
        _fill..color = i.isEven ? _gold : _cream,
      );
    }
    ink.thread(c, _arc, ink.color, 3, .85);
  }

  // 两段贝塞尔按弧长只采样一次，两道光从心尖向上爬升，在中间汇合。
  static final _heart = _sampleHeart();
  static List<Offset> _sampleHeart() {
    final path = Path()
      ..moveTo(0, 193)
      ..cubicTo(66, 134, 309, 82, 309, -63)
      ..cubicTo(309, -212, 114, -248, 0, -109);
    final curve = path.computeMetrics().first;
    return List.generate(
      81,
      (i) => curve.getTangentForOffset(curve.length * i / 80)!.position,
    );
  }

  /// 老镜头有超宽横屏和竖屏旋转两种模式，按实际画面比例适配，预留顶栏和落点。
  void paintFinale(Canvas c, Rect view, double seconds) {
    if (view.isEmpty ||
        !view.isFinite ||
        !seconds.isFinite ||
        seconds <= 0 ||
        seconds >= 2.55) {
      return;
    }
    final width = math.min(view.width * .715, view.height * 1.44);
    final height = math.min(view.height * .64, width * .84);
    final sx = width / 618;
    final sy = height / 386;
    final frame = Size(view.width / sx, view.height / sy);
    final progress = (seconds / .81).clamp(0.0, 1.0);
    final count = (progress * (_heart.length - 1)).floor();
    final alpha = ((2.02 - seconds) / .36).clamp(0.0, 1.0);
    c.save();
    // 先抵消镜头，而后在局部坐标布局，长地图末段也不会因大数取整抖动。
    c.translate(view.left, view.top);
    c.clipRect(Offset.zero & view.size);
    c.translate(view.width * .5, view.height * .44);
    c.scale(sx, sy);
    for (final side in _sides) {
      c.save();
      c.scale(side, 1);
      if (alpha > 0) _traceHeart(c, count, seconds, alpha);
      _shower(c, frame, seconds, side);
      c.restore();
    }
    if (seconds > .76 && seconds < 1.55) {
      final shine = math.sin((seconds - .76) / .79 * math.pi);
      ink.spark(c, _heart.last, 42 * shine, shine, 0);
    }
    c.restore();
  }

  void _traceHeart(Canvas c, int count, double t, double alpha) {
    _arc.reset();
    _thread.reset();
    _arc.moveTo(_heart.first.dx, _heart.first.dy);
    _thread.moveTo(_heart.first.dx, _heart.first.dy);
    for (var i = 1; i <= count; i++) {
      final p = _heart[i];
      final sway = i * .28 - t * 7;
      _arc.lineTo(p.dx, p.dy);
      _thread.lineTo(p.dx + 12 * math.sin(sway), p.dy + 12 * math.cos(sway));
    }
    _stroke.color = ink.second.withValues(alpha: .28 * alpha);
    c.drawPath(_arc, _stroke..strokeWidth = 34);
    _stroke.color = _rose.withValues(alpha: .86 * alpha);
    c.drawPath(_arc, _stroke..strokeWidth = 21);
    _stroke.color = _gold.withValues(alpha: alpha);
    c.drawPath(_arc, _stroke..strokeWidth = 14);
    _stroke.color = ink.color.withValues(alpha: alpha);
    c.drawPath(_arc, _stroke..strokeWidth = 9);
    _stroke.color = _cream.withValues(alpha: alpha);
    c.drawPath(_arc, _stroke..strokeWidth = 4);
    ink.thread(c, _thread, _gold, 2.75, alpha);
    for (var i = 0; i <= count; i++) {
      final seed = i * 2.382;
      final burn = (t * 1.42 + i * .617) % 1;
      final p = _heart[i].translate(
        (22 + 35 * burn) * math.sin(seed),
        (15 + 35 * burn) * math.cos(seed),
      );
      final flare = alpha * math.sin(burn * math.pi);
      if (i % 5 == 0) {
        ink.spark(c, p, 6 + 11 * flare, flare, seed);
      } else {
        final color = i.isEven ? _gold : _cream;
        c.drawCircle(
          p,
          1.4 + flare * 2.8,
          _fill..color = color.withValues(alpha: flare),
        );
      }
    }
    final head = _heart[count];
    ink.glow(c, head, 60, alpha);
    ink.spark(c, head, 28, alpha, t * 3);
  }

  /// 轮廓里的花瓣在第二小节向外扬起。另有高处落花，让宽屏两侧也有前景。
  void _shower(Canvas c, Size frame, double t, double side) {
    final fade = ((2.55 - t) / .45).clamp(0.0, 1.0);
    for (var i = 0; i < 40; i++) {
      final birth = .82 * i / 40;
      if (birth > t) break;
      final seed = i * 2.382 + side;
      final wind = math.cos(seed);
      final age = math.max(0.0, t - 1.34 - .18 * wind);
      final point = _heart[2 * i + 1].translate(
        (26 + frame.width * age * .17) * wind +
            15 * math.sin(seed + t * 3) +
            62 * age,
        23 * math.sin(seed) + age * (253 * age - 106 - 89 * wind),
      );
      final opacity = fade * ((t - birth) * 10).clamp(0.0, 1.0);
      _flake(
        c,
        point,
        frame,
        turn: seed + t * (1 + wind),
        opacity: opacity,
        scale: .76 + .30 * wind,
        emblem: i % 7 == 4,
      );
    }
    if (t < 1.09) return;
    for (var i = 0; i < 41; i++) {
      final seed = i * 2.621 + side;
      final age = t - 1.09 - (i * .377 % .64);
      if (age <= 0) continue;
      final p = Offset(
        (i + .5) * frame.width / 82 + 39 * math.cos(age * 4 + seed),
        frame.height * (-.47 + age * (.56 + .34 * math.cos(seed))),
      );
      final size = 1.1 + .64 * math.sin(seed + age * 2);
      _flake(
        c,
        p,
        frame,
        turn: seed + age * 4,
        opacity: fade * .92,
        scale: size,
        emblem: false,
      );
    }
  }

  void _flake(
    Canvas c,
    Offset p,
    Size frame, {
    required double turn,
    required double scale,
    required double opacity,
    required bool emblem,
  }) {
    // 保留中间题字与文字外发光的空间。
    if (p.dx.abs() < frame.width * .228 && p.dy.abs() < frame.height * .121) {
      return;
    }
    if (emblem) {
      ink.seal(c, p, scale * 12, turn, opacity);
      return;
    }
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(turn);
    c.scale(scale, scale * (.7 + .35 * math.cos(2 * turn)));
    _petalPaint.color = _cream.withValues(alpha: opacity);
    c.drawPath(_petal, _petalPaint);
    _stroke.color = _cream.withValues(alpha: opacity);
    c.drawPath(_petal, _stroke..strokeWidth = 1.25);
    c.drawPath(_vein, _stroke..strokeWidth = .8);
    c.restore();
  }
}
