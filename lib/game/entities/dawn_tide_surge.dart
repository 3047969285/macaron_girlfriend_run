import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/dawn_tide_course.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

enum DawnTideEvent { warning, splashed }

/// 穿过水尺时固定出现一次迎面潮。碰撞始终跟随画出来的近地浪头；
/// 挡潮板后方可以避开，踩中只扣一次时间，不改跳跃、移动或生命。
class DawnTideSurge extends PositionComponent {
  DawnTideSurge(double floor)
    : super(
        position: Vector2(DawnTideCourse.waveOrigin * _tile, floor),
        size: Vector2(140, 72),
        anchor: Anchor.bottomCenter,
        priority: 20,
      );

  static const _tile = GameConstants.tileSize;
  static const _warningTime = .8;
  static const _speed = 300.0;
  static const penaltySeconds = 2.0;
  static const _crest = 46.0;
  static final _foam = Paint()..color = const Color(0xffd5fbf5);
  static final _tint = Paint()..color = const Color(0xff198c9b);
  static final _water = Paint()..color = const Color(0xe543bac5);
  final _warningPaint = Paint();
  final _crestPath = Path();

  bool started = false;
  bool finished = false;
  bool splashed = false;
  double _elapsed = 0;

  bool get warning => started && !finished && _elapsed < _warningTime;

  DawnTideEvent? advance(Rect hero, double dt) {
    if (finished) return null;
    if (!started) {
      if (hero.center.dx < DawnTideCourse.trigger * _tile) return null;
      started = true;
      return DawnTideEvent.warning;
    }
    _elapsed += dt;
    if (warning) return null;
    x = DawnTideCourse.waveOrigin * _tile - (_elapsed - _warningTime) * _speed;
    if (x <= DawnTideCourse.shoreEnd * _tile) {
      finished = true;
      return null;
    }
    final dry = DawnTideCourse.breakwater;
    final sheltered =
        hero.center.dx >= dry.left * _tile &&
        hero.center.dx < dry.right * _tile;
    if (!splashed &&
        !sheltered &&
        hero.overlaps(Rect.fromLTRB(x - 42, y - _crest, x + 44, y))) {
      splashed = true;
      return DawnTideEvent.splashed;
    }
    return null;
  }

  @override
  void render(Canvas canvas) {
    if (!started || finished) return;
    if (warning) {
      // 预警在前方肉眼看得到的水尺上，潮头本身来自更远的上游。
      canvas.save();
      canvas.translate(
        (DawnTideCourse.signalColumn - DawnTideCourse.waveOrigin) * _tile,
        0,
      );
      final fill = (_elapsed / _warningTime).clamp(0.0, 1.0);
      canvas.drawCircle(
        const Offset(70, -42),
        13.5 + fill * 4,
        _warningPaint
          ..color = const Color(0xffffdd92).withValues(alpha: .20 + .44 * fill)
          ..style = PaintingStyle.fill,
      );
      for (var i = 0; i < 3; i++) {
        final pulse = (_elapsed / _warningTime + i / 3) % 1;
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(70, 68),
            width: 10 + pulse * 111,
            height: 3 + pulse * 10,
          ),
          _warningPaint
            ..color = const Color(
              0xfff9edbf,
            ).withValues(alpha: .8 * (1 - pulse))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }
      canvas.restore();
      return;
    }
    final nod = 1.8 * math.sin(_elapsed * 16);
    final wave = _crestPath
      ..reset()
      ..moveTo(27, 72)
      ..cubicTo(31, 53, 51, 33 + nod, 68, 29 + nod)
      ..cubicTo(88, 22 + nod, 86, 42, 67, 47)
      ..quadraticBezierTo(101, 53, 117, 72)
      ..close();
    canvas.drawPath(wave, _tint);
    canvas.drawPath(
      _crestPath
        ..reset()
        ..moveTo(26, 72)
        ..cubicTo(34, 46, 56, 30 + nod, 73, 31 + nod)
        ..quadraticBezierTo(91, 37, 68, 47)
        ..quadraticBezierTo(95, 49, 117, 72)
        ..close(),
      _water,
    );
    canvas.drawPath(
      _crestPath
        ..reset()
        ..moveTo(27, 64)
        ..cubicTo(41, 46, 57, 28 + nod, 74, 29 + nod)
        ..quadraticBezierTo(90, 29 + nod, 82, 38)
        ..quadraticBezierTo(76, 41, 66, 41)
        ..quadraticBezierTo(52, 32 + nod, 31, 65)
        ..close(),
      _foam,
    );
    canvas.drawOval(const Rect.fromLTWH(24, 69, 96, 3.5), _foam);
    for (var i = 0; i < 5; i++) {
      final flower = Offset(
        31 + i * 10.0,
        44 + 6 * math.sin(_elapsed * 16 + i),
      );
      canvas.drawCircle(flower, i.isOdd ? 1.7 : 2.7, _foam);
    }
  }
}
