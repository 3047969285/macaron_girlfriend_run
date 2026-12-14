import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_flower_field.dart';

abstract final class SuyanFlowerFieldArt {
  static const _tile = GameConstants.tileSize;
  static const _cream = Color(0xFFFFE9CF);
  static const _plum = Color(0xFF805878);
  static const _rose = Color(0xFFE39DAF);
  static const _leaf = Color(0xFF9DBCA2);
  static const _quartz = Color(0xFFD9B5DB);
  static final _paint = Paint();
  static final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  static void drawField(Canvas canvas, double floor) {
    for (final (left, right) in SuyanFlowerField.shadows) {
      final x0 = left * _tile;
      final x1 = right * _tile;
      final size = x1 - x0;
      final shade = Path()
        ..moveTo(x0, floor - 1)
        ..quadraticBezierTo(
          x0 + size * .04,
          floor - 48,
          x0 + size * .28,
          floor - 42,
        )
        ..quadraticBezierTo(
          x0 + size * .50,
          floor - 60,
          x0 + size * .72,
          floor - 38,
        )
        ..quadraticBezierTo(x1 - 12, floor - 41, x1, floor - 1)
        ..close();
      _paint.shader = Gradient.linear(
        Offset(x0, floor - 55),
        Offset(x1, floor),
        const [Color(0xA37D719F), Color(0xBA8877A8), Color(0xCF694C72)],
        const [0, .52, 1],
      );
      canvas.drawPath(shade, _paint);
      _paint.shader = null;
      _edge.color = const Color(0xBEF6DFDB);
      canvas.drawLine(
        Offset(x0 + 3, floor - 2),
        Offset(x1 - 3, floor - 2),
        _edge,
      );
      for (var j = 0; j < 9; j++) {
        final x = x0 + (size - 20) * j / 8 + 10;
        final y = floor - 14 - j * 7 % 25;
        _edge.color = const Color(0xAA7FA38D);
        canvas.drawLine(Offset(x + 1, floor - 4), Offset(x - 3, y - 3), _edge);
        _paint.color = j.isEven ? _cream : _rose;
        canvas.drawCircle(Offset(x - 4, y - 5), 4, _paint);
        canvas.drawCircle(Offset(x + 3, y - 3), 3, _paint);
      }
    }
    const gate = 126.5 * _tile;
    final y = floor - 6 * _tile;
    _edge.color = const Color(0xBB9C7B98);
    canvas.drawPath(
      Path()
        ..moveTo(gate - 89, y)
        ..quadraticBezierTo(gate - 90, y - 112, gate, y - 112)
        ..quadraticBezierTo(gate + 90, y - 112, gate + 89, y),
      _edge,
    );
    for (var i = -4; i <= 4; i++) {
      final x = gate + i * 17;
      final y1 = y - 86 + math.pow(i.abs(), 1.45) * 6;
      _paint.color = i.isEven ? _quartz : _rose;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y1), width: 21, height: 13),
        _paint,
      );
      _paint.color = _cream;
      canvas.drawCircle(Offset(x + 2, y1 - 3), 3, _paint);
    }
  }

  static bool isFieldVisitor(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 7 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool warning, {
    required bool sentry,
  }) {
    final w = size.width;
    final h = size.height;
    final y = -h * .43 + math.sin(phase * .151) * h * .044;
    final petal = kind == EnemyKind.roller;
    final kitten = kind == EnemyKind.popper;
    void oval(double cx, double cy, double sw, double sh, Color tint) {
      _paint.color = tint;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: sw * w,
          height: sh * h,
        ),
        _paint,
      );
    }

    if (sentry) {
      for (final (x, yy) in [(-.24, -.21), (0.0, -.31), (.24, -.21)]) {
        oval(x, y + yy * h, .22, .24, _rose);
      }
    } else if (kitten) {
      oval(-.19, y - .24 * h, .21, .28, _quartz);
      oval(.19, y - .23 * h, .21, .27, _quartz);
    } else {
      oval(-.23, y - .13 * h, .25, .24, _leaf);
      oval(.23, y - .13 * h, .25, .24, _leaf);
    }
    oval(-.2, y + .25 * h, .14, .13, _plum);
    oval(.2, y + .25 * h, .14, .13, _plum);
    oval(
      0,
      y,
      petal ? .83 : .72,
      .57,
      sentry
          ? _rose
          : kitten
          ? _quartz
          : _leaf,
    );
    oval(.04, y + .11 * h, .49, .22, _cream);
    for (final x in [-.115, .12]) {
      oval(
        x,
        y - .067 * h,
        sentry && warning ? .125 : .064,
        warning ? .18 : .094,
        _plum,
      );
      if (sentry && warning) oval(x + .01, y - .08 * h, .056, .079, _cream);
    }
    if (warning) {
      oval(.36, y - .27 * h, .10, .18, _cream);
      oval(.36, y - .13 * h, .08, .07, _cream);
    }
  }
}
