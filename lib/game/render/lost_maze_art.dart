import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_maze_stairs.dart';

/// 石梯迷宫的层间穿行。岩拱逐步退进暮色，实际踏面保留亮边。
abstract final class LostMazeArt {
  static final _purple = Paint()..color = const Color(0x9C76668E);
  static final _line = Paint()
    ..color = const Color(0xC5BDACC4)
    ..strokeWidth = 2.3
    ..style = PaintingStyle.stroke;
  static final _light = Paint()..color = const Color(0xCFEDC4CC);
  static final _mist = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -525),
      Offset.zero,
      const [Color(0x00695A96), Color(0x7462588F), Color(0xA9414064)],
      const [0, .51, 1],
    );

  static void drawAisles(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(LostMazeStairs.shoe.left * GameConstants.tileSize, floor);
    for (var i = 0; i < 5; i++) {
      final x = 17.0 + i * 312;
      final rise = 188.0 + i * 72;
      final base = Path()
        ..moveTo(x - 97, 0)
        ..lineTo(x - 92, -rise + 83)
        ..quadraticBezierTo(x - 57, -rise, x, -rise - 20)
        ..quadraticBezierTo(x + 98, -rise + 1, x + 117, -rise + 83)
        ..lineTo(x + 117, 0)
        ..close();
      canvas.drawPath(base, _mist);
      canvas.drawPath(base, _line);
      for (var k = 0; k < 4; k++) {
        final dy = -25.0 - k * 31;
        canvas.drawLine(Offset(x - 89, dy), Offset(x - 66, dy), _line);
        canvas.drawLine(Offset(x + 96, dy), Offset(x + 115, dy), _line);
      }
      for (final dx in [-65.0, 87.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x + dx, -77), width: 15, height: 22),
            const Radius.circular(5),
          ),
          _purple,
        );
        canvas.drawCircle(Offset(x + dx, -77), 4.1, _light);
      }
    }
    canvas.restore();
  }

  static void drawWarden(Canvas canvas, Size size, EnemyKind kind, bool alert) {
    canvas.save();
    canvas.scale(size.width / 47, size.height / 44);
    final wing = kind == EnemyKind.swooper;
    final heavy = kind == EnemyKind.shell || kind == EnemyKind.bruiser;
    final fast = kind == EnemyKind.roller;
    final color = switch (kind) {
      EnemyKind.walker => const Color(0xFFD8BAD5),
      EnemyKind.trapper => const Color(0xFFB399D0),
      EnemyKind.swooper => const Color(0xFFABBEDB),
      _ => const Color(0xFFC5AFF3),
    };
    final fill = Paint()
      ..shader = Gradient.linear(const Offset(10, 8), const Offset(32, 38), [
        const Color(0xFFF7E8EC),
        color,
      ]);
    if (wing) {
      for (final dx in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(23.0, 24)
            ..quadraticBezierTo(23 + 17 * dx, -3, 23 + 22 * dx, 9)
            ..quadraticBezierTo(23 + 27 * dx, 22, 23 + 8 * dx, 31)
            ..close(),
          fill,
        );
      }
    } else {
      canvas.drawOval(const Rect.fromLTWH(2, 31, 43, 11), _purple);
    }
    final masonry = RRect.fromLTRBR(
      5,
      heavy || fast ? 8 : 11,
      42,
      36,
      Radius.circular(fast ? 14 : (heavy ? 6 : 9)),
    );
    canvas.drawRRect(masonry, fill);
    canvas.drawRRect(masonry, _line);
    canvas.drawLine(const Offset(9, 16), const Offset(38, 16), _line);
    for (final x in [17.0, 30.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 23),
          width: 3.9,
          height: alert ? 5.9 : 4.7,
        ),
        _purple,
      );
    }
    if (kind == EnemyKind.walker || alert) {
      canvas.drawCircle(const Offset(23.5, 8), alert ? 4.4 : 3.4, _light);
    }
    canvas.drawLine(const Offset(21, 29), const Offset(26, 29), _line);
    canvas.restore();
  }
}
