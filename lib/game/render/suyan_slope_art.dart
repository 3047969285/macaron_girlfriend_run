import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_slope.dart';

/// 素净坡是带着纸风车的晨坡，不复用雨檐和相片框。
abstract final class SuyanSlopeArt {
  static const _tile = GameConstants.tileSize;
  static final _forest = Paint()..color = const Color(0xff365954);
  static final _sage = Paint()..color = const Color(0xff8abb99);
  static final _tea = Paint()..color = const Color(0xffad7153);
  static final _cream = Paint()..color = const Color(0xfffff5cf);
  static final _sand = Paint()..color = const Color(0xffe8bc7b);
  static final _rose = Paint()..color = const Color(0xfff4ad9c);
  static final _chalk = Paint()
    ..color = const Color(0xe8ffe9bc)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;
  static final _pasture = Paint()
    ..color = const Color(0xb970aa8d)
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _paper = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.24, -.52),
      colors: [Color(0xfffffcdf), Color(0xffeac99a), Color(0xff9b8172)],
      stops: [0, .70, 1],
    ).createShader(const Rect.fromLTWH(-22, -26, 44, 50));
  static final _wood = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xfff7dfac), Color(0xffce8f62), Color(0xffa96c5a)],
    ).createShader(const Rect.fromLTWH(0, 0, 10, 32));
  static final _blade = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(0, -13, 15, -27)
    ..quadraticBezierTo(27, -29, 21, -12)
    ..quadraticBezierTo(15, -2, 0, 0);

  static void drawSlope(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final cartBase = -(SuyanSlope.cartRise - 1) * _tile;
    final left = (SuyanSlope.railStart + .3) * _tile;
    final right = (SuyanSlope.railEnd - .1) * _tile;
    canvas.drawLine(
      Offset(left, cartBase + 16),
      Offset(right, cartBase + 16),
      _pasture,
    );
    for (var x = left + 8; x < right - 6; x += 27) {
      canvas.drawLine(
        Offset(x, cartBase + 13),
        Offset(x + 4, cartBase + 20),
        _chalk,
      );
    }
    for (final (x, base, scale) in const [
      (8.4, 0, .70),
      (26.7, 0, .94),
      (42.1, 0, .83),
      (56.6, 2, .74),
      (60.8, 2, 1.18),
      (65.1, 2, .6),
      (75.9, 2, .82),
      (80.1, 7, 1.11),
      (85.85, 7, 1.31),
      (95.6, 3, .72),
      (135.3, 0, .65),
      (163.7, 0, .92),
      (171.2, 0, .82),
    ]) {
      canvas.save();
      canvas.translate(x * _tile, -base * _tile);
      canvas.scale(scale);
      canvas.drawPath(
        Path()
          ..moveTo(-7, 4)
          ..quadraticBezierTo(2, -40, 1, -92),
        _pasture,
      );
      canvas.drawOval(const Rect.fromLTRB(-31, -22, -4, -14), _sage);
      canvas.drawOval(const Rect.fromLTRB(1, -39, 24, -31), _sage);
      canvas.translate(0, -89);
      _pinwheel(canvas, x * .3, .84);
      canvas.restore();
    }
    canvas.restore();
  }

  static void _pinwheel(Canvas canvas, double phase, double scale) {
    canvas.save();
    canvas.rotate(phase);
    canvas.scale(scale);
    for (var i = 0; i < 4; i++) {
      canvas.rotate(math.pi / 2);
      canvas.drawPath(_blade, i.isEven ? _cream : _rose);
      canvas.drawLine(const Offset(0, 0), const Offset(12, -18), _chalk);
    }
    canvas.drawCircle(Offset.zero, 5, _tea);
    canvas.drawCircle(Offset.zero, 2.7, _sand);
    canvas.restore();
  }

  static void drawCart(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawRRect(
      RRect.fromLTRBR(0, 1, w, 27, const Radius.circular(7)),
      _wood,
    );
    canvas.drawLine(const Offset(8, 2), Offset(w - 8, 2), _chalk);
    for (final x in [26.0, w - 26]) {
      canvas.drawCircle(Offset(x, 34), 13, _tea);
      canvas.drawCircle(Offset(x, 34), 8, _sand);
      canvas.drawLine(Offset(x - 7, 34), Offset(x + 7, 34), _chalk);
      canvas.drawLine(Offset(x, 27), Offset(x, 41), _chalk);
      canvas.drawCircle(Offset(x, 34), 3, _forest);
    }
    for (var x = 10.0; x < w - 12; x += 12) {
      canvas.drawLine(Offset(x, 8), Offset(x + 5, 23), _pasture);
    }
    canvas.save();
    canvas.translate(w * .65, -6);
    _pinwheel(canvas, .38, .42);
    canvas.restore();
  }

  static bool isPeddler(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 2 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.popper ||
          kind == EnemyKind.roller);

  static void drawPeddler(
    Canvas canvas,
    EnemyKind kind,
    Size hitSize,
    double distance,
    bool warning,
  ) {
    final pace = math.sin(distance / 7);
    canvas.save();
    canvas.translate(0, -hitSize.height * .46);
    canvas.scale(hitSize.width / 46, hitSize.height / 46);
    canvas.drawOval(const Rect.fromLTRB(-20, -13, 20, 17), _paper);
    if (kind == EnemyKind.walker) {
      canvas.drawOval(const Rect.fromLTRB(-9, -24, 18, 2), _cream);
      canvas.drawOval(const Rect.fromLTRB(10, -10, 22, -3), _sand);
      canvas.drawCircle(const Offset(11, -12), 2, _forest);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(-2, 3 + pace * 2), width: 15, height: 7),
        _sand,
      );
      if (warning) canvas.drawCircle(const Offset(2, -17), 3, _rose);
    } else if (kind == EnemyKind.roller) {
      canvas.save();
      canvas.rotate(distance / 15);
      canvas.drawCircle(Offset.zero, 20, warning ? _rose : _sand);
      canvas.drawRRect(
        RRect.fromLTRBR(-12, -19, 12, 19, const Radius.circular(7)),
        _cream,
      );
      for (final offset in [-8.0, 0.0, 8.0]) {
        canvas.drawLine(Offset(-11, offset), Offset(11, offset), _pasture);
      }
      canvas.restore();
      canvas.drawCircle(const Offset(7, -3), 2, _forest);
      canvas.drawCircle(const Offset(12, -3), 2, _forest);
    } else {
      canvas.drawOval(const Rect.fromLTRB(-17, -19, 17, 9), _sage);
      for (final x in [-6.0, 6.0]) {
        canvas.drawCircle(Offset(x, -4), 2, _forest);
      }
      canvas.save();
      canvas.translate(0, -11);
      _pinwheel(canvas, pace * (warning ? 1.7 : .22), .34);
      canvas.restore();
      if (warning) canvas.drawCircle(const Offset(0, 6), 3, _rose);
    }
    for (final dir in [-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(dir * (9 + 3 * pace), 15 + dir * pace),
          width: 9,
          height: 5,
        ),
        _tea,
      );
    }
    canvas.restore();
  }
}
