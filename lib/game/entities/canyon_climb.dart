import 'dart:math' as math;

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_canyon.dart';

/// Only the two inner walls in the canyon can apply a kick. Walking, dashing,
/// normal jumps and the existing air-hop remain independent.
class CanyonClimb {
  CanyonClimb(this.floor);

  static const _tile = GameConstants.tileSize;
  final double floor;
  double _remaining = 0;
  int _direction = 0;

  double get lateralBoost => _remaining > 0 ? _direction * 475.0 : 0;

  int take(
    double dt,
    double x,
    double feet,
    double halfWidth, {
    required bool request,
  }) {
    _remaining = math.max(0, _remaining - dt);
    if (!request || _remaining > 0) return 0;
    for (final (wall, side) in [
      (SuyanCanyon.leftWall, 1),
      (SuyanCanyon.rightWall, -1),
    ]) {
      final edge = (wall.col + (side > 0 ? 1 : 0)) * _tile + side * halfWidth;
      if ((x - edge).abs() > 10 ||
          feet < floor - wall.top * _tile + 4 ||
          feet > floor - (wall.bottom - 1) * _tile + 8) {
        continue;
      }
      _direction = side;
      _remaining = .165;
      return side;
    }
    return 0;
  }
}
