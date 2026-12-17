import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 同一件物品随他们的关系变化。椅子挪近、车票重叠，窗里的灯慢慢亮起来。
class NeighborArt extends StatelessWidget {
  const NeighborArt({super.key, required this.level, required this.index});
  final int level, index;

  @override
  Widget build(BuildContext context) {
    final end = (index / 3).clamp(0.0, 1.0);
    final still = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? end : math.max(0, end - 1 / 3), end: end),
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 820),
        builder: (_, t, _) =>
            CustomPaint(size: Size.infinite, painter: _Keepsake(level, t)),
      ),
    );
  }
}

const _ink = Color(0xff412439);
const _gold = Color(0xffffd27d);
const _cream = Color(0xfffff0ca);
const _red = Color(0xffb44656);

class _Keepsake extends CustomPainter {
  const _Keepsake(this.level, this.t);
  final int level;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    final unit = math.min(size.width / 370, size.height / 308);
    c.scale(unit);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xd2ffda94), Color(0x995f3040), Color(0x00231926)],
        stops: [0, .48, 1],
      ).createShader(const Rect.fromLTRB(-188, -166, 188, 171));
    c.drawCircle(Offset.zero, 189, glow);
    if (level == 0) {
      _chair(c, -1);
      _chair(c, 1);
    } else if (level == 4) {
      _ticket(c, -1);
      _ticket(c, 1);
    } else {
      _lamp(c);
    }
    c.restore();
  }

  void _line(
    Canvas c,
    double x1,
    double y1,
    double x2,
    double y2,
    double width,
    Color color,
  ) {
    c.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _panel(Canvas c, Rect rect, Color color, [double radius = 5]) {
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    c.drawRRect(shape, Paint()..color = color);
    c.drawRRect(
      shape,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  void _chair(Canvas c, double side) {
    c.save();
    c.translate(side * (90 - 30 * t), 15);
    c.rotate(side * .036);
    c.drawOval(
      const Rect.fromLTWH(-67, 79, 134, 16),
      Paint()..color = const Color(0x63241425),
    );
    for (final x in [-45.0, 45.0]) {
      _line(c, x, -72, x * 1.17, 82, 9, _ink);
      _line(c, x, -72, x * 1.17, 82, 4, _gold);
      _line(c, x * .86, 16, x * .75, 69, 7, _ink);
      c.drawCircle(Offset(x, -79), 8, Paint()..color = _cream);
    }
    _panel(c, const Rect.fromLTWH(-49, -87, 98, 89), _gold, 19);
    _panel(
      c,
      const Rect.fromLTWH(-40, -78, 80, 72),
      side < 0 ? _red : const Color(0xff537886),
      15,
    );
    for (final x in [-17.0, 0.0, 17.0]) {
      _line(c, x, -70, x, -17, 1, const Color(0x72fff2bc));
      c.drawCircle(Offset(x, -43), 2.2, Paint()..color = _gold);
    }
    _panel(c, const Rect.fromLTWH(-56, -1, 112, 23), _cream, 8);
    _panel(c, const Rect.fromLTWH(-55, 17, 110, 10), _gold);
    c.restore();
  }

  void _ticket(Canvas c, double side) {
    c.save();
    c.translate((32 - t * 20) * side, (55 - t * 20) * side);
    c.rotate(side < 0 ? -.21 : .11);
    final paper = side < 0 ? const Color(0xffc4e5db) : _cream;
    final ink = side < 0 ? const Color(0xff245967) : _red;
    _panel(c, const Rect.fromLTWH(-118, -51, 236, 102), paper);
    _line(c, -110, -39, 110, -39, 8, ink);
    for (var i = 0; i < 12; i++) {
      _line(c, 76, -31 + i * 7, 76, -29 + i * 7, 1.4, ink);
    }
    for (var i = 0; i < 16; i++) {
      _line(c, 84, -25 + i * 4, 106, -25 + i * 4, i % 3 == 1 ? 2.8 : 1.3, _ink);
    }
    for (final x in [-83.0, 38.0]) {
      c.drawCircle(Offset(x, -4), 12, Paint()..color = ink);
      c.drawCircle(Offset(x, -4), 6, Paint()..color = paper);
    }
    _line(c, -58, -4, 13, -4, 2.3, ink);
    for (final y in [-13.0, 5.0]) {
      _line(c, side > 0 ? 13 : -58, -4, side > 0 ? 0 : -45, y, 2.3, ink);
    }
    _line(c, -100, 29, -34, 29, 4, ink);
    _line(c, -27, 29, -6, 29, 4, ink);
    _line(c, 7, 29, 53, 29, 2, ink);
    c.restore();
  }

  void _lamp(Canvas c) {
    _panel(c, const Rect.fromLTWH(-89, -120, 178, 218), _ink, 68);
    _panel(
      c,
      const Rect.fromLTWH(-79, -111, 158, 199),
      const Color(0xff424163),
      60,
    );
    _line(c, -76, -34, 76, -34, 7, _gold);
    _line(c, 0, -109, 0, 80, 6, _gold);
    c.drawCircle(const Offset(-33, -72), 13, Paint()..color = _cream);
    _panel(c, const Rect.fromLTWH(-112, 80, 224, 18), _gold, 4);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          _cream,
          _gold.withValues(alpha: .52 + .42 * t),
          const Color(0x00ffd58b),
        ],
      ).createShader(const Rect.fromLTWH(-125, -122, 250, 250));
    c.drawCircle(Offset.zero, 76 + 66 * t, glow);
    _line(c, 0, 10, 0, 70, 10, _ink);
    _line(c, -32, 74, 32, 74, 9, _ink);
    final shade = Path()
      ..moveTo(-30, -48)
      ..lineTo(30, -48)
      ..lineTo(55, 12)
      ..quadraticBezierTo(0, 27, -55, 12)
      ..close();
    c.drawShadow(shade, _cream, 14, false);
    c.drawPath(
      shade,
      Paint()..color = Color.lerp(const Color(0xffd88249), _gold, t)!,
    );
    c.drawPath(
      shade,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _ink,
    );
    for (final x in [-18.0, -6.0, 6.0, 18.0]) {
      _line(c, x, -45, x * 1.68, 12, 1.8, _cream);
    }
  }

  @override
  bool shouldRepaint(_Keepsake old) => level != old.level || t != old.t;
}
