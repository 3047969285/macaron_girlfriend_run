import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/song_landing.dart';

/// 支路的台面和信物各录制一次。台面以实际落脚点正中为原点。
class RoleRouteArt {
  RoleRouteArt(this.role, this.theme);

  final PlayerRole role;
  final SongWorldTheme theme;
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
    c.translate(-48, 0);
    SongLanding(c, theme, 96, Landing.open, variant: role.index).draw();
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

  void _keepsake(Canvas c) {
    final shimmer = Gradient.radial(
      Offset.zero,
      43,
      [_cream, theme.light.withAlpha(100), theme.light.withAlpha(0)],
      const [0, .48, 1],
    );
    c.drawCircle(Offset.zero, 43, _paint..shader = shimmer);
    _paint.shader = null;
    shimmer.dispose();
    switch (role) {
      case PlayerRole.boyfriend:
        c.rotate(-.25);
        c.scale(.53);
        c.translate(0, -9);
        _paper(c);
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
