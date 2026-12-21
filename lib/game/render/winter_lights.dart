import 'dart:math' as math;
import 'dart:ui';

/// 封面与街灯共用暖白灯芯。雪晶用冷白细线，与可收集的金色物件分开。
abstract final class WinterLights {
  static const gold = Color(0xffffcd78);
  static const ivory = Color(0xfffff5d5);
  static const ice = Color(0xffedfaff);
  static final _ink = Paint();
  static final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  static final _glow = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      const [
        Color(0xfffffee1),
        Color(0xffffd985),
        Color(0x84ffad47),
        Color(0x23ff992e),
        Color(0x00ff9225),
      ],
      const [0, .085, .24, .58, 1],
    );
  static final _crystal = _branches();
  static final _flare = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.06, -.08, .72, 0)
    ..quadraticBezierTo(.06, .08, 0, 1)
    ..quadraticBezierTo(-.06, .08, -.72, 0)
    ..quadraticBezierTo(-.06, -.08, 0, -1);

  static Path _branches() {
    final frost = Path();
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final arm = Offset.fromDirection(angle);
      frost
        ..moveTo(0, 0)
        ..lineTo(arm.dx, arm.dy);
      for (final side in [-1, 1]) {
        final fork = arm * .53 + Offset.fromDirection(angle + side * .88, .32);
        frost
          ..moveTo(arm.dx * .53, arm.dy * .53)
          ..lineTo(fork.dx, fork.dy);
      }
    }
    return frost;
  }

  static void snowflake(
    Canvas c,
    Offset at,
    double r,
    double turn,
    double opacity,
  ) {
    if (r < .5 || opacity < .02) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
    c.scale(r);
    c.drawPath(
      _crystal,
      _line
        ..color = ice.withValues(alpha: opacity)
        ..strokeWidth = (1.15 / r).clamp(.043, .24),
    );
    c.restore();
  }

  static void glow(Canvas c, Offset at, double r, double opacity) {
    if (r < .2 || opacity < .01) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(r);
    c.drawCircle(
      Offset.zero,
      1,
      _glow..color = ivory.withValues(alpha: opacity),
    );
    c.restore();
  }

  static void glint(Canvas c, Offset at, double r, double strength) {
    if (r < .1 || strength < .01) return;
    glow(c, at, r * 2.2, strength * .75);
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(r);
    c.drawPath(_flare, _ink..color = ivory.withValues(alpha: strength));
    c.restore();
  }

  /// 用相邻的明暗折面保留纸星的折痕。
  static void star(Canvas c, Offset center, double r) {
    glow(c, center, r * 3.5, .88);
    c.save();
    c.translate(center.dx, center.dy);
    c.scale(r);
    const shades = [0xfffff8cc, 0xffeda64d, 0xffffdc83, 0xffcc7633];
    final tip = Path();
    for (var i = 0; i < 10; i++) {
      final a = (i * .2 - .5) * math.pi;
      final u = Offset.fromDirection(a, i.isEven ? 1 : .45);
      final v = Offset.fromDirection(a + math.pi / 5, i.isOdd ? 1 : .45);
      tip
        ..reset()
        ..moveTo(0, 0)
        ..lineTo(u.dx, u.dy)
        ..lineTo(v.dx, v.dy)
        ..close();
      c.drawPath(tip, _ink..color = Color(shades[i % 4]));
    }
    c.restore();
    glint(c, center, .61 * r, .93);
  }

  static Offset cable(Offset from, Offset to, double sag, double fraction) {
    final position = Offset.lerp(from, to, fraction)!;
    return position.translate(0, 4 * sag * fraction * (1 - fraction));
  }

  static void garland(
    Canvas c,
    Offset from,
    Offset to,
    double sag,
    int bulbs,
    double radius, {
    double time = 0,
    double energy = 1,
  }) {
    final mid = (from + to) * .5;
    final cord = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(mid.dx, mid.dy + sag * 2, to.dx, to.dy);
    c.drawPath(
      cord,
      _line
        ..strokeWidth = radius * .51
        ..color = const Color(0xbc473327),
    );
    for (var i = 0; i <= bulbs; i++) {
      final knot = cable(from, to, sag, i / bulbs);
      final p = knot.translate(0, 1.6 * radius);
      final size = radius * (i.isEven ? 1 : .78);
      final warm = (.68 + .3 * math.sin(i * 2.7 - time * 2.1)) * energy;
      c.drawLine(knot, p, _line..strokeWidth = radius * .61);
      glow(c, p, size * (5 + warm * 4), warm);
      c.drawCircle(p, size * 1.23, _ink..color = const Color(0xffbc7f41));
      c.drawCircle(
        p,
        size,
        _ink..color = Color.lerp(const Color(0xffac8960), ivory, energy)!,
      );
    }
  }

  /// 对角线错开两层风雪。相机瞬移只改变视差，不在场景里生成粒子实体。
  static void snow(
    Canvas c,
    Size area,
    double seconds, {
    double scroll = 0,
    bool cover = false,
  }) {
    if (area.isEmpty ||
        !area.isFinite ||
        !seconds.isFinite ||
        !scroll.isFinite) {
      return;
    }
    final scale = area.height / 540;
    final width = area.width / scale;
    if (!width.isFinite || scale == 0) return;
    final age = seconds * (cover ? 1 : 1.16);
    final count = (width / (cover ? 7 : 12)).round().clamp(
      38,
      cover ? 180 : 99,
    );
    c.save();
    c.clipRect(Offset.zero & area);
    c.scale(scale);
    for (var i = 0; i < count; i++) {
      final depth = (i * 37 % 19) / 19;
      final wind = math.sin(i * 17.8 + age * .72) * (3 + 10 * depth);
      final x =
          ((i * .618034 * width +
                  wind -
                  scroll * (.12 + .2 * depth) -
                  age * (4 + 5 * depth)) %
              (width + 20)) -
          10;
      final y = (i * 73.11 + age * (16 + 36 * depth)) % 565 - 12;
      final at = Offset(x, y);
      final light = .65 + .23 * math.sin(age * 1.7 + i);
      final edge = math.min(1.0, math.min((y - 8) / 66, (510 - y) / 103));
      final alpha = edge * light * (.56 + depth * .44);
      if (alpha <= .02) continue;
      if (i % 13 == 4) {
        snowflake(c, at, 3.3 + depth * 4, i + age * .33, alpha);
      } else {
        final radius = .75 + depth * depth * 1.92;
        c.drawCircle(
          at,
          radius * 1.84,
          _ink..color = ice.withValues(alpha: .14 * alpha),
        );
        c.drawCircle(at, radius, _ink..color = ice.withValues(alpha: alpha));
      }
    }
    c.restore();
  }
}
