import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/nameless_tower.dart';

/// 空名牌和断阶与前三座水镜完全不同。扣环只标悬住客的位置，不是可站的砖。
abstract final class NamelessTowerArt {
  static final _ink = Paint()
    ..color = const Color(0xDB547594)
    ..strokeWidth = 2.7
    ..style = PaintingStyle.stroke;
  static final _sky = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -393),
      Offset.zero,
      const [Color(0x487AA1BE), Color(0xAA84ABBA), Color(0xB042607A)],
      const [0, .55, 1],
    );
  static final _cream = Paint()..color = const Color(0xEDF3F3E8);
  static final _rose = Paint()..color = const Color(0xE5E6B5D1);

  static void drawTower(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    canvas.save();
    canvas.translate(0, floor);
    for (final (col, height) in [(6.0, 270.0), (11.5, 330.0), (31.4, 429.0)]) {
      final x = col * tile;
      final wall = Path()
        ..moveTo(x - 91, 0)
        ..lineTo(x - 91, -height + 46)
        ..lineTo(x - 103, -height + 27)
        ..lineTo(x - 103, -height + 2)
        ..lineTo(x - 63, -height + 2)
        ..lineTo(x - 63, -height + 18)
        ..lineTo(x - 21, -height + 18)
        ..lineTo(x - 21, -height + 2)
        ..lineTo(x + 21, -height + 2)
        ..lineTo(x + 21, -height + 18)
        ..lineTo(x + 63, -height + 18)
        ..lineTo(x + 63, -height + 2)
        ..lineTo(x + 103, -height + 2)
        ..lineTo(x + 103, -height + 27)
        ..lineTo(x + 91, -height + 46)
        ..lineTo(x + 91, 0)
        ..close();
      canvas.drawPath(wall, _sky);
      canvas.drawPath(wall, _ink);
      canvas.drawLine(
        Offset(x - 99, -height + 27),
        Offset(x + 99, -height + 27),
        _ink,
      );
      canvas.drawLine(
        Offset(x - 88, -height + 49),
        Offset(x + 88, -height + 49),
        _ink,
      );

      final label = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 44, -height + 80, 88, 36),
        const Radius.circular(10),
      );
      canvas.drawRRect(label, _cream);
      canvas.drawRRect(label, _ink);
      canvas.drawCircle(Offset(x - 30, -height + 98), 3.4, _rose);
      canvas.drawCircle(Offset(x + 30, -height + 98), 3.4, _rose);
      for (var z = 0; z < 4; z++) {
        final y = -37.0 - z * 33;
        canvas.drawLine(Offset(x - 84, y), Offset(x - 63, y), _ink);
        canvas.drawLine(Offset(x + 63, y), Offset(x + 84, y), _ink);
      }
    }
    for (final (col: col, rise: rise) in NamelessTower.steps) {
      final x = (col + .5) * tile;
      final y = -rise * tile;
      canvas.drawLine(Offset(x, y - 98), Offset(x, y - 56), _ink);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y - 55), width: 15, height: 11),
        _rose,
      );
      canvas.drawArc(
        Rect.fromLTWH(x - 31, y + 3, 62, 20),
        .13,
        2.87,
        false,
        _ink,
      );
    }
    canvas.restore();
  }

  static void drawGuest(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    bool hanging,
  ) {
    canvas.save();
    canvas.scale(size.width / 44, size.height / 42);
    final mask = Paint()
      ..shader = Gradient.linear(const Offset(8, 1), const Offset(29, 37), [
        const Color(0xFFF9F1F0),
        hanging ? const Color(0xFFAACFDC) : const Color(0xFFB7B4E0),
      ]);
    if (hanging || kind == EnemyKind.swooper) {
      for (final d in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(22, 24)
            ..quadraticBezierTo(22 + d * 18, -3, 22 + d * 21, 10)
            ..lineTo(22 + d * 10, 31)
            ..close(),
          _rose,
        );
      }
    } else {
      canvas.drawOval(const Rect.fromLTWH(3, 30, 38, 10), _cream);
    }
    final maskFrame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5, 6, 34, 30),
      Radius.circular(hanging ? 13 : 9),
    );
    canvas.drawRRect(maskFrame, mask);
    canvas.drawRRect(maskFrame, _ink);
    for (final x in [16.0, 28.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 20), width: 4.1, height: 5.1),
        _ink,
      );
    }
    if (hanging) canvas.drawOval(const Rect.fromLTWH(16, 1, 12, 6), _rose);
    canvas.drawArc(const Rect.fromLTWH(18, 24, 8, 4), 0, 3.14, false, _ink);
    canvas.restore();
  }
}
