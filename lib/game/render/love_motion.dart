import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';

/// 同一关复用四个短动画。锚点在世界里，不随手机转屏或镜头移动而跳变。
class LoveMotion extends Component {
  LoveMotion(this.game, {this.onLaunch, this.onLand}) : super(priority: 37);

  final void Function(Offset)? onLaunch, onLand;

  final MacaronGame game;
  late final _fx = LoveEffects(game.worldIndex);
  bool reduceMotion = false;
  bool _grounded = false;
  Offset? _previous;
  double _clock = 0;
  double _airtime = 0;
  _Pulse? _lift, _touch, _heart, _pair;

  bool get takingOff => _lift != null;
  bool get landing => _touch != null;
  bool get unfolding => _heart != null;
  bool get together => _pair != null;

  void catchLetter(Offset at) {
    if (!reduceMotion) _heart = _Pulse(at, _clock, 1.45);
  }

  void answer() {
    if (reduceMotion || game.userPaused || game.player.dead) return;
    _pair = _Pulse(game.player.position.toOffset(), _clock, 2);
  }

  @override
  void update(double dt) {
    if (game.userPaused || dt <= 0) return;
    final p = game.player;
    final feet = p.position.toOffset();
    final previous = _previous;
    if (reduceMotion ||
        p.dead ||
        p.reachedGoal ||
        previous != null && (previous - feet).distanceSquared > 96 * 96) {
      _clear();
      return;
    }
    _clock += math.min(dt, 1 / 30);
    _lift = _lift?.alive(_clock);
    _touch = _touch?.alive(_clock);
    _heart = _heart?.alive(_clock);
    _pair = _pair?.alive(_clock);
    // 地面碰撞有短暂的离地帧。用和脚底绘制一致的状态，避免此时按跳漏掉光圈。
    final grounded = p.visuallyGrounded && !p.flying && !p.bridgeHanging;
    if (previous != null && !grounded && _grounded && p.velocity.y < -190) {
      _lift = _Pulse(previous, _clock, .62);
      onLaunch?.call(previous);
    }
    if (grounded && !_grounded && _airtime > .16) {
      _touch = _Pulse(feet, _clock, .65);
      onLand?.call(feet);
    }
    _airtime = grounded || p.flying || p.bridgeHanging ? 0 : _airtime + dt;
    _grounded = grounded;
    _previous = feet;
  }

  void _clear() {
    _previous = null;
    _lift = _touch = _heart = _pair = null;
    _airtime = 0;
    _grounded = false;
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (reduceMotion || p.dead || p.reachedGoal) return;
    if (_lift case final a?) _fx.takeoff(canvas, a.at, a.progress(_clock));
    if (_touch case final a?) _fx.landing(canvas, a.at, a.progress(_clock));
    if (_heart case final a?) {
      final t = a.progress(_clock);
      final target = p.position.toOffset().translate(0, -p.hitHeight * .7);
      _fx.letter(canvas, Offset.lerp(a.at, target, t)!, t);
    }
    if (_pair case final a?) {
      final center = p.position.toOffset().translate(0, -p.hitHeight - 48);
      _fx.reunion(canvas, center, a.progress(_clock));
    }
  }
}

class _Pulse {
  const _Pulse(this.at, this.birth, this.duration);
  final Offset at;
  final double birth, duration;

  double progress(double now) => (now - birth) / duration;
  _Pulse? alive(double now) => now - birth < duration ? this : null;
}
