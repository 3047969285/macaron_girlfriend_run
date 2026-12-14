import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';

/// 《谁》首章。拱窗录进地形缓存；三只水生精灵的动画只读现有动作。
class ReflectionArt {
  ReflectionArt._();

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 2 &&
      level == 0 &&
      (kind == EnemyKind.shell ||
          kind == EnemyKind.popper ||
          kind == EnemyKind.roller);

  static final _ink = Paint()..color = const Color(0xff303650);
  static final _pearl = Paint()..color = const Color(0xfffef9ef);
  static final _gold = Paint()..color = const Color(0xffffcb73);
  static final _petal = Paint()..color = const Color(0xffff96a1);
  static final _alarm = Paint()..color = const Color(0xffff674e);
  static final _aqua = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffbdfff1), Color(0xff48c6d7), Color(0xff6b62bb)],
    ).createShader(const Rect.fromLTWH(-20, -39, 40, 35));
  static final _rim = Paint()
    ..color = const Color(0xfffff7d1)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.3;
  static final _line = Paint()
    ..color = const Color(0xff303650)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _scallop = Path()
    ..moveTo(-13, -5)
    ..cubicTo(-28, -18, -23, -30, -15, -29)
    ..quadraticBezierTo(-13, -38, -6, -35)
    ..quadraticBezierTo(0, -43, 6, -35)
    ..quadraticBezierTo(13, -38, 15, -29)
    ..cubicTo(23, -30, 28, -18, 13, -5)
    ..quadraticBezierTo(0, 0, -13, -5)
    ..close();
  static final _bell = Path()
    ..moveTo(-21, -15)
    ..cubicTo(-21, -46, 21, -46, 21, -15)
    ..quadraticBezierTo(18, -5, 10, -11)
    ..quadraticBezierTo(0, -4, -10, -11)
    ..quadraticBezierTo(-18, -5, -21, -15)
    ..close();
  static final _fin = Path()
    ..moveTo(-6, -20)
    ..quadraticBezierTo(-11, -33, -20, -30)
    ..quadraticBezierTo(-21, -22, -17, -20)
    ..quadraticBezierTo(-22, -16, -19, -10)
    ..quadraticBezierTo(-12, -8, -6, -20)
    ..close();

  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required bool warning,
    required bool guarding,
    required bool airborne,
    required int hitPoints,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final step = math.sin(distance / 6);
    final fill = warning ? _alarm : _aqua;
    switch (kind) {
      case EnemyKind.shell:
        // 合拢的贝壳是真正的防御状态；贝冠每少一粒珍珠，代表掉一层盔甲。
        for (final side in const [-1.0, 1.0]) {
          final foot = Rect.fromLTWH(side * (11 + step * 2) - 6, -9, 12, 8);
          canvas.drawOval(foot, _petal);
          canvas.drawOval(foot, _line);
        }
        canvas.translate(0, guarding ? 1 : -step.abs() * 1.5);
        canvas.drawPath(_scallop, fill);
        canvas.drawPath(_scallop, _line);
        for (final dx in const [-16.0, -8.0, 0.0, 8.0, 16.0]) {
          canvas.drawLine(
            Offset(dx, -35 + dx.abs() * .6),
            Offset(dx * .16, -8),
            _rim,
          );
        }
        if (guarding) {
          canvas.drawCircle(const Offset(0, -14), 5, _gold);
          canvas.drawCircle(const Offset(-1, -15), 2.5, _pearl);
        } else {
          const inside = Rect.fromLTWH(-16, -28, 32, 23);
          canvas.drawOval(inside, _pearl);
          canvas.drawOval(inside, _line);
          _face(canvas, 1, -17, warning);
        }
        for (var i = 0; i < hitPoints; i++) {
          final pearl = Offset(i == 0 ? -7 : 7, -34);
          canvas.drawCircle(pearl, 4.6, _ink);
          canvas.drawCircle(pearl, 3.3, _gold);
          canvas.drawCircle(pearl + const Offset(-1, -1), 1.8, _pearl);
        }
      case EnemyKind.popper:
        // 水母蓄力时收伞，弹起后伞盖抬高、触须伸长。
        for (var i = -2; i <= 2; i++) {
          final dx = 7.0 * i;
          final foot = Rect.fromLTWH(
            dx + (i.isEven ? step : -step) * 2 - 3,
            airborne ? -21 : -15,
            6,
            airborne ? 19 : 13,
          );
          final strand = RRect.fromRectAndRadius(
            foot,
            const Radius.circular(3),
          );
          canvas.drawRRect(strand, i.isEven ? _petal : _gold);
          canvas.drawRRect(strand, _line);
        }
        canvas.translate(
          0,
          airborne
              ? -5
              : warning
              ? 4
              : -step.abs() * 2,
        );
        canvas.drawPath(_bell, fill);
        canvas.drawPath(_bell, _line);
        canvas.drawArc(
          const Rect.fromLTWH(-16, -33, 32, 28),
          -2.8,
          1.05,
          false,
          _rim,
        );
        canvas.drawCircle(const Offset(6, -30), 2.2, _pearl);
        canvas.drawCircle(const Offset(11, -27), 1.3, _pearl);
        _face(canvas, 1, -20, warning);
      case EnemyKind.roller:
        // 小鱼保持朝向，只有外层玻璃泡按实际滚动距离旋转。
        const bubble = Offset(0, -22);
        canvas.drawCircle(bubble, 21, _ink);
        canvas.drawCircle(bubble, 19, fill);
        canvas.drawArc(
          const Rect.fromLTWH(-16, -38, 32, 32),
          distance / 16,
          2.7,
          false,
          _rim,
        );
        canvas.drawArc(
          const Rect.fromLTWH(-16, -38, 32, 32),
          distance / 16 + 3.4,
          .8,
          false,
          _rim,
        );
        canvas.translate(0, -2 + step * 1.5);
        canvas.drawPath(_fin, _petal);
        canvas.drawPath(_fin, _line);
        canvas.drawOval(const Rect.fromLTWH(-9, -32, 26, 24), _pearl);
        canvas.drawOval(const Rect.fromLTWH(-9, -32, 26, 24), _line);
        canvas.drawOval(const Rect.fromLTWH(-5, -31, 14, 7), _petal);
        _face(canvas, 5, -19, warning);
      default:
        break;
    }
    canvas.restore();
  }

  static void _face(Canvas canvas, double x, double y, bool warning) {
    canvas.save();
    canvas.translate(x, y);
    for (final side in const [-1.0, 1.0]) {
      final eye = Offset(side * 5.8, -1);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(side * 8, 3), width: 5, height: 3),
        _petal,
      );
      if (warning) {
        canvas.drawLine(
          eye + Offset(side * 2, -2),
          eye - Offset(side * 2, -1),
          _line,
        );
      } else {
        canvas.drawCircle(eye, 2.5, _ink);
        canvas.drawCircle(eye + const Offset(-.6, -.9), .9, _pearl);
      }
    }
    canvas.drawArc(const Rect.fromLTWH(-2, 1, 4, 4), 0, math.pi, false, _line);
    canvas.restore();
  }

  /// 两扇玻璃花窗分别围住水隙。底部留空，细线和透光玻璃都不伪装成可踩的台阶。
  static void drawTowers(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    const axis = (LevelCatalog.mirrorAxis + .5) * tile;
    final glass = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0x9683f7ff),
          Color(0x57effffb),
          Color(0x75487aaa),
          Color(0x2177cbd3),
        ],
      ).createShader(const Rect.fromLTWH(-88, -365, 176, 320));
    final arch = Path()
      ..moveTo(-87, -42)
      ..lineTo(-87, -265)
      ..cubicTo(-87, -329, -24, -317, 0, -389)
      ..cubicTo(24, -317, 87, -329, 87, -265)
      ..lineTo(87, -42);
    final frame = Paint()
      ..color = const Color(0x9c2c5a72)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;
    final gold = Paint()
      ..color = const Color(0xdcffe4b6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final light = Paint()..color = const Color(0xa6fffdf1);
    final glint = Path()
      ..moveTo(0, -23)
      ..quadraticBezierTo(2, -3, 14, 0)
      ..quadraticBezierTo(2, 3, 0, 23)
      ..quadraticBezierTo(-2, 3, -14, 0)
      ..quadraticBezierTo(-2, -3, 0, -23);
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(axis + side * 9.5 * tile, floor);
      canvas.scale(-side, 1);
      canvas.drawPath(arch, glass);
      canvas.drawPath(arch, frame);
      canvas.drawPath(arch, gold);
      canvas.drawLine(const Offset(-64, -196), const Offset(47, -305), gold);
      canvas.drawLine(const Offset(-62, -168), const Offset(-9, -220), gold);
      canvas.drawArc(
        const Rect.fromLTWH(-68, -315, 136, 136),
        math.pi,
        math.pi,
        false,
        gold,
      );
      canvas.drawLine(const Offset(0, -387), const Offset(0, -320), gold);
      canvas.drawCircle(const Offset(0, -388), 9, light);
      for (final dx in const [-60.0, 60.0]) {
        final end = dx > 0 ? -132.0 : -88.0;
        canvas.drawLine(Offset(dx, -279), Offset(dx, end), gold);
        canvas.save();
        canvas.translate(dx, end);
        canvas.drawPath(glint, light);
        canvas.restore();
      }
      canvas.restore();
    }
    glass.shader?.dispose();
  }
}
