import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

/// 两种路标用同一盏灯。路过存档旗时冷白转暖，终点的红双尾旗始终亮着。
abstract final class WinterPost {
  static final _paint = Paint();
  static final _pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  static const _brass = Color(0xffd39451);
  static const _fir = Color(0xff165044);
  static const _berry = Color(0xffac2840);
  static const _dark = Color(0xff2c2a33);

  static void paint(
    Canvas c,
    Size size,
    double wave, {
    required bool lit,
    bool finish = false,
    double age = 0,
  }) {
    final h = size.height;
    c.save();
    c.translate(size.width * .5, 0);
    c.drawOval(
      Rect.fromCenter(center: Offset(0, h - 1), width: 29, height: 5),
      _paint..color = const Color(0x68261929),
    );
    c.drawRRect(
      RRect.fromLTRBR(-3, 3, 3, h, const Radius.circular(2)),
      _paint..color = _dark,
    );
    c.drawRect(Rect.fromLTRB(-1.5, 4, .3, h - 2), _paint..color = _brass);
    for (final inset in const [0.0, 7.0, 13.0]) {
      final y = h - inset;
      final r = 7 - inset * .24;
      c.drawRect(Rect.fromLTRB(-r, y - 4, r, y), _paint..color = _dark);
      c.drawRect(Rect.fromLTRB(-r, y - 4, r, y - 2.8), _paint..color = _brass);
    }
    _flag(c, wave, lit, finish);
    _lantern(c, lit, finish);
    if (lit && !finish && age < 1.32) {
      final t = age / 1.32;
      final pulse = math.sin(math.pi * t);
      final radius = 16 + 40 * t * (2 - t);
      WinterLights.glow(c, Offset.zero, radius * 1.3, .75 * pulse);
      for (var i = 0; i < 7; i++) {
        final point = Offset.fromDirection(
          math.pi * (1 + i / 6),
          radius,
        ).translate(0, 10 * t);
        WinterLights.snowflake(c, point, 6 * pulse, t + i, pulse);
      }
    }
    c.restore();
  }

  static void _flag(Canvas c, double wave, bool lit, bool finish) {
    final fabric = finish
        ? _berry
        : lit
        ? _fir
        : const Color(0xff356585);
    c.save();
    c.translate(2, 11);
    if (finish) c.scale(1.28);
    final fly = 33.0 + wave;
    final flag = Path()
      ..moveTo(0, 0)
      ..cubicTo(17, -6, fly - 9, 4, fly, wave * .74)
      ..lineTo(fly - 8, 11 + wave)
      ..lineTo(fly, 23 + wave * .7)
      ..cubicTo(fly - 12, 28, 13, 17, 0, 23)
      ..close();
    c.drawPath(
      flag,
      _pen
        ..color = _dark
        ..strokeWidth = 4,
    );
    c.drawPath(flag, _paint..color = fabric);
    c.drawPath(
      flag,
      _pen
        ..color = lit ? WinterLights.gold : WinterLights.ice
        ..strokeWidth = 1.4,
    );
    final p = Offset(12, 10 + wave * .23);
    if (lit) {
      WinterLights.star(c, p, 7);
    } else {
      WinterLights.snowflake(c, p, 6.9, wave * .06, 1);
    }
    c.restore();
  }

  static void _lantern(Canvas c, bool lit, bool finish) {
    if (finish) c.scale(1.24);
    final casework = Path()
      ..moveTo(-11, -9)
      ..lineTo(0, -17)
      ..lineTo(11, -9)
      ..lineTo(8, -7)
      ..lineTo(6, 7)
      ..lineTo(-6, 7)
      ..lineTo(-8, -7)
      ..close();
    c.drawPath(casework, _paint..color = _dark);
    c.drawPath(
      casework,
      _pen
        ..color = _brass
        ..strokeWidth = 1.45,
    );
    c.drawRect(
      const Rect.fromLTRB(-5.7, -6, 5.7, 4.4),
      _paint..color = lit ? WinterLights.ivory : const Color(0xffc4e1f4),
    );
    c.drawCircle(const Offset(0, -17), 2.45, _paint..color = WinterLights.gold);
    if (lit) WinterLights.glow(c, const Offset(0, -2), 38, .87);
    if (finish) WinterLights.star(c, const Offset(0, -21), 10);
    for (final dir in const [-1.0, 1.0]) {
      c.save();
      c.translate(0, 8);
      c.scale(dir, 1);
      for (var i = 0; i < 4; i++) {
        c.rotate(.36);
        c.drawOval(
          Rect.fromLTWH(1, -3, 13 - i * 1.3, 5),
          _paint..color = i.isOdd ? _fir : const Color(0xff267461),
        );
      }
      c.restore();
      c.drawCircle(Offset(3 * dir, 9), 3.1, _paint..color = _berry);
      c.drawCircle(
        Offset(3 * dir - 1, 8),
        .9,
        _paint..color = WinterLights.ivory,
      );
    }
  }
}
