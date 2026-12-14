import 'dart:math' as math;

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_comet.dart';

/// Acceleration belongs to the marked stardust surface only. One takeoff can
/// carry that horizontal momentum; opposite input or ducking brakes it.
class CometStride {
  CometStride(this.floor);

  static const _tile = GameConstants.tileSize;
  static const readyAt = .73;
  static const _airDuration = 1.10;
  static const _gain = .77;

  final double floor;
  double charge = 0;
  double _carry = 0;
  double _launchSpeed = 0;
  int _direction = 0;

  bool onTrack(double x, double feet) =>
      x >= QuietComet.track.left * _tile &&
      x < QuietComet.track.right * _tile &&
      (floor - QuietComet.track.rise * _tile - feet).abs() < 6;

  double adjust(
    double dt, {
    required double x,
    required double feet,
    required double velocity,
    required bool grounded,
    required bool running,
    required bool braking,
    required bool takingOff,
  }) {
    final direction = velocity.sign.toInt();
    if (braking || (direction != 0 && direction != _direction && _carry > 0)) {
      charge = 0;
      _carry = 0;
      return velocity;
    }
    if (grounded) {
      _carry = 0;
      if (!onTrack(x, feet) || !running || direction == 0) {
        charge = 0;
        return velocity;
      }
      if (direction != _direction) charge = 0;
      _direction = direction;
      charge = math.min(1, charge + dt / .47);
      final faster = velocity * (1 + _gain * charge);
      if (takingOff && charge >= readyAt) {
        _launchSpeed = faster;
        _carry = _airDuration;
      }
      return faster;
    }
    if (_carry <= 0) {
      charge = 0;
      return velocity;
    }
    _carry = math.max(0, _carry - dt);
    return _launchSpeed;
  }
}
