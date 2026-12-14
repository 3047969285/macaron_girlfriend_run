import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/reflection_fountain.dart';

/// 第二关的瓷器、弧光和精灵。只绘制现有探路、布陷阱、俯冲和蓄力状态。
class ReflectionFountainArt {
  ReflectionFountainArt._();

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 2 &&
      level == 1 &&
      (kind == EnemyKind.swooper ||
          kind == EnemyKind.trapper ||
          kind == EnemyKind.bruiser);

  static final _ink = Paint()..color = const Color(0xff332f4d);
  static final _glaze = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffebfcdd), Color(0xff6ed7c3), Color(0xff795bb2)],
    ).createShader(const Rect.fromLTWH(-20, -40, 40, 40));
  static final _warningGlaze = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffffdc84), Color(0xffff7654), Color(0xffbe3b6e)],
    ).createShader(const Rect.fromLTWH(-20, -39, 40, 38));
  static final _cream = Paint()..color = const Color(0xfffff7e1);
  static final _mint = Paint()..color = const Color(0xff8af0ca);
  static final _rose = Paint()..color = const Color(0xffe37291);
  static final _honey = Paint()..color = const Color(0xffffc06d);
  static final _edge = Paint()
    ..color = const Color(0xff332f4d)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 1.75;
  static final _spark = Paint()
    ..color = const Color(0xfff9ffea)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.65;

  static final _wing = Path()
    ..moveTo(4, 0)
    ..cubicTo(-7, -16, -19, -19, -29, -13)
    ..quadraticBezierTo(-25, -8, -19, -7)
    ..quadraticBezierTo(-24, -4, -19, -2)
    ..quadraticBezierTo(-9, 3, 4, 0)
    ..close();
  static final _vase = Path()
    ..moveTo(-17, -31)
    ..quadraticBezierTo(-7, -29, -4, -32)
    ..lineTo(8, -32)
    ..quadraticBezierTo(8, -21, 17, -17)
    ..cubicTo(27, -7, 15, -1, 0, -3)
    ..cubicTo(-17, -1, -24, -6, -20, -15)
    ..quadraticBezierTo(-19, -18, -17, -31)
    ..close();
  static final _fleece = Path()
    ..moveTo(-19, -10)
    ..quadraticBezierTo(-24, -14, -19, -20)
    ..quadraticBezierTo(-25, -26, -17, -30)
    ..quadraticBezierTo(-21, -36, -12, -36)
    ..quadraticBezierTo(-10, -43, -2, -38)
    ..quadraticBezierTo(3, -44, 10, -38)
    ..quadraticBezierTo(19, -41, 20, -32)
    ..quadraticBezierTo(26, -27, 20, -21)
    ..quadraticBezierTo(24, -13, 17, -12)
    ..quadraticBezierTo(7, -2, -19, -10)
    ..close();

  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required double clock,
    required bool warning,
    required bool attacking,
    required int hitPoints,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final step = math.sin(distance / 5);
    final shade = warning || attacking ? _warningGlaze : _glaze;
    switch (kind) {
      case EnemyKind.swooper:
        // 翼尖拍动；真正俯冲时两翼收拢，不拿一个悬浮图标假装运动。
        canvas.rotate(attacking ? .16 : -.06);
        canvas.drawOval(const Rect.fromLTWH(-17, -29, 34, 25), shade);
        canvas.drawOval(const Rect.fromLTWH(-17, -29, 34, 25), _edge);
        canvas.save();
        canvas.translate(3, -14);
        canvas.rotate(
          attacking
              ? -.30
              : warning
              ? -.18
              : math.sin(clock * 2.8) * .24,
        );
        canvas.drawPath(_wing, _honey);
        canvas.drawPath(_wing, _edge);
        canvas.drawArc(
          const Rect.fromLTWH(-22, -13, 19, 15),
          3.5,
          2,
          false,
          _spark,
        );
        canvas.restore();
        canvas.drawCircle(const Offset(8, -26), 13, _cream);
        canvas.drawCircle(const Offset(8, -26), 13, _edge);
        canvas.drawOval(const Rect.fromLTWH(16, -27, 7, 5), _honey);
        canvas.drawOval(const Rect.fromLTWH(9, -32, 4.5, 6), _ink);
        canvas.drawCircle(const Offset(10.3, -30.9), 1.2, _cream);
        if (warning || attacking) {
          canvas.drawLine(const Offset(8, -34), const Offset(15, -30), _edge);
        } else {
          canvas.drawOval(const Rect.fromLTWH(9, -26, 5, 2.8), _rose);
        }
      case EnemyKind.trapper:
        // 水壶低头时露出喷嘴和水滴，提示即将铺黏泥。
        canvas.drawOval(Rect.fromLTWH(-24, -24 + step, 18, 13), _edge);
        canvas.rotate(warning ? .18 : step * .025);
        canvas.drawPath(_vase, shade);
        canvas.drawPath(_vase, _edge);
        canvas.drawOval(const Rect.fromLTWH(-18, -34, 27, 7), _ink);
        canvas.drawOval(const Rect.fromLTWH(-15, -33, 21, 3.5), _mint);
        canvas.drawOval(const Rect.fromLTWH(-6, -24, 20, 15), _cream);
        _eyes(canvas, 3, -17, warning);
        canvas.drawArc(
          const Rect.fromLTWH(-19, -17, 32, 11),
          2.4,
          2.1,
          false,
          _spark,
        );
        if (warning) {
          canvas.drawOval(const Rect.fromLTWH(16, -12, 7, 11), _mint);
        } else {
          canvas.drawOval(Rect.fromLTWH(-10, -42 + step, 7, 8), _mint);
        }
      case EnemyKind.bruiser:
        for (final side in const [-1.0, 1.0]) {
          final foot = Rect.fromLTWH(
            10 * side + side * step * 3 - 5,
            -10,
            11,
            9,
          );
          canvas.drawOval(foot, _rose);
          canvas.drawOval(foot, _edge);
        }
        canvas.translate(attacking ? 1.5 : 0, warning ? 3 : -step.abs());
        canvas.drawPath(_fleece, shade);
        canvas.drawPath(_fleece, _edge);
        for (final x in const [-16.0, 14.0]) {
          final horn = Rect.fromLTWH(x - 6, -35, 13, 13);
          canvas.drawOval(horn, _honey);
          canvas.drawOval(horn, _edge);
          canvas.drawArc(horn.deflate(3), -.2, 4.6, false, _edge);
        }
        canvas.drawOval(const Rect.fromLTWH(-10, -30, 26, 22), _cream);
        canvas.drawOval(const Rect.fromLTWH(-10, -30, 26, 22), _edge);
        _eyes(canvas, 3, -19, warning || attacking);
        for (var i = 0; i < hitPoints; i++) {
          canvas.drawCircle(Offset(-4.0 + i * 8, -35), 3.5, _rose);
          canvas.drawCircle(Offset(-4.7 + i * 8, -35.6), 1.45, _cream);
        }
      default:
        break;
    }
    canvas.restore();
  }

  static void _eyes(Canvas canvas, double x, double y, bool warning) {
    for (final side in const [-1.0, 1.0]) {
      final eye = Offset(x + side * 4.1, y);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye + Offset(side * 1.6, 2.8),
          width: 4,
          height: 2,
        ),
        _rose,
      );
      if (warning) {
        canvas.drawLine(
          eye + Offset(side * 1.8, -2),
          eye - Offset(side * 1.8, 0),
          _edge,
        );
      } else {
        canvas.drawCircle(eye, 1.75, _ink);
      }
    }
    canvas.drawArc(Rect.fromLTWH(x - 2, y + 1, 4, 3), 0, math.pi, false, _edge);
  }

  /// 喷泉水线沿实际回跳方向，靠右的是低水台，左侧是拿心的高台。
  /// 无可踩砖纹、无标签；地形绘制一次后整段使用原有缓存。
  static void drawFountain(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    final brass = Paint()
      ..color = const Color(0xd7ffe8ba)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final porcelain = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xaf2e5a78), Color(0xaaccf3e0), Color(0xba416987)],
      ).createShader(const Rect.fromLTWH(-36, -201, 72, 120));
    final fog = Paint()..color = const Color(0x5eaeefe5);
    final water = Paint()..color = const Color(0xcff0fff5);
    canvas.save();
    canvas.translate((ReflectionFountain.springColumn + .5) * tile, floor);
    final stand = Path()
      ..moveTo(-17, -195)
      ..lineTo(17, -195)
      ..cubicTo(16, -168, 24, -144, 36, -139)
      ..lineTo(-36, -139)
      ..cubicTo(-24, -144, -16, -168, -17, -195)
      ..close();
    canvas.drawPath(stand, porcelain);
    canvas.drawPath(stand, brass);
    canvas.drawOval(const Rect.fromLTWH(-62, -149, 124, 34), fog);
    canvas.drawArc(
      const Rect.fromLTWH(-58, -148, 116, 28),
      .1,
      math.pi - .2,
      false,
      brass,
    );

    final arc = Path()
      ..moveTo(1, -214)
      ..cubicTo(-15, -371, -156, -442, -238, -337);
    final line = arc.computeMetrics().first;
    for (var i = 1; i <= 13; i++) {
      final t = line.getTangentForOffset(line.length * i / 14)!;
      canvas.drawCircle(t.position, i % 4 == 0 ? 4.2 : 2.3, water);
      if (i % 4 == 0) {
        canvas.drawCircle(t.position, 7.2, brass);
      }
    }
    for (final x in const [-32.0, 32.0]) {
      canvas.drawCircle(Offset(x, -221), 5.2, water);
      canvas.drawCircle(Offset(x * 1.2, -237), 3.1, water);
    }

    canvas.translate(
      (ReflectionFountain.heartColumn - ReflectionFountain.springColumn) * tile,
      -7 * tile,
    );
    final fixture = Path()
      ..moveTo(-49, -73)
      ..cubicTo(-22, -98, -50, -123, -26, -110)
      ..quadraticBezierTo(0, -97, 26, -110)
      ..cubicTo(50, -123, 22, -98, 49, -73)
      ..quadraticBezierTo(40, -36, 0, -21)
      ..quadraticBezierTo(-40, -36, -49, -73);
    canvas.drawPath(fixture, fog);
    canvas.drawPath(fixture, brass);
    canvas.drawLine(const Offset(-19, -15), const Offset(19, -15), brass);
    canvas.drawCircle(const Offset(0, -18), 4.5, water);
    canvas.restore();
    porcelain.shader?.dispose();
  }
}
