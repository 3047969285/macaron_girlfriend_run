import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_turn.dart';

/// 路图背面是没寄出的信。纸页、折线和铆扣与上一关的灯罩完全分开。
abstract final class LostTurnArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xff2f294c);
  static final _under = Paint()..color = const Color(0xff706588);
  static final _petal = Paint()..color = const Color(0xffffb6b6);
  static final _vein = Paint()..color = const Color(0xffa2dacb);
  static final _paper = Paint()..color = const Color(0xffffecd8);
  static final _mint = Paint()..color = const Color(0xff8cd5d1);
  static final _brass = Paint()..color = const Color(0xfff3bf78);
  static final _crease = Paint()
    ..color = const Color(0xeb877ca9)
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  static final _seam = Paint()
    ..color = const Color(0xc9fee5b5)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  static final _rail = Paint()
    ..color = const Color(0xbb756bba)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  static final _tin = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffffdfb8), Color(0xffe6a49f), Color(0xff624e80)],
      stops: [0, .4, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 20, 31));
  static final _seal = Path()
    ..moveTo(0, 4)
    ..cubicTo(-9, -3, -4, -9, 0, -5)
    ..cubicTo(4, -9, 9, -3, 0, 4)
    ..close();
  static final _arrowDown = Path()
    ..moveTo(-8, -5)
    ..lineTo(0, 4)
    ..lineTo(8, -5);
  static final _post = Path()
    ..moveTo(-31, -12)
    ..lineTo(-23, -35)
    ..lineTo(-17, -28)
    ..lineTo(17, -28)
    ..lineTo(26, -35)
    ..lineTo(31, -12)
    ..quadraticBezierTo(19, -3, 0, -6)
    ..quadraticBezierTo(-19, -3, -31, -12);

  static void drawCourse(Canvas canvas, double floor) {
    final mastLeft = (LostTurn.liftStart - .25) * _tile;
    final mastRight = (LostTurn.liftEnd + .25) * _tile;
    final top = -LostTurn.liftRise * _tile - 85;
    final home = -LostTurn.liftRise * _tile;
    final lower = home + LostTurn.liftDrop * _tile;
    canvas.save();
    canvas.translate(0, floor);
    for (final x in [mastLeft, mastRight]) {
      canvas.drawLine(Offset(x, top), Offset(x, lower + 13), _rail);
      canvas.drawLine(Offset(x + 5, top + 7), Offset(x + 5, lower + 6), _seam);
      for (final y in [top, home, lower]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: 14, height: 11),
            const Radius.circular(3),
          ),
          _under,
        );
        canvas.drawCircle(Offset(x, y), 2.5, y == lower ? _petal : _brass);
      }
    }
    for (final x in [
      (mastLeft + mastRight) * .5 - 22,
      (mastLeft + mastRight) * .5 + 22,
    ]) {
      for (var y = home + 34; y <= lower - 18; y += 23) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPath(_arrowDown, _seam);
        canvas.restore();
      }
    }
    final (start, end) = LostTurn.hatch;
    final flapY = home - _tile - 10;
    final flap = Path()
      ..moveTo((start - .25) * _tile, flapY + 18)
      ..quadraticBezierTo(
        (start + 1.5) * _tile,
        flapY - 40,
        (start + 3.2) * _tile,
        flapY - 17,
      )
      ..lineTo((end + .36) * _tile, flapY + 6);
    canvas.drawPath(flap, _seam);
    for (final (x, rise, tilt, scale) in const [
      (12.5, 1.3, -.26, 1.1),
      (50.0, .46, .17, .92),
      (67.0, 5.72, -.19, .9),
      (70.8, 6.15, .10, 1.3),
      (76.7, 5.60, -.09, 1.25),
      (84.8, 4.45, .17, .78),
      (99.1, 1.25, .13, 1.1),
      (142.2, .74, -.24, .84),
      (204.8, 1.15, .18, .86),
      (241.65, 1.85, -.15, 1.42),
      (244.35, .48, .30, 1.27),
    ]) {
      canvas.save();
      canvas.translate(x * _tile, -rise * _tile);
      canvas.rotate(tilt);
      canvas.scale(scale);
      _mail(canvas);
      canvas.restore();
    }

    for (final (x, length) in LostTurn.gaps) {
      final center = (x + length * .5) * _tile;
      final w = length * _tile;
      canvas.drawPath(
        Path()
          ..moveTo(center - w * .42, 9)
          ..quadraticBezierTo(center, 26, center + w * .42, 14)
          ..moveTo(center - w * .31, 25)
          ..quadraticBezierTo(center, 35, center + w * .28, 26),
        _crease,
      );
    }
    canvas.restore();
  }

  static void _mail(Canvas canvas) {
    final frame = RRect.fromLTRBR(-26, -15, 26, 15, const Radius.circular(6));
    canvas.drawRRect(frame.shift(const Offset(0, 3)), _under);
    canvas.drawRRect(frame, _paper);
    canvas.drawPath(
      Path()
        ..moveTo(-23, -10)
        ..quadraticBezierTo(0, 11, 23, -10)
        ..moveTo(-23, 11)
        ..lineTo(-15, 4)
        ..moveTo(23, 11)
        ..lineTo(15, 4),
      _crease,
    );
    canvas.drawCircle(const Offset(0, 1), 6.5, _petal);
    canvas.drawPath(_seal, _paper);
    canvas.drawCircle(const Offset(-18, -5), 1.8, _brass);
  }

  /// 金色前缘永远在实际脚底，不改变单向落脚、摇杆或技能。
  static void drawLift(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawRRect(
      RRect.fromLTRBR(0, .5, w, 21, const Radius.circular(7)),
      _tin,
    );
    canvas.drawLine(const Offset(6, 2), Offset(w - 6, 2), _seam);
    for (final x in [17.0, w - 17]) {
      canvas.drawCircle(Offset(x, 12), 4.6, _under);
      canvas.drawCircle(Offset(x, 11), 2.2, _brass);
    }
    canvas.save();
    canvas.translate(w * .5, 20);
    canvas.scale(.82);
    _mail(canvas);
    canvas.restore();
  }

  static bool isCourier(int? world, int? level, EnemyKind kind) =>
      world == 5 &&
      level == 1 &&
      (kind == EnemyKind.walker || kind == EnemyKind.trapper);

  static void drawCourier(
    Canvas canvas,
    EnemyKind kind,
    Size hitSize,
    double distance,
    bool warning,
  ) {
    final stride = math.sin(distance / 7);
    canvas.save();
    canvas.translate(0, -hitSize.height * .40);
    canvas.scale(hitSize.width / 73, hitSize.height / 67);
    if (kind == EnemyKind.walker) {
      canvas.drawPath(_post, warning ? _brass : _petal);
      canvas.drawOval(const Rect.fromLTRB(-29, -22, 29, 22), _paper);
      canvas.save();
      canvas.translate(2, 3);
      canvas.rotate(stride * .09);
      canvas.scale(.69);
      _mail(canvas);
      canvas.restore();
    } else {
      canvas.drawRRect(
        RRect.fromLTRBR(-31, -32, 31, 19, const Radius.circular(16)),
        warning ? _brass : _mint,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(-25, -27, 24, -10, const Radius.circular(5)),
        _ink,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-24, 8)
          ..quadraticBezierTo(0, 16 + stride * 3, 23, 8),
        _seam,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(-8, -33, 18, -22, const Radius.circular(2)),
        _paper,
      );
    }
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(side * 11, -15),
        2.7,
        kind == EnemyKind.walker ? _ink : _paper,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * (17 + stride * 6), 18.5),
          width: 12,
          height: 7,
        ),
        _vein,
      );
    }
    canvas.restore();
  }
}
