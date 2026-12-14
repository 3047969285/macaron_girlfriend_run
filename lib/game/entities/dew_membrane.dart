import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_dew_art.dart';

class DewMembrane extends StagePlatform {
  DewMembrane({required super.position, required super.tiles})
    : super(kind: StagePlatformKind.oneWay);

  static const _duration = .42;
  static const _tapWindow = .15;
  static const _lip = GameConstants.tileSize * .65;

  double _ripple = 0;
  double _center = 0;

  bool letsThrough(double feetBefore, double playerX, bool duck) {
    if (feetBefore < position.y - 2 ||
        playerX < position.x + _lip ||
        playerX > position.x + size.x - _lip) {
      return false;
    }
    // A quick tap still clears the normal one-way landing tolerance.
    if (_ripple > _duration - _tapWindow) return true;
    if (!duck) return false;
    if (_ripple <= 0) {
      _center = playerX - position.x;
      _ripple = _duration;
    }
    return true;
  }

  @override
  void step(
    double dt, {
    bool lowering = false,
    bool nudge = false,
    double balance = 0,
  }) {
    _ripple = math.max(0, _ripple - dt);
  }

  @override
  void render(Canvas canvas) {
    SuyanDewArt.drawMembrane(
      canvas,
      Size(size.x, size.y),
      _center,
      _ripple / _duration,
    );
  }
}
