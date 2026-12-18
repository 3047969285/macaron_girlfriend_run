import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/song_sky.dart';

/// 跑者身边的金鸟保留三个音的高低。回望时另一只纸鸟才折回来。
class LetterBird extends Component {
  LetterBird(this.game) : super(priority: 24);

  final MacaronGame game;
  final _art = PaperDuet();
  final _fill = Paint();
  final _walk = WalkingPace();
  double _clock = 0;
  double _highlight = 0;
  int _shown = 0;
  Offset? _at;

  void remember(String line, void Function() onAnswer) {
    _walk.remember(game.player.x, line, onAnswer);
  }

  bool obscured = false;
  String? get line => obscured ? null : _walk.line;

  @override
  void update(double dt) {
    if (game.userPaused || dt <= 0 || !dt.isFinite) return;
    final p = game.player;
    if (p.dead || p.reachedGoal) {
      _at = null;
      _walk.resetPosition();
      return;
    }
    _clock += dt;
    _walk.advance(
      p.x,
      math.min(dt, 1 / 30),
      walking:
          p.visuallyGrounded && !p.flying && !p.bridgeHanging && !p.ducking,
      waiting:
          !game.leftPressed && !game.rightPressed && p.velocity.x.abs() < 14,
      blocked: obscured,
    );
    final target = Offset(
      p.x + (p.facingRight ? -56 : 56),
      p.y - p.hitHeight - 13 + 4 * math.sin(_clock * 3),
    );
    final at = _at;
    _at = at == null || (target - at).distanceSquared > 180 * 180
        ? target
        : Offset.lerp(at, target, 1 - math.exp(-dt * 12));
    final notes = game.phrase.count;
    if (_shown != notes) {
      _shown = notes;
      _highlight = .48;
    }
    _highlight = math.max(0, _highlight - dt);
  }

  @override
  void render(Canvas canvas) {
    final at = _at;
    final p = game.player;
    if (at == null || p.dead || p.reachedGoal || obscured) return;
    final reply = _walk.replyAge;
    if (_shown == 0 && reply == null) return;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    if (!p.facingRight) canvas.scale(-1, 1);
    _art.paint(canvas, Offset.zero, _clock, scale: .58, paired: false);
    _notes(canvas, game.phrase);
    if (reply != null) _flyBack(canvas, reply);
    canvas.restore();
  }

  void _flyBack(Canvas canvas, double age) {
    final t = (age / 1.3).clamp(0.0, 1.0);
    final bend = math.pi * t;
    final size = math.min(
      1.0,
      math.min(age * 4, (WalkingPace.duration - age) * 2),
    );
    final x = 46 + 198 * (1 - t) * (1 - t);
    final y = -33 - 56 * math.sin(bend) + 3 * math.cos(_clock * 3);
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(-math.cos(bend), 1);
    _art.paint(
      canvas,
      Offset.zero,
      _clock,
      scale: .54 * size,
      paired: false,
      rose: true,
    );
    canvas.restore();
  }

  void _notes(Canvas canvas, MemoryPhrase phrase) {
    for (var i = 0; i < _shown; i++) {
      final point = Offset((i - 1) * 10.0, phrase.highAt(i) ? -24 : -16);
      final r = i == _shown - 1 ? 3.2 + _highlight * 4 : 3.2;
      canvas.drawCircle(point, r + 1.3, _fill..color = game.songTheme.dark);
      canvas.drawCircle(point, r, _fill..color = const Color(0xffffdc72));
      canvas.drawCircle(
        point - const Offset(.75, .75),
        1.3,
        _fill..color = const Color(0xffffffff),
      );
    }
  }

  @override
  void onRemove() {
    _art.dispose();
    super.onRemove();
  }
}

/// 场景结束后的松键不算主动停步。先走一段，再等人或折返，触发一次。
class WalkingPace {
  static const duration = 5.6;
  double? _lastX;
  double _steps = 0;
  double _returning = 0;
  double _still = 0;
  double? _age;
  String? _words;
  void Function()? _onAnswer;

  double? get replyAge => _age != null && _age! < duration ? _age : null;
  String? get line => (replyAge ?? 0) >= .84 ? _words : null;

  void remember(double x, String words, void Function() onAnswer) {
    if (_words != null) return;
    _words = words;
    _onAnswer = onAnswer;
    _lastX = x;
  }

  void resetPosition() {
    _lastX = null;
    _steps = _returning = _still = 0;
    if (_age != null) _age = duration;
  }

  void advance(
    double x,
    double dt, {
    required bool walking,
    required bool waiting,
    required bool blocked,
  }) {
    if (_words == null || _age == duration) return;
    final dx = x - (_lastX ?? x);
    if (dx.abs() > 96) {
      resetPosition();
      _lastX = x;
      return;
    }
    _lastX = x;
    // 字幕占用时只推迟回应，玩家刚才走过的那段路仍然算数。
    if (walking && dx > 0) _steps += dx;
    if (blocked) {
      _still = _returning = 0;
      return;
    }
    if (_age case final age?) {
      _age = math.min(duration, age + dt);
      if (age < .84 && _age! >= .84) _onAnswer?.call();
      return;
    }
    if (!walking) {
      _still = _returning = 0;
      return;
    }
    if (_steps < 80) return;
    _returning = math.max(0, _returning - dx);
    _still = waiting ? _still + dt : 0;
    if (_still >= 1.15 || _returning >= 36) _age = 0;
  }
}
