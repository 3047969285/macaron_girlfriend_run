import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/render/light_ink.dart';

/// 每个脉冲只保留触发点和起始时刻。绘制不靠逐帧随机数，暂停与重绘不会换形。
class RunLightArt {
  RunLightArt(this.ink);
  final LightInk ink;
  final _path = Path();
  final _dots = Paint();

  double _fade(double t) => math.min(1, math.min(t * 10, (1 - t) * 2.5));

  /// 轻柔模式只切换姿态，不按时间旋转或闪烁。腾空时展开双翼，拾取后点亮上方徽章。
  void steady(Canvas c, {required bool airborne, required bool charged}) {
    final tip = airborne ? const Offset(83, -55) : const Offset(66, -21);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      _path.reset();
      _path.moveTo(7, -6);
      _path.quadraticBezierTo(57, -7, tip.dx, tip.dy);
      ink.thread(c, _path, ink.color, 3.3, .94);
      _path.reset();
      _path.moveTo(17, -11);
      _path.quadraticBezierTo(40, -17, tip.dx - 4, tip.dy - 5);
      ink.thread(c, _path, LightInk.amber, 1.6, .94);
      ink.seal(c, tip, 13, -.25, 1);
      ink.spark(c, tip.translate(16, -8), 8, 1, 0);
      if (charged) {
        ink.seal(c, const Offset(49, -88), 15, .25, 1);
        ink.spark(c, const Offset(70, -100), 13, 1, 0);
        ink.spark(c, const Offset(37, -109), 7, 1, .3);
      }
      c.restore();
    }
  }

  void footstep(Canvas c, double t) {
    final a = _fade(t);
    final r = t * (2 - t);
    final at = Offset(-28 * r, -7 - 43 * r + 24 * t * t);
    _path.reset();
    _path.moveTo(2, -3);
    _path.quadraticBezierTo(-31 * r, -3, at.dx, at.dy);
    ink.thread(c, _path, ink.second, 2.6 - t * 1.8, a);
    ink.seal(c, at, 12 * a, t * 2 - .4, a);
    ink.spark(c, Offset(-58 * r, -9 - 8 * t), 8 * a, a, t);
    ink.glow(c, Offset(6, -4 - 25 * r), 6, a);
  }

  /// 旋翼跟随当前速度，松开方向后绕角色缓慢旋转。
  void satellites(Canvas c, double clock, double speed, double light) {
    for (final side in const [-1.0, 1.0]) {
      final wave = clock * 3.25 + (side < 0 ? math.pi : 0);
      final tint = side < 0 ? ink.color : ink.second;
      _path.reset();
      Offset head = Offset.zero;
      for (var i = 0; i <= 18; i++) {
        final f = 1 - i / 18;
        final a = wave - f * 1.42;
        final x =
            (69 + f * 25) * math.cos(a) * (1 - .66 * speed) -
            (63 + f * 161) * speed;
        final y =
            -55 - 35 * math.sin(a) - f * 34 * speed - 19 * math.cos(a * 1.61);
        head = Offset(x, y);
        if (i == 0) {
          _path.moveTo(x, y);
        } else {
          _path.lineTo(x, y);
        }
        if (i % 5 == 0) {
          ink.glow(c, head.translate(0, 14 * math.sin(i + wave)), 6, light);
        }
      }
      ink.thread(c, _path, tint, 2.2 + 1.6 * speed, light * .8);
      ink.seal(c, head, 12 + 6 * speed, math.cos(wave) * .6, light);
      ink.spark(c, head.translate(-9, -8), 8, light, wave);
    }
  }

  void rush(Canvas c, double clock, double light) {
    for (var i = 0; i < 6; i++) {
      final t = (clock * 2.25 + i * .33) % 1;
      final a = _fade(t) * light;
      final x = -26 - 130 * t;
      final y = -8.0 - i * 14;
      _path.reset();
      _path.moveTo(x, y);
      _path.quadraticBezierTo(x - 62, y + 6, x - 156 * t, y - 16 * t);
      ink.thread(
        c,
        _path,
        i.isEven ? ink.color : ink.second,
        1 + i % 3 * .6,
        a,
      );
      ink.spark(c, Offset(x, y), 6, a, 0);
    }
  }

  void ring(Canvas c, double t, {required bool rising}) {
    final a = _fade(t);
    final r = 15 + t * (2 - t) * (rising ? 101 : 152);
    for (final sign in const [-1.0, 1.0]) {
      final skew = sign * .18 * (1 - t);
      c.save();
      c.rotate(skew);
      final w = sign > 0 ? r : r * .74;
      final y = rising ? -18 - 77 * t : -6 - 9 * math.sin(t * math.pi);
      final rect = Rect.fromCenter(
        center: Offset(0, y),
        width: w * 2,
        height: w * .32,
      );
      _path.reset();
      _path.addArc(rect, t * 5 * sign, math.pi * 1.84);
      ink.thread(c, _path, sign > 0 ? ink.color : LightInk.amber, 4 - 2 * t, a);
      for (var i = 0; i < 6; i++) {
        final q = sign * t * 3 + i * math.pi / 3;
        final at = Offset(w * math.cos(q), y + w * .16 * math.sin(q));
        ink.spark(c, at, 5 + i * 1.6, a, q);
      }
      c.restore();
    }
  }

  void pluck(Canvas c, double t) {
    final a = _fade(t);
    final f = t * (2 - t);
    ink.glow(c, Offset.zero, 38 * (1 - t), a);
    for (var i = 0; i < 7; i++) {
      final angle = i * math.pi * 2 / 7 + .42 * t;
      final at = Offset(
        (41 + i * 6) * math.cos(angle) * f,
        55 * math.sin(angle) * f - t * 62,
      );
      if (i % 3 == 0) {
        ink.seal(c, at, 8 * a, angle, a);
      } else {
        ink.spark(c, at, 11 * a, a, angle);
      }
    }
  }

  /// 彗星先射出弧线，再沿相同轨道碎成分色火星。
  void firework(Canvas c, double t, double radius) {
    if (t <= 0 || t >= 1) return;
    final flight = 1 - math.pow(1 - t, 3).toDouble();
    final alpha = _fade(t);
    ink.glow(c, Offset.zero, radius * .72 * (1 - t), alpha * (1 - t));
    final spokes = radius > 105 ? 20 : 12;
    for (var i = 0; i < spokes; i++) {
      final angle = 2 * math.pi * i / spokes - 1.4;
      final reach = radius * (.82 + .18 * math.cos(i * 21));
      final ray = Offset(math.cos(angle), math.sin(angle)) * reach;
      final gravity = Offset(0, t * t * radius * .48);
      final head = ray * flight + gravity;
      final tail = ray * (flight * (.23 + .74 * t)) + gravity * .36;
      _meteor(c, tail, head, i, alpha, t);
    }
  }

  void _meteor(Canvas c, Offset tail, Offset head, int i, double a, double t) {
    final dye = i % 3 == 0
        ? LightInk.amber
        : i.isEven
        ? ink.color
        : ink.second;
    final mid = Offset.lerp(tail, head, .5)!.translate(0, -12 * t);
    if (t < .78) {
      _path.reset();
      _path.moveTo(tail.dx, tail.dy);
      _path.quadraticBezierTo(mid.dx, mid.dy, head.dx, head.dy);
      ink.thread(
        c,
        _path,
        dye,
        2.8 - 2.5 * t,
        a * math.min(1.0, (.78 - t) * 4),
      );
    }
    if (i % 4 == 0) {
      ink.seal(c, head, 11 * a, t * 2, a);
    } else {
      ink.spark(c, head, (6 + i % 5) * a, a, t * 3);
    }
    if (t < .28) return;
    for (var j = 1; j <= 3; j++) {
      final size = (1 + j * .7) * a;
      final spark = head.translate(math.sin(i * 5 + j) * t * 30, j * t * 12);
      c.drawCircle(
        spark,
        size * 1.75,
        _dots..color = dye.withValues(alpha: a * .67),
      );
      c.drawCircle(
        spark,
        size,
        _dots..color = LightInk.ivory.withValues(alpha: a),
      );
    }
  }

  void salutes(Canvas c, Rect view, double seconds) {
    final size = math.min(view.width * .15, view.height * .22);
    for (var i = 0; i < 4; i++) {
      final t = (seconds - .22 - i * .4) / 1.09;
      if (t <= 0 || t >= 1) continue;
      final x = i.isEven ? .145 : .855;
      final y = i < 2 ? .32 : .56;
      c.save();
      c.translate(view.left + view.width * x, view.top + view.height * y);
      firework(c, t, i < 2 ? size * .85 : size);
      c.restore();
    }
  }
}
