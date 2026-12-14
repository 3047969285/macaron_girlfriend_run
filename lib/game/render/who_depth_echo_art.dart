import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/who_depth_echo.dart';

/// 深处仍是「未说的答案」，让空席、垂灯和井壁的声音纹路带路，而不是镜片。
abstract final class WhoDepthEchoArt {
  static final _picture = _build();
  static final _teal = Paint()..color = const Color(0xA75B8F8E);
  static final _ink = Paint()
    ..color = const Color(0xDD506E77)
    ..strokeWidth = 4
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static final _plaster = Paint()..color = const Color(0x9AF2E9D7);
  static final _brass = Paint()..color = const Color(0xE9F7D19A);
  static final _ivory = Paint()..color = const Color(0xB9FDF0DC);

  static Picture _build() {
    const t = GameConstants.tileSize;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (column, y, warm) in [
      (41.3, 6, true),
      (48.0, 6, false),
      (36.0, 11, true),
      (43.1, 14, true),
      (36.0, 16, false),
      (25.8, 21, true),
      (23.4, 31, false),
      (26.9, 41, true),
    ]) {
      final x = column * t;
      final floor = y * t;
      final niche = Path()
        ..moveTo(x - 71, floor)
        ..lineTo(x - 71, floor - 74)
        ..cubicTo(x - 70, floor - 147, x + 70, floor - 147, x + 71, floor - 74)
        ..lineTo(x + 71, floor)
        ..close();
      canvas.drawPath(niche, _plaster);
      canvas.drawPath(niche, _ink);
      final bench = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, floor - 30), width: 100, height: 17),
        const Radius.circular(7),
      );
      canvas.drawRRect(bench, _teal);
      for (final direction in [-1, 1]) {
        final end = x + direction * 38;
        canvas.drawLine(Offset(end, floor - 25), Offset(end, floor - 8), _ink);
      }
      canvas.drawLine(Offset(x, floor - 121), Offset(x, floor - 82), _ink);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, floor - 71), width: 28, height: 25),
          const Radius.circular(10),
        ),
        warm ? _brass : _ivory,
      );
    }

    final x = (WhoDepthEcho.mouth.left + .6) * t;
    final top = 10.5 * t;
    final shelf = WhoDepthEcho.row * t;
    final panel = RRect.fromRectAndRadius(
      Rect.fromLTRB(x - 52, top, x + 56, shelf - 2),
      const Radius.circular(30),
    );
    canvas.drawRRect(panel, _teal);
    for (var n = 0; n < 3; n++) {
      final y = top + 37 + n * 40.0;
      canvas.drawPath(
        Path()
          ..moveTo(x - 17, y - 8)
          ..quadraticBezierTo(x, y + 16, x + 17, y - 8),
        _ink,
      );
    }
    canvas.drawCircle(Offset(x, shelf - 22), 6, _brass);
    return recorder.endRecording();
  }

  static void draw(Canvas canvas) => canvas.drawPicture(_picture);
}
