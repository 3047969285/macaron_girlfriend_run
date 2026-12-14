import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/white_depth_course.dart';

abstract final class WhiteDepthArt {
  static const _tile = GameConstants.tileSize;
  static const _plum = Color(0xff56495c);
  static const _tack = Color(0xffa78277);
  static const _gold = Color(0xfff7c999);
  static const _snow = Color(0xfff1f3f4);
  static final _p = Paint()..strokeCap = StrokeCap.round;

  static void drawStable(Canvas canvas) {
    for (final (column, layer, span) in [
      (13.0, 0, 8.0),
      (25.0, 0, 9.0),
      (34.0, 1, 5.2),
      (44.0, 1, 9.0),
      (32.0, 2, 11.0),
      (56.0, 3, 8.0),
      (41.0, 4, 9.0),
      (51.0, 5, 12.0),
      (24.0, 6, 9.0),
      (30.0, 7, 12.0),
    ]) {
      final x = column * _tile;
      final floor =
          (LevelCatalog.depthFirstRow + layer * LevelCatalog.depthRowGap) *
          _tile;
      final w = span * _tile / 2;
      final portico = Path()
        ..moveTo(x - w, floor)
        ..lineTo(x - w, floor - 143)
        ..lineTo(x - w * .81, floor - 143)
        ..lineTo(x, floor - 212)
        ..lineTo(x + w * .81, floor - 143)
        ..lineTo(x + w, floor - 143)
        ..lineTo(x + w, floor)
        ..close();
      canvas.drawPath(
        portico,
        _p
          ..shader = Gradient.linear(
            Offset(x - w, floor - 180),
            Offset(x + w, floor),
            const [Color(0xe7989ba9), Color(0xe265637a)],
          ),
      );
      _p.shader = null;
      for (var i = -2; i <= 2; i++) {
        final slatX = x + i * w * .35;
        canvas.drawLine(
          Offset(slatX, floor - 137 - (2 - i.abs()) * 13),
          Offset(slatX, floor - 3),
          _p
            ..color = const Color(0x779ba0ac)
            ..strokeWidth = 2,
        );
      }
      final eave = Path()
        ..moveTo(x - w * .82, floor - 145)
        ..lineTo(x, floor - 218)
        ..lineTo(x + w * .82, floor - 145)
        ..quadraticBezierTo(x + w * .72, floor - 139, x + w * .66, floor - 144)
        ..lineTo(x, floor - 204)
        ..lineTo(x - w * .73, floor - 141)
        ..close();
      canvas.drawPath(eave, _p..color = _snow);
      for (final side in [-1, 1]) {
        final post = x + side * w * .88;
        canvas.drawLine(
          Offset(post, floor - 1),
          Offset(post, floor - 130),
          _p
            ..color = _plum
            ..strokeWidth = 10,
        );
        canvas.drawLine(
          Offset(post - 2, floor - 3),
          Offset(post - 2, floor - 130),
          _p
            ..color = _tack
            ..strokeWidth = 3,
        );
        canvas.drawLine(
          Offset(post, floor - 84),
          Offset(post - side * 41, floor - 125),
          _p
            ..color = _tack
            ..strokeWidth = 5,
        );
      }
      final shoe = Offset(x, floor - 112);
      canvas.drawCircle(shoe, 24, _p..color = _plum);
      _hoof(canvas, shoe, 1.4);
      for (final side in [-1, 1]) {
        final light = Offset(x + side * w * .64, floor - 89);
        canvas.drawLine(
          light - const Offset(0, 32),
          light,
          _p
            ..color = _plum
            ..strokeWidth = 2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: light, width: 14, height: 20),
            const Radius.circular(5),
          ),
          _p..color = _gold,
        );
      }
    }

    const oldBonuses = WhiteDepthCourse.bonus;
    for (final (column, row) in [
      oldBonuses.gum,
      oldBonuses.plane,
      oldBonuses.superman,
    ]) {
      final peg = Offset((column + .5) * _tile, (row + .5) * _tile);
      canvas.drawLine(
        peg - const Offset(0, 29),
        peg - const Offset(0, 14),
        _p
          ..color = _tack
          ..strokeWidth = 2,
      );
      canvas.drawCircle(peg, 20, _p..color = const Color(0x996f6276));
      canvas.drawCircle(peg, 17, _p..color = const Color(0x68f9e1c4));
    }

    final layers = LevelCatalog.depthLayers(WhiteDepthCourse.world);
    for (var k = 0; k < layers.length; k++) {
      final (from, length, _, direction) = layers[k];
      final row = LevelCatalog.depthFirstRow + k * LevelCatalog.depthRowGap;
      final sign = direction > 0 ? from + length - 2 : from + 2;
      _hoof(canvas, Offset(sign * _tile, row * _tile - 15), 1);
      _hoof(
        canvas,
        Offset((sign + direction * .75) * _tile, row * _tile - 12),
        .76,
      );
    }

    const bend = WhiteDepthCourse.returnPath;
    final start = Offset(
      (bend.entryRight - 1) * _tile,
      (bend.entryRow - 1.45) * _tile,
    );
    final outside = Offset(
      (bend.entryRight + 1.1) * _tile,
      (bend.entryRow + .53) * _tile,
    );
    final turn = Offset(
      (bend.entryRight + .9) * _tile,
      (bend.entryRow + 2.55) * _tile,
    );
    final landing = Offset(
      bend.candyColumn * _tile,
      (bend.catchRow - .48) * _tile,
    );
    // Only small horseshoe prints in the air: no new platform silhouette.
    for (final (point, scale) in [
      (start, 1.2),
      (outside, .88),
      (turn, .88),
      (Offset.lerp(turn, landing, .32)!, .76),
      (Offset.lerp(turn, landing, .57)!, .70),
      (landing, .70),
    ]) {
      _hoof(canvas, point, scale);
    }
    final arrow = Path()
      ..moveTo(turn.dx + 19, turn.dy)
      ..lineTo(turn.dx - 17, turn.dy)
      ..relativeLineTo(9, -7)
      ..moveTo(turn.dx - 17, turn.dy)
      ..relativeLineTo(9, 7);
    canvas.drawPath(
      arrow,
      _p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..color = _gold,
    );
    _p.style = PaintingStyle.fill;
  }

  static void _hoof(Canvas canvas, Offset anchor, double scale) {
    final print = Path()
      ..moveTo(anchor.dx - 7 * scale, anchor.dy - 7 * scale)
      ..cubicTo(
        anchor.dx - 12 * scale,
        anchor.dy + 8 * scale,
        anchor.dx + 12 * scale,
        anchor.dy + 8 * scale,
        anchor.dx + 7 * scale,
        anchor.dy - 7 * scale,
      );
    canvas.drawPath(
      print,
      _p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.1 * scale
        ..color = _plum,
    );
    canvas.drawPath(
      print,
      _p
        ..strokeWidth = 2.0 * scale
        ..color = _gold,
    );
    _p.style = PaintingStyle.fill;
  }
}
