import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_last_yard.dart';

/// 退潮车场留下磨砂刻线、落水牌和偏在一侧的检修棚。
abstract final class LostLastYardArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xD42B455C);
  static final _green = Paint()..color = const Color(0xD487C0BC);
  static final _ivory = Paint()..color = const Color(0xFFE6E8D1);
  static final _fog = Paint()..color = const Color(0x5870A7AF);
  static final _red = Paint()..color = const Color(0xFFE39A87);
  static final _line = Paint()
    ..color = const Color(0xBDD1DED0)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3;

  static void draw(Canvas canvas, double floor, double mid) {
    _shed(canvas, Offset(11 * _tile, floor - 6), 2.45);
    _signal(canvas, Offset(20 * _tile, floor - 8), .88);
    final center = Offset(mid, floor - 76);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 527, height: 115),
      _fog,
    );
    final oval = Rect.fromCenter(
      center: center + const Offset(0, 7),
      width: 370,
      height: 77,
    );
    canvas.drawOval(oval, _line);
    final rose = Path()
      ..moveTo(center.dx - 166, center.dy + 4)
      ..lineTo(center.dx - 28, center.dy - 3)
      ..lineTo(center.dx + 4, center.dy - 27)
      ..lineTo(center.dx + 28, center.dy - 6)
      ..lineTo(center.dx + 164, center.dy + 8)
      ..lineTo(center.dx + 22, center.dy + 17)
      ..lineTo(center.dx - 2, center.dy + 35)
      ..lineTo(center.dx - 28, center.dy + 17)
      ..close();
    canvas.drawPath(rose, _green);
    canvas.drawCircle(center + const Offset(0, 6), 7, _ivory);
    for (var x = -8; x <= 8; x++) {
      final p = Offset(mid + x * _tile, floor - 15);
      canvas.drawLine(p, p + const Offset(21, 0), _line);
    }
    for (final rack in LostLastYard.steps) {
      final a = mid + rack.left * _tile;
      final b = mid + rack.right * _tile;
      final y = floor - rack.rise * _tile;
      final braces = Path()
        ..moveTo(a + 12, y + 16)
        ..lineTo(a + 32, floor - 9)
        ..lineTo(b - 24, y + 17)
        ..lineTo(b - 12, floor - 9);
      canvas.drawPath(braces, _line);
    }
    _shed(canvas, Offset(mid + 10.5 * _tile, floor - 4 * _tile), 1.68);
    _signal(canvas, Offset(mid - 9.6 * _tile, floor), .95);
    _signal(canvas, Offset(mid + 14.5 * _tile, floor), .73);
  }

  static void _shed(Canvas canvas, Offset at, double scale) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final house = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-78, -77, 143, 74),
      const Radius.circular(9),
    );
    canvas.drawRRect(house, _ink);
    canvas.drawRRect(house, _line);
    final roof = Path()
      ..moveTo(-93, -79)
      ..lineTo(-54, -109)
      ..lineTo(56, -113)
      ..lineTo(73, -83)
      ..lineTo(80, -73)
      ..close();
    canvas.drawPath(roof, _green);
    canvas.drawPath(roof, _line);
    for (var i = 0; i < 3; i++) {
      final glass = RRect.fromRectAndRadius(
        Rect.fromLTWH(-62 + i * 31, -65, 23, 34),
        const Radius.circular(4),
      );
      canvas.drawRRect(glass, _fog);
      canvas.drawRRect(glass, _line);
      canvas.drawLine(
        Offset(-57 + i * 31, -36),
        Offset(-45 + i * 31, -59),
        _line,
      );
    }
    final inset = RRect.fromRectAndRadius(
      const Rect.fromLTWH(39, -62, 16, 59),
      const Radius.circular(4),
    );
    canvas.drawRRect(inset, _green);
    canvas.drawCircle(const Offset(50, -33), 2.5, _ivory);
    canvas.restore();
  }

  static void _signal(Canvas canvas, Offset at, double size) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(size);
    canvas.drawLine(Offset.zero, const Offset(0, -78), _line);
    final sign = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-10, -83, 31, 24),
      const Radius.circular(5),
    );
    canvas.drawRRect(sign, _ink);
    canvas.drawRRect(sign, _line);
    for (var i = 0; i < 2; i++) {
      canvas.drawCircle(Offset(-2 + i * 13, -71), 3.6, i == 1 ? _red : _fog);
    }
    canvas.restore();
  }

  static void walker(Canvas canvas, double pace) {
    final y = math.sin(pace * .10) * 1.2;
    final caseBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(-18, -35 + y, 36, 28),
      const Radius.circular(6),
    );
    canvas.drawRRect(caseBody, _ink);
    canvas.drawRRect(caseBody.deflate(3), _green);
    canvas.drawCircle(Offset(-8, -21 + y), 3.2, _ivory);
    canvas.drawCircle(Offset(8, -21 + y), 3.2, _ivory);
    canvas.drawCircle(Offset(0, -14 + y), 3.2, _red);
    canvas.drawOval(const Rect.fromLTWH(-17, -8, 12, 7), _ink);
    canvas.drawOval(const Rect.fromLTWH(6, -8, 12, 7), _ink);
  }
}
