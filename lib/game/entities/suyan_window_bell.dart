import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// 可读的往复纸钟。准备走上窗廊时，铃的位置、影子和软碰撞都是同一条摆线。
class SuyanWindowBell extends PositionComponent {
  SuyanWindowBell({
    required super.position,
    required this.length,
    required this.period,
    required this.phase,
  }) : super(priority: 19);

  final double length;
  final double period;
  final double phase;
  static const _amplitude = 1.02;
  static const radius = 21.0;
  double _time = 0;
  bool clipped = false;

  Offset bobAfter([double dt = 0]) {
    final angle =
        _amplitude * math.sin(phase + (_time + dt) * math.pi * 2 / period);
    return Offset(x + math.sin(angle) * length, y + math.cos(angle) * length);
  }

  bool near(Rect runner) {
    if (runner.left > x + length + radius ||
        runner.right < x - length - radius) {
      return false;
    }
    final bob = bobAfter();
    final dx = bob.dx - bob.dx.clamp(runner.left, runner.right);
    final dy = bob.dy - bob.dy.clamp(runner.top, runner.bottom);
    return dx * dx + dy * dy <= radius * radius;
  }

  @override
  void update(double dt) {
    _time = (_time + dt.clamp(0.0, 1 / 30)) % period;
  }

  static final _pink = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -17),
      const Offset(0, 21),
      const [Color(0xFFFFE8D7), Color(0xFFE9A3A8), Color(0xFFC87490)],
      const [0, .53, 1],
    );
  static final _silk = Paint()
    ..color = const Color(0xD4F5CFB8)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3.1;
  static final _accent = Paint()..color = const Color(0xEAFFF0D9);
  static final _dark = Paint()
    ..color = const Color(0xC4A35270)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  @override
  void render(Canvas canvas) {
    final b = bobAfter() - position.toOffset();
    canvas.drawLine(Offset.zero, b, _silk);
    canvas.drawCircle(Offset.zero, 7.8, _accent);
    canvas.drawCircle(Offset.zero, 7.8, _dark);
    canvas.save();
    canvas.translate(b.dx, b.dy);
    final bell = Path()
      ..moveTo(-15, -15)
      ..cubicTo(-13, -27, 13, -27, 15, -15)
      ..quadraticBezierTo(15, 3, 22, 13)
      ..quadraticBezierTo(0, 24, -22, 13)
      ..quadraticBezierTo(-15, 4, -15, -15)
      ..close();
    canvas.drawPath(bell, _pink);
    canvas.drawPath(bell, _dark);
    canvas.drawPath(
      Path()
        ..moveTo(-18, 6)
        ..quadraticBezierTo(0, 16, 18, 6),
      _silk,
    );
    canvas.drawOval(const Rect.fromLTWH(-5, 17, 10, 6), _accent);
    canvas.restore();
  }
}
