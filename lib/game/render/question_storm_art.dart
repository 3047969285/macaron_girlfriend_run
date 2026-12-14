import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/question_storm.dart';

/// 在原镜城背景上铺出暴风设备。镀金铆钉、悬索和支座分别提示实体落点。
abstract final class QuestionStormArt {
  static final _bronze = Paint()..color = const Color(0xE675668D);
  static final _white = Paint()
    ..color = const Color(0xD9FAE5CB)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _reflection = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -390),
      Offset.zero,
      const [Color(0x004E456D), Color(0x99675F9A), Color(0x454e5576)],
      const [0, .52, 1],
    );

  static void drawCanopy(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    for (final (col, rise) in QuestionStorm.crates) {
      final x = (col + 1) * GameConstants.tileSize;
      final canopy = Path()
        ..moveTo(x - 201, 0)
        ..lineTo(x - 191, -205)
        ..cubicTo(x - 158, -418, x + 135, -419, x + 191, -220)
        ..lineTo(x + 203, 0)
        ..close();
      canvas.drawPath(canopy, _reflection);
      canvas.drawPath(
        Path()
          ..moveTo(x - 175, -162)
          ..lineTo(x - 142, -224)
          ..lineTo(x - 70, -257)
          ..moveTo(x + 70, -257)
          ..lineTo(x + 142, -224)
          ..lineTo(x + 175, -162),
        _white,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, -rise - 42), width: 28, height: 11),
        _bronze,
      );
      for (final dx in [-43.0, 43.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + dx - 7, -92, 14, 91),
            const Radius.circular(7),
          ),
          _bronze,
        );
        canvas.drawLine(Offset(x + dx, -85), Offset(x + dx, -13), _white);
      }
      for (final dx in [-160.0, -130.0, 128.0, 159.0]) {
        final y = -137 - (179 - dx.abs()) * 1.6;
        canvas.drawCircle(Offset(x + dx, y), 4.2, _white);
      }
    }
    canvas.restore();
  }

  static void drawActor(Canvas canvas, Size size, EnemyKind kind, bool alert) {
    canvas.save();
    canvas.scale(size.width / 45, size.height / 43);
    final wing = kind == EnemyKind.swooper;
    final coil = kind == EnemyKind.hopper;
    final guard = kind == EnemyKind.bruiser || kind == EnemyKind.shell;
    final spin = kind == EnemyKind.roller;
    final tint = switch (kind) {
      EnemyKind.trapper => const Color(0xFFF3BF9F),
      EnemyKind.swooper => const Color(0xFF9BCAD6),
      EnemyKind.roller => const Color(0xFFAAA0D8),
      EnemyKind.shell => const Color(0xFFD3A5C5),
      _ => const Color(0xFFA4CFC8),
    };
    final glow = Paint()
      ..shader = Gradient.linear(const Offset(15, 6), const Offset(29, 42), [
        const Color(0xFFFFF3E8),
        tint,
      ]);
    if (wing || coil) {
      for (final side in [-1.0, 1.0]) {
        final root = wing ? 20.0 : 34.0;
        final tip = wing ? 0.0 : 41.0;
        canvas.drawPath(
          Path()
            ..moveTo(22.5 + 6 * side, root)
            ..quadraticBezierTo(
              22.5 + 18 * side,
              tip,
              22.5 + 21 * side,
              tip + 8,
            )
            ..lineTo(22.5 + 14 * side, root + 8)
            ..close(),
          glow,
        );
      }
    } else if (guard || spin) {
      canvas.drawOval(const Rect.fromLTWH(1, 4, 43, 36), _bronze);
      for (final x in [6.0, 39.0]) {
        canvas.drawCircle(Offset(x, 23), 2.1, _white);
      }
    }
    final box = RRect.fromRectAndRadius(
      Rect.fromLTRB(7, guard ? 6 : 10, 38, 35),
      const Radius.circular(11),
    );
    canvas.drawRRect(box, glow);
    canvas.drawRRect(box, _white);
    for (final x in [16.0, 29.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 20),
          width: 4,
          height: alert ? 6 : 4.7,
        ),
        _bronze,
      );
    }
    if (alert) canvas.drawCircle(const Offset(22.5, 3), 3.2, _white);
    canvas.drawArc(const Rect.fromLTWH(19, 25, 8, 5), 0, 3.14, false, _white);
    canvas.restore();
  }
}
