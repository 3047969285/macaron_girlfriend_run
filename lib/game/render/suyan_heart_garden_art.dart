import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_heart_garden.dart';

/// 雨后的蔷薇拱、奶油木篱和低花坛。只画花园，不参与碰撞。
abstract final class SuyanHeartGardenArt {
  static final _picture = _build();
  static final _wood = Paint()
    ..color = const Color(0xE4FFF0D9)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 9
    ..strokeCap = StrokeCap.round;
  static final _petal = Paint()..color = const Color(0xE6DE91AC);
  static final _petalLight = Paint()..color = const Color(0xF6FFE1D8);
  static final _leaf = Paint()..color = const Color(0xC1779872);
  static final _trim = Paint()
    ..color = const Color(0xBAAB7285)
    ..strokeWidth = 2.5
    ..style = PaintingStyle.stroke;

  static Picture _build() {
    const tile = GameConstants.tileSize;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (col, height) in [
      (7.0, 240.0),
      (19.0, 206.0),
      (SuyanHeartGarden.roofStart + 2.5, 284.0),
      (SuyanHeartGarden.roofEnd - 2.6, 278.0),
    ]) {
      final x = col * tile;
      final trellis = Path()
        ..moveTo(x - 102, -2)
        ..lineTo(x - 102, -height * .63)
        ..cubicTo(x - 102, -height, x + 102, -height, x + 102, -height * .63)
        ..lineTo(x + 102, -2);
      canvas.drawPath(trellis, _wood);
      canvas.drawPath(trellis, _trim);
      for (final column in [-135, -109, 110, 136]) {
        final left = x + column;
        canvas.drawLine(Offset(left, -2), Offset(left, -63), _wood);
      }
      canvas.drawLine(Offset(x - 145, -35), Offset(x - 101, -35), _wood);
      canvas.drawLine(Offset(x + 100, -35), Offset(x + 145, -35), _wood);
      for (final (dx, dy, r) in [
        (-92, -.74, 17.0),
        (-71, -.84, 15.0),
        (-49, -.87, 19.0),
        (-26, -.91, 17.0),
        (4, -.9, 16.0),
        (31, -.88, 11.0),
        (80, -.8, 15.0),
        (98, -.71, 13.0),
      ]) {
        final at = Offset(x + dx, height * dy);
        canvas.drawOval(
          Rect.fromCenter(center: at.translate(-12, 12), width: 39, height: 14),
          _leaf,
        );
        canvas.drawCircle(at, r, _petal);
        canvas.drawCircle(
          at.translate(-r * .3, -r * .25),
          r * .52,
          _petalLight,
        );
      }
    }
    final flower = (SuyanHeartGarden.flowerbed + .5) * tile;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(flower, -45), width: 67, height: 23),
      _leaf,
    );
    canvas.drawCircle(Offset(flower - 11, -55), 14, _petal);
    canvas.drawCircle(Offset(flower + 9, -57), 14, _petalLight);
    final sign = (SuyanHeartGarden.flowerbed + 3.05) * tile;
    canvas.drawLine(Offset(sign, -1), Offset(sign, -103), _wood);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(sign, -94), width: 68, height: 39),
        const Radius.circular(9),
      ),
      _petalLight,
    );
    canvas.drawPath(
      Path()
        ..moveTo(sign + 15, -94)
        ..lineTo(sign - 15, -94)
        ..moveTo(sign - 6, -103)
        ..lineTo(sign - 15, -94)
        ..lineTo(sign - 6, -85),
      _trim,
    );
    return recorder.endRecording();
  }

  static void drawGarden(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    canvas.drawPicture(_picture);
    canvas.restore();
  }
}
