import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/mist_rail_course.dart';

/// 雾轨的暖窗、旧镜头和四个生物。保留受击范围和已经存在的攻击提示。
abstract final class MistRailArt {
  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 2 &&
      level == 2 &&
      const {
        EnemyKind.popper,
        EnemyKind.roller,
        EnemyKind.shell,
        EnemyKind.trapper,
      }.contains(kind);

  static final _ink = Paint()..color = const Color(0xff2d294c);
  static final _light = Paint()..color = const Color(0xffffe7a8);
  static final _parchment = Paint()..color = const Color(0xfffff4db);
  static final _coral = Paint()..color = const Color(0xffff798e);
  static final _blue = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffd1f4ed), Color(0xff79bdcc), Color(0xff7865bf)],
    ).createShader(const Rect.fromLTWH(-23, -40, 46, 40));
  static final _rose = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffe6a4), Color(0xffff9b9d), Color(0xffa7558f)],
    ).createShader(const Rect.fromLTWH(-23, -40, 46, 40));
  static final _line = Paint()
    ..color = const Color(0xff2d294c)
    ..strokeWidth = 2.0
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _rim = Paint()
    ..color = const Color(0xfffefac9)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.0
    ..style = PaintingStyle.stroke;
  static final _mothWing = Path()
    ..moveTo(1, -12)
    ..cubicTo(-5, -16, -4, -33, -14, -33)
    ..cubicTo(-25, -33, -25, -19, -19, -17)
    ..cubicTo(-24, -8, -16, -5, -9, -7)
    ..quadraticBezierTo(-3, -8, 1, -12)
    ..close();
  static final _quill = Path()
    ..moveTo(-9, -15)
    ..lineTo(-11, -29)
    ..lineTo(-6, -28)
    ..lineTo(-9, -40)
    ..lineTo(0, -34)
    ..lineTo(4, -42)
    ..lineTo(13, -31)
    ..lineTo(17, -33)
    ..lineTo(20, -21)
    ..lineTo(14, -11)
    ..close();

  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required bool warning,
    required bool guarding,
    required bool airborne,
    required bool advancing,
    required int hitPoints,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final glide = math.sin(distance / 7);
    final shade = warning || advancing ? _rose : _blue;
    switch (kind) {
      case EnemyKind.popper:
        // 雾蛾从团缩到完全张翼，和水母的触须及纸船轮都不是一种姿势。
        for (final flip in const [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(
            flip *
                (airborne
                    ? 1.02
                    : warning
                    ? .47
                    : .7 + glide.abs() * .12),
            1,
          );
          canvas.translate(
            0,
            airborne
                ? -5
                : warning
                ? 3
                : 0,
          );
          canvas.drawPath(_mothWing, shade);
          canvas.drawPath(_mothWing, _line);
          canvas.drawOval(const Rect.fromLTWH(-19, -26, 8, 9), _light);
          canvas.drawOval(const Rect.fromLTWH(-16, -23, 4, 4), _coral);
          canvas.restore();
        }
        canvas.translate(
          0,
          airborne
              ? -5
              : warning
              ? 3
              : -glide.abs(),
        );
        canvas.drawOval(const Rect.fromLTWH(-9, -30, 18, 26), _parchment);
        canvas.drawOval(const Rect.fromLTWH(-9, -30, 18, 26), _line);
        canvas.drawLine(const Offset(-5, -28), const Offset(-9, -39), _line);
        canvas.drawLine(const Offset(5, -28), const Offset(9, -39), _line);
        canvas.drawCircle(const Offset(-9, -39), 2.6, _light);
        canvas.drawCircle(const Offset(9, -39), 2.6, _light);
        _face(canvas, 0, -20, warning);
      case EnemyKind.roller:
        // 铜卷轴保留脸朝跑动方向，旋转的是外圈的槽，不会出现倒着走。
        canvas.translate(0, -21);
        canvas.drawCircle(Offset.zero, 21, _ink);
        canvas.drawCircle(Offset.zero, 19, shade);
        canvas.save();
        canvas.rotate(distance / 18);
        for (var i = 0; i < 6; i++) {
          final tab = RRect.fromLTRBR(
            -2.8,
            -18,
            2.8,
            -11,
            const Radius.circular(2.6),
          );
          canvas.drawRRect(tab, _light);
          canvas.rotate(math.pi / 3);
        }
        canvas.restore();
        final frame = RRect.fromLTRBR(
          -12,
          -11,
          12,
          11,
          const Radius.circular(7),
        );
        canvas.drawRRect(frame, _parchment);
        canvas.drawRRect(frame, _line);
        _face(canvas, 1, -2, warning || advancing);
      case EnemyKind.shell:
        // 镜头龟的快门实际闭合；镜圈两颗侧珠随护甲掉落。
        for (final side in const [-1.0, 1.0]) {
          final x = side * (13 + glide * 2);
          final foot = Rect.fromLTWH(x - 6, -10, 12, 9);
          canvas.drawOval(foot, _coral);
          canvas.drawOval(foot, _line);
        }
        canvas.translate(0, guarding ? 2 : -glide.abs());
        final body = RRect.fromLTRBR(
          -21,
          -37,
          21,
          -6,
          const Radius.circular(12),
        );
        canvas.drawRRect(body, shade);
        canvas.drawRRect(body, _line);
        canvas.drawCircle(const Offset(0, -22), 13, _ink);
        canvas.drawCircle(
          const Offset(0, -22),
          11.1,
          guarding ? _rose : _parchment,
        );
        if (guarding) {
          canvas.drawArc(
            const Rect.fromLTWH(-9, -31, 18, 18),
            -.2,
            4.5,
            false,
            _rim,
          );
          for (final dx in const [-6.0, 0.0, 6.0]) {
            canvas.drawLine(Offset(dx - 2, -30), Offset(dx + 2, -15), _line);
          }
        } else {
          _face(canvas, 0, -22, warning);
        }
        for (var i = 0; i < hitPoints; i++) {
          final x = i == 0 ? -15.5 : 15.5;
          canvas.drawCircle(Offset(x, -32), 4.3, _ink);
          canvas.drawCircle(Offset(x, -32), 3.3, _light);
        }
      case EnemyKind.trapper:
        // 云刺猬把云团压向地面才吐雾，轮廓与另外三个敌人区分。
        canvas.rotate(warning ? .20 : glide * .065);
        canvas.drawPath(_quill, shade);
        canvas.drawPath(_quill, _line);
        canvas.drawOval(const Rect.fromLTWH(-20, -25, 35, 22), shade);
        canvas.drawOval(const Rect.fromLTWH(-20, -25, 35, 22), _line);
        canvas.drawOval(const Rect.fromLTWH(-13, -22, 27, 17), _parchment);
        _face(canvas, -1, -15, warning);
        canvas.drawCircle(const Offset(-13, -24), 2.2, _light);
        if (warning) {
          canvas.drawOval(const Rect.fromLTWH(15, -11, 8, 10), _blue);
          canvas.drawLine(const Offset(18, -9), const Offset(21, -4), _rim);
        } else {
          canvas.drawOval(Rect.fromLTWH(-15 + glide * 2, -8, 7, 6), _light);
          canvas.drawOval(Rect.fromLTWH(4 - glide * 2, -8, 7, 6), _light);
        }
      default:
        break;
    }
    canvas.restore();
  }

  static void _face(Canvas canvas, double x, double y, bool warning) {
    for (final side in const [-1.0, 1.0]) {
      final center = Offset(x + side * 4.8, y);
      canvas.drawOval(
        Rect.fromCenter(
          center: center + Offset(side * 1.6, 3),
          width: 4,
          height: 2,
        ),
        _coral,
      );
      if (warning) {
        canvas.drawLine(
          center + Offset(side * 2, -2),
          center - Offset(side * 2, 0),
          _line,
        );
      } else {
        canvas.drawCircle(center, 2.0, _ink);
        canvas.drawCircle(center + const Offset(-.55, -.7), .74, _parchment);
      }
    }
    canvas.drawArc(
      Rect.fromLTWH(x - 2.3, y + 1, 4.6, 3.7),
      0,
      math.pi,
      false,
      _line,
    );
  }

  /// 干栈道的磨砂侧窗和反光铆钉。灯线在实体层，不置于前景大雾或歌词上。
  static void drawScenery(Canvas canvas, double floor) {
    final frame = Paint()
      ..color = const Color(0x9e536986)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final brass = Paint()
      ..color = const Color(0xc0ffdcac)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final milk = Paint()..color = const Color(0x57c1dee9);
    final dust = Paint()..color = const Color(0xbbfff1c8);
    final lamp = Path()
      ..moveTo(-11, 0)
      ..quadraticBezierTo(-5, -4, 0, -10)
      ..quadraticBezierTo(5, -4, 11, 0)
      ..quadraticBezierTo(4, 3, 0, 7)
      ..quadraticBezierTo(-4, 3, -11, 0)
      ..close();

    const tile = GameConstants.tileSize;
    for (final (column, _, _) in MistRailCourse.signals) {
      canvas.save();
      canvas.translate((column + 1.5) * tile, floor);
      // 斜面的侧窗像铺在高架轨旁的刻度尺，不和双塔、驿站或水闸轮廓相似。
      final glass = Path()
        ..moveTo(-121, -155)
        ..lineTo(-121, -244)
        ..lineTo(-28, -277)
        ..lineTo(72, -265)
        ..lineTo(113, -240)
        ..lineTo(113, -148);
      canvas.drawPath(glass, milk);
      canvas.drawPath(glass, frame);
      canvas.drawPath(glass, brass);
      for (final x in const [-91.0, -56.0, 54.0, 88.0]) {
        final y = -205 + x.abs() * .47;
        canvas.drawLine(Offset(x, -247 + x.abs() * .17), Offset(x, y), brass);
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPath(lamp, dust);
        canvas.restore();
      }
      for (var i = 0; i < 18; i++) {
        final x = -110.0 + i * 12.5;
        final base = -138.0 - (i % 3) * 7;
        canvas.drawCircle(Offset(x, base), i % 3 == 1 ? 2.4 : 1.4, dust);
      }
      canvas.restore();
    }
  }
}
