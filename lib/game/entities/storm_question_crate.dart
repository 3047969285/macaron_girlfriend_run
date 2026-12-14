import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';

enum StormCrateEvent { none, warning, impact, caught }

/// 同一个物件的上表面跟着它下落，而警示、落地波与悬吊外观共享一个时钟。
class StormQuestionCrate extends PositionComponent {
  StormQuestionCrate({
    required this.col,
    required this.floor,
    required this.rise,
  }) : super(position: Vector2((col + 1) * _tile, floor), priority: 17) {
    tread = StagePlatform(
      position: Vector2(col * _tile, floor - rise),
      tiles: 2,
      kind: StagePlatformKind.oneWay,
      paintSurface: (_, _) {},
    );
  }

  final int col;
  final double floor;
  final double rise;
  late final StagePlatform tread;
  static const _tile = GameConstants.tileSize;
  static const _landing = 143.0;
  static const _prelude = .37;
  static const _fall = .25;
  static const _impactTime = _prelude + _fall;
  static const _waveLife = .41;
  static const _waveSpeed = 375.0;
  double _time = -1;
  bool _caught = false;
  bool get armed => _time >= 0;
  bool get caughtRunner => _caught;
  bool get seated => _time >= _impactTime;
  double get waveRadius => seated ? (_time - _impactTime) * _waveSpeed : 0;

  StormCrateEvent advance(
    double dt,
    Rect runner, {
    required bool grounded,
    required bool flying,
  }) {
    if (!armed) {
      final inApproach =
          runner.center.dx >= x - 234 && runner.center.dx <= x - 137;
      if (flying || !grounded || !inApproach || runner.bottom < floor - 16) {
        return StormCrateEvent.none;
      }
      _time = 0;
      return StormCrateEvent.warning;
    }
    if (_time > _impactTime + _waveLife) return StormCrateEvent.none;
    final before = _time;
    _time += dt;
    final fall = ((_time - _prelude) / _fall).clamp(0.0, 1.0);
    tread.y = floor - rise + (rise - _landing) * fall * fall;
    tread.solid = fall == 0 || fall == 1;
    if (before < _impactTime && seated) return StormCrateEvent.impact;
    if (_caught ||
        flying ||
        !seated ||
        _time > _impactTime + _waveLife ||
        runner.bottom < floor - 30) {
      return StormCrateEvent.none;
    }
    final delta = (runner.center.dx - x).abs();
    final prevRadius = math.max(0, before - _impactTime) * _waveSpeed;
    if (delta < prevRadius - 16 || delta > waveRadius + 19) {
      return StormCrateEvent.none;
    }
    _caught = true;
    return StormCrateEvent.caught;
  }

  void reset() {
    _time = -1;
    _caught = false;
    tread
      ..y = floor - rise
      ..solid = true;
  }

  static final _shadow = Paint()..color = const Color(0x606E8BA0);
  static final _ink = Paint()
    ..color = const Color(0xFF455875)
    ..strokeWidth = 3.2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _shell = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 53),
      const [Color(0xFFFDF3E4), Color(0xFFB9DDE5), Color(0xFF778AAA)],
      const [0, .44, 1],
    );
  static final _warning = Paint()
    ..color = const Color(0xFFF3CCA4)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  static final _rim = Paint()
    ..color = const Color(0xFFE9FEFC)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8;

  @override
  void render(Canvas canvas) {
    final top = tread.y - floor;
    final signal = RRect.fromRectAndRadius(
      Rect.fromLTWH(-230, -8, 90, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(signal, _shadow);
    canvas.drawRRect(signal, armed && !seated ? _warning : _rim);
    for (var i = 0; i < 4; i++) {
      final dx = -221.0 + i * 20;
      canvas.drawLine(Offset(dx, -7), Offset(dx + 5, 0), _rim);
    }
    for (final sx in [-42.0, 42.0]) {
      canvas.drawLine(
        Offset(sx, -rise - 44),
        Offset(sx, seated ? -92 : top),
        _ink,
      );
    }
    if (seated && _time <= _impactTime + _waveLife) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(0, -7),
          width: 24 + waveRadius * 2,
          height: 14,
        ),
        _warning,
      );
    }
    canvas.save();
    canvas.translate(-_tile, top);
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(1, 0, 94, 52),
      const Radius.circular(11),
    );
    canvas.drawRRect(box, _shell);
    canvas.drawRRect(box, _ink);
    canvas.drawRRect(box.deflate(4), armed && !seated ? _warning : _rim);
    canvas.drawPath(
      Path()
        ..moveTo(36, 15)
        ..quadraticBezierTo(43, 4, 54, 12)
        ..quadraticBezierTo(63, 18, 54, 24)
        ..quadraticBezierTo(48, 27, 48, 32)
        ..moveTo(48, 40)
        ..lineTo(48, 41),
      _ink,
    );
    canvas.restore();
  }
}
