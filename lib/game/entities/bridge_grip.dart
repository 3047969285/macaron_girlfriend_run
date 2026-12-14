import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_light_bridge.dart';

/// A short hand-over-hand section under a stationary bridge. Releasing jump or
/// reaching either end restores the ordinary fall without an impulse.
class BridgeGrip extends PositionComponent {
  BridgeGrip(double floor)
    : railY = floor - SuyanLightBridge.rail.rise * _tile,
      super(priority: 18);

  static const _tile = GameConstants.tileSize;
  static const handHeight = 102.0;
  static final _left = SuyanLightBridge.rail.left * _tile;
  static final _right = SuyanLightBridge.rail.right * _tile;
  static final _glow = Paint()..color = const Color(0x47FFE6AD);
  static final _line = Paint()
    ..color = const Color(0xFFB88A87)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  static final _rim = Paint()
    ..color = const Color(0xFFFAE1AF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;

  final double railY;
  bool holding = false;
  bool _canCatch = true;

  double get feetY => railY + handHeight;

  bool follow(
    double x,
    double feet, {
    required bool held,
    required bool eligible,
  }) {
    if (!held) _canCatch = true;
    if (!held || !eligible || x < _left || x >= _right) {
      if (holding && held) _canCatch = false;
      return holding = false;
    }
    if (holding) return true;
    if (!_canCatch || (feet - feetY).abs() > 22) return false;
    return holding = true;
  }

  void align(double x) {
    position.setValues(x, railY);
  }

  @override
  void render(Canvas canvas) {
    if (!holding) return;
    canvas.drawOval(const Rect.fromLTWH(-21, 1, 42, 34), _glow);
    canvas.drawCircle(const Offset(0, 5), 8, _rim);
    canvas.drawArc(
      const Rect.fromLTWH(-17, 16, 34, 24),
      0,
      math.pi,
      false,
      _line,
    );
    canvas.drawLine(const Offset(-16, 28), const Offset(-5, 12), _line);
    canvas.drawLine(const Offset(16, 28), const Offset(5, 12), _line);
  }
}
