import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_opening.dart';

/// 夜路上，猫耳灯指向可以抓的砖；尖耳、灯芯和糖线箭头不算碰撞体。
abstract final class LostLanternArt {
  static final _ink = Paint()..color = const Color(0xff282244);
  static final _brass = Paint()..color = const Color(0xffc77f57);
  static final _honey = Paint()..color = const Color(0xffffce75);
  static final _cream = Paint()..color = const Color(0xfffff3d5);
  static final _rose = Paint()..color = const Color(0xffff8c9d);
  static final _berry = Paint()..color = const Color(0xffc94371);
  static final _blue = Paint()..color = const Color(0xff7778c5);
  static final _mint = Paint()..color = const Color(0xff85e1d4);
  static final _navy = Paint()..color = const Color(0xff464777);
  static final _pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = const Color(0xff282244);
  static final _shine = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xffffe79b);

  /// 固定地标随地形录入一次 Picture。光迹用游戏里的糖线射程，不遮住灯架上的收集物。
  static void drawTrail(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xccfffbc3), Color(0x5bffc369), Color(0x00ff9747)],
        stops: [0, .41, 1],
      ).createShader(const Rect.fromLTWH(-92, -200, 184, 184));
    final glass = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xfffdac52), Color(0xfffff3af), Color(0xffffd0a0)],
      ).createShader(const Rect.fromLTWH(-20, -126, 40, 40));
    final hood = Path()
      ..moveTo(-32, -125)
      ..quadraticBezierTo(-25, -131, -26, -153)
      ..lineTo(-10, -143)
      ..quadraticBezierTo(0, -147, 10, -143)
      ..lineTo(26, -153)
      ..quadraticBezierTo(25, -131, 32, -125)
      ..quadraticBezierTo(0, -119, -32, -125);
    final arrow = Path()
      ..moveTo(84, -150)
      ..lineTo(97, -157)
      ..lineTo(92, -166)
      ..lineTo(117, -163)
      ..lineTo(104, -141)
      ..lineTo(101, -150)
      ..lineTo(87, -143)
      ..close();
    final heart = Path()
      ..moveTo(0, -94)
      ..cubicTo(-28, -115, -7, -120, 0, -110)
      ..cubicTo(7, -120, 28, -115, 0, -94);
    for (final (x, rise, target) in LostOpening.lights) {
      final turn = target < x;
      canvas.save();
      canvas.translate((x + .5) * tile, floor - rise * tile);
      if (turn) canvas.scale(-1, 1);
      // 站到灯下施放糖线时，灯罩和铜扣都要留在噜妹头顶之上。
      canvas.drawRect(const Rect.fromLTWH(-5, -119, 10, 119), _ink);
      canvas.drawRect(const Rect.fromLTWH(-3, -110, 2, 92), _brass);
      canvas.drawOval(const Rect.fromLTWH(-13, -8, 26, 11), _ink);
      canvas.save();
      canvas.translate(0, -30);
      canvas.drawCircle(const Offset(0, -73), 7, _honey);
      canvas.drawCircle(const Offset(0, -108), 92, glow);
      canvas.drawRRect(
        RRect.fromLTRBR(-24, -130, 24, -81, const Radius.circular(13)),
        _ink,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(-19, -127, 19, -86, const Radius.circular(9)),
        glass,
      );
      canvas.drawPath(hood, _ink);
      canvas.drawArc(
        const Rect.fromLTWH(-29, -131, 58, 9),
        0,
        math.pi,
        false,
        _shine,
      );
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(Offset(side * 20, -139), 3.6, _rose);
        if (!turn) {
          canvas.drawCircle(Offset(side * 8, -108), 3, _ink);
          canvas.drawOval(Rect.fromLTWH(side * 12 - 3, -103, 6, 4), _rose);
        }
      }
      if (turn) {
        canvas.drawPath(heart, _berry);
      } else {
        canvas.drawArc(
          const Rect.fromLTWH(-4, -105, 8, 6),
          0,
          math.pi,
          false,
          _pen,
        );
      }
      canvas.restore();
      for (var i = 0; i < 4; i++) {
        final dot = Offset(36 + 13.0 * i, -134 - 2 * i - i * i * .8);
        canvas.drawCircle(dot, 3.6, _ink);
        canvas.drawCircle(dot, 2.6, turn ? _rose : _honey);
      }
      canvas.drawPath(arrow, turn ? _rose : _honey);
      canvas.drawPath(arrow, _pen);
      canvas.restore();
    }
    glow.shader?.dispose();
    glass.shader?.dispose();
  }

  static final _ear = Path()
    ..moveTo(-18, -22)
    ..lineTo(-18, -39)
    ..quadraticBezierTo(-18, -42, -15, -40)
    ..lineTo(-4, -32)
    ..close();
  static final _body = RRect.fromLTRBR(
    -20,
    -32,
    20,
    -4,
    const Radius.circular(14),
  );
  static final _cap = Path()
    ..moveTo(-21, -15)
    ..cubicTo(-22, -46, 22, -46, 21, -15)
    ..quadraticBezierTo(0, -25, -21, -15);
  static final _wing = Path()
    ..moveTo(0, 0)
    ..cubicTo(-9, -21, -21, -19, -19, -10)
    ..quadraticBezierTo(-19, -3, 0, 0);

  /// 共用街灯的琥珀色眼睛。动作来自实际步距、蓄力和腾空状态，身形不越出命中范围。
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
    final tint = warning
        ? _berry
        : switch (kind) {
            EnemyKind.walker => _blue,
            EnemyKind.trapper => _mint,
            EnemyKind.shell => _navy,
            EnemyKind.roller => _brass,
            EnemyKind.bruiser => _rose,
            _ => _honey,
          };
    if (kind == EnemyKind.roller) {
      // 月轮鼠：辐条转，脸不跟着翻。
      canvas.translate(0, -21);
      canvas.drawCircle(Offset.zero, 21, _ink);
      canvas.drawCircle(Offset.zero, 19, tint);
      for (var i = 0; i < 5; i++) {
        canvas.drawArc(
          const Rect.fromLTWH(-16.5, -16.5, 33, 33),
          i * math.pi * .4 + distance / 19,
          .72,
          false,
          _shine,
        );
      }
      canvas.drawCircle(Offset.zero, 13, _cream);
      canvas.translate(0, 15);
    } else {
      for (final side in [-1.0, 1.0]) {
        final paw = Offset(side * (10 + (guarding ? 0 : step * 3)), -5);
        canvas.drawCircle(paw, 5, _ink);
        canvas.drawCircle(paw, 3, _brass);
      }
      canvas.translate(0, warning ? 3 : -step.abs());
      if (kind == EnemyKind.walker || kind == EnemyKind.bruiser) {
        // 送信猫和巡夜猫：蓄力时压低耳朵，巡夜猫多一条横斑和一双护耳。
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1);
          if (warning) canvas.translate(-4, 7);
          canvas.drawPath(_ear, _ink);
          canvas.drawCircle(const Offset(-14, -33), 3, _rose);
          canvas.restore();
        }
      }
      canvas.drawRRect(_body, tint);
      canvas.drawRRect(_body, _pen);
      canvas.drawOval(const Rect.fromLTWH(-14, -23, 30, 18), _cream);
      switch (kind) {
        case EnemyKind.trapper:
          // 收集露水的小蜗牛，背上糖浆的颜色与地面提示相呼应。
          for (final side in [-1.0, 1.0]) {
            final bulb = Offset(side * (9 + step * 2), warning ? -33 : -38);
            canvas.drawLine(Offset(side * 5, -28), bulb, _pen);
            canvas.drawCircle(bulb, 4.5, _ink);
            canvas.drawCircle(bulb, 3, warning ? _rose : _honey);
          }
          canvas.drawCircle(const Offset(-12, -20), 10, _ink);
          canvas.drawCircle(const Offset(-12, -20), 8, _blue);
          canvas.drawArc(
            const Rect.fromLTWH(-17, -25, 10, 10),
            step,
            4.5,
            false,
            _shine,
          );
          canvas.translate(6, 0);
        case EnemyKind.walker:
          canvas.drawRect(const Rect.fromLTWH(-7, -33, 14, 9), _cream);
          canvas.drawLine(const Offset(-7, -33), const Offset(0, -27), _pen);
          canvas.drawLine(const Offset(7, -33), const Offset(0, -27), _pen);
        case EnemyKind.bruiser:
          canvas.drawRect(const Rect.fromLTWH(-20, -29, 40, 5), _navy);
          for (final side in [-1.0, 1.0]) {
            canvas.drawCircle(Offset(side * 18, -23), 6, _ink);
            canvas.drawCircle(Offset(side * 18, -23), 4, _honey);
          }
        case EnemyKind.shell:
          // 双灯甲虫每次破甲熄一盏灯，防御时闭盔。
          if (guarding) canvas.drawRRect(_body, _navy);
          canvas.drawPath(_cap, warning ? _berry : _blue);
          canvas.drawPath(_cap, _pen);
          for (var i = 0; i < 2; i++) {
            final at = Offset(14.0 * i - 7, -29);
            canvas.drawCircle(at, 5.5, _ink);
            canvas.drawCircle(at, 4, i < hitPoints ? _honey : _navy);
            if (guarding) {
              canvas.drawLine(at.translate(0, 15), at.translate(0, 20), _shine);
            }
          }
        case EnemyKind.popper:
          // 扑灯蛾落地会掀起光波，腾空时振翅。
          for (final side in [-1.0, 1.0]) {
            canvas.save();
            canvas.translate(side * 2, -25);
            canvas.scale(
              side,
              airborne
                  ? 1.12
                  : warning
                  ? .3
                  : .64 + step * .15,
            );
            canvas.drawPath(_wing, airborne ? _mint : _rose);
            canvas.drawPath(_wing, _pen);
            canvas.restore();
          }
          canvas.drawCircle(const Offset(0, -28), 4.5, _brass);
          canvas.drawCircle(const Offset(0, -28), 3, _cream);
        default:
          break;
      }
    }
    if (!guarding) {
      for (final side in [-1.0, 1.0]) {
        final eye = Offset(1 + side * 5.5, -16);
        canvas.drawCircle(eye, warning ? 3.6 : 2.8, _ink);
        canvas.drawCircle(
          eye.translate(.5, -.75),
          warning ? 2 : 1,
          warning ? _honey : _cream,
        );
        canvas.drawOval(
          Rect.fromLTWH(eye.dx + side * 3 - 2.5, -12, 5, 2.6),
          _rose,
        );
      }
      canvas.drawArc(
        const Rect.fromLTWH(-1, -14, 4, 4),
        0,
        math.pi,
        false,
        _pen,
      );
    }
    canvas.restore();
  }
}
