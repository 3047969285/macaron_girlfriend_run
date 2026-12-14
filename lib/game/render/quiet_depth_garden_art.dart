import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_depth_garden.dart';

/// 线沿实际有承接的露台，花垂在远离主路的花室一侧。
abstract final class QuietDepthGardenArt {
  static const _tile = GameConstants.tileSize;
  static final _line = Paint()
    ..color = const Color(0xABDBBCEA)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke;
  static final _mist = Paint()..color = const Color(0x599D71BB);
  static final _plum = Paint()..color = const Color(0xC567567F);
  static final _gold = Paint()..color = const Color(0xFFF8DEB5);
  static final _petal = Paint()..color = const Color(0xEDE291B2);
  static final _light = Paint()..color = const Color(0xFFFFD8EB);
  static final _tray = Paint()..color = const Color(0xD0B690C2);

  static void draw(Canvas canvas) {
    for (final (col, row, seed) in const [
      (7, 6, 1),
      (14, 6, 2),
      (22, 6, 3),
      (30, 6, 4),
    ]) {
      final x = (col + .5) * _tile;
      final y = row * _tile;
      final sweep = Path()
        ..moveTo(x - 38, y - 164)
        ..quadraticBezierTo(x + 29, y - 148, x + 9, y - 56)
        ..quadraticBezierTo(x - 12, y - 42, x + 15, y - 23);
      canvas.drawPath(sweep, _line);
      for (var i = 0; i < 6; i++) {
        final drift = math.sin(seed + i * .9) * 22;
        _bloom(canvas, Offset(x + drift, y - 138 + i * 17), 1 - i * .078);
      }
    }
    final first = Offset(31.0 * _tile, 6.0 * _tile - 15);
    final next = Offset(34.7 * _tile, 11.0 * _tile - 27);
    final guide = Path()
      ..moveTo(first.dx, first.dy)
      ..cubicTo(
        first.dx + 43,
        first.dy - 23,
        next.dx - 17,
        next.dy - 56,
        next.dx,
        next.dy,
      );
    canvas.drawPath(guide, _line);
    canvas.drawPath(
      Path()
        ..moveTo(next.dx - 8, next.dy - 13)
        ..lineTo(next.dx, next.dy)
        ..lineTo(next.dx + 8, next.dy - 8),
      _line,
    );
    canvas.drawCircle(next, 13, _mist);
    canvas.drawCircle(next, 4, _gold);

    const row = QuietDepthGarden.shelfRow;
    const min = QuietDepthGarden.first * _tile;
    const end = QuietDepthGarden.alcoveEnd * _tile;
    const top = (row - 2) * _tile;
    final room = RRect.fromRectAndRadius(
      const Rect.fromLTRB(min, top + 12, end, row * _tile),
      const Radius.circular(12),
    );
    canvas.drawRRect(room, _plum);
    canvas.drawRRect(room.deflate(5), _line);
    for (var x = min + 18.0; x <= end - 22; x += 42) {
      final arch = RRect.fromRectAndRadius(
        Rect.fromLTRB(x, top + 8, x + 30, row * _tile - 9),
        const Radius.circular(12),
      );
      canvas.drawRRect(arch, _mist);
      canvas.drawRRect(arch.deflate(3), _line);
      _bloom(canvas, Offset(x + 14, top - 8), .72);
    }
    for (var x = min + 7.0; x < QuietDepthGarden.eavesEnd * _tile; x += 15) {
      canvas.drawOval(Rect.fromLTWH(x, top + 26, 11, 16), _tray);
    }
    final bowl = Rect.fromCenter(
      center: const Offset(
        (QuietDepthGarden.heart + .5) * _tile,
        row * _tile - 7,
      ),
      width: 45,
      height: 14,
    );
    canvas.drawOval(bowl, _mist);
    canvas.drawArc(bowl, 0, math.pi, false, _line);
  }

  static void _bloom(Canvas canvas, Offset at, double scale) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    canvas.drawCircle(Offset.zero, 21, _mist);
    for (var i = 0; i < 5; i++) {
      canvas.rotate(math.pi * 2 / 5);
      canvas.drawOval(const Rect.fromLTWH(-6, -18, 12, 15), _petal);
    }
    canvas.drawCircle(Offset.zero, 4.3, _light);
    canvas.restore();
  }
}
