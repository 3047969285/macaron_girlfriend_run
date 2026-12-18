import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

/// 花开有信接替原地的悬空踏点。花心上沿固定在原接触高度，侧面与下方可穿过。
class PetalStep extends PositionComponent {
  PetalStep(this.hitbox)
    : super(position: Vector2(hitbox.center.dx, hitbox.top), priority: 41);

  final Rect hitbox;
  double _clock = 0;
  static final _petal = Path()
    ..moveTo(0, 12)
    ..cubicTo(-13, 11, -13, -5, 0, -11)
    ..cubicTo(13, -5, 13, 11, 0, 12);
  static final _rose = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -11),
      const Offset(0, 12),
      const [Color(0xfffff6d9), Color(0xffff89ad), Color(0xffd64875)],
      const [0, .52, 1],
    );
  static final _rim = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..color = const Color(0xffffebcc);
  static final _glow = Paint()
    ..shader = Gradient.radial(Offset.zero, 36, const [
      Color(0xbaffdda4),
      Color(0x00ff79a3),
    ]);
  static final _core = Paint()..color = const Color(0xffffe291);
  static final _chevron = Path()
    ..moveTo(-9, 0)
    ..lineTo(0, -7)
    ..lineTo(9, 0);
  static final _outline = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 6
    ..color = const Color(0xbb853451);

  @override
  void update(double dt) => _clock += dt * 4;

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(0, 11);
    canvas.drawCircle(Offset.zero, 36, _glow);
    for (final side in [-1, 1]) {
      for (final angle in [.74, 1.3, 1.94]) {
        canvas.save();
        canvas.rotate(angle * side);
        canvas.translate(0, -11);
        canvas.drawPath(_petal, _rose);
        canvas.drawPath(_petal, _rim);
        canvas.restore();
      }
    }
    canvas.drawOval(const Rect.fromLTRB(-10, -9, 10, 2), _core);
    canvas.drawOval(const Rect.fromLTRB(-10, -9, 10, 2), _rim);
    canvas.translate(0, -23 + 2 * math.sin(_clock));
    canvas.drawPath(_chevron, _outline);
    canvas.drawPath(_chevron, _rim);
    canvas.restore();
  }
}
