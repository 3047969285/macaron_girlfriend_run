import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_firefly_art.dart';

class FireflyDeck extends StagePlatform {
  FireflyDeck({
    required super.position,
    required super.tiles,
    required this.jade,
  }) : _phase = jade ? _beat * 3 : 0,
       super(kind: StagePlatformKind.oneWay);

  static final _beat = 60 / SongProfile.of(3).bpm;
  static final _period = 6 * _beat;
  static final _litSpan = 3.8 * _beat;

  final bool jade;
  double _phase;

  double get lightRemaining => (_litSpan - _phase).clamp(0.0, _litSpan);
  bool get warning => solid && lightRemaining <= _beat;

  @override
  void step(
    double dt, {
    bool lowering = false,
    bool nudge = false,
    double balance = 0,
  }) {
    // Stationary one-way deck. Closing changes only support; no shove or damage.
    _phase = (_phase + dt) % _period;
    solid = _phase < _litSpan;
  }

  @override
  void render(Canvas canvas) {
    QuietFireflyArt.drawDeck(
      canvas,
      size.toSize(),
      jade,
      solid,
      warning,
      _phase,
    );
  }
}
