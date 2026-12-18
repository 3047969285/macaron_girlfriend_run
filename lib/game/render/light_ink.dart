import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 三位跑者的光迹沿用纸信、樱花和糖星的轮廓。深色边缘让白天也看得清。
class LightInk {
  LightInk(this.role) {
    _halo.shader = Gradient.radial(
      Offset.zero,
      1,
      [ivory, bright, color.withAlpha(120), color.withAlpha(0)],
      const [0, .16, .46, 1],
    );
  }

  final PlayerRole role;
  static const amber = Color(0xffefc187);
  static const ivory = Color(0xfffffce4);
  late final color = switch (role) {
    PlayerRole.boyfriend => const Color(0xff82afbe),
    PlayerRole.girlfriend => const Color(0xffd48392),
    PlayerRole.lumei => const Color(0xffd58282),
  };
  late final bright = switch (role) {
    PlayerRole.boyfriend => const Color(0xffd5ecec),
    PlayerRole.girlfriend => const Color(0xffffd8d9),
    PlayerRole.lumei => const Color(0xffffdfa9),
  };
  late final second = switch (role) {
    PlayerRole.boyfriend => const Color(0xff7993ab),
    PlayerRole.girlfriend => const Color(0xffac758a),
    PlayerRole.lumei => const Color(0xffe7a38e),
  };
  final _fill = Paint();
  final _halo = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.09, -.1, .79, 0)
    ..quadraticBezierTo(.09, .1, 0, 1)
    ..quadraticBezierTo(-.09, .1, -.79, 0)
    ..quadraticBezierTo(-.09, -.1, 0, -1);
  static final _star = _candy();
  static final _bloom = _blossom();
  static final _crane = Path()
    ..moveTo(-1.24, -.03)
    ..lineTo(-.52, -.16)
    ..lineTo(-.86, -.97)
    ..lineTo(.13, -.3)
    ..lineTo(.86, -.73)
    ..lineTo(1.18, -.45)
    ..lineTo(.82, -.5)
    ..lineTo(.27, .26)
    ..lineTo(-.78, .82)
    ..lineTo(-.42, .22)
    ..close();
  static final _wing = Path()
    ..moveTo(-.8, -.84)
    ..lineTo(.18, -.14)
    ..lineTo(-.35, .14)
    ..close()
    ..moveTo(-.68, .71)
    ..lineTo(-.16, .06)
    ..lineTo(.22, .16)
    ..close();

  static Path _candy() {
    final path = Path()..moveTo(0, -.82);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * .4;
      Offset point(double t, double r) =>
          Offset(r * math.sin(a + t), -r * math.cos(a + t));
      final peak = point(0, 1.26);
      final edge = point(.46, .56);
      final corner = point(.63, .52);
      final next = point(.8, .56);
      final end = point(math.pi * .4, .82);
      path.quadraticBezierTo(peak.dx, peak.dy, edge.dx, edge.dy);
      path.quadraticBezierTo(corner.dx, corner.dy, next.dx, next.dy);
      path.lineTo(end.dx, end.dy);
    }
    return path..close();
  }

  static Path _blossom() {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * .4;
      Offset point(double x, double y) => Offset(
        x * math.cos(a) - y * math.sin(a),
        y * math.cos(a) + x * math.sin(a),
      );
      for (final side in [-1.0, 1.0]) {
        final root = point(0, -.06);
        final outside = point(side * .76, -.73);
        final tip = point(side * .24, -1.28);
        final split = point(0, -.89);
        path.moveTo(root.dx, root.dy);
        path.cubicTo(
          outside.dx,
          outside.dy,
          tip.dx,
          tip.dy,
          split.dx,
          split.dy,
        );
      }
    }
    return path;
  }

  void dispose() => _halo.shader?.dispose();

  void glow(Canvas c, Offset at, double radius, double alpha) {
    if (radius < .2 || alpha < .01) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(radius);
    c.drawCircle(Offset.zero, 1, _halo..color = ivory.withValues(alpha: alpha));
    c.restore();
  }

  void spark(Canvas c, Offset at, double size, double alpha, double turn) {
    if (size < .3 || alpha < .02) return;
    glow(c, at, size * 1.9, alpha * .8);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
    c.scale(size);
    c.drawPath(_spark, _fill..color = ivory.withValues(alpha: alpha));
    c.restore();
  }

  void seal(Canvas c, Offset at, double size, double turn, double alpha) {
    if (size < .4 || alpha < .02) return;
    final path = switch (role) {
      PlayerRole.boyfriend => _crane,
      PlayerRole.girlfriend => _bloom,
      PlayerRole.lumei => _star,
    };
    glow(c, at, size * 2, alpha * .58);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(turn);
    c.scale(size);
    c.drawPath(
      path,
      _line
        ..strokeWidth = .22
        ..color = color.withValues(alpha: alpha),
    );
    c.drawPath(path, _fill..color = bright.withValues(alpha: alpha));
    if (role == PlayerRole.boyfriend) {
      c.drawPath(_wing, _fill..color = ivory.withValues(alpha: alpha));
    } else {
      c.scale(.54);
      c.drawPath(path, _fill..color = ivory.withValues(alpha: alpha));
      c.drawCircle(
        Offset.zero,
        .32,
        _fill..color = amber.withValues(alpha: alpha),
      );
    }
    c.restore();
  }

  /// 染色外缘、亮芯和柔光共用同一条曲线，避免为每颗星生成模糊图层。
  void thread(Canvas c, Path path, Color dye, double width, double alpha) {
    if (alpha < .01) return;
    c.drawPath(
      path,
      _line
        ..strokeWidth = width * 5
        ..color = dye.withValues(alpha: alpha * .18),
    );
    c.drawPath(
      path,
      _line
        ..strokeWidth = width * 2
        ..color = dye.withValues(alpha: alpha * .85),
    );
    c.drawPath(
      path,
      _line
        ..strokeWidth = width * .65
        ..color = ivory.withValues(alpha: alpha),
    );
  }
}
