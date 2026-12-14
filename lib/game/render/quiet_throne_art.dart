import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_throne_arena.dart';

/// 月燕与月冠只是可读的分区地标；只有目录中的砖参与碰撞。
abstract final class QuietThroneArt {
  static const _tile = GameConstants.tileSize;
  static final _pearl = Paint()..color = const Color(0xFFE9D9FD);
  static final _pink = Paint()..color = const Color(0xFFDCA9C9);
  static final _soft = Paint()..color = const Color(0xDF846EAB);
  static final _gold = Paint()..color = const Color(0xFFF4D8B6);
  static final _eye = Paint()..color = const Color(0xFF58416B);
  static final _halo = Paint()..color = const Color(0x359F82D5);
  static final _line = Paint()
    ..color = const Color(0xAFDCC4ED)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3.5;

  static void draw(Canvas canvas, double floor, double mid) {
    _bird(canvas, Offset(8 * _tile, floor - 41), 1, .96);
    final center = Offset(mid + .5 * _tile, floor - 185);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 490, height: 368),
      _halo,
    );
    final circle = Path()..addOval(Rect.fromCircle(center: center, radius: 85));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(center: center + const Offset(31, -24), radius: 70),
      );
    canvas.drawPath(Path.combine(PathOperation.difference, circle, cut), _gold);
    for (final (dx, dy, r) in const [
      (-172.0, -47.0, 4.0),
      (-119.0, -102.0, 6.0),
      (112.0, -66.0, 5.0),
      (155.0, 18.0, 4.0),
      (69.0, -91.0, 4.5),
    ]) {
      final point = center + Offset(dx, dy);
      canvas.drawLine(
        point - Offset(r * 2, 0),
        point + Offset(r * 2, 0),
        _line,
      );
      canvas.drawLine(
        point - Offset(0, r * 2),
        point + Offset(0, r * 2),
        _line,
      );
      canvas.drawCircle(point, r, _pearl);
    }
    for (final wing in QuietThroneArena.wings) {
      final a = mid + wing.start * _tile;
      final b = mid + wing.end * _tile;
      final top = floor - wing.rise * _tile;
      final support = Path()
        ..moveTo(a + 3, top + 8)
        ..quadraticBezierTo(a + 30, floor - 35, b - 5, floor - 18)
        ..lineTo(b - 5, top + 8)
        ..close();
      canvas.drawPath(support, _halo);
      canvas.drawLine(
        Offset(a + 12, top + 17),
        Offset(b - 10, top + 17),
        _line,
      );
    }
    _bird(canvas, Offset(mid - 10.2 * _tile, floor - 3 * _tile), 1, .92);
    _bird(canvas, Offset(mid + 6.8 * _tile, floor - 3 * _tile), -1, 1.05);
    final mat = RRect.fromRectAndRadius(
      Rect.fromLTWH(mid - 3.2 * _tile, floor - 10, 7.1 * _tile, 18),
      const Radius.circular(9),
    );
    canvas.drawRRect(mat, _halo);
    canvas.drawRRect(mat.deflate(2), _line);
  }

  static void _bird(
    Canvas canvas,
    Offset point,
    double direction,
    double scale,
  ) {
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.scale(scale * direction, scale);
    final wings = Path()
      ..moveTo(16, -15)
      ..cubicTo(5, -70, -66, -90, -78, -71)
      ..cubicTo(-63, -33, -50, -22, -21, -17)
      ..cubicTo(-32, -17, -54, -17, -66, -5)
      ..cubicTo(-43, 6, -23, 3, 14, -1)
      ..close();
    canvas.drawPath(wings, _soft);
    final bloom = Path()
      ..moveTo(6, -22)
      ..cubicTo(-16, -57, -42, -72, -70, -69)
      ..cubicTo(-57, -48, -37, -32, -18, -24)
      ..cubicTo(-43, -26, -54, -20, -59, -13)
      ..cubicTo(-27, -4, -1, -7, 6, -22)
      ..close();
    canvas.drawPath(bloom, _pink);
    canvas.drawOval(const Rect.fromLTWH(-19, -35, 50, 31), _pearl);
    canvas.drawCircle(const Offset(26, -38), 16, _pearl);
    canvas.drawPath(
      Path()
        ..moveTo(38, -41)
        ..lineTo(51, -35)
        ..lineTo(39, -33)
        ..close(),
      _gold,
    );
    canvas.drawCircle(const Offset(32, -39), 2.7, _eye);
    canvas.drawCircle(const Offset(30, -32), 3.1, _pink);
    canvas.drawLine(const Offset(11, -5), const Offset(16, 0), _line);
    canvas.restore();
  }
}
