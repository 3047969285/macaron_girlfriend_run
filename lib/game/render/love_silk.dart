import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 羽缘、花瓣和余光共用一套色温。渐变保存在局部坐标，随笔触一起缩放。
class LoveSilk {
  LoveSilk(PlayerRole role) {
    final tones = switch (role) {
      PlayerRole.boyfriend => (
        const Color(0xffb7e4f0),
        const Color(0xff567daa),
      ),
      PlayerRole.girlfriend => (
        const Color(0xffffbacf),
        const Color(0xffae527c),
      ),
      PlayerRole.lumei => (const Color(0xffffc7ad), const Color(0xffc16378)),
    };
    color = tones.$1;
    shade = tones.$2;
    _glow.shader = Gradient.radial(
      Offset.zero,
      1,
      [
        ivory,
        champagne,
        color.withAlpha(110),
        color.withAlpha(28),
        color.withAlpha(0),
      ],
      const [0, .07, .26, .57, 1],
    );
    _petal.shader = Gradient.linear(
      const Offset(-1, -.22),
      const Offset(.72, .54),
      [shade, const Color(0xffe88b9d), color, ivory],
      const [0, .39, .79, 1],
    );
    _ribbon.shader = Gradient.linear(
      const Offset(0, 209),
      const Offset(0, -202),
      [color.withAlpha(0), color, ivory, color, champagne, ivory],
      const [0, .11, .26, .47, .78, 1],
    );
  }

  late final Color color;
  late final Color shade;
  static const ivory = Color(0xfffffbef);
  static const champagne = Color(0xffffe3b5);
  final _glow = Paint();
  final _ribbon = Paint();
  final _petal = Paint();
  final _fill = Paint();

  static final _blade = Path()
    ..moveTo(-1, .2)
    ..cubicTo(-.43, -.35, .42, -1.18, .7, -.38)
    ..cubicTo(1.3, -.4, 1, .38, .35, .51)
    ..quadraticBezierTo(-.29, .66, -1, .2);
  static final _fold = Path()
    ..moveTo(-1, .2)
    ..cubicTo(-.34, .29, .18, .65, .9, -.14)
    ..cubicTo(.85, .51, -.22, .79, -1, .2);
  static final _glint = Path()
    ..moveTo(-1, 0)
    ..quadraticBezierTo(-.04, -.02, 0, -.86)
    ..quadraticBezierTo(.04, -.02, 1, 0)
    ..quadraticBezierTo(.04, .02, 0, .86)
    ..quadraticBezierTo(-.04, .02, -1, 0);

  void dispose() {
    _glow.shader?.dispose();
    _ribbon.shader?.dispose();
    _petal.shader?.dispose();
  }

  void ribbon(Canvas c, Path path, double opacity) {
    c.drawPath(path, _ribbon..color = ivory.withValues(alpha: opacity));
  }

  void halo(
    Canvas c,
    Offset point,
    double radius,
    double opacity, {
    double aspect = 1,
  }) {
    if (opacity < .01 || radius < .1) return;
    c.save();
    c.translate(point.dx, point.dy);
    c.scale(radius, radius * aspect);
    c.drawCircle(
      Offset.zero,
      1,
      _glow..color = ivory.withValues(alpha: opacity),
    );
    c.restore();
  }

  void glint(Canvas c, Offset point, double radius, double opacity) {
    if (opacity < .01 || radius < .1) return;
    halo(c, point, radius * 2.4, opacity * .65);
    halo(c, point, radius * 3.4, opacity * .45, aspect: .055);
    c.save();
    c.translate(point.dx, point.dy);
    c.scale(radius);
    c.drawPath(_glint, _fill..color = ivory.withValues(alpha: opacity));
    c.restore();
  }

  /// 盛开的一瞬，花瓣先翻向镜头，再依次被风卷走。
  void bloom(Canvas c, Offset at, double radius, double open, double drift) {
    final a = open * (1 - drift);
    if (a <= .01) return;
    halo(c, at, radius * 2.6, a * .7);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(.14 * open + .39 * math.cos(at.dx * .11));
    for (var i = 0; i < 5; i++) {
      final angle = i * math.pi * .4 + math.sin(i * 5) * .08 - .29;
      final f = .5 + .5 * math.cos(i * 2.5);
      final spread = radius * (.4 + f * .13 + drift * (1 + f * 2.5));
      final point = Offset.fromDirection(angle, spread * open);
      petal(
        c,
        point,
        radius * (.54 + .12 * f) * open,
        angle + drift * 1.7,
        .84,
        a,
      );
      final stamen = point * .35;
      c.drawCircle(
        stamen,
        radius * .054,
        _fill..color = champagne.withValues(alpha: a),
      );
    }
    glint(c, Offset.zero, radius * .48, a);
    c.restore();
  }

  /// 折面跟着花瓣翻转。侧面变薄，背光时会露出深一层的绯色。
  void petal(
    Canvas c,
    Offset point,
    double radius,
    double angle,
    double face,
    double alpha,
  ) {
    if (alpha < .02 || radius < .15) return;
    c.save();
    c.translate(point.dx, point.dy);
    c.rotate(angle);
    c.scale(radius, radius * (.24 + face.abs() * .81));
    c.drawPath(_blade, _petal..color = ivory.withValues(alpha: alpha));
    final tint = face < 0 ? shade : ivory;
    c.drawPath(_fold, _fill..color = tint.withValues(alpha: alpha * .44));
    c.restore();
  }
}
