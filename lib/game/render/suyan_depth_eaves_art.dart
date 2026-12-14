import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_depth_eaves.dart';

/// 静态连檐图。燕尾、玻璃雨水和檐下灯的轮廓标出下一层和粉檐岔路。
abstract final class SuyanDepthEavesArt {
  static final _picture = _build();
  static final _glaze = Paint()..color = const Color(0x76EEC2D3);
  static final _window = Paint()..color = const Color(0x65FFF4DE);
  static final _gold = Paint()..color = const Color(0xE6FFD89E);
  static final _edge = Paint()
    ..color = const Color(0xC0C76E91)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  static final _rain = Paint()
    ..color = const Color(0x92F3F1FF)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;

  static Picture _build() {
    const t = GameConstants.tileSize;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (left, right, row) in [
      (5, 16, 6),
      (18, 30, 6),
      (SuyanDepthEaves.left, SuyanDepthEaves.right, SuyanDepthEaves.row),
      (29, 44, 11),
      (43, 60, 16),
      (43, 63, 21),
      (28, 51, 26),
      (12, 31, 31),
    ]) {
      final x = left * t;
      final end = right * t;
      final span = end - x;
      final foot = row * t;
      final top = foot - (right - left < 7 ? 99.0 : 155.0);
      final canopy = Path()
        ..moveTo(x - 16, top + 7)
        ..quadraticBezierTo(x + span * .5, top - 37, end + 16, top + 7)
        ..quadraticBezierTo(x + span * .5, top + 31, x - 16, top + 7)
        ..close();
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x + 11, top + 16, end - 11, foot),
          const Radius.circular(17),
        ),
        _window,
      );
      canvas.drawPath(canopy, _glaze);
      canvas.drawPath(canopy, _edge);
      for (var tx = x + 31; tx < end - 16; tx += 64) {
        canvas.drawLine(Offset(tx, top + 27), Offset(tx, foot - 7), _rain);
        final dy = top + 33 + ((tx ~/ 6) % 27);
        canvas.drawLine(Offset(tx + 11, dy), Offset(tx + 4, dy + 23), _rain);
        if (((tx - x) ~/ 64).isEven) {
          final lamp = Offset(tx + 16, top + 22);
          canvas.drawOval(
            Rect.fromCenter(center: lamp, width: 22, height: 15),
            _gold,
          );
        }
      }
    }
    // 显眼的向下双燕尾不画在实体边上，以免被当作额外平台。
    for (final (x, y) in [(31.2 * t, 7.45 * t), (41.7 * t, 8.72 * t)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 13, y - 7)
          ..lineTo(x, y + 6)
          ..lineTo(x + 13, y - 7)
          ..moveTo(x - 13, y + 4)
          ..lineTo(x, y + 17)
          ..lineTo(x + 13, y + 4),
        _edge,
      );
    }
    return recorder.endRecording();
  }

  static void draw(Canvas canvas) => canvas.drawPicture(_picture);
}
