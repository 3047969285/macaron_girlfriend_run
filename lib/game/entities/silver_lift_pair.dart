import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 只移动本关的两架实台。第一架的上限恰好等于第二架的初始高度。
class SilverLiftPair {
  SilverLiftPair(this.first, this.second, this.topY) : transferY = second.y;

  final StagePlatform first;
  final StagePlatform second;
  final double topY;
  final double transferY;
  late final _decks = [(first, transferY), (second, topY)];

  double advance(
    double dt, {
    required double x,
    required double feet,
    required bool grounded,
  }) {
    var lift = 0.0;
    for (final (platform, upper) in _decks) {
      final standing =
          grounded &&
          (feet - platform.y).abs() <= 3 &&
          x >= platform.x &&
          x < platform.x + platform.size.x;
      final aim = standing ? upper : platform.origin.y;
      final delta = (aim - platform.y).clamp(-210 * dt, 210 * dt);
      platform.y += delta;
      if (standing) lift = delta;
    }
    return lift;
  }
}
