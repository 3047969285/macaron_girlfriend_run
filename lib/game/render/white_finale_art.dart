import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_finale_course.dart';

abstract final class WhiteFinaleArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xff6f5665);
  static const _lead = Color(0xffa997ac);
  static const _snow = Color(0xfff1edf0);
  static const _gold = Color(0xffeecaa2);
  static final _p = Paint()..strokeCap = StrokeCap.round;

  static void drawCourtyard(Canvas canvas, double floor) {
    for (final (col, width, rise) in [
      (6.0, 197.0, 243.0),
      (19.0, 228.0, 309.0),
      (149.0, 166.0, 240.0),
      (169.6, 380.0, 382.0),
      (180.0, 178.0, 264.0),
    ]) {
      final x = col * _tile;
      final top = floor - rise;
      final wall = Path()
        ..moveTo(x - width / 2, floor)
        ..lineTo(x - width / 2, top + 46)
        ..lineTo(x - width * .31, top + 46)
        ..lineTo(x - width * .31, top + 25)
        ..lineTo(x - width * .17, top + 25)
        ..lineTo(x - width * .17, top)
        ..lineTo(x + width * .17, top)
        ..lineTo(x + width * .17, top + 25)
        ..lineTo(x + width * .31, top + 25)
        ..lineTo(x + width * .31, top + 46)
        ..lineTo(x + width / 2, top + 46)
        ..lineTo(x + width / 2, floor)
        ..close();
      canvas.drawPath(
        wall,
        _p
          ..shader = Gradient.linear(
            Offset(x - width * .52, top),
            Offset(x + width * .44, floor),
            const [Color(0xf4eae4e8), Color(0xee9c8b9c)],
          ),
      );
      _p.shader = null;
      final recess = Path()
        ..moveTo(x - width * .30, floor)
        ..lineTo(x - width * .30, top + rise * .54)
        ..quadraticBezierTo(
          x,
          top + rise * .28,
          x + width * .30,
          top + rise * .54,
        )
        ..lineTo(x + width * .30, floor)
        ..close();
      canvas.drawPath(
        recess,
        _p
          ..shader = Gradient.linear(
            Offset(x - width * .23, top + rise * .5),
            Offset(x + width * .31, floor),
            const [Color(0xf1604c61), Color(0xef534350), Color(0xea80717e)],
            const [0, .42, 1],
          ),
      );
      _p.shader = null;
      canvas.drawPath(
        recess,
        _p
          ..style = PaintingStyle.stroke
          ..color = const Color(0xaaeee3e8)
          ..strokeWidth = 4.5,
      );
      _p.style = PaintingStyle.fill;
      for (final lane in [-.24, -.16, -.08, 0.0, .08, .16, .24]) {
        final barX = x + width * lane;
        final barTop = top + rise * (.42 + lane.abs() * .46);
        canvas.drawLine(
          Offset(barX, barTop),
          Offset(barX, floor - 4),
          _p
            ..color = const Color(0x48523f50)
            ..strokeWidth = 2.6,
        );
      }
      for (final (lane, lift, length) in [
        (-.49, 46.0, .18),
        (-.30, 25.0, .12),
        (-.16, 0.0, .32),
        (.18, 25.0, .12),
        (.32, 46.0, .17),
      ]) {
        final from = x + width * lane;
        final y = top + lift;
        final end = from + width * length;
        final powder = Path()
          ..moveTo(from, y)
          ..lineTo(end, y)
          ..quadraticBezierTo(
            end - width * .04,
            y + 11,
            from + width * .068,
            y + 8,
          )
          ..quadraticBezierTo(from + width * .026, y + 15, from, y)
          ..close();
        canvas.drawPath(powder, _p..color = const Color(0xeff9f3f4));
      }
      for (var y = top + 90; y < floor - 8; y += 22) {
        for (final sign in [-1, 1]) {
          canvas.drawLine(
            Offset(x + sign * width * .35, y),
            Offset(x + sign * width * .49, y),
            _p
              ..color = const Color(0x8277627e)
              ..strokeWidth = 1.6,
          );
        }
      }
      final badge = Offset(x, top + 67);
      canvas.drawCircle(badge, 24, _p..color = _ink);
      canvas.drawCircle(badge, 21, _p..color = _gold);
      canvas.drawCircle(
        badge,
        18.4,
        _p
          ..color = const Color(0x88664d59)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .85,
      );
      _p.style = PaintingStyle.fill;
      final horse = Path()
        ..moveTo(badge.dx - 14, badge.dy + 10)
        ..quadraticBezierTo(
          badge.dx - 8,
          badge.dy - 11,
          badge.dx + 5,
          badge.dy - 13,
        )
        ..lineTo(badge.dx + 6, badge.dy - 19)
        ..lineTo(badge.dx + 11, badge.dy - 10)
        ..lineTo(badge.dx + 18, badge.dy - 3)
        ..quadraticBezierTo(
          badge.dx + 18,
          badge.dy + 4,
          badge.dx + 10,
          badge.dy + 3,
        )
        ..lineTo(badge.dx + 4, badge.dy + 1)
        ..lineTo(badge.dx + 4, badge.dy + 12)
        ..close();
      canvas.drawPath(horse, _p..color = _snow);
      canvas.drawCircle(badge + const Offset(9.5, -6), 1.6, _p..color = _ink);
    }
    final center = (WhiteFinaleCourse.bossColumn + .5) * _tile;
    for (final side in [-1, 1]) {
      final x = center + side * 229;
      final post = Offset(x, floor - 76);
      canvas.drawLine(
        post,
        Offset(x, floor),
        _p
          ..color = _ink
          ..strokeWidth = 3,
      );
      final soft = Path()
        ..moveTo(x, floor - 75)
        ..quadraticBezierTo(
          x + side * 26,
          floor - 82,
          x + side * 51,
          floor - 70,
        )
        ..lineTo(x + side * 42, floor - 44)
        ..quadraticBezierTo(x + side * 20, floor - 52, x, floor - 45)
        ..close();
      canvas.drawPath(soft, _p..color = const Color(0xffdaa2b2));
      canvas.drawCircle(post, 5, _p..color = _gold);
    }
  }

  static void drawHorseTracks(Canvas canvas, double floor) {
    for (final (from, to) in [(0, 41), (43, 66), (149, 188)]) {
      canvas.drawRect(
        Rect.fromLTWH(from * _tile, floor + 2, (to - from) * _tile, 17),
        _p..color = _lead,
      );
      for (var x = from * _tile + 3; x < to * _tile - 12; x += 48) {
        const outline = Radius.circular(3);
        canvas.drawRRect(
          RRect.fromLTRBR(x, floor + 3, x + 41, floor + 13, outline),
          _p..color = _snow,
        );
      }
    }
    final left = WhiteFinaleCourse.bossColumn - 2.5;
    final right = WhiteFinaleCourse.bossColumn + 3.5;
    for (var col = left; col < right; col += .8) {
      final x = col * _tile;
      final shoe = Path()
        ..moveTo(x - 6, floor + 14)
        ..quadraticBezierTo(x - 8, floor + 5, x, floor + 4)
        ..quadraticBezierTo(x + 8, floor + 5, x + 6, floor + 14);
      canvas.drawPath(
        shoe,
        _p
          ..color = _ink
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke,
      );
      _p.style = PaintingStyle.fill;
    }
  }
}
