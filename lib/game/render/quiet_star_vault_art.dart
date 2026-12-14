import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_star_vault.dart';

/// 一次腾空，先升后降。只有主角经过两个有色半心的开口才会记分。
class QuietStarVaultChime extends PositionComponent {
  QuietStarVaultChime(double floor)
    : super(
        position: Vector2(QuietStarVault.lip.left * _tile, floor),
        priority: 9,
      );

  static const _tile = GameConstants.tileSize;
  bool firstCaught = false;
  bool complete = false;
  bool _falling = false;
  double _join = 0;

  static Offset _from(({double col, double lift}) data) =>
      Offset((data.col - QuietStarVault.lip.left) * _tile, -data.lift);

  static final _first = _from(QuietStarVault.first);
  static final _second = _from(QuietStarVault.second);

  bool pass(
    Rect body, {
    required double verticalSpeed,
    required bool grounded,
  }) {
    if (complete) return false;
    if (grounded) {
      cancel();
      return false;
    }
    if (firstCaught && verticalSpeed > 35) _falling = true;
    if (firstCaught && _falling && verticalSpeed < -35) {
      cancel();
      return false;
    }
    final center = body.center - Offset(x, y);
    final delta = center - (firstCaught ? _second : _first);
    final inside = delta.dx.abs() <= 42 && delta.dy.abs() <= 40;
    if (!inside) return false;
    if (!firstCaught && verticalSpeed < -35) {
      firstCaught = true;
    } else if (firstCaught && verticalSpeed > 35) {
      complete = true;
      return true;
    }
    return false;
  }

  void cancel() {
    if (!complete) firstCaught = false;
    _falling = false;
  }

  @override
  void update(double dt) {
    if (complete) _join = math.min(1, _join + dt * 2.9);
  }

  @override
  void render(Canvas canvas) {
    final reach = CameraComponent.currentCamera?.visibleWorldRect;
    if (reach != null &&
        (x + _second.dx + 80 < reach.left ||
            x + _first.dx - 80 > reach.right)) {
      return;
    }
    final hinge = Offset.lerp(_first, _second, .5)! - const Offset(0, 28);
    final a = Offset.lerp(_first, hinge, _join)!;
    final b = Offset.lerp(_second, hinge, _join)!;
    if (_join < 1) {
      final arc = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(hinge.dx, hinge.dy - 59, b.dx, b.dy);
      canvas.drawPath(arc, QuietStarVaultArt.trace);
    }
    QuietStarVaultArt.half(
      canvas,
      a,
      left: true,
      active: firstCaught,
      reunited: _join,
    );
    QuietStarVaultArt.half(
      canvas,
      b,
      left: false,
      active: complete,
      reunited: _join,
    );
  }
}

abstract final class QuietStarVaultArt {
  static const _tile = GameConstants.tileSize;
  static final trace = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xADDABFF1);
  static final _rose = Paint()..color = const Color(0xFFD68FB9);
  static final _plum = Paint()..color = const Color(0xFF74629C);
  static final _ice = Paint()..color = const Color(0xFFC2C3F3);
  static final _light = Paint()..color = const Color(0xFFFFE6CE);
  static final _glow = Paint()..color = const Color(0x38FFD3EC);

  static void half(
    Canvas canvas,
    Offset at, {
    required bool left,
    required bool active,
    double reunited = 0,
    double scale = 1,
  }) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale * (left ? 1 : -1), scale);
    final origin = Offset(-12 * (1 - reunited), 0);
    canvas.translate(origin.dx, origin.dy);
    final shell = Path()
      ..moveTo(0, -15)
      ..cubicTo(-16, -45, -48, -38, -47, -11)
      ..cubicTo(-46, 9, -27, 27, 0, 43)
      ..lineTo(0, -15)
      ..close();
    if (active) canvas.drawCircle(const Offset(-11, 2), 52, _glow);
    canvas.drawPath(shell, left ? _rose : _ice);
    final inlay = Path()
      ..moveTo(-5, -7)
      ..cubicTo(-17, -29, -37, -29, -38, -12)
      ..cubicTo(-40, 2, -21, 19, -6, 30);
    canvas.drawPath(inlay, trace);
    canvas.drawCircle(const Offset(-26, -13), 4, active ? _light : _plum);
    canvas.restore();
  }

  static void approach(Canvas canvas, double floor) {
    final a = Offset(6.1 * _tile, floor - 104);
    final b = Offset(13.4 * _tile, floor - 193);
    final curved = Path()
      ..moveTo(a.dx, floor)
      ..quadraticBezierTo(a.dx + 52, b.dy - 12, b.dx, b.dy - 9)
      ..quadraticBezierTo(b.dx + 92, b.dy - 21, b.dx + 192, floor - 22);
    canvas.drawPath(curved, trace);
    half(canvas, a, left: true, active: true, scale: 1.44);
    half(canvas, b, left: false, active: false, scale: 1.37);
    for (final (x, y, r) in [
      (a.dx - 50, a.dy - 11, 3.0),
      (a.dx + 51, a.dy - 46, 5.0),
      (b.dx - 66, b.dy - 18, 3.5),
      (b.dx + 79, b.dy + 12, 4.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r * 2, _glow);
      canvas.drawCircle(Offset(x, y), r, _light);
    }
  }

  static void sprite(Canvas canvas, double phase) {
    final wobble = math.sin(phase * .12) * 2;
    canvas.save();
    canvas.translate(0, wobble - 17);
    canvas.drawOval(const Rect.fromLTWH(-19, -14, 38, 29), _plum);
    canvas.drawOval(const Rect.fromLTWH(-15, -11, 30, 23), _ice);
    final a = Offset(-9, -4);
    final b = Offset(8, -4);
    canvas.drawCircle(a, 3.2, _plum);
    canvas.drawCircle(b, 3.2, _plum);
    canvas.drawCircle(const Offset(-15, 1), 4.4, _rose);
    canvas.drawCircle(const Offset(14, 1), 4.4, _rose);
    canvas.drawCircle(const Offset(0, 6), 3, _light);
    canvas.restore();
  }
}
