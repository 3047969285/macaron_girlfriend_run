import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_wayfinder.dart';

/// 地图上的纸灯只画出真实桥石的方向。各实台在亮或暗时都保持原碰撞。
class LostWayfinderLamp extends PositionComponent {
  LostWayfinderLamp(double floor)
    : super(
        position: Vector2((LostWayfinder.booth.lamp + .5) * _tile, floor),
        priority: 7,
      );

  static const _tile = GameConstants.tileSize;
  final _footfalls = List<bool>.filled(LostWayfinder.steps.length, false);

  bool lit = false;
  bool complete = false;

  bool observe(double feetX, double feetY, {required bool grounded}) {
    if (complete || !grounded) return false;
    final floor = y + LostWayfinder.booth.rise * _tile;
    final col = feetX / _tile;
    if (!lit && (feetY - y).abs() <= 5 && (feetX - x).abs() <= 46) {
      lit = true;
      return false;
    }
    if (!lit) return false;
    for (final (i, (left, width, rise)) in LostWayfinder.steps.indexed) {
      if (col > left + .18 &&
          col < left + width - .18 &&
          (feetY - floor + rise * _tile).abs() <= 5) {
        _footfalls[i] = true;
        if (_footfalls.every((visited) => visited)) {
          complete = true;
          return true;
        }
        break;
      }
    }
    return false;
  }

  bool visited(int i) => _footfalls[i];

  void reset() {
    if (complete) return;
    lit = false;
    _footfalls.fillRange(0, _footfalls.length, false);
  }

  @override
  void render(Canvas canvas) {
    LostWayfinderArt.drawLantern(canvas, Offset.zero, lit: lit);
    if (!lit) return;
    final floor = LostWayfinder.booth.rise * _tile;
    var last = const Offset(5, -55);
    for (final (left, width, rise) in LostWayfinder.steps) {
      final at = Offset(
        (left + width / 2) * _tile - x,
        floor - rise * _tile - 4,
      );
      final arc = Path()
        ..moveTo(last.dx, last.dy)
        ..quadraticBezierTo(
          (last.dx + at.dx) / 2,
          math.min(last.dy, at.dy) - 82,
          at.dx,
          at.dy,
        );
      canvas.drawPath(arc, LostWayfinderArt._guide);
      final direction = (at - last).direction;
      canvas.save();
      canvas.translate(at.dx, at.dy - 7);
      canvas.rotate(direction.clamp(-.62, .62));
      final arrow = Path()
        ..moveTo(-7, -5)
        ..lineTo(1, 0)
        ..lineTo(-7, 5);
      canvas.drawPath(arrow, LostWayfinderArt._arrow);
      canvas.restore();
      last = at;
    }
  }
}

abstract final class LostWayfinderArt {
  static const _tile = GameConstants.tileSize;
  static final _paper = Paint()..color = const Color(0xFFFFE3B3);
  static final _mauve = Paint()..color = const Color(0xFFAC80AB);
  static final _ink = Paint()..color = const Color(0xFF49375D);
  static final _blue = Paint()..color = const Color(0xFF827DAC);
  static final _pink = Paint()..color = const Color(0xFFDD9EC2);
  static final _glow = Paint()..color = const Color(0x58FFDCA2);
  static final _guide = Paint()
    ..color = const Color(0x92FADF9F)
    ..strokeWidth = 2.5
    ..style = PaintingStyle.stroke;
  static final _arrow = Paint()
    ..color = const Color(0xFFF6D7A1)
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static void drawLantern(
    Canvas canvas,
    Offset at, {
    required bool lit,
    double scale = 1,
  }) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final ears = Path()
      ..moveTo(-25, -56)
      ..lineTo(0, -111)
      ..lineTo(27, -56)
      ..close();
    canvas.drawPath(ears, _ink);
    canvas.drawLine(const Offset(0, -105), const Offset(0, -75), _guide);
    if (lit) canvas.drawOval(const Rect.fromLTWH(-60, -96, 120, 112), _glow);
    final folds = Path()
      ..moveTo(-7, -78)
      ..lineTo(-35, -49)
      ..lineTo(-26, -23)
      ..lineTo(0, -10)
      ..lineTo(27, -24)
      ..lineTo(36, -49)
      ..lineTo(7, -78)
      ..close();
    canvas.drawPath(folds, lit ? _paper : _blue);
    for (final x in [-18.0, 0.0, 18.0]) {
      canvas.drawLine(Offset(x / 2, -76), Offset(x, -27), _guide);
    }
    final tail = Path()
      ..moveTo(-25, -23)
      ..lineTo(0, -9)
      ..lineTo(27, -24);
    canvas.drawPath(tail, _arrow);
    canvas.drawOval(const Rect.fromLTWH(-19, -7, 38, 6), _pink);
    canvas.restore();
  }

  static void drawApproach(Canvas canvas, double floor) {
    final a = 5 * _tile;
    final b = 20 * _tile;
    final under = Path()
      ..moveTo(a - 110, floor + 24)
      ..quadraticBezierTo(a + 152, floor - 42, b, floor - 19)
      ..lineTo(b + 138, floor)
      ..quadraticBezierTo(b - 84, floor + 41, a - 110, floor + 44)
      ..close();
    canvas.drawPath(under, Paint()..color = const Color(0x807874AC));
    for (final (i, (x, rise, scale)) in [
      (a, _tile, 1.62),
      (a + 172, 1.8 * _tile, 1.02),
      (b - 36, .7 * _tile, .95),
    ].indexed) {
      final at = Offset(x, floor - rise);
      canvas.drawLine(Offset(x, floor + 21), at, _arrow);
      drawLantern(canvas, at, lit: i != 1, scale: scale);
    }
  }

  static void drawStep(
    Canvas canvas,
    Size size, {
    required bool lit,
    required bool done,
  }) {
    final deck = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(7),
    );
    canvas.drawRRect(deck, _ink);
    canvas.drawRRect(
      deck.deflate(2),
      done
          ? _paper
          : lit
          ? _pink
          : _mauve,
    );
    for (var x = 20.0; x < size.width - 12; x += 35) {
      canvas.drawLine(Offset(x, 9), Offset(x + 11, 9), lit ? _arrow : _guide);
    }
  }

  static void drawVisitor(Canvas canvas, double wobble) {
    final shift = math.sin(wobble * .11) * 1.4;
    final body = Path()
      ..moveTo(-20, -11)
      ..lineTo(-13, -30)
      ..lineTo(7, -33)
      ..lineTo(19, -16)
      ..lineTo(17, -4)
      ..lineTo(-18, -4)
      ..close();
    canvas.drawPath(body, _ink);
    canvas.drawOval(Rect.fromLTWH(-16, -28 + shift, 29, 22), _blue);
    canvas.drawOval(const Rect.fromLTWH(-12, -21, 6, 6), _paper);
    canvas.drawOval(const Rect.fromLTWH(2, -21, 6, 6), _paper);
    canvas.drawLine(const Offset(-6, -30), const Offset(-3, -36), _guide);
    canvas.drawOval(const Rect.fromLTWH(-18, -6, 11, 6), _pink);
    canvas.drawOval(const Rect.fromLTWH(8, -6, 11, 6), _pink);
  }
}
