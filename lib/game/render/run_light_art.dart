import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';

/// 日常的光停在脚边或刚接住的物件上。章节决定光色，跑者决定印记。
class RunLightArt {
  RunLightArt(this.ink, this.theme);
  final LightInk ink;
  final SongWorldTheme theme;
  late final _tint = Color.lerp(theme.light, LightInk.ivory, .52)!;
  final _path = Path();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  double _fade(double t) => math.sin(t * math.pi);

  void footstep(Canvas c, double t) {
    final a = _fade(t);
    if (theme == SongWorldTheme.firstLove || theme == SongWorldTheme.reflection) {
      _ripple(c, 5 + t * 23, -2, .65 * a);
      return;
    }
    final p = Offset(-14 * t, -3 - 9 * a);
    ink.spark(c, p, 3.5 * a, a * .78, t);
  }

  void _ripple(Canvas c, double radius, double y, double alpha) {
    final oval = Rect.fromCenter(
      center: Offset(0, y),
      width: 2 * radius,
      height: radius * .23,
    );
    _stroke
      ..strokeWidth = 1.5
      ..color = _tint.withValues(alpha: alpha);
    c.drawArc(oval, .24, math.pi * .83, false, _stroke);
    c.drawArc(oval, 3.5, math.pi * .72, false, _stroke..strokeWidth = .85);
  }

  void ring(Canvas c, double t, {required bool rising}) {
    final a = _fade(t);
    final r = 8 + t * (2 - t) * (rising ? 37 : 58);
    _ripple(c, r, -4, .84 * a);
    for (final side in const [-1.0, 1.0]) {
      final top = Offset(r * side * .78, -6 - a * (rising ? 18 : 7));
      ink.glow(c, top, 8 * a, .55 * a);
    }
  }

  void pluck(Canvas c, double t) {
    final a = _fade(t);
    final at = Offset(-23 - t * 9, -4 - t * 38);
    ink.glow(c, at, 19 * a, .68 * a);
    switch (theme) {
      case SongWorldTheme.firstLove:
        // 一线反光像从相纸上掠过，位置始终在脸的后方。
        final edge = Rect.fromCenter(center: at, width: 20, height: 23);
        c.save();
        c.translate(at.dx, at.dy);
        c.rotate(-.16);
        c.translate(-at.dx, -at.dy);
        c.drawRect(edge, _stroke..color = LightInk.ivory.withValues(alpha: a * .66)
          ..strokeWidth = 1.45);
        ink.spark(c, Offset.lerp(edge.bottomLeft, edge.topRight, t)!, 7 * a, a, .1);
        c.restore();
      case SongWorldTheme.reflection:
        _ripple(c, 9 + 21 * t, at.dy, a);
        ink.spark(c, at, 6 * a, a, 0);
      case SongWorldTheme.whiteHorse:
      case SongWorldTheme.quietLove:
      case SongWorldTheme.dawn:
      case SongWorldTheme.lost:
        ink.seal(c, at, 9 * a, .42 * t - .18, a * .85);
    }
  }

  void impact(Canvas c, double t) {
    final a = _fade(t);
    final reach = 13 + 25 * t;
    for (final side in const [-1.0, 1.0]) {
      _path
        ..reset()
        ..moveTo(10 * side, 0)
        ..quadraticBezierTo(24 * side, -4, reach * side, -19 * a);
      ink.thread(c, _path, _tint, 1.15, a * .63);
    }
  }

  void glimmer(Canvas c, double t) {
    final a = _fade(t);
    final tip = Offset(44 * t - 22, -12 * a);
    _path
      ..reset()
      ..moveTo(-22, 0)
      ..quadraticBezierTo(tip.dx - 10, tip.dy, tip.dx, tip.dy);
    ink.thread(c, _path, _tint, 1, .4 * a);
    ink.spark(c, tip, 7 * a, a * .86, t * .45);
  }
}
