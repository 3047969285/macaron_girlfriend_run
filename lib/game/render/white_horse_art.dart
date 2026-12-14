import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';

/// 马蹄台阶：驿道三关与守关兽。关楼只进静态地形 Picture；
/// 角色只读已有怪物的动作状态，外层保留预警、受击、阴影与伤害判定。
class WhiteHorseArt {
  WhiteHorseArt._();

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 1 &&
      level == 0 &&
      (kind == EnemyKind.roller ||
          kind == EnemyKind.shell ||
          kind == EnemyKind.popper);

  static final _ink = Paint()..color = const Color(0xff512e42);
  static final _cream = Paint()..color = const Color(0xfffff2df);
  static final _gold = Paint()..color = const Color(0xffffcf77);
  static final _rose = Paint()..color = const Color(0xffd64b64);
  static final _blush = Paint()..color = const Color(0xffffaca2);
  static final _pearl = Paint()..color = const Color(0xffa4ebe1);
  static final _detail = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.65
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xff763c51);
  static final _harness = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xffffdf99);
  static final _jade = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xff93dcc6), Color(0xff277478), Color(0xff333457)],
    ).createShader(const Rect.fromLTWH(-22, -40, 44, 35));
  static final _lamp = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.25, -.25),
      radius: .68,
      colors: [Color(0xffffd58a), Color(0xfff77d58), Color(0xffad2b52)],
    ).createShader(const Rect.fromLTWH(-21, -36, 42, 30));
  static final _crest = Path()
    ..moveTo(-21, -16)
    ..cubicTo(-22, -30, -14, -37, 0, -38)
    ..cubicTo(14, -37, 22, -30, 21, -16)
    ..quadraticBezierTo(12, -16, 0, -22)
    ..quadraticBezierTo(-12, -16, -21, -16)
    ..close();

  /// 驿旗、云檐、铜铃各自位于怪物后面。悬灯从一盏到三盏指示旅途进度，
  /// 中央不铺面板或文字，保留完整预警和落脚区。
  static void drawPasses(Canvas canvas, double floor) {
    final timber = Paint()..color = const Color(0x99974b49);
    final eaves = Paint()..color = const Color(0xc24f475a);
    final silk = Paint()..color = const Color(0xdce67161);
    final glint = Paint()
      ..color = const Color(0xe6ffe1aa)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final roof = Path()
      ..moveTo(-158, -209)
      ..quadraticBezierTo(-99, -200, -67, -235)
      ..lineTo(67, -235)
      ..quadraticBezierTo(99, -200, 158, -209)
      ..quadraticBezierTo(138, -180, 78, -185)
      ..lineTo(-78, -185)
      ..quadraticBezierTo(-138, -180, -158, -209)
      ..close();
    for (final (index, (x, _)) in LevelCatalog.whiteHorsePasses.indexed) {
      canvas.save();
      canvas.translate((x + .5) * GameConstants.tileSize, floor);
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.scale(side, 1);
        canvas.drawRect(const Rect.fromLTWH(97, -194, 14, 194), timber);
        canvas.drawRRect(
          RRect.fromLTRBR(90, -25, 118, 0, const Radius.circular(4)),
          eaves,
        );
        canvas.drawPath(
          Path()
            ..moveTo(102, -120)
            ..lineTo(67, -177)
            ..lineTo(100, -177)
            ..close(),
          timber,
        );
        canvas.drawPath(
          Path()
            ..moveTo(113, -176)
            ..lineTo(153, -176)
            ..lineTo(153, -100)
            ..lineTo(133, -115)
            ..lineTo(113, -100)
            ..close(),
          silk,
        );
        canvas.drawArc(
          const Rect.fromLTWH(123, -158, 20, 23),
          -.62,
          math.pi + 1.24,
          false,
          glint,
        );
        canvas.restore();
      }
      canvas.drawRect(const Rect.fromLTWH(-126, -193, 252, 18), timber);
      canvas.drawPath(roof, eaves);
      canvas.drawPath(
        Path()
          ..moveTo(-152, -205)
          ..quadraticBezierTo(-107, -187, 0, -194)
          ..quadraticBezierTo(107, -187, 152, -205),
        glint,
      );
      for (var i = 0; i <= index; i++) {
        final dx = 38.0 * (i - index / 2);
        final y = -144.0 + (i.isOdd ? 7 : 0);
        canvas.drawLine(Offset(dx, -175), Offset(dx, y + 22), glint);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(dx, y), width: 29, height: 32),
          silk,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(dx, y), width: 14, height: 28),
          glint,
        );
      }
      canvas.restore();
    }
  }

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
    final stride = math.sin(distance / 6);
    switch (kind) {
      case EnemyKind.roller:
        // 风沙轮：金色马蹄随实际移动转，预警时两只长耳向后贴。
        canvas.translate(0, -19);
        canvas.save();
        canvas.rotate(warning ? -1.15 : -.25);
        for (final dx in [-5.0, 5.0]) {
          canvas.drawOval(Rect.fromLTWH(dx - 4, -24, 8, 17), _ink);
          canvas.drawOval(Rect.fromLTWH(dx - 2.5, -22, 5, 12), _blush);
        }
        canvas.restore();
        canvas.drawCircle(Offset.zero, 18.8, _ink);
        canvas.drawCircle(Offset.zero, 16.9, warning ? _rose : _jade);
        canvas.drawArc(
          const Rect.fromLTWH(-14.3, -14.3, 28.6, 28.6),
          distance / 16,
          4.9,
          false,
          _harness,
        );
        canvas.drawCircle(const Offset(1, 0), 11.5, _cream);
        _face(canvas, 2, -1, warning);
      case EnemyKind.shell:
        // 双珠盔：受击少一颗珠，护甲生效时面罩真正闭合。
        for (final side in [-1.0, 1.0]) {
          final dx = side * (11 + (guarding ? 0 : stride * 2));
          canvas.drawOval(Rect.fromLTWH(dx - 6, -9, 13, 9), _ink);
          canvas.drawCircle(Offset(side * 15, -25), 7, _ink);
          canvas.drawCircle(Offset(side * 15, -25), 5, _gold);
        }
        canvas.translate(
          0,
          guarding
              ? 4
              : warning
              ? 2
              : -stride.abs(),
        );
        canvas.drawOval(const Rect.fromLTWH(-20, -29, 40, 25), _ink);
        canvas.drawOval(
          const Rect.fromLTWH(-18, -27, 36, 21),
          guarding ? _jade : _cream,
        );
        if (!guarding) _face(canvas, 2, -14, warning);
        canvas.drawPath(_crest, warning ? _rose : _jade);
        canvas.drawPath(_crest, _detail);
        canvas.drawArc(
          const Rect.fromLTWH(-13, -35, 26, 9),
          0,
          math.pi,
          false,
          _harness,
        );
        for (var i = 0; i < hitPoints; i++) {
          canvas.drawCircle(
            Offset(11.0 * (i - (hitPoints - 1) * .5), -36),
            4,
            _ink,
          );
          canvas.drawCircle(
            Offset(11.0 * (i - (hitPoints - 1) * .5), -36),
            2.9,
            _pearl,
          );
        }
        if (guarding) {
          for (final x in [-8.0, 0.0, 8.0]) {
            canvas.drawLine(Offset(x, -16), Offset(x, -11), _harness);
          }
        }
      case EnemyKind.popper:
        // 灯笼精：落地前流苏伸开，起跳前收紧；震波交给实际落地事件。
        canvas.translate(
          0,
          airborne
              ? -2
              : warning
              ? 5
              : stride,
        );
        for (final side in [-1.0, 0.0, 1.0]) {
          canvas.drawLine(
            Offset(side * 2, -10),
            Offset(side * (airborne ? 8 : 4), warning ? -7 : -2),
            _harness,
          );
        }
        canvas.drawCircle(const Offset(0, -36), 4.8, _ink);
        canvas.drawCircle(const Offset(0, -36), 2.8, _gold);
        const body = Rect.fromLTWH(-21, -36, 42, 28);
        canvas.drawOval(body, _lamp);
        canvas.drawOval(body, _detail);
        canvas.drawOval(const Rect.fromLTWH(-15, -36, 30, 28), _harness);
        canvas.drawRect(const Rect.fromLTWH(-8, -37, 16, 4), _ink);
        canvas.drawRect(const Rect.fromLTWH(-8, -11, 16, 4), _ink);
        _face(canvas, 2, -22, warning);
      default:
        break;
    }
    canvas.restore();
  }

  static void _face(Canvas canvas, double x, double y, bool warning) {
    for (final side in [-1.0, 1.0]) {
      final eye = Offset(x + side * 5, y);
      canvas.drawCircle(eye, warning ? 3.4 : 2.65, _ink);
      canvas.drawCircle(
        eye.translate(-.4, -.6),
        warning ? 1.8 : 1,
        warning ? _gold : _cream,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(1.8 * side, 4),
          width: 4,
          height: 2.5,
        ),
        _blush,
      );
    }
    canvas.drawArc(
      Rect.fromCenter(center: Offset(x, y + 2), width: 3.4, height: 3),
      0,
      math.pi,
      false,
      _detail,
    );
  }
}
