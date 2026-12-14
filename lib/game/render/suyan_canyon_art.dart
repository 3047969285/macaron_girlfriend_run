import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_canyon.dart';

abstract final class SuyanCanyonArt {
  static const _tile = GameConstants.tileSize;
  static const _sand = Color(0xFFDAAE8E);
  static const _rose = Color(0xFFD897A2);
  static const _moss = Color(0xFF91B7A1);
  static const _cream = Color(0xFFFFEBCD);
  static const _ink = Color(0xFF5A3A51);

  static final _paint = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  static void drawCanyon(Canvas canvas, double floor) {
    for (final (wall, side) in [
      (SuyanCanyon.leftWall, 1),
      (SuyanCanyon.rightWall, -1),
    ]) {
      final left = wall.col * _tile;
      final top = floor - wall.top * _tile;
      final height = (wall.top - wall.bottom + 1) * _tile;
      final edge = left + (side > 0 ? 0 : _tile);
      final outside = -side.toDouble();
      final shoulder = Path()
        ..moveTo(edge, top + 9)
        ..quadraticBezierTo(
          edge + outside * 34,
          top + 13,
          edge + outside * 43,
          top + height * .34,
        )
        ..cubicTo(
          edge + outside * 75,
          top + height * .63,
          edge + outside * 86,
          top + height * .9,
          edge,
          top + height - 3,
        )
        ..close();
      _paint.shader = Gradient.linear(
        Offset(edge, top),
        Offset(edge + outside * 79, top + height),
        const [Color(0x93F1C5A5), Color(0x738F759C), Color(0x45DBB798)],
        const [0, .72, 1],
      );
      canvas.drawPath(shoulder, _paint);
      _paint.shader = null;
      final slab = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, _tile, height),
        const Radius.circular(7),
      );
      _paint.shader = Gradient.linear(
        Offset(left, top),
        Offset(left + _tile, top + height * .6),
        const [Color(0xFFEBC8A7), Color(0xFFE2B2A8), Color(0xFFB687A2)],
        const [0, .51, 1],
      );
      canvas.drawRRect(slab, _paint);
      _paint.shader = null;
      _stroke.color = const Color(0xFFEFCDBA);
      canvas.drawRRect(slab, _stroke);
      final face = left + (side > 0 ? _tile - 3 : 3);
      for (var y = top + 33; y < top + height - 12; y += 41) {
        _stroke.color = const Color(0xBD946D83);
        canvas.drawPath(
          Path()
            ..moveTo(left + 3, y - 2)
            ..cubicTo(
              left + 15,
              y + 6,
              left + 31,
              y - 5,
              left + _tile - 3,
              y + 1,
            ),
          _stroke,
        );
        _paint.color = _cream;
        canvas.drawPath(
          Path()
            ..moveTo(face - side * 13, y + 11)
            ..lineTo(face, y + 2)
            ..lineTo(face, y + 16)
            ..close(),
          _paint,
        );
      }
      for (var n = 0; n < 4; n++) {
        final x = left + 6 + n * 13;
        _paint.color = n.isEven ? _moss : _rose;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, top - n % 3 * 3),
            width: 19,
            height: 8,
          ),
          _paint,
        );
      }
    }
    final shelf = SuyanCanyon.overlook;
    final y = floor - shelf.rise * _tile;
    for (var col = shelf.left + 1; col < shelf.right; col += 3) {
      final x = (col + .5) * _tile;
      _stroke.color = _sand;
      canvas.drawLine(Offset(x, y - 31), Offset(x, y - 5), _stroke);
      _paint.color = _cream;
      canvas.drawCircle(Offset(x, y - 32), 5.5, _paint);
      if (col + 3 < shelf.right) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 24)
            ..quadraticBezierTo(x + _tile * 1.5, y - 1, x + _tile * 3, y - 24),
          _stroke,
        );
      }
    }
  }

  static bool isCanyonVisitor(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 5 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double distance,
    bool alert,
  ) {
    final w = size.width;
    final h = size.height;
    final rabbit = kind == EnemyKind.walker;
    final stone = kind == EnemyKind.roller;
    final y = -h * .39 + math.sin(distance * .16) * h * .048;
    void oval(double x, double cy, double width, double height, Color color) {
      _paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, cy),
          width: width * w,
          height: height * h,
        ),
        _paint,
      );
    }

    if (rabbit) {
      oval(-.18, y - .31 * h, .13, .41, _rose);
      oval(.15, y - .32 * h, .13, .42, _rose);
      oval(-.18, y - .34 * h, .06, .28, _cream);
      oval(.15, y - .35 * h, .06, .28, _cream);
    } else if (!stone) {
      oval(0, y - .20 * h, .88, .35, _rose);
      for (final x in [-.26, 0.0, .26]) {
        oval(x, y - .24 * h, .11, .10, _cream);
      }
    }
    oval(-.22, y + .22 * h, .14, .14, _ink);
    oval(.22, y + .22 * h, .14, .14, _ink);
    oval(
      0,
      y,
      rabbit
          ? .71
          : stone
          ? .83
          : .53,
      .55,
      rabbit
          ? _cream
          : stone
          ? _moss
          : _sand,
    );
    if (stone) {
      _stroke.color = _cream;
      canvas.drawPath(
        Path()
          ..moveTo(-.30 * w, y + .04 * h)
          ..quadraticBezierTo(0, y - .20 * h, .34 * w, y + .044 * h),
        _stroke,
      );
    }
    for (final eye in [-.105, .11]) {
      oval(eye, y - .049 * h, .065, alert ? .15 : .09, _ink);
    }
    oval(0, y + .077 * h, .08, .06, _rose);
    if (alert) {
      oval(.37, y - .26 * h, .10, .19, _cream);
      oval(.37, y - .12 * h, .075, .069, _cream);
    }
  }
}
