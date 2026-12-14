import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_depth_course.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';

abstract final class DawnDepthArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xff635063);
  static const _rail = Color(0xffc58b82);
  static const _cream = Color(0xfffae6c5);
  static const _copper = Color(0xffe7b997);
  static final _p = Paint()..strokeCap = StrokeCap.round;

  static void drawPressRoom(Canvas canvas) {
    for (final (column, layer, span) in [
      (16.0, 0, 9.0),
      (31.0, 0, 8.0),
      (45.5, 1, 10.0),
      (60.0, 1, 4.0),
      (35.0, 2, 8.0),
      (56.0, 3, 8.0),
      (37.0, 4, 6.0),
      (14.0, 5, 11.0),
      (23.0, 6, 10.0),
      (56.0, 7, 8.0),
    ]) {
      final floor =
          (LevelCatalog.depthFirstRow + layer * LevelCatalog.depthRowGap) *
          _tile;
      final center = column * _tile;
      final width = span * _tile;
      final panel = RRect.fromLTRBAndCorners(
        center - width / 2,
        floor - 185,
        center + width / 2,
        floor - 4,
        topLeft: const Radius.circular(45),
        topRight: const Radius.circular(45),
        bottomLeft: const Radius.circular(11),
        bottomRight: const Radius.circular(11),
      );
      canvas.drawRRect(
        panel,
        _p
          ..shader = Gradient.linear(
            Offset(center - width / 2, floor - 187),
            Offset(center + width / 2, floor - 4),
            const [Color(0xdff4c9ae), Color(0xd6bb9098)],
          ),
      );
      _p.shader = null;
      final lip = floor - 38;
      final rollerWidth = width * .72;
      for (final y in [lip - 95, lip - 70, lip - 45]) {
        final roller = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center, y),
            width: rollerWidth,
            height: 16,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(roller, _p..color = _ink);
        canvas.drawRRect(roller.deflate(2), _p..color = _copper);
        canvas.drawLine(
          Offset(center - rollerWidth * .42, y - 4),
          Offset(center + rollerWidth * .42, y - 4),
          _p
            ..color = _cream
            ..strokeWidth = 2.3,
        );
        for (final side in [-1, 1]) {
          canvas.drawCircle(
            Offset(center + side * rollerWidth * .48, y),
            4.1,
            _p..color = const Color(0xfff5d4aa),
          );
        }
      }
      final sheet = Path()
        ..moveTo(center - width * .17, lip - 104)
        ..quadraticBezierTo(center, lip - 112, center + width * .17, lip - 103)
        ..lineTo(center + width * .17, lip - 22)
        ..quadraticBezierTo(
          center + width * .08,
          lip - 16,
          center - width * .17,
          lip - 23,
        )
        ..close();
      canvas.drawPath(sheet, _p..color = const Color(0xf7fff1d6));
      for (var i = 0; i < 4; i++) {
        final y = lip - 76 + i * 9;
        canvas.drawLine(
          Offset(center - width * .105, y),
          Offset(center + width * .09, y),
          _p
            ..color = _rail
            ..strokeWidth = 1.3,
        );
      }
    }

    final layers = LevelCatalog.depthLayers(DawnDepthCourse.world);
    for (var i = 0; i < layers.length; i++) {
      final (left, length, _, direction) = layers[i];
      final row = LevelCatalog.depthFirstRow + i * LevelCatalog.depthRowGap;
      final column = direction > 0 ? left + length - 1.4 : left + 1.4;
      _mark(canvas, Offset(column * _tile, row * _tile - 43), down: true);
    }
    final side = DawnDepthCourse.side;
    _mark(
      canvas,
      Offset((side.left + .9) * _tile, side.row * _tile - 46),
      down: false,
    );
    const delivery = DawnDepthCourse.delivery;
    final window = Offset(
      (delivery.column + .5) * _tile,
      (delivery.row + .5) * _tile,
    );
    final frame = RRect.fromRectAndRadius(
      Rect.fromCenter(center: window, width: 78, height: 62),
      const Radius.circular(11),
    );
    canvas.drawRRect(frame, _p..color = _ink);
    canvas.drawRRect(frame.deflate(3), _p..color = _cream);
    canvas.drawLine(
      window - const Offset(31, 16),
      window + const Offset(31, -16),
      _p
        ..color = _rail
        ..strokeWidth = 2,
    );
    _mark(canvas, window + const Offset(63, 20), down: false);
    const optional = DawnDepthCourse.bonus;
    for (final (column, row) in [
      optional.gum,
      optional.plane,
      optional.superman,
    ]) {
      final point = Offset((column + .5) * _tile, (row + .5) * _tile);
      canvas.drawOval(
        Rect.fromCenter(center: point, width: 54, height: 41),
        _p..color = const Color(0x62fff1c9),
      );
      for (final side in [-1, 1]) {
        final diamond = point + Offset(side * 29, 0);
        final tip = Path()
          ..moveTo(diamond.dx, diamond.dy - 6)
          ..relativeLineTo(3.5, 6)
          ..relativeLineTo(-3.5, 6)
          ..relativeLineTo(-3.5, -6)
          ..close();
        canvas.drawPath(tip, _p..color = _cream);
      }
    }
  }

  static void _mark(Canvas canvas, Offset center, {required bool down}) {
    final bounds = Rect.fromCenter(center: center, width: 27, height: 31);
    final flag = RRect.fromRectAndRadius(bounds, const Radius.circular(8));
    canvas.drawRRect(flag, _p..color = down ? _ink : _rail);
    final y = down ? 1 : -1;
    final arrow = Path()
      ..moveTo(center.dx, center.dy - y * 8)
      ..lineTo(center.dx, center.dy + y * 8)
      ..lineTo(center.dx - 5, center.dy + y * 2)
      ..moveTo(center.dx, center.dy + y * 8)
      ..lineTo(center.dx + 5, center.dy + y * 2);
    canvas.drawPath(
      arrow,
      _p
        ..style = PaintingStyle.stroke
        ..color = _cream
        ..strokeWidth = 2.4,
    );
    _p.style = PaintingStyle.fill;
  }
}
