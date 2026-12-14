import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/game/render/briar_art.dart';

/// 藤架只有遮到身体的部分造成伤害，只有亮结能剪开。
/// 被命中的同一帧就清除碰撞；卷拢动画不会让判定留在背后。
class BriarLatch extends PositionComponent {
  BriarLatch(Vector2 anchor) : super(position: anchor, priority: 11);

  bool clipped = false;
  double _curl = 0;
  double _sway = 0;

  Rect get knot => Rect.fromCenter(
    center: Offset(position.x, position.y - 44),
    width: 24,
    height: 36,
  );
  Rect get hazard => Rect.fromLTWH(position.x - 16, position.y - 90, 32, 81);

  @override
  void update(double dt) {
    _sway = (_sway + dt * 1.8) % (math.pi * 2);
    if (clipped) _curl = math.min(1, _curl + dt * 3.7);
  }

  @override
  void render(Canvas canvas) {
    BriarArt.drawLatch(
      canvas,
      curl: _curl,
      sway: math.sin(_sway),
      clipped: clipped,
    );
  }
}
