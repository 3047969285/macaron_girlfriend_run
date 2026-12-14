import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 奶油墙、朱红窗格与晨风绸影，不用铜日轮形状。
abstract final class SuyanBellArt {
  static final _lacquer = Paint()
    ..color = const Color(0xBCAD667E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.2
    ..strokeCap = StrokeCap.round;
  static final _wall = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -380),
      Offset.zero,
      const [Color(0x00F1D0C9), Color(0xB8F2D7BF), Color(0x8CDDB7A8)],
      const [0, .44, 1],
    );
  static final _wallLine = Paint()
    ..color = const Color(0xB6D8969C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  static final _edge = Paint()..color = const Color(0xECFFF2DC);
  static final _silk = Paint()..color = const Color(0x5EE3A0AB);
  static final _tile = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 24),
      const [Color(0xFFFAE5D2), Color(0xFFEBB8B8), Color(0xFFD28FA8)],
      const [0, .37, 1],
    );

  static void drawGallery(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    canvas.save();
    canvas.translate(0, floor);
    for (final (col, t) in [
      (7.4, 291.0),
      (16.6, 339.0),
      (30.5, 400.0),
      (39.8, 447.0),
    ]) {
      final x = col * tile;
      final facade = Path()
        ..moveTo(x - 118, 0)
        ..lineTo(x - 118, -t + 75)
        ..lineTo(x - 101, -t + 52)
        ..lineTo(x - 101, -t)
        ..lineTo(x + 101, -t)
        ..lineTo(x + 101, -t + 52)
        ..lineTo(x + 118, -t + 76)
        ..lineTo(x + 118, 0)
        ..close();
      canvas.drawPath(facade, _wall);
      canvas.drawPath(facade, _wallLine);
      canvas.drawPath(
        Path()
          ..moveTo(x - 126, -t + 58)
          ..quadraticBezierTo(x, -t + 84, x + 126, -t + 58)
          ..moveTo(x - 129, -t + 69)
          ..quadraticBezierTo(x, -t + 93, x + 129, -t + 69),
        _lacquer,
      );
      for (final offset in [-62.0, 0.0, 62.0]) {
        final w = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + offset, -t + 143),
            width: 48,
            height: 94,
          ),
          const Radius.circular(13),
        );
        canvas.drawRRect(w, _silk);
        canvas.drawRRect(w, _lacquer);
        canvas.drawLine(
          Offset(x + offset, -t + 103),
          Offset(x + offset, -t + 188),
          _wallLine,
        );
        canvas.drawLine(
          Offset(x + offset - 23, -t + 145),
          Offset(x + offset + 23, -t + 145),
          _wallLine,
        );
      }
      for (var i = 0; i < 3; i++) {
        final bottom = -38.0 - i * 31;
        canvas.drawLine(
          Offset(x - 94, bottom),
          Offset(x - 67, bottom),
          _wallLine,
        );
        canvas.drawLine(
          Offset(x + 67, bottom),
          Offset(x + 94, bottom),
          _wallLine,
        );
      }
    }
    canvas.restore();
  }

  static void drawRail(Canvas canvas, Size size) {
    final rim = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, 20),
      const Radius.circular(9),
    );
    canvas.drawRRect(rim, _tile);
    canvas.drawRRect(rim, _wallLine);
    for (var x = 10.0; x < size.width - 7; x += 32) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 9), width: 9, height: 4),
        _edge,
      );
    }
  }
}
