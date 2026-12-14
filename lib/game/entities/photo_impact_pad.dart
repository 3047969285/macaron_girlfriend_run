import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 压簧需要穿过同一真踏面且有实质落速；走路、站着、贴侧不会触发。
class PhotoImpactPad extends PositionComponent {
  PhotoImpactPad({required int col, required double atY})
    : super(
        position: Vector2((col + .5) * GameConstants.tileSize, atY),
        priority: 14,
      );

  static const threshold = 390.0;
  static const _band = 36.0;
  double _compression = 0;
  bool _armed = true;
  int impacts = 0;

  double press({
    required double x,
    required double before,
    required double feet,
    required double speed,
    required bool contact,
  }) {
    if ((position.x - x).abs() > _band) {
      _armed = true;
      return 0;
    }
    if (!_armed ||
        !contact ||
        (feet - y).abs() > 2 ||
        before > y + 1 ||
        speed < threshold) {
      return 0;
    }
    _armed = false;
    impacts++;
    _compression = 1;
    return 915 + math.min(1020.0, speed) * .45;
  }

  @override
  void update(double dt) {
    _compression = (_compression - dt * 5.2).clamp(0.0, 1.0);
  }

  static final _pink = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -3),
      const Offset(0, 17),
      const [Color(0xFFFBE1DF), Color(0xFFEDACC1), Color(0xFFBE81A4)],
      const [0, .48, 1],
    );
  static final _dark = Paint()
    ..color = const Color(0xDF986985)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke;
  static final _cream = Paint()..color = const Color(0xFFF9E9D4);
  static final _glow = Paint()..color = const Color(0x9DFCE9C6);

  @override
  void render(Canvas canvas) {
    final squish = _compression * 6;
    canvas.drawOval(const Rect.fromLTWH(-37, -3, 74, 9), _glow);
    for (final x in [-17.0, 17.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 8, 6 + squish)
          ..lineTo(x + 6, 11 + squish)
          ..lineTo(x - 6, 16 + squish * .6)
          ..lineTo(x + 7, 21),
        _dark,
      );
    }
    final top = RRect.fromRectAndRadius(
      Rect.fromLTWH(-33, squish, 66, 11),
      const Radius.circular(6),
    );
    canvas.drawRRect(top, _pink);
    canvas.drawRRect(top, _dark);
    for (final x in [-21.0, 0.0, 21.0]) {
      canvas.drawCircle(Offset(x, 5.5 + squish), 2.4, _cream);
    }
  }
}
