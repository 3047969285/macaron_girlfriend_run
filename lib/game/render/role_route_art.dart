import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 支路的台面和信物各录制一次。台面以实际落脚点正中为原点。
class RoleRouteArt {
  RoleRouteArt(this.role, this.light);

  final PlayerRole role;
  final Color light;
  final _paint = Paint();
  Picture? _deck;
  Picture? _charm;

  static const _cream = Color(0xfffff5df);
  static const _gold = Color(0xfffbc673);
  static const _blue = Color(0xff3e6386);
  static const _rose = Color(0xff983f60);
  static const _jam = Color(0xff784172);

  Picture _record(void Function(Canvas) paint) {
    final recording = PictureRecorder();
    paint(Canvas(recording));
    return recording.endRecording();
  }

  void dispose() {
    _deck?.dispose();
    _charm?.dispose();
  }

  void platform(Canvas c, Offset anchor, {required bool open}) {
    c.save();
    c.translate(anchor.dx, anchor.dy);
    if (open) {
      c.drawPicture(_deck ??= _record(_surface));
    } else {
      for (var x = -40.0; x <= 40; x += 10) {
        c.drawCircle(Offset(x, 0), 2, _paint..color = _cream);
      }
      c.drawOval(const Rect.fromLTWH(-10, 2, 20, 9), _paint..color = _rose);
    }
    c.restore();
  }

  void charm(Canvas c, Offset anchor, double phase, {required bool open}) {
    c.save();
    c.translate(anchor.dx, anchor.dy + 4 * math.sin(phase));
    final size = open ? 1.0 : .60;
    c.scale(size);
    c.rotate(.085 * math.sin(phase * .7));
    c.drawPicture(_charm ??= _record(_keepsake));
    if (open) {
      c.translate(21, -14);
      c.scale(1 + .32 * math.cos(phase * 2));
      c.drawOval(
        const Rect.fromLTWH(-1.4, -7, 2.8, 14),
        _paint..color = _cream,
      );
      c.drawOval(const Rect.fromLTWH(-5, -1.2, 10, 2.4), _paint);
    }
    c.restore();
  }

