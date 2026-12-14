import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 浮动积分糖（问号砖积分反馈）
class ScoreCandyBurst extends PositionComponent {
  ScoreCandyBurst({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(28),
        anchor: Anchor.center,
        priority: 80,
      );

  double _life = 0.7;

  @override
  void update(double dt) {
    _life -= dt;
    position.y -= 40 * dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final a = (_life / 0.7).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      10,
      Paint()..color = MacaronColors.lemon.withValues(alpha: a),
    );
  }
}
