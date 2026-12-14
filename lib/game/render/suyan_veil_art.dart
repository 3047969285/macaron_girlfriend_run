import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_veil.dart';

abstract final class SuyanVeilArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xFF623D54);
  static const _hemp = Color(0xFFAF7C76);
  static const _cream = Color(0xFFFFF3DF);
  static const _plum = Color(0xFFBC829F);
  static const _foam = Color(0xFFD7EEE1);
  static const _jade = Color(0xFF558374);
  static final _edge = Paint()
    ..color = _hemp
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;
  static final _thread = Paint()
    ..color = const Color(0xA0FFF4E7)
    ..strokeWidth = 1.6
    ..style = PaintingStyle.stroke;

  static bool isBankVisitor(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 3 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.hopper ||
          kind == EnemyKind.roller);

  // Tile edges stay legible. Props hanging in the wind are scenery, never solids.
  static void drawBank(Canvas canvas, double floor) {
    final paint = Paint();
    final top = floor - SuyanVeil.windTop * _tile + 31;
    for (var x = SuyanVeil.windStart - 2; x <= SuyanVeil.windEnd; x += 7) {
      final left = x * _tile;
      final bias = x == SuyanVeil.windStart - 2 ? 21.0 : -9.0;
      final y = top + bias;
      final right = left + 286;
      final hem = Path()
        ..moveTo(left, y)
        ..cubicTo(left + 106, y + 7, right - 110, y + 37, right, y - 21)
        ..cubicTo(right + 28, y + 18, right - 47, y + 72, right - 65, y + 93)
        ..cubicTo(left + 166, y + 141, left + 80, y + 59, left, y + 105)
        ..close();
      paint.shader = Gradient.linear(
        Offset(left, y),
        Offset(right - 28, y + 105),
        const [Color(0x92FFF6E2), Color(0xB0FFFDF0), Color(0x569AC8B7)],
        const [0, .55, 1],
      );
      canvas.drawPath(hem, paint);
      paint.shader = null;
      for (var k = 1; k <= 3; k++) {
        final endY = y + 22 * k;
        canvas.drawPath(
          Path()
            ..moveTo(left + 4, endY)
            ..cubicTo(
              left + 93,
              endY - 25,
              right - 137,
              endY + 45,
              right - 28 - k * 11,
              endY - 2,
            ),
          _thread,
        );
      }
      canvas.drawLine(Offset(left, y - 8), Offset(left, y + 119), _edge);
      paint.color = _hemp;
      canvas.drawCircle(Offset(left, y - 8), 5, paint);
      for (var j = 0; j < 5; j++) {
        final cx = left + 34 + 46 * j;
        final cy = y + 124 - j * 12;
        paint.color = j.isEven
            ? const Color(0xABFFF2DF)
            : const Color(0xA1B8DFCC);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 13, height: 5),
          paint,
        );
      }
    }
    for (final (from, count, rise) in const [
      (SuyanVeil.launchStart, 7, 2),
      (SuyanVeil.terraceStart, 12, SuyanVeil.terraceRise),
    ]) {
      final y = floor - rise * _tile;
      for (var i = 0; i < count; i += 2) {
        final x = (from + i + .5) * _tile;
        paint.color = const Color(0xD080786E);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 2.5, y - 45, 5, 44),
            const Radius.circular(2.5),
          ),
          paint,
        );
        paint.color = _cream;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y - 45), width: 14, height: 7),
          paint,
        );
        if (i + 2 < count) {
          canvas.drawPath(
            Path()
              ..moveTo(x, y - 35)
              ..quadraticBezierTo(x + _tile, y - 20, x + 2 * _tile, y - 35),
            _edge,
          );
        }
      }
    }
  }

  /// 三个剪影是白纱下的小水鸟、水獭和苇叶团，警告时仍在命中轮廓内。
  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double distance,
    bool warning,
  ) {
    final w = size.width;
    final h = size.height;
    final bob = math.sin(distance * .13) * h * .052;
    final y = -h * .43 + bob;
    final paint = Paint();
    final otter = kind == EnemyKind.hopper;
    final reed = kind == EnemyKind.roller;
    void oval(double cx, double cy, double width, double height, Color color) {
      paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: width * w,
          height: height * h,
        ),
        paint,
      );
    }

    oval(-.18, y + .23 * h, .15, .12, _hemp);
    oval(.18, y + .23 * h, .15, .12, _hemp);
    oval(-.15, y - .19 * h, otter ? .18 : .12, .17, otter ? _hemp : _jade);
    oval(.14, y - .19 * h, otter ? .18 : .12, .17, otter ? _hemp : _jade);
    oval(
      0,
      y,
      reed ? .83 : .73,
      .62,
      otter
          ? _hemp
          : reed
          ? _jade
          : _foam,
    );
    oval(
      .03,
      y + .085 * h,
      .54,
      .37,
      otter
          ? _cream
          : reed
          ? _foam
          : _cream,
    );
    if (reed) {
      canvas.drawPath(
        Path()
          ..moveTo(-.31 * w, y + .02 * h)
          ..quadraticBezierTo(0, y - .17 * h, .29 * w, y + .08 * h),
        _edge,
      );
    } else {
      oval(.26, y + .015 * h, .23, .16, otter ? _plum : _hemp);
    }
    for (final eye in [-.12, .11]) {
      oval(eye, y - .075 * h, .065, warning ? .145 : .095, _ink);
    }
    if (warning) {
      oval(.34, y - .27 * h, .12, .19, _plum);
      oval(.34, y - .135 * h, .08, .07, _cream);
    }
  }
}
