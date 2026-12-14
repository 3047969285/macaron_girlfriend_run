import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_steps.dart';

/// 轻声台阶的折纸、芦叶和风铃。水岸只画到地形缓存里，不挡人物和按钮。
abstract final class QuietStepsArt {
  static const _tile = GameConstants.tileSize;
  static final _silver = Paint()..color = const Color(0xffecfff4);
  static final _jade = Paint()..color = const Color(0xff77caba);
  static final _shade = Paint()..color = const Color(0xff519189);
  static final _gold = Paint()..color = const Color(0xffffce92);
  static final _berry = Paint()..color = const Color(0xfff99096);
  static final _ink = Paint()..color = const Color(0xff302b4e);
  static final _reed = Paint()
    ..color = const Color(0x9461acaa)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;
  static final _water = Paint()
    ..color = const Color(0xa085dbdb)
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;
  static final _cord = Paint()
    ..color = const Color(0xb7edcb9b)
    ..strokeWidth = 1.2
    ..style = PaintingStyle.stroke;
  static final _lantern = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffefc1), Color(0xffefbb96), Color(0xbb9b70ab)],
    ).createShader(const Rect.fromLTWH(-19, -34, 38, 60));
  static final _luster = Paint()
    ..shader = const RadialGradient(
      colors: [Color(0x75ffe5a0), Color(0x24ffc48f), Color(0x00ffd3b2)],
      stops: [0, .45, 1],
    ).createShader(const Rect.fromLTWH(-46, -46, 92, 92));
  static final _wing = Path()
    ..moveTo(-11, 2)
    ..lineTo(1, -19)
    ..lineTo(13, -4)
    ..lineTo(26, -1)
    ..lineTo(7, 7)
    ..close();
  static final _fold = Path()
    ..moveTo(-11, 2)
    ..lineTo(13, -4)
    ..lineTo(7, 7)
    ..lineTo(-3, 6)
    ..close();
  static final _neck = Path()
    ..moveTo(5, 7)
    ..lineTo(14, -11)
    ..lineTo(20, -14)
    ..lineTo(23, -10)
    ..lineTo(18, -8)
    ..lineTo(14, 3)
    ..close();
  static final _beak = Path()
    ..moveTo(19, -13)
    ..lineTo(27, -10)
    ..lineTo(21, -8)
    ..close();
  static final _bell = Path()
    ..moveTo(0, -29)
    ..lineTo(17, -17)
    ..lineTo(19, 5)
    ..lineTo(0, 19)
    ..lineTo(-19, 5)
    ..lineTo(-17, -17)
    ..close();

  static void draw(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    for (final (x, length) in QuietSteps.streamGaps) {
      final width = length * _tile;
      final center = (x + length / 2) * _tile;
      for (var i = 0; i < 4; i++) {
        final span = width * (.22 - i * .032);
        final y = 12.0 + i * 9;
        canvas.drawLine(
          Offset(center - span, y),
          Offset(center + span, y),
          _water,
        );
      }
    }

    for (final x in [
      6.0,
      37.1,
      48.0,
      56.5,
      60.5,
      68.1,
      75.25,
      83.7,
      93.4,
      101.2,
      132.5,
      151.6,
      174.6,
      200.1,
    ]) {
      final reedX = x * _tile;
      final contour = Path();
      for (var branch = -2; branch <= 2; branch++) {
        final tip = reedX + branch * 15;
        final y = -47.0 - 7 * ((x.floor() + branch.abs()) % 4);
        contour
          ..moveTo(reedX + branch * 4, 0)
          ..quadraticBezierTo(reedX + branch * 9, y * .7, tip, y);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(tip, y), width: 5, height: 13),
          branch == 1 ? _gold : _jade,
        );
      }
      canvas.drawPath(contour, _reed);
    }

    for (final (x, length, rise) in QuietSteps.stairTreads) {
      final left = (x + .25) * _tile;
      final right = (x + length - .25) * _tile;
      final y = -rise * _tile + 16;
      final base = rise.isEven ? 24.0 : 37.0;
      final thread = Path()
        ..moveTo(left, y)
        ..quadraticBezierTo((left + right) * .5, y + base * 1.6, right, y);
      canvas.drawPath(thread, _cord);
      canvas.save();
      canvas.translate((left + right) * .5, y + base);
      canvas.scale(.68);
      _drawBell(canvas);
      canvas.restore();
    }
    // 两只折纸鹊从相反方向停在出口，呼应“悄悄心动”，不再使用首关的圆形花窗。
    for (final (x, rise, scale) in const [
      (49.5, 2.8, 1.23),
      (66.35, 7.35, .98),
      (83.45, 7.25, 1.2),
      (101.2, 1.05, -.82),
      (203.1, .55, 1.56),
      (206.55, .63, -1.4),
    ]) {
      canvas.save();
      canvas.translate(x * _tile, -rise * _tile);
      canvas.scale(scale, scale.abs());
      _drawBird(canvas, -0.16);
      canvas.restore();
    }

    final (a, b) = QuietSteps.reedArch;
    final archY = -3 * _tile - 10;
    final left = (a + .10) * _tile;
    final right = (b - .14) * _tile;
    canvas.drawPath(
      Path()
        ..moveTo(left - 18, archY + 21)
        ..quadraticBezierTo(
          (left + right) * .5,
          archY - 43,
          right + 16,
          archY + 21,
        ),
      _reed,
    );
    for (final x in [left + 22, (left + right) * .5, right - 18]) {
      canvas.save();
      canvas.translate(x, archY + 8);
      canvas.scale(.61);
      _drawBell(canvas);
      canvas.restore();
    }
    canvas.restore();
  }

  static final _wood = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffcbf6df), Color(0xff6caea5), Color(0xff365464)],
      stops: [0, .61, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 10, 18));
  static final _satin = Paint()
    ..color = const Color(0xbffff7d3)
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round;

  /// 上缘与碰撞面齐平。两端留出清晰落点，细纹比人物浅，移动时仍可读。
  static void drawTread(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 1, w, 15),
        const Radius.circular(6),
      ),
      _wood,
    );
    canvas.drawLine(const Offset(8, 2), Offset(w - 8, 2), _satin);
    for (var x = 12.0; x < w - 9; x += 15) {
      canvas.drawLine(Offset(x - 2, 4), Offset(x + 2, 9), _reed);
    }
    for (final x in [8.0, w - 8]) {
      canvas.drawCircle(Offset(x, 7), 2, _gold);
    }
  }

  static void _drawBell(Canvas canvas) {
    canvas.drawCircle(Offset.zero, 43, _luster);
    canvas.drawPath(_bell, _lantern);
    canvas.drawPath(_bell, _cord);
    canvas.drawLine(const Offset(0, 18), const Offset(0, 32), _cord);
    canvas.drawCircle(const Offset(0, 31), 2.4, _gold);
    canvas.drawLine(const Offset(-10, 4), const Offset(10, 4), _cord);
    canvas.drawCircle(const Offset(0, -6), 2.4, _silver);
  }

  static void _drawBird(Canvas canvas, double tilt) {
    canvas.drawPath(_neck, _silver);
    canvas.drawPath(_beak, _gold);
    canvas.save();
    canvas.rotate(tilt);
    canvas.drawPath(_wing, _silver);
    canvas.drawPath(_fold, _jade);
    canvas.restore();
    canvas.drawCircle(const Offset(18, -10), 1.4, _ink);
  }

  static bool isVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 1 &&
      (kind == EnemyKind.walker || kind == EnemyKind.hopper);

  /// 两个新角色只换外观：纸鹊抬翅、芦蛙缩腿；黄色是既有攻击前摇。
  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size hitSize,
    double distance,
    bool warning,
    bool airborne,
  ) {
    final stride = math.sin(distance / 7);
    canvas.save();
    canvas.translate(0, -hitSize.height * .47);
    if (kind == EnemyKind.walker) {
      canvas.scale(hitSize.width / 60, hitSize.height / 37);
      canvas.drawLine(
        Offset(1 + stride * 4, 6),
        Offset(1 + stride * 3, 11),
        _reed,
      );
      canvas.drawLine(
        Offset(9 - stride * 4, 6),
        Offset(9 - stride * 3, 11),
        _reed,
      );
      _drawBird(canvas, warning ? -.14 : stride * .15);
      if (warning) canvas.drawCircle(const Offset(10, -2), 3, _gold);
    } else {
      canvas.scale(hitSize.width / 44, hitSize.height / 37);
      canvas.drawOval(const Rect.fromLTWH(-17, -10, 34, 24), _shade);
      canvas.drawOval(const Rect.fromLTWH(-15, -12, 30, 22), _jade);
      for (final side in [-1, 1]) {
        final x = 10.0 * side;
        final y = warning ? -6.0 : -11.0;
        canvas.drawCircle(Offset(x, y), 5.4, warning ? _gold : _jade);
        canvas.drawCircle(Offset(x + 1, y), 2, _ink);
        canvas.drawCircle(Offset(x * 1.15, 2), 2.1, _berry);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              x + side * (airborne ? 6 : 2),
              10 + side * stride * 1.5,
            ),
            width: 10,
            height: 5.5,
          ),
          _silver,
        );
      }
      canvas.drawArc(const Rect.fromLTWH(-5, -3, 10, 6), .3, 2.5, false, _reed);
    }
    canvas.restore();
  }
}
