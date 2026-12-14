import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';

/// 《素颜》首关雨巷与舞池的角色皮肤。以现有怪物脚底为原点，
/// 只读取巡逻距离、离地和前摇，不写入攻击、碰撞或巡逻状态。
class SuyanEnemyArt {
  SuyanEnemyArt._();

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 0 &&
      (kind == EnemyKind.walker || kind == EnemyKind.hopper);

  static const _bounds = Rect.fromLTWH(-21, -36, 42, 36);

  static final _ink = Paint()..color = const Color(0xff292039);
  static final _innerInk = Paint()..color = const Color(0xff191b31);
  static final _apricot = Paint()..color = const Color(0xffffd296);
  static final _hot = Paint()..color = const Color(0xffff815e);
  static final _shine = Paint()..color = const Color(0xfffff1d2);
  static final _denim = Paint()..color = const Color(0xff584f7a);
  static final _plum = Paint()..color = const Color(0xff68406d);
  static final _paleRain = Paint()..color = const Color(0xffb9ece3);
  static final _coatBorder = _edge(const Color(0xffd7c5e6), 1.25);
  static final _umbrellaBorder = _edge(const Color(0xfff2c5e4), 1.25);
  static final _rainFold = _edge(const Color(0xff9292bb), 1);
  static final _umbrellaFold = _edge(const Color(0xff694e88), 1);
  static final _springPaint = _edge(const Color(0xfffcca91), 2.1);

