import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_whisper.dart';

/// 两只空心陶兔以屋脊上的一条细红线相连。花弹只在近端铃面接触生效。
class QuietWhisperBells extends PositionComponent {
  QuietWhisperBells(double floor)
    : super(
        position: Vector2((QuietWhisper.sender + .5) * _tile, floor),
        priority: 7,
      );

  static const _tile = GameConstants.tileSize;
  static const _span = (QuietWhisper.receiver - QuietWhisper.sender) * _tile;
  static const transit = .74;
  static const duration = 6.2;
  double _elapsed = duration;

  bool get ringing => _elapsed < duration;
  bool get received => ringing && _elapsed >= transit;
  double? get diversionX => received ? x + _span + 16 : null;

  void reset() => _elapsed = duration;

  bool strike(Rect shot) {
    if (!shot.overlaps(
      Rect.fromCenter(center: Offset(x, y - 31), width: 38, height: 46),
    )) {
      return false;
    }
    if (ringing) return false;
    _elapsed = 0;
    return true;
  }

  @override
  void update(double dt) {
    _elapsed = math.min(duration, _elapsed + dt);
  }

  @override
  void render(Canvas canvas) {
    final wire = Path()
      ..moveTo(0, -49)
      ..quadraticBezierTo(_span / 2, -10, _span, -49);
    canvas.drawPath(wire, QuietWhisperArt.wire);
    QuietWhisperArt.rabbit(canvas, 0, 0, inward: 1, lit: ringing);
    QuietWhisperArt.rabbit(canvas, _span, 0, inward: -1, lit: received);
    if (ringing && !received) {
      final t = _elapsed / transit;
      final pulse = Offset(_span * t, -49 + 78 * t * (1 - t));
      canvas.drawCircle(pulse, 11, QuietWhisperArt.glow);
      canvas.drawCircle(pulse, 4.4, QuietWhisperArt.cream);
    }
  }
}

abstract final class QuietWhisperArt {
  static const _tile = GameConstants.tileSize;
  static final wire = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..color = const Color(0xC1E398B8);
  static final cream = Paint()..color = const Color(0xFFFFF3D9);
  static final glow = Paint()..color = const Color(0x67FFE1A5);
  static final _porcelain = Paint()..color = const Color(0xFFF2D3E6);
  static final _ridge = Paint()..color = const Color(0xFF8B648E);
  static final _eye = Paint()..color = const Color(0xFF554566);
  static final _blush = Paint()..color = const Color(0xFFE8A5BB);
  static final _wood = Paint()..color = const Color(0xFF826680);
  static final _mist = Paint()..color = const Color(0x37644182);
  static final _dome = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 7
    ..strokeCap = StrokeCap.round
    ..color = const Color(0xC4F7D7C5);

  static void rabbit(
    Canvas canvas,
    double x,
    double y, {
    required double inward,
    bool lit = false,
    double size = 1,
  }) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(size * inward, size);
    canvas.drawOval(const Rect.fromLTWH(-32, -13, 64, 12), _mist);
    if (lit) canvas.drawCircle(const Offset(0, -36), 34, glow);
    for (final (dx, len) in const [(-14.0, 41.0), (5.0, 34.0)]) {
      final ear = RRect.fromLTRBR(
        dx,
        -42 - len,
        dx + 14,
        -36,
        const Radius.circular(9),
      );
      canvas.drawRRect(ear, _ridge);
      canvas.drawRRect(ear.deflate(2), _porcelain);
      canvas.drawRRect(ear.deflate(5), _blush);
    }
    final shell = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-27, -54, 54, 51),
      const Radius.circular(22),
    );
    canvas.drawRRect(shell, _ridge);
    canvas.drawRRect(shell.deflate(2.1), _porcelain);
    canvas.drawOval(const Rect.fromLTWH(4, -39, 20, 24), lit ? cream : _blush);
    canvas.drawOval(const Rect.fromLTWH(9, -34, 11, 15), _ridge);
    canvas.drawCircle(const Offset(-5, -35), 3.5, _eye);
    canvas.drawOval(const Rect.fromLTWH(-22, -29, 12, 6), _blush);
    canvas.drawCircle(const Offset(-2, -11), 3.2, cream);
    canvas.restore();
  }

  static void drawApproach(Canvas canvas, double floor) {
    final left = 5 * _tile;
    final right = 24 * _tile;
    final arch = Path()
      ..moveTo(left, floor)
      ..cubicTo(left + 8, floor - 174, right - 28, floor - 194, right, floor);
    canvas.drawPath(arch, _dome);
    final sill = Path()
      ..moveTo(left, floor - 16)
      ..quadraticBezierTo((left + right) / 2, floor + 32, right, floor - 16);
    canvas.drawPath(sill, wire);
    rabbit(canvas, left + 24, floor - _tile, inward: 1, size: 1.24);
    rabbit(canvas, right - 18, floor - _tile, inward: -1, size: 1.15);
    for (final (x, dy, height) in [
      (left + 60, 125.0, 16.0),
      ((left + right) / 2, 136.0, 24.0),
      (right - 46, 115.0, 19.0),
    ]) {
      canvas.drawLine(
        Offset(x, floor - dy - height),
        Offset(x, floor - dy),
        wire,
      );
      canvas.drawCircle(Offset(x, floor - dy + 5), 11, glow);
      canvas.drawCircle(Offset(x, floor - dy + 5), 5, cream);
    }
  }

  static void drawVisitor(Canvas canvas, double direction, double lean) {
    canvas.save();
    canvas.translate(0, -1 + lean);
    canvas.scale(1, .77);
    rabbit(canvas, 0, 0, inward: direction, size: .57);
    canvas.drawOval(const Rect.fromLTWH(-16, -8, 11, 6), _wood);
    canvas.drawOval(const Rect.fromLTWH(7, -8, 12, 6), _wood);
    canvas.restore();
  }
}
