import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/pale_photo_rail.dart';

/// 照片条是《素颜》这一段的起点地标；后面显露两块真实的回弹垫。
abstract final class PalePhotoArt {
  static final _frame = Paint()..color = const Color(0xE8F0D6B7);
  static final _ink = Paint()
    ..color = const Color(0x8FB87B83)
    ..strokeWidth = 3.3
    ..style = PaintingStyle.stroke;
  static final _card = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -180),
      Offset.zero,
      const [Color(0xDDDDF0ED), Color(0xB8F9D8D0), Color(0x86D7A28E)],
      const [0, .43, 1],
    );
  static final _leaf = Paint()..color = const Color(0xC0B8C7A0);
  static final _rose = Paint()..color = const Color(0xF3E8A4AF);

  static void drawGallery(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    canvas.save();
    canvas.translate(0, floor);
    final cord = Path()
      ..moveTo(2.3 * tile, -236)
      ..cubicTo(7 * tile, -214, 13 * tile, -217, 20 * tile, -256);
    canvas.drawPath(cord, _ink);
    for (final (index, (col, offset, pitch)) in [
      (6.1, 0.0, -.095),
      (9.15, 22.0, .06),
      (12.3, 33.0, -.065),
    ].indexed) {
      canvas.save();
      canvas.translate(col * tile, -155 + offset);
      canvas.rotate(pitch);
      final sheet = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-62, -77, 124, 162),
        const Radius.circular(12),
      );
      canvas.drawRRect(sheet, _frame);
      canvas.drawRRect(sheet, _ink);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-51, -66, 102, 113),
          const Radius.circular(6),
        ),
        _card,
      );
      switch (index) {
        case 0:
          canvas.drawCircle(const Offset(25, -40), 9, _rose);
          canvas.drawPath(
            Path()
              ..moveTo(-50, 44)
              ..quadraticBezierTo(-31, 0, -14, 18)
              ..quadraticBezierTo(13, -11, 47, 36)
              ..lineTo(47, 45)
              ..close(),
            _leaf,
          );
        case 1:
          canvas.drawOval(const Rect.fromLTWH(-47, 5, 94, 39), _leaf);
          canvas.drawPath(
            Path()
              ..moveTo(-44, 17)
              ..quadraticBezierTo(0, -28, 43, 17)
              ..moveTo(-44, 22)
              ..quadraticBezierTo(0, -23, 43, 22),
            _ink,
          );
          for (final x in [-31.0, -16.0, 0.0, 16.0, 31.0]) {
            canvas.drawLine(Offset(x, 22), Offset(x, 33), _ink);
          }
        case 2:
          canvas.drawPath(
            Path()
              ..moveTo(-46, 27)
              ..quadraticBezierTo(-14, -3, 11, -15)
              ..lineTo(41, -34)
              ..moveTo(-14, -3)
              ..lineTo(2, -29)
              ..moveTo(11, -15)
              ..lineTo(35, -3),
            _ink,
          );
          for (final (x, y, r) in [
            (39.0, -35.0, 7.0),
            (3.0, -31.0, 7.0),
            (-8.0, -22.0, 5.0),
            (34.0, -5.0, 6.0),
            (-24.0, 2.0, 7.0),
            (20.0, -15.0, 4.0),
          ]) {
            canvas.drawCircle(Offset(x, y), r, _rose);
          }
      }
      canvas.drawCircle(const Offset(-7, -77), 5.0, _rose);
      canvas.drawLine(const Offset(-21, 62), const Offset(22, 62), _ink);
      canvas.restore();
    }
    for (final data in PalePhotoRail.pads) {
      final x = (data.col + .5) * tile;
      final y = -data.rise * tile;
      for (final side in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x + side * 34, y + 4)
            ..lineTo(x + side * 47, y - 18)
            ..lineTo(x + side * 66, y - 39),
          _ink,
        );
        canvas.drawCircle(Offset(x + side * 67, y - 42), 4.1, _rose);
      }
    }
    canvas.restore();
  }

  static void drawGuest(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    bool warning,
  ) {
    canvas.save();
    canvas.scale(size.width / 44, size.height / 42);
    final flying = kind == EnemyKind.swooper;
    final rolling = kind == EnemyKind.roller;
    final tint = switch (kind) {
      EnemyKind.trapper => const Color(0xFFB7C8A2),
      EnemyKind.swooper => const Color(0xFFEAB4C7),
      EnemyKind.shell => const Color(0xFFD3A2C1),
      _ => const Color(0xFFEDBBAC),
    };
    final glaze = Paint()
      ..shader = Gradient.linear(const Offset(12, 7), const Offset(32, 38), [
        const Color(0xFFFFF0DF),
        tint,
      ]);
    if (flying) {
      for (final d in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(22, 23)
            ..quadraticBezierTo(22 + d * 22, -5, 22 + d * 21, 11)
            ..quadraticBezierTo(22 + d * 24, 25, 22 + d * 6, 29)
            ..close(),
          glaze,
        );
      }
    } else {
      canvas.drawOval(const Rect.fromLTWH(4, 32, 36, 9), _frame);
    }
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(5, 7, 34, 29),
      Radius.circular(rolling ? 14 : 7),
    );
    canvas.drawRRect(frame, glaze);
    canvas.drawRRect(frame, _ink);
    if (kind == EnemyKind.shell || kind == EnemyKind.bruiser) {
      canvas.drawRRect(frame.deflate(4), _ink);
    }
    for (final x in [16.0, 28.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 21),
          width: 4.5,
          height: warning ? 6.3 : 4.5,
        ),
        _ink,
      );
    }
    if (warning) canvas.drawCircle(const Offset(22, 6), 4.8, _rose);
    canvas.drawArc(const Rect.fromLTWH(19, 25, 6, 4), 0, 3.14, false, _ink);
    canvas.restore();
  }
}