  static final _coatPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xff8778a0), Color(0xff444868), Color(0xff282842)],
      stops: [0.0, 0.65, 1],
    ).createShader(const Rect.fromLTWH(-21, -35, 42, 32));

  static final _umbrellaPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffedbfdf), Color(0xff9e6da6), Color(0xff644878)],
      stops: [0.0, 0.55, 1],
    ).createShader(const Rect.fromLTWH(-21, -32, 42, 18));

  static final _raincoat = Path()
    ..moveTo(-18, -9)
    ..quadraticBezierTo(-16, -17, -16, -22)
    ..cubicTo(-15, -32, -8, -35, 0, -34)
    ..cubicTo(10, -35, 17.5, -30, 18, -22)
    ..quadraticBezierTo(17, -17, 19, -10)
    ..cubicTo(16, -3, -14, -2.5, -18, -9)
    ..close();

  static final _canopy = Path()
    ..moveTo(-19.5, -18)
    ..cubicTo(-17, -26, -10, -32, -0.7, -32)
    ..cubicTo(8, -32, 17, -26, 19.5, -18)
    ..quadraticBezierTo(13, -20, 11, -14.8)
    ..quadraticBezierTo(5.5, -17.7, 0, -14.7)
    ..quadraticBezierTo(-5.2, -17.7, -10.5, -14.8)
    ..quadraticBezierTo(-13.4, -20, -19.5, -18)
    ..close();

  static final _ribLeft = Path()
    ..moveTo(-.8, -31.1)
    ..quadraticBezierTo(-10, -27.6, -10.5, -17);
  static final _ribRight = Path()
    ..moveTo(-.8, -31.1)
    ..quadraticBezierTo(8.8, -27.6, 11, -17);

  static Paint _edge(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  static void _pill(Canvas c, Rect rect, double radius, Paint paint) => c
      .drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);

  static void draw(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required double clock,
    required bool warning,
    required bool airborne,
    required double landing,
  }) {
    canvas.save();
    canvas.scale(
      hitSize.width / _bounds.width,
      hitSize.height / _bounds.height,
    );
    // 非碰撞提示仍由外层绘制；实体轮廓不冒出实际可踩的方盒。
    canvas.clipRect(_bounds, doAntiAlias: false);
    final stride = distance * math.pi / 19;
    switch (kind) {
      case EnemyKind.walker:
        _walk(canvas, stride, warning);
      case EnemyKind.hopper:
        _hop(canvas, clock, warning, airborne, landing);
      default:
        break;
    }
    canvas.restore();
  }

  static void _boot(Canvas canvas, double x, double lift, Paint upper) {
    canvas.save();
    canvas.translate(x, -lift);
    _pill(canvas, const Rect.fromLTWH(-4.4, -7.2, 9.7, 6.6), 2.85, _ink);
    _pill(canvas, const Rect.fromLTWH(-3, -6.4, 7.7, 4.45), 1.8, upper);
    canvas.drawLine(
      const Offset(-2.4, -2.3),
      const Offset(3.6, -2.3),
      _rainFold,
    );
    canvas.restore();
  }

  static void _walk(Canvas canvas, double stride, bool warning) {
    final gait = warning ? 0.0 : math.sin(stride);
    final lift = warning ? 0.0 : math.cos(stride);
    _boot(canvas, -8.5 - gait * 2.6, math.max(0, -lift) * 3.0, _denim);
    _boot(canvas, 8.1 + gait * 3.7, math.max(0, lift) * 3.3, _apricot);

    canvas.save();
    canvas.translate(
      warning ? -1.4 : gait * 0.65,
      warning ? 2.1 : -gait.abs() * 0.85,
    );
    canvas.drawPath(_raincoat, _coatPaint);
    canvas.drawPath(_raincoat, _coatBorder);
    _pill(
      canvas,
      const Rect.fromLTWH(-10.8, -26.3, 25.7, 10.2),
      5.1,
      _innerInk,
    );
    _pill(canvas, const Rect.fromLTWH(-7, -24.1, 3.1, 2.0), 1, _rainFoldFill);
    final gaze = warning ? _hot : _paleRain;
    _pill(canvas, const Rect.fromLTWH(.1, -23.8, 3.2, 4.5), 1.5, gaze);
    _pill(canvas, const Rect.fromLTWH(7.6, -23.8, 3.6, 4.5), 1.6, gaze);
    canvas.drawLine(
      const Offset(-12.1, -12.2),
      const Offset(5, -11.4),
      _rainFold,
    );
    canvas.drawLine(
      const Offset(-12.4, -9.2),
      const Offset(-4.2, -9.0),
      _rainFold,
    );

    // 亮着的巡路灯是方向标记；真正蓄力时外轮廓和灯焦同时改变。
    _pill(canvas, const Rect.fromLTWH(6.8, -14.3, 9.6, 8), 2.6, _ink);
    _pill(
      canvas,
      const Rect.fromLTWH(8.1, -13.3, 7.2, 5.9),
      2,
      warning ? _hot : _apricot,
    );
    canvas.drawCircle(const Offset(12, -10.4), warning ? 1.75 : 1.05, _shine);
    canvas.restore();
  }

  static final _rainFoldFill = Paint()..color = const Color(0xff797898);

  static void _hop(
    Canvas canvas,
    double clock,
    bool warning,
    bool airborne,
    double landing,
  ) {
    final compression = warning ? 1.0 : landing.clamp(0.0, 1.0);
    final lift = airborne ? .8 : 0.0;
    final springDx = math.sin(clock * .95) * (airborne ? 2.35 : .5);
    final capY = compression * 2.25 - lift;

    _pill(canvas, Rect.fromLTWH(-5 + springDx, -4.3, 10.5, 3.7), 1.8, _ink);
    final coil = Path()
      ..moveTo(-.2, -12 + capY)
      ..lineTo(2.8 + springDx, -9.2 + compression)
      ..lineTo(-2.9 + springDx, -7)
      ..lineTo(2.3 + springDx, -4.3);
    canvas.drawPath(coil, _springPaint);

    canvas.save();
    canvas.translate(0, capY);
    canvas.rotate(airborne ? math.sin(clock * .7) * .054 : 0);
    _pill(canvas, const Rect.fromLTWH(-10.5, -19.5, 22.5, 13.2), 5.1, _ink);
    _pill(canvas, const Rect.fromLTWH(-8.9, -18.1, 19.3, 10.3), 4.4, _plum);
    canvas.drawCircle(const Offset(0.8, -11.5), 1.6, warning ? _hot : _shine);
    canvas.drawCircle(const Offset(6.1, -11.3), 1.65, warning ? _hot : _shine);
    canvas.drawPath(_canopy, _umbrellaPaint);
    canvas.drawPath(_canopy, _umbrellaBorder);
    canvas.drawPath(_ribLeft, _umbrellaFold);
    canvas.drawPath(_ribRight, _umbrellaFold);
    canvas.drawCircle(const Offset(-.8, -32), 1.8, _apricot);
    canvas.drawCircle(const Offset(-10.4, -17.8), 1.1, _paleRain);
    canvas.drawCircle(
      const Offset(10.8, -17.8),
      1.1,
      warning ? _hot : _paleRain,
    );
    canvas.restore();
  }
}
