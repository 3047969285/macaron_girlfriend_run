import 'dart:math' as math;

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_hoop_course.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 第一次站稳才开动。离开后踏台绕回原位，地面跑者不会被卷走。
class WhiteHoopRide {
  WhiteHoopRide(this.deck);

  final StagePlatform deck;
  static const _tile = GameConstants.tileSize;
  double _phase = 0;

  bool get nearRim =>
      deck.x >= deck.origin.x + 4 * _tile && deck.y < deck.origin.y - 3 * _tile;

  (double, double) advance(
    double dt, {
    required double x,
    required double feet,
    required bool grounded,
  }) {
    final riding =
        grounded &&
        (feet - deck.y).abs() <= 3 &&
        x >= deck.x &&
        x < deck.x + deck.size.x;
    if (!riding && _phase == 0) return (0, 0);
    final previousX = deck.x;
    final previousY = deck.y;
    _phase += .94 * dt;
    if (_phase >= math.pi * 2) {
      _phase = riding ? _phase % (math.pi * 2) : 0;
    }
    deck.x =
        deck.origin.x + WhiteHoopCourse.horizontal * _tile * math.sin(_phase);
    deck.y =
        deck.origin.y +
        WhiteHoopCourse.vertical * _tile * (math.cos(_phase) - 1);
    return riding ? (deck.x - previousX, deck.y - previousY) : (0, 0);
  }
}
