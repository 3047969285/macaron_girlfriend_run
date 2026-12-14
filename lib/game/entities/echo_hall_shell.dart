import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/echo_hall.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

enum EchoShellAction { none, kicked, stompedReturn, hit }

/// 只用于失落大厅。壳先向前走，实碰右柱后折返，抵达左柱收回。
class EchoHallShell extends PositionComponent {
  EchoHallShell(this.floor)
    : super(
        position: Vector2((EchoHall.shell + .5) * _tile, floor),
        priority: 24,
      );

  static const _tile = GameConstants.tileSize;
  static const _radius = 20.0;
  static const _left = EchoHall.leftWall * _tile + _radius;
  static const _right = EchoHall.rightWall * _tile - _radius;
  static const _launchSpeed = 671.0;
  static const _returnSpeed = 542.0;

  final double floor;
  double _speed = 0;
  double _rotation = 0;
  bool _spent = false;
  bool get moving => _speed != 0;
  bool get returning => _speed < 0;
  bool get spent => _spent;

  Rect get hitbox =>
      Rect.fromLTRB(x - _radius, floor - 2 * _radius, x + _radius, floor);

  bool roll(double dt) {
    if (!moving) return false;
    _rotation += _speed * dt / _radius;
    x += _speed * dt;
    if (x >= _right && !returning) {
      x = _right - (x - _right);
      _speed = -_returnSpeed;
      return true;
    }
    if (x <= _left && returning) {
      x = _left;
      _speed = 0;
      _spent = true;
    }
    return false;
  }

  EchoShellAction touch(Rect runner, double previousFeet) {
    if (_spent || !runner.overlaps(hitbox)) return EchoShellAction.none;
    final fromAbove =
        runner.bottom > previousFeet && previousFeet <= hitbox.top + 8;
    if (!moving) {
      if (!fromAbove) return EchoShellAction.none;
      _speed = _launchSpeed;
      return EchoShellAction.kicked;
    }
    if (!returning) return EchoShellAction.none;
    if (!fromAbove) return EchoShellAction.hit;
    _speed = 0;
    _spent = true;
    return EchoShellAction.stompedReturn;
  }

  void reset() {
    _rotation = _speed = 0;
    _spent = false;
    x = (EchoHall.shell + .5) * _tile;
  }

  static final _edge = Paint()..color = const Color(0xFF525075);
  static final _ribbon = Paint()
    ..color = const Color(0xFFE3C7EE)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3;
  static final _pink = Paint()..color = const Color(0xFFFFE5E1);
  static final _gel = Paint()
    ..shader = Gradient.linear(
      const Offset(-14, -18),
      const Offset(14, 17),
      const [Color(0xFFFBF5FF), Color(0xFFD1B5ED), Color(0xFF957CB6)],
      const [0, .47, 1],
    );

  @override
  void render(Canvas canvas) {
    if (_spent) return;
    if (moving) {
      final trail = -_speed.sign;
      for (var i = 0; i < 3; i++) {
        final spread = i * 7.0;
        final dx = trail * (26 + spread);
        canvas.drawPath(
          Path()
            ..moveTo(dx, -29 + i * 3)
            ..quadraticBezierTo(dx + trail * 12, -20, dx, -11 - i * 3),
          _ribbon,
        );
      }
    }
    canvas.save();
    canvas.translate(0, -_radius);
    canvas.rotate(_rotation);
    canvas.drawCircle(Offset.zero, _radius, _edge);
    canvas.drawCircle(Offset.zero, _radius - 3, _gel);
    canvas.drawPath(
      Path()
        ..moveTo(-14, 3)
        ..cubicTo(-10, -12, 6, -14, 12, -3)
        ..cubicTo(17, 8, 1, 13, -4, 5)
        ..quadraticBezierTo(-7, -2, 4, -2),
      _ribbon,
    );
    canvas.drawCircle(const Offset(4, -2), 3.4, _pink);
    canvas.restore();
  }
}
