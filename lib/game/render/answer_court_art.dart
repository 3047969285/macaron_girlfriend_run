import 'dart:ui';

import 'package:macaron_girlfriend_run/data/answer_court.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 低平的回信庭：檐廊、浅粉信页与雾绿木栏，不沿用玻璃镜桥。
abstract final class AnswerCourtArt {
  static final _cream = Paint()..color = const Color(0xEAFDF0E0);
  static final _rose = Paint()..color = const Color(0xD0BC6679);
  static final _line = Paint()
    ..color = const Color(0x997B9B88)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  static final _lip = Paint()
    ..color = const Color(0xFFFEEFDA)
    ..strokeWidth = 3;

  static final _picture = _buildCourt();

  static Picture _buildCourt() {
    const tile = GameConstants.tileSize;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (column, breadth) in [
      (3, 12),
      (17, 10),
      (AnswerCourt.bossColumn - 17, 10),
      (AnswerCourt.bossColumn - 4, 10),
    ]) {
      final x = column * tile;
      final width = breadth * tile;
      for (var pillar = x + 20; pillar < x + width; pillar += 122) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(pillar, -183, 15, 183),
            const Radius.circular(6),
          ),
          _cream,
        );
      }
      final eave = Path()
        ..moveTo(x - 16, -177)
        ..quadraticBezierTo(x + width * .5, -223, x + width + 16, -177)
        ..quadraticBezierTo(x + width * .5, -184, x - 16, -177)
        ..close();
      canvas.drawPath(eave, _rose);
      canvas.drawPath(eave, _line);
      for (final fraction in [.23, .66]) {
        final left = x + width * fraction;
        final paper = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, -146, 92, 63),
          const Radius.circular(8),
        );
        canvas.drawLine(
          Offset(left + 46, -191),
          Offset(left + 46, -146),
          _line,
        );
        canvas.drawRRect(paper, _cream);
        canvas.drawRRect(paper, _line);
        canvas.drawPath(
          Path()
            ..moveTo(left + 1, -140)
            ..lineTo(left + 46, -108)
            ..lineTo(left + 91, -140)
            ..moveTo(left + 1, -86)
            ..lineTo(left + 33, -113)
            ..moveTo(left + 91, -86)
            ..lineTo(left + 59, -113),
          _line,
        );
        canvas.drawCircle(Offset(left + 46, -108), 6, _rose);
      }
    }
    return recorder.endRecording();
  }

  static void drawCourt(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    canvas.drawPicture(_picture);
    canvas.restore();
  }

  static void drawDeck(Canvas canvas, Size size) {
    final rail = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(7),
    );
    canvas.drawRRect(rail, _rose);
    canvas.drawRRect(rail.deflate(2.5), _cream);
    canvas.drawLine(Offset(7, 3), Offset(size.width - 7, 3), _lip);
    for (var x = 23.0; x < size.width - 12; x += 48) {
      canvas.drawLine(Offset(x, 7), Offset(x, size.height - 3), _line);
    }
  }
}