  void _surface(Canvas c) {
    final ink = switch (role) {
      PlayerRole.boyfriend => _blue,
      PlayerRole.girlfriend => _rose,
      PlayerRole.lumei => _jam,
    };
    c.drawOval(
      const Rect.fromLTWH(-42, 7, 84, 14),
      _paint..color = ink.withAlpha(100),
    );
    switch (role) {
      case PlayerRole.boyfriend:
        _paper(c);
      case PlayerRole.girlfriend:
        _petals(c);
      case PlayerRole.lumei:
        _candy(c);
    }
    final edge = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-48, -2, 96, 6),
      const Radius.circular(3),
    );
    c.drawRRect(edge, _paint..color = ink);
    c.drawRRect(edge.deflate(1.25), _paint..color = _cream);
    c.drawRRect(edge.deflate(2.5), _paint..color = light);
  }

  void _paper(Canvas c) {
    final hull = Path()
      ..moveTo(-48, 0)
      ..lineTo(48, 0)
      ..lineTo(5, 15)
      ..lineTo(-14, 28)
      ..lineTo(-9, 15)
      ..close();
    c.drawPath(hull, _paint..color = _blue);
    final wing = Path()
      ..moveTo(-42, 2)
      ..lineTo(40, 2)
      ..lineTo(1, 14)
      ..close();
    c.drawPath(wing, _paint..color = const Color(0xffecfbff));
    final crease = Path()
      ..moveTo(-10, 15)
      ..lineTo(39, 2)
      ..lineTo(-3, 12)
      ..lineTo(-11, 24)
      ..close();
    c.drawPath(crease, _paint..color = const Color(0xff7cbbd0));
    c.drawCircle(const Offset(-8, 8), 4.5, _paint..color = _blue);
    c.drawCircle(const Offset(-8, 8), 3, _paint..color = _gold);
    for (var i = 0; i < 2; i++) {
      final wind = Path()
        ..moveTo(-50 + i * 6, 13 + i * 5)
        ..relativeQuadraticBezierTo(13, -3, 27, 1)
        ..relativeQuadraticBezierTo(-14, -1, -27, -1);
      c.drawPath(wind, _paint..color = _cream);
    }
  }

  void _petals(Canvas c) {
    for (var i = -3; i <= 3; i++) {
      c.save();
      c.translate(i * 8.0, 5);
      c.rotate(-.34 * i);
      final leaf = Rect.fromLTWH(-11, -4, 22, 25 - i.abs() * 1.5);
      c.drawOval(leaf, _paint..color = _rose);
      c.drawOval(
        leaf.deflate(1.6),
        _paint
          ..color = i.isEven
              ? const Color(0xffff9da0)
              : const Color(0xffe35e85),
      );
      c.drawOval(leaf.deflate(5), _paint..color = const Color(0x70fff3bf));
      c.restore();
    }
    for (var i = -2; i <= 2; i++) {
      c.drawCircle(
        Offset(i * 8.0, 8 - i.abs() * 1.1),
        2.5,
        _paint..color = _gold,
      );
    }
  }

  void _candy(Canvas c) {
    const radius = Radius.circular(11);
    final cookie = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-45, 0, 90, 20),
      radius,
    );
    c.drawRRect(cookie, _paint..color = _jam);
    c.drawRRect(cookie.deflate(2), _paint..color = const Color(0xffffaa67));
    c.save();
    c.clipRRect(cookie.deflate(2));
    for (var i = -52.0; i < 52; i += 18) {
      c.save();
      c.translate(i, 10);
      c.rotate(.53);
      c.drawRect(const Rect.fromLTWH(-4, -14, 8, 28), _paint..color = _cream);
      c.restore();
    }
    c.restore();
    c.drawCircle(const Offset(0, 11), 11, _paint..color = _jam);
    c.save();
    c.translate(0, 11);
    c.scale(.43);
    c.drawPath(_star(), _paint..color = _gold);
    c.restore();
  }

  void _keepsake(Canvas c) {
    final shimmer = Gradient.radial(
      Offset.zero,
      43,
      [_cream, light.withAlpha(100), light.withAlpha(0)],
      const [0, .48, 1],
    );
    c.drawCircle(Offset.zero, 43, _paint..shader = shimmer);
    _paint.shader = null;
    shimmer.dispose();
    switch (role) {
      case PlayerRole.boyfriend:
        _letter(c);
      case PlayerRole.girlfriend:
        _flower(c);
      case PlayerRole.lumei:
        final star = _star();
        c.drawPath(star, _paint..color = _jam);
        c.scale(.84);
        c.drawPath(star, _paint..color = const Color(0xffffaa44));
        c.scale(.82);
        c.translate(0, -2);
        c.drawPath(star, _paint..color = const Color(0xffffdf62));
        c.drawCircle(const Offset(-6, -5), 3, _paint..color = _cream);
    }
  }

  void _letter(Canvas c) {
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-21, -14, 42, 28),
      const Radius.circular(4),
    );
    c.rotate(-.14);
    c.drawRRect(frame, _paint..color = _blue);
    c.drawRRect(frame.deflate(2.5), _paint..color = const Color(0xffb7e5f4));
    final flap = Path()
      ..moveTo(-19, -11)
      ..lineTo(19, -11)
      ..lineTo(0, 5)
      ..close();
    c.drawPath(flap.shift(const Offset(0, 2)), _paint..color = _blue);
    c.drawPath(flap, _paint..color = _cream);
    c.drawCircle(const Offset(0, 4), 5, _paint..color = _rose);
    c.drawCircle(const Offset(-1, 3), 2, _paint..color = _gold);
  }

  void _flower(Canvas c) {
    const petal = Rect.fromLTWH(-9, -22, 18, 23);
    for (var i = 0; i < 5; i++) {
      c.rotate(math.pi * .4);
      c.drawOval(petal, _paint..color = _rose);
      c.drawOval(petal.deflate(2), _paint..color = const Color(0xffff879e));
      c.drawOval(petal.deflate(5), _paint..color = const Color(0xffffcab9));
    }
    c.drawCircle(Offset.zero, 8, _paint..color = _rose);
    c.drawCircle(Offset.zero, 6, _paint..color = _gold);
    c.drawCircle(const Offset(-1, -2), 3, _paint..color = _cream);
  }

  Path _star() {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 24.0 : 12.0;
      final angle = i * math.pi / 5;
      final x = r * math.sin(angle);
      final y = -r * math.cos(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }
}
