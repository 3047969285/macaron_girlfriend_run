import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_roof_return.dart';

/// 大轮廓先标出屋檐与背廊，箭头跟真实砖边缘对齐。
abstract final class LostRoofReturnArt {
  static const _tile = GameConstants.tileSize;
  static final _plaster = Paint()..color = const Color(0xB946325E);
  static final _slate = Paint()..color = const Color(0xD154497A);
  static final _blue = Paint()..color = const Color(0xFF777CBA);
  static final _cream = Paint()..color = const Color(0xFFFFD59E);
  static final _pink = Paint()..color = const Color(0xFFE39EBD);
  static final _glow = Paint()..color = const Color(0x5BFFD5A5);
  static final _tassel = Paint()
    ..color = const Color(0xFFE5B2BC)
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;
  static final _metal = Paint()
    ..color = const Color(0xFFDAB991)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  static void draw(Canvas canvas, double floor) {
    final x = 9.3 * _tile;
    _tower(canvas, x, floor - 20, 132, 149);
    _tower(canvas, x + 165, floor - 87, 96, 108);
    // 石拱的两条窄道挂灯沿实际 7–17 列承重梁布置。
    for (final (left, right) in const [(7.0, 12.0), (12.0, 17.0)]) {
      final a = left * _tile;
      final b = right * _tile;
      final arch = Path()
        ..moveTo(a + 7, floor - 8)
        ..cubicTo(a + 25, floor - 114, b - 25, floor - 114, b - 7, floor - 8);
      canvas.drawPath(arch, _metal);
      _lamp(canvas, Offset((a + b) / 2, floor - 91), .57);
    }
    for (var col = 175; col < 180; col++) {
      canvas.drawCircle(Offset((col + .5) * _tile, floor - 67), 3.7, _cream);
    }
    final roof = LostRoofReturn.roof;
    final gallery = LostRoofReturn.gallery;
    final top = floor - roof.rise * _tile;
    final base = floor - gallery.rise * _tile;
    final minX = roof.left * _tile;
    final maxX = roof.right * _tile;
    canvas.drawRect(
      Rect.fromLTRB(minX + _tile, top + 26, maxX, base),
      _plaster,
    );
    _tower(canvas, minX + 126, top + 14, 172, 153);
    _tower(canvas, maxX - 206, top - 8, 93, 98);
    for (var col = gallery.left + 1; col < roof.right; col += 2) {
      final pi = col * _tile + 12;
      final opening = RRect.fromRectAndRadius(
        Rect.fromLTWH(pi, top + 40, 39, 45),
        const Radius.circular(12),
      );
      canvas.drawRRect(opening, _blue);
      canvas.drawRRect(opening.deflate(4), _plaster);
      _lamp(canvas, Offset(pi + 20, top + 70), .38);
    }
    _brace(canvas, Offset(maxX - 16, top - 77), down: true);
    _brace(
      canvas,
      Offset((gallery.right - 3.2) * _tile, base - 52),
      down: false,
    );
    _lamp(canvas, Offset((gallery.right - 1.25) * _tile, base - 7), .94);
  }

  static void _tower(
    Canvas canvas,
    double x,
    double floor,
    double width,
    double body,
  ) {
    final top = floor - body;
    final facade = RRect.fromRectAndRadius(
      Rect.fromLTWH(x - width / 2, top, width, body),
      const Radius.circular(12),
    );
    canvas.drawRRect(facade, _plaster);
    canvas.drawRRect(facade.deflate(4), _metal);
    final crest = Path()
      ..moveTo(x - width * .65, top + 10)
      ..quadraticBezierTo(x - width * .18, top - 29, x, top - body * .49)
      ..quadraticBezierTo(x + width * .22, top - 25, x + width * .66, top + 10)
      ..close();
    canvas.drawPath(crest, _slate);
    canvas.drawPath(crest, _metal);
    canvas.drawCircle(Offset(x, top - body * .48), 5.2, _cream);
    for (var i = -1; i <= 1; i++) {
      final tile = Offset(x + i * width * .25, floor - body * .42);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: tile - const Offset(0, 7),
            width: 19,
            height: 44,
          ),
          const Radius.circular(8),
        ),
        _slate,
      );
      _lamp(canvas, tile, .54);
    }
  }

  static void _lamp(Canvas canvas, Offset at, double scale) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    canvas.drawCircle(Offset.zero, 19, _glow);
    final lamp = Path()
      ..moveTo(-10, -15)
      ..lineTo(0, -22)
      ..lineTo(10, -15)
      ..lineTo(10, 2)
      ..lineTo(0, 9)
      ..lineTo(-10, 2)
      ..close();
    canvas.drawPath(lamp, _cream);
    canvas.drawLine(const Offset(0, 9), const Offset(0, 19), _tassel);
    canvas.restore();
  }

  static void _brace(Canvas canvas, Offset at, {required bool down}) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    if (down) canvas.rotate(-math.pi / 2);
    final route = Path()
      ..moveTo(18, -5)
      ..lineTo(16, 4)
      ..lineTo(-16, 4)
      ..moveTo(-7, -5)
      ..lineTo(-17, 4)
      ..lineTo(-7, 13);
    canvas.drawCircle(Offset.zero, 30, _glow);
    canvas.drawPath(route, _tassel);
    canvas.restore();
  }

  static void visitor(Canvas canvas, double stride) {
    final lift = math.sin(stride * .14) * 1.75;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(-19, -33 + lift, 38, 29),
      const Radius.circular(10),
    );
    canvas.drawRRect(body, _slate);
    canvas.drawRRect(body.deflate(3), _pink);
    canvas.drawCircle(Offset(-8, -18 + lift), 3.3, _plaster);
    canvas.drawCircle(Offset(7, -18 + lift), 3.3, _plaster);
    canvas.drawCircle(Offset(0, -10 + lift), 4, _cream);
    canvas.drawOval(const Rect.fromLTWH(-15, -7, 10, 6), _blue);
    canvas.drawOval(const Rect.fromLTWH(7, -7, 10, 6), _blue);
  }
}
