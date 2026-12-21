import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';
import 'package:macaron_girlfriend_run/game/render/song_sky.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

/// 日常的光停在脚边或刚接住的物件上。章节决定光色，跑者决定印记。
class RunLightArt {
  RunLightArt(this.ink, this.theme);
  final LightInk ink;
  final SongWorldTheme theme;
  late final _silk = LoveSilk(ink.role);
  PaperDuet? _birds;
  late final _tint = Color.lerp(theme.light, LightInk.ivory, .52)!;
  final _path = Path();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  double _fade(double t) => math.sin(t * math.pi);

  void footstep(Canvas c, double t) {
    final a = _fade(t);
    if (theme == SongWorldTheme.firstLove ||
        theme == SongWorldTheme.reflection) {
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
    if (t <= 0 || t >= 1 || !t.isFinite) return;
    // 起跳时风向上卷，落回地面后光沿路面散开，花瓣比波纹慢半拍。
    final spread = t * (2 - t);
    final a = math.min(1.0, t * 9) * (1 - t * t);
    final radius = 9 + spread * (rising ? 42 : 79);
    _silk.halo(c, const Offset(0, -5), radius * 1.4, a, aspect: .22);
    _ripple(c, radius, -6, a);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final lift = (rising ? 72 * spread : 17 * _fade(t)) * (side < 0 ? 1 : .8);
      final x = rising ? radius * (1 - .36 * t) : radius;
      final tip = Offset(x, -6 - lift);
      _path
        ..reset()
        ..moveTo(6, -5)
        ..cubicTo(radius * .5, -6, radius * 1.15, -6 - lift * .3, x, tip.dy);
      ink.thread(c, _path, ink.color, 1.6, a * .86);
      _silk.glint(c, tip, 9 * a, a);
      final flake = tip.translate(0, -5 * a);
      WinterLights.snowflake(c, flake, 10 * a, t * 1.7, a);
      for (var i = 0; i < 3; i++) {
        final u = ((t - i * .055) / (1 - i * .055)).clamp(0.0, 1.0);
        final turn = 4 * u + side * 1.2 + i * 2.4;
        final reach = (rising ? 45 : 88) - i * 13;
        final width = 7 + reach * u * (2 - u) + 9 * math.sin(turn) * u;
        final rise = (rising ? 80 : 41) - i * 10 + 4 * side;
        final height = rise * u * (rising ? 1.35 - .4 * u : 3.4 - 3.1 * u);
        final size = (9 - i * 1.3) * math.min(1.0, u * 6);
        _silk.petal(
          c,
          Offset(width, -6 - height),
          size,
          turn,
          math.cos(turn),
          a,
        );
      }
      c.restore();
    }
  }

  void meet(Canvas c, double t) {
    if (t <= 0 || t >= 1 || !t.isFinite) return;
    final birds = _birds ??= PaperDuet();
    final size = math.min(1.0, math.min(t * 5, (1 - t) * 6));
    final distance = 153 * (1 - t) * (1 - t) + 20 * size;
    for (final side in const [-1.0, 1.0]) {
      final rose = side > 0;
      final y = (rose ? 23 : -23) * _fade(t) + 12 * (1 - t);
      c.save();
      c.translate(side * distance, y);
      c.scale(-side, 1);
      c.rotate((rose ? 1 : -1) * .38 * math.cos(t * math.pi));
      birds.paint(
        c,
        Offset.zero,
        t * 1.6 + (rose ? .55 : 0),
        scale: .81 * size,
        paired: false,
        rose: rose,
      );
      c.restore();
    }
    final join = ((t - .63) / .37).clamp(0.0, 1.0);
    _silk.glint(c, Offset.zero, 17 * join, join);
  }

  void flower(Canvas c, double t) {
    if (t < 0 || t >= 1 || !t.isFinite) return;
    final open = 1 - math.pow(1 - math.min(1, t * 3.6), 3).toDouble();
    final drift = ((t - .27) / .73).clamp(0.0, 1.0);
    final at = Offset(0, -19 * t);
    _silk.glint(c, at, 17, 1 - open);
    _silk.bloom(c, at, 31, open, drift * drift);
    for (var i = 0; i < 6; i++) {
      final offset = Offset.fromDirection(
        i * math.pi / 3 + .5 * t,
        21 + 43 * t,
      );
      WinterLights.snowflake(c, at + offset, 8 * _fade(t), t + i, _fade(t));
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
        c.drawRect(
          edge,
          _stroke
            ..color = LightInk.ivory.withValues(alpha: a * .66)
            ..strokeWidth = 1.45,
        );
        ink.spark(
          c,
          Offset.lerp(edge.bottomLeft, edge.topRight, t)!,
          7 * a,
          a,
          .1,
        );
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
      final outside = Offset(side * (20 + 45 * t), -12 - 14 * a);
      WinterLights.snowflake(c, outside, 8 * a, side * t * 1.35, a);
      WinterLights.glint(c, outside.translate(-side * 11, 9), 5 * a, a);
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

  void dispose() {
    _birds?.dispose();
    _silk.dispose();
    ink.dispose();
  }
}
