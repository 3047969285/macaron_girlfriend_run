import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_maze_stairs.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 被守卫压着的阶梯没有虚拟碰撞；松开后展开并固定，没有定时或载人移动。
class LostMazeGate extends PositionComponent {
  LostMazeGate(this.guard, double floor)
    : super(
        position: Vector2(LostMazeStairs.shoe.right * _tile, floor),
        priority: 7,
      ) {
    for (final (left: from, right: to, rise: height) in LostMazeStairs.folds) {
      final step = StagePlatform(
        position: Vector2(from * _tile, floor - height * _tile),
        tiles: to - from,
        kind: StagePlatformKind.oneWay,
        paintSurface: (_, _) {},
      )..solid = false;
      steps.add(step);
    }
  }

  static const _tile = GameConstants.tileSize;
  final SoftEnemy guard;
  final steps = <StagePlatform>[];
  double _progress = 0;
  bool get unfolded => _progress >= 1;

  bool release(double dt) {
    if (!guard.dead || unfolded) return false;
    _progress = math.min(1, _progress + dt * 2.75);
    if (!unfolded) return false;
    for (final step in steps) {
      step.solid = true;
    }
    return true;
  }

  static final _stone = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 27),
      const [Color(0xFFEAE6F6), Color(0xFFBBB0DD), Color(0xFF64668F)],
      const [0, .56, 1],
    );
  static final _joint = Paint()..color = const Color(0xFF746C98);
  static final _brass = Paint()
    ..color = const Color(0xE9E4B5C0)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;
  static final _frame = Paint()
    ..color = const Color(0xAC706894)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 6;

  @override
  void renderTree(Canvas canvas) {
    final view = CameraComponent.currentCamera?.visibleWorldRect;
    if (view != null &&
        (steps.last.rect.right < view.left - 24 || x > view.right + 24)) {
      return;
    }
    super.renderTree(canvas);
  }

  @override
  void render(Canvas canvas) {
    final gain = _progress * (2 - _progress);
    final hinge = Offset(-11, -2 * _tile);
    canvas.drawLine(const Offset(-12, 0), hinge, _frame);
    canvas.drawCircle(hinge, 9, _joint);
    canvas.drawCircle(hinge, 5.8, _brass);
    var previous = hinge;
    for (final step in steps) {
      final shift = step.x - x;
      final open = step.y - y;
      final top = -2 * _tile + (open + 2 * _tile) * gain;
      final pin = Offset(shift + 15, top + 17);
      canvas.drawLine(previous, pin, _frame);
      previous = Offset(pin.dx + step.size.x - 27, pin.dy);
      canvas.drawLine(pin, previous, _frame);
      canvas.save();
      canvas.translate(shift, top);
      final board = RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 0, step.size.x - 2, 26),
        const Radius.circular(10),
      );
      canvas.drawRRect(board, _stone);
      canvas.drawRRect(board, _brass);
      for (var dx = 17.0; dx < step.size.x - 10; dx += _tile) {
        canvas.drawCircle(Offset(dx, 13), 3.2, _joint);
      }
      canvas.restore();
    }
  }
}
