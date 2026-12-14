import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_dew.dart';

abstract final class SuyanDewArt {
  static const _tile = GameConstants.tileSize;
  static const _pink = Color(0xFFE39EAD);
  static const _cream = Color(0xFFFFECD0);
  static const _iris = Color(0xFFB2D8C6);
  static const _ink = Color(0xFF64405A);
  static final _paint = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  static void drawMembrane(
    Canvas canvas,
    Size size,
    double center,
    double ripple,
  ) {
    final w = size.width;
    final h = size.height;
    final wave = Path()
      ..moveTo(0, 2)
      ..quadraticBezierTo(w * .5, -1, w, 2)
      ..cubicTo(w * .95, h * .95, w * .10, h * 1.8, 0, 2)
      ..close();
    _paint.color = const Color(0xA88CDCD8);
    canvas.drawPath(wave, _paint);
    _stroke.color = const Color(0xFFF3FDF0);
    canvas.drawPath(wave, _stroke);
    _paint.color = const Color(0xD9F9FFED);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, 0, w - 12, 3.7),
        const Radius.circular(2),
      ),
      _paint,
    );
    for (var x = 29.0; x < w - 16; x += 43) {
      _paint.color = const Color(0xB6C9FAEB);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, h * .7), width: 13, height: 4),
        _paint,
      );
    }
    if (ripple > 0) {
      final spread = 14 + (1 - ripple) * 68;
      _stroke.color = const Color(0xFFF7FDF1).withValues(alpha: ripple);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center, h * .49),
          width: spread,
          height: spread * .27,
        ),
        _stroke,
      );
    }
  }

  static void drawChamber(Canvas canvas, double floor) {
    final x0 = SuyanDew.chamber.left * _tile + 13;
    final x1 = SuyanDew.chamber.right * _tile - 13;
    final center = (x0 + x1) / 2;
    final y0 = floor - SuyanDew.membrane.rise * _tile;
    final y1 = floor - SuyanDew.chamber.rise * _tile - 8;
    final glass = Path()
      ..moveTo(x0, y0 + 14)
      ..quadraticBezierTo(center, y0 - 16, x1, y0 + 14)
      ..cubicTo(x1 - 13, y1 + 11, center + 82, y1 + 30, center, y1 + 33)
      ..cubicTo(center - 82, y1 + 30, x0 + 13, y1 + 11, x0, y0 + 14)
      ..close();
    _paint.shader = Gradient.linear(
      Offset(x0, y0),
      Offset(x1, y1),
      const [Color(0xBCF7F2DF), Color(0x57B9EADD), Color(0xA8ECA9B6)],
      const [0, .51, 1],
    );
    canvas.drawPath(glass, _paint);
    _paint.shader = null;
    _stroke.color = const Color(0xF0E4F9EB);
    _stroke.strokeWidth = 3;
    canvas.drawPath(glass, _stroke);
    _stroke.strokeWidth = 2;
    for (var j = 0; j < 15; j++) {
      final x = x0 + 30 + (x1 - x0 - 60) * j / 15;
      final y = y0 + 34 + 20 * (j * 7 % 5);
      final r = 2.7 + (j * 3 % 5);
      _paint.color = const Color(0x4FF3FCE8);
      canvas.drawCircle(Offset(x, y), r * 2.6, _paint);
      _paint.color = j.isEven ? _cream : _iris;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r),
        _paint,
      );
    }
    for (var j = 0; j < 8; j++) {
      final x = x0 - _tile * 4 + j * (x1 - x0 + _tile * 8) / 7;
      final y = floor - 5;
      final stem = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - 13, y - 27, x + 10, y - 40)
        ..quadraticBezierTo(x + 9, y - 14, x + 3, y)
        ..close();
      _paint.color = const Color(0x9B77A98A);
      canvas.drawPath(stem, _paint);
      _paint.color = const Color(0x91F9E9B9);
      canvas.drawCircle(Offset(x + 10, y - 42), 5, _paint);
    }
  }

  static bool isDewVisitor(int? w, int? l, EnemyKind kind) =>
      w == 0 &&
      l == 4 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double distance,
    bool warning,
  ) {
    final w = size.width;
    final h = size.height;
    final y = -h * .43 + math.sin(distance * .15) * h * .052;
    final bug = kind == EnemyKind.walker;
    final puff = kind == EnemyKind.popper;
    void oval(double cx, double cy, double width, double height, Color color) {
      _paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: width * w,
          height: height * h,
        ),
        _paint,
      );
    }

    oval(-.22, y + .22 * h, .16, .15, _ink);
    oval(.22, y + .22 * h, .16, .15, _ink);
    if (bug || puff) {
      oval(-.17, y - .22 * h, .17, .23, puff ? _iris : _ink);
      oval(.16, y - .22 * h, .17, .23, puff ? _iris : _ink);
    }
    oval(
      0,
      y,
      .78,
      .60,
      bug
          ? _pink
          : puff
          ? _iris
          : const Color(0xFFD8ACE3),
    );
    oval(.04, y + .093 * h, .51, .28, _cream);
    if (bug) {
      for (final x in [-.29, -.16, .23]) {
        oval(x, y - .08 * h, .1, .095, _ink);
      }
    } else if (!puff) {
      oval(-.23, y - .16 * h, .19, .17, const Color(0xFFFAECF9));
    } else {
      oval(-.33, y + .01 * h, .18, .16, _pink);
      oval(.33, y + .01 * h, .18, .16, _pink);
    }
    for (final eye in [-.12, .11]) {
      oval(eye, y - .075 * h, .063, warning ? .15 : .095, _ink);
    }
    if (warning) {
      oval(.36, y - .27 * h, .1, .18, _cream);
      oval(.36, y - .13 * h, .08, .07, _cream);
    }
  }
}
