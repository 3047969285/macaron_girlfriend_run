import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_bay.dart';

/// 水岸独有的相片台和三只动物。动作绑定怪物原有状态，不影响判定和速度。
class SuyanBayArt {
  SuyanBayArt._();

  static bool applies(int? w, int? l, EnemyKind kind) =>
      w == 0 &&
      l == 1 &&
      (kind == EnemyKind.popper ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.hopper);

  static final _ink = Paint()..color = const Color(0xff40304c);
  static final _paper = Paint()..color = const Color(0xfffff1de);
  static final _peach = Paint()..color = const Color(0xffff9b80);
  static final _pink = Paint()..color = const Color(0xffe2778b);
  static final _fern = Paint()..color = const Color(0xff4a936f);
  static final _alarm = Paint()..color = const Color(0xfff96e59);
  static final _line = Paint()
    ..color = const Color(0xff40304c)
    ..strokeWidth = 1.9
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  static final _shine = Paint()
    ..color = const Color(0xfffff9ec)
    ..strokeWidth = 1.7
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static final _fur = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffdc9e), Color(0xffefa688), Color(0xffb56895)],
    ).createShader(const Rect.fromLTWH(-22, -39, 44, 39));
  static final _leaf = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffd5fead), Color(0xff83cc9a), Color(0xff509b95)],
    ).createShader(const Rect.fromLTWH(-22, -37, 44, 37));
  static final _boat = Path()
    ..moveTo(-22, -17)
    ..lineTo(-12, -5)
    ..lineTo(15, -5)
    ..lineTo(22, -19)
    ..lineTo(3, -16)
    ..close();
  static final _sail = Path()
    ..moveTo(-2, -4)
    ..lineTo(-2, -22)
    ..quadraticBezierTo(3, -27, 6, -22)
    ..lineTo(15, -8)
    ..close();
  static final _lily = Path()
    ..moveTo(-18, -23)
    ..cubicTo(-16, -40, 0, -43, 18, -31)
    ..lineTo(8, -27)
    ..quadraticBezierTo(2, -20, -18, -23)
    ..close();

  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required bool warning,
    required bool leaping,
    required bool charging,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final stride = math.sin(distance / 6);
    switch (kind) {
      case EnemyKind.popper:
        // 汽水獭：平时护着瓶盖，收身蓄力再扬起手和盖子。
        final pose = leaping
            ? -4.0
            : warning
            ? 3.0
            : stride;
        for (final x in const [-14.0, 14.0]) {
          final paw = Rect.fromLTWH(
            x - 6,
            leaping ? -20 : -10 - x * stride / 9,
            12,
            9,
          );
          canvas.drawOval(paw, _peach);
          canvas.drawOval(paw, _line);
          canvas.drawCircle(Offset(x, -29 + pose), 6.0, _fur);
          canvas.drawCircle(Offset(x, -29 + pose), 6.0, _line);
        }
        canvas.translate(0, pose);
        canvas.drawOval(
          const Rect.fromLTWH(-19, -31, 38, 26),
          warning ? _alarm : _fur,
        );
        canvas.drawOval(const Rect.fromLTWH(-19, -31, 38, 26), _line);
        canvas.drawOval(const Rect.fromLTWH(-12, -22, 26, 13), _paper);
        _face(canvas, 1, -21, warning);
        canvas.save();
        canvas.translate(4, leaping ? -35 : -30.0);
        canvas.rotate(leaping ? -.32 : .12);
        final cap = RRect.fromLTRBR(-8, -4, 8, 2, const Radius.circular(3));
        canvas.drawRRect(cap, _fern);
        canvas.drawRRect(cap, _line);
        for (final x in const [-5.0, 0.0, 5.0]) {
          canvas.drawLine(Offset(x, -2), Offset(x, 0), _shine);
        }
        canvas.restore();
      case EnemyKind.roller:
        // 船形轮：纸帆在冲刺时折下，波纹随真实轮转速度划开水面。
        canvas.translate(0, -20);
        canvas.drawCircle(Offset.zero, 18.8, _ink);
        canvas.drawCircle(
          Offset.zero,
          17.2,
          warning || charging ? _alarm : _leaf,
        );
        canvas.drawArc(
          const Rect.fromLTWH(-14.5, -14.5, 29, 29),
          distance / 12,
          3.0,
          false,
          _shine,
        );
        canvas.translate(0, 16 + stride);
        canvas.drawPath(_boat, _paper);
        canvas.drawPath(_boat, _line);
        canvas.save();
        canvas.translate(0, -16);
        canvas.rotate(warning || charging ? .72 : .09 * stride);
        canvas.drawPath(_sail, _pink);
        canvas.drawPath(_sail, _line);
        canvas.drawLine(const Offset(1, -19), const Offset(9, -9), _shine);
        canvas.restore();
        _face(canvas, 0, -12, warning || charging);
      case EnemyKind.hopper:
        // 荷叶蛙蹲时把脚收紧，跳时两脚反向划动。
        for (final side in const [-1.0, 1.0]) {
          final x = side * (leaping ? 15.0 + stride * 2 : 14.0 + stride);
          final leg = Rect.fromLTWH(x - 7, leaping ? -13.5 : -7.5, 14, 8);
          canvas.drawOval(leg, _fern);
          canvas.drawOval(leg, _line);
        }
        canvas.translate(
          0,
          leaping
              ? -3
              : warning
              ? 3
              : -stride.abs(),
        );
        canvas.drawOval(
          const Rect.fromLTWH(-20, -30, 40, 24),
          warning ? _alarm : _leaf,
        );
        canvas.drawOval(const Rect.fromLTWH(-20, -30, 40, 24), _line);
        canvas.drawOval(const Rect.fromLTWH(-13, -19, 26, 11), _paper);
        canvas.drawPath(_lily, _fern);
        canvas.drawPath(_lily, _line);
        canvas.drawLine(const Offset(-14, -26), const Offset(10, -29), _shine);
        _face(canvas, 0, -19, warning);
      default:
        break;
    }
    canvas.restore();
  }

  static void _face(Canvas canvas, double x, double y, bool warning) {
    for (final side in const [-1.0, 1.0]) {
      final p = Offset(x + side * 5.1, y);
      canvas.drawOval(
        Rect.fromCenter(
          center: p + Offset(side * 1.4, 3),
          width: 4,
          height: 2.2,
        ),
        _pink,
      );
      if (warning) {
        canvas.drawLine(
          p + Offset(side * 2, -2),
          p - Offset(side * 2, 0),
          _line,
        );
      } else {
        canvas.drawCircle(p, 2.05, _ink);
        canvas.drawCircle(p + const Offset(-.4, -.55), .7, _paper);
      }
    }
    canvas.drawArc(
      Rect.fromLTWH(x - 2.6, y + 1, 5.2, 4),
      0,
      math.pi,
      false,
      _line,
    );
  }

  /// 不挡角色或歌词的相片框。亮点从低台往上转折，只标方向，不假装是可踩砖。
  static void drawWaterfront(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    final mat = Paint()..color = const Color(0x97fff4d8);
    final trim = Paint()
      ..color = const Color(0xc2865468)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final glint = Paint()
      ..color = const Color(0xeffff9e9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final pink = Paint()..color = const Color(0xdded989b);
    final shade = Paint()..color = const Color(0x54806d83);
    final petal = Path()
      ..moveTo(0, 4)
      ..quadraticBezierTo(-9, -2, -6, -10)
      ..quadraticBezierTo(-2, -14, 0, -10)
      ..quadraticBezierTo(2, -14, 6, -10)
      ..quadraticBezierTo(9, -2, 0, 4)
      ..close();

    for (final (column, rise, tilt) in [
      (SuyanBay.jumpDock + 2, 3, -.09),
      (SuyanBay.heartColumn, 7, .065),
    ]) {
      canvas.save();
      canvas.translate((column + .5) * tile, floor - rise * tile);
      canvas.rotate(tilt);
      final frame = RRect.fromLTRBR(
        -87,
        -129,
        87,
        6,
        const Radius.circular(12),
      );
      final inset = RRect.fromLTRBR(
        -77,
        -119,
        77,
        -13,
        const Radius.circular(5),
      );
      canvas.drawRRect(frame.shift(const Offset(5, 5)), shade);
      canvas.drawDRRect(frame, inset, mat);
      canvas.drawRRect(frame, trim);
      canvas.drawRRect(inset, glint);
      canvas.drawLine(const Offset(-58, -9), const Offset(21, -9), glint);
      for (final dx in const [-65.0, 63.0]) {
        canvas.save();
        canvas.translate(dx, -118);
        canvas.rotate(dx < 0 ? -.82 : .82);
        canvas.drawPath(petal, pink);
        canvas.drawPath(petal, glint);
        canvas.restore();
      }
      canvas.restore();
    }

    final arc = Path()
      ..moveTo((SuyanBay.jumpDock + 4.3) * tile, floor - 3.45 * tile)
      ..quadraticBezierTo(
        32.4 * tile,
        floor - 8.1 * tile,
        34.4 * tile,
        floor - 7.0 * tile,
      )
      ..quadraticBezierTo(
        36.4 * tile,
        floor - 10.25 * tile,
        38.2 * tile,
        floor - 7.5 * tile,
      );
    final metric = arc.computeMetrics().first;
    for (var i = 0; i < 17; i++) {
      final t = metric.getTangentForOffset((i + .4) * metric.length / 17)!;
      canvas.save();
      canvas.translate(t.position.dx, t.position.dy);
      final turn = i == 9;
      canvas.scale(turn ? .62 : .30);
      canvas.rotate(t.angle + math.pi / 2);
      canvas.drawPath(petal, pink);
      canvas.drawPath(petal, glint);
      canvas.restore();
    }
  }
}
