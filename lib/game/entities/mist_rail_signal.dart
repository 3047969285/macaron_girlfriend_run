import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// 雾灯只在第三关出现。灯线的亮度、箭头和实际判定永远使用同一档位。
class MistRailSignal extends PositionComponent {
  MistRailSignal({
    required double left,
    required double width,
    required double floor,
    required this.fixedLow,
  }) : super(
         position: Vector2(left, floor - _postHeight),
         size: Vector2(width, _postHeight),
         priority: 10,
       );

  static const _postHeight = 119.0;
  static const _cycle = 5.25;
  static const _warningAt = 1.70;
  static const _brightAt = 2.35;

  final bool? fixedLow;
  double _clock = 0;
  int _lastSnare = -1;

  int get _beat => _clock ~/ _cycle;
  double get _phase => _clock % _cycle;
  bool get low => fixedLow ?? _beat.isOdd;
  bool get bright => _phase >= _brightAt;
  bool get warning => _phase >= _warningAt && !bright;
  int get pulsesCaught => _pulsesCaught;
  int _pulsesCaught = 0;

  Rect get _beam => Rect.fromLTWH(0, low ? 93 : 37, size.x, low ? 22 : 32);

  bool catches(Rect player) {
    if (!bright ||
        _lastSnare == _beat ||
        !_beam.shift(position.toOffset()).overlaps(player)) {
      return false;
    }
    _lastSnare = _beat;
    _pulsesCaught++;
    return true;
  }

  @override
  void update(double dt) {
    _clock += dt.clamp(0.0, 1 / 30);
  }

  static final _frame = Paint()..color = const Color(0xff535574);
  static final _steel = Paint()..color = const Color(0xff9cbbca);
  static final _glint = Paint()..color = const Color(0xfff9ffef);
  static final _off = Paint()..color = const Color(0xffacd6d0);
  static final _amber = Paint()..color = const Color(0xfffed07d);
  static final _hot = Paint()..color = const Color(0xffee709e);
  static final _beamPaint = Paint();
  static final _stripe = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7
    ..strokeCap = StrokeCap.round;

  @override
  void renderTree(Canvas canvas) {
    final view = CameraComponent.currentCamera?.visibleWorldRect;
    if (view != null &&
        !view.overlaps(
          Rect.fromLTWH(
            position.x - 24,
            position.y - 22,
            size.x + 48,
            size.y + 24,
          ),
        )) {
      return;
    }
    super.renderTree(canvas);
  }

  @override
  void render(Canvas canvas) {
    final beam = _beam;
    final cue = bright
        ? _hot
        : warning
        ? _amber
        : _off;
    for (final x in [-7.0, size.x - 6]) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 16, x + 13, size.y, const Radius.circular(4)),
        _frame,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(
          x + 3,
          17,
          x + 5.5,
          size.y - 2,
          const Radius.circular(1),
        ),
        _steel,
      );
      canvas.drawCircle(Offset(x + 6.5, beam.center.dy), 8, _frame);
      canvas.drawCircle(Offset(x + 6.5, beam.center.dy), 5, cue);
      canvas.drawCircle(Offset(x + 5, beam.center.dy - 1.6), 1.4, _glint);
    }
    // 亮区内的两条边刚好画在判定边界，不把半透明雾铺到玩家眼前。
    _beamPaint.color = cue.color.withValues(
      alpha: bright
          ? .28
          : warning
          ? .13
          : .055,
    );
    canvas.drawRect(beam, _beamPaint);
    _stripe.color = cue.color.withValues(
      alpha: bright
          ? .87
          : warning
          ? .7
          : .32,
    );
    for (var x = 4.0; x < size.x - 6; x += 14) {
      final end = math.min(x + 6, size.x - 4);
      canvas.drawLine(Offset(x, beam.top), Offset(end, beam.top), _stripe);
      canvas.drawLine(
        Offset(x, beam.bottom),
        Offset(end, beam.bottom),
        _stripe,
      );
    }
    // 低线用朝上的三角，高线朝下；颜色看不清也能分辨。
    final y = beam.top - 10;
    final middle = size.x / 2;
    final dir = low ? -1.0 : 1.0;
    canvas.drawCircle(Offset(middle, y), 9, _frame);
    canvas.drawLine(
      Offset(middle - 4, y - 2 * dir),
      Offset(middle, y + 2.5 * dir),
      _stripe,
    );
    canvas.drawLine(
      Offset(middle, y + 2.5 * dir),
      Offset(middle + 4, y - 2 * dir),
      _stripe,
    );
  }
}
