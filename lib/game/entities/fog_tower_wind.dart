import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/fog_tower.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

class FogTowerWind extends PositionComponent {
  FogTowerWind(double floor)
    : super(
        position: Vector2(FogTower.shaft.$1 * GameConstants.tileSize, floor),
        priority: 6,
      );
  static const _tile = GameConstants.tileSize;
  static final _width = (FogTower.shaft.$2 - FogTower.shaft.$1) * _tile;
  static const _low = -_tile * 3.3;
  static const _high = -_tile * (FogTower.towerRise + 2.6);
  double _drift = 0;
  static final _veil = Paint()
    ..shader = Gradient.linear(
      const Offset(0, 0),
      Offset(_width, 0),
      const [Color(0x0024c3da), Color(0x5dbdd7ff), Color(0x0024c3da)],
      const [0, .5, 1],
    );
  static final _line = Paint()
    ..color = const Color(0xb0f2e4f5)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.4;

  static final _edge = Paint()..color = const Color(0xce384061);
  static final _cap = Paint()..color = const Color(0xffa3b3cb);
  static final _joy = Paint()..color = const Color(0xfff5c4dc);
  static final _alert = Paint()..color = const Color(0xffffbb91);
  static final _stone = Paint()..color = const Color(0xb27c83a5);

  bool lift(Vector2 feet, Vector2 velocity) {
    final x = feet.x - position.x;
    final y = feet.y - position.y;
    if (x < 0 || x >= _width || y > _low || y < _high - 30) return false;
    final desired = ((y - _high) * 7).clamp(0.0, 388.0);
    velocity.y = math.min(velocity.y, -desired - 3);
    if (y <= _high) velocity.y = math.max(velocity.y, -9);
    return true;
  }

  @override
  void update(double dt) {
    _drift = (_drift + dt * 82) % 69;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTRB(0, _high, _width, _low), _veil);
    for (final x in [-9.0, _width + 9]) {
      canvas.drawRect(
        Rect.fromLTRB(x - 6, _high + 26, x + 6, _low + 27),
        _stone,
      );
      for (var y = _high + 46; y < _low + 15; y += 38) {
        canvas.drawLine(Offset(x - 7, y), Offset(x + 7, y), _line);
      }
      canvas.drawRect(Rect.fromLTWH(x - 11, _high + 14, 22, 14), _cap);
    }
    final arch = Path()
      ..moveTo(-7, _high + 37)
      ..cubicTo(
        _width * .18,
        _high - 24,
        _width * .82,
        _high - 24,
        _width + 7,
        _high + 37,
      );
    canvas.drawPath(arch, _line);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, _high, _width, _low));
    for (var col = 1; col < 7; col += 2) {
      final x = col * _tile + math.sin(col * 1.8 + _drift / 32) * 8;
      for (var y = _low - _drift - col * 14; y >= _high - 16; y -= 69) {
        canvas.drawLine(Offset(x, y + 15), Offset(x, y), _line);
        canvas.drawLine(Offset(x - 4, y + 5), Offset(x, y), _line);
        canvas.drawLine(Offset(x + 4, y + 5), Offset(x, y), _line);
      }
    }
    canvas.restore();
  }

  static void drawGuardian(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    double steps,
    bool warning,
  ) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44));
    final sway = math.sin(steps / 9);
    canvas.translate(0, sway * 1.7);
    final dome = Path()
      ..moveTo(-21, -6)
      ..lineTo(-19, -27)
      ..quadraticBezierTo(-16, -33, 0, -38)
      ..quadraticBezierTo(16, -33, 19, -27)
      ..lineTo(21, -6)
      ..close();
    canvas.drawPath(dome, _edge);
    canvas.save();
    canvas.scale(.86, .90);
    canvas.drawPath(
      dome,
      warning
          ? _alert
          : kind.index.isEven
          ? _cap
          : _joy,
    );
    canvas.restore();
    if (kind == EnemyKind.roller) {
      canvas.drawCircle(const Offset(0, -23), 15, _stone);
      canvas.drawArc(
        const Rect.fromLTWH(-12, -35, 24, 24),
        sway,
        2.2,
        false,
        _line,
      );
    } else if (kind == EnemyKind.hopper) {
      canvas.drawOval(const Rect.fromLTWH(-10, -43, 6, 15), _joy);
      canvas.drawOval(const Rect.fromLTWH(4, -43, 6, 15), _cap);
    } else if (kind == EnemyKind.trapper) {
      canvas.drawCircle(const Offset(-19, -13), 4.8, _joy);
      canvas.drawCircle(const Offset(19, -11), 4.9, _cap);
    }
    for (final x in [-7.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -20),
          width: 4.5,
          height: warning ? 3 : 6.7,
        ),
        _edge,
      );
    }
    canvas.drawArc(
      const Rect.fromLTWH(-5, -20, 10, 11),
      .15,
      2.84,
      false,
      _line,
    );
    canvas.restore();
  }
}
