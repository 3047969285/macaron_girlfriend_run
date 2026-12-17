import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';
import 'package:macaron_girlfriend_run/game/render/love_finale.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/run_light_art.dart';
import 'package:macaron_girlfriend_run/game/render/song_sky.dart';

enum _Cue {
  foot(.58),
  pickup(.64),
  launch(.55),
  landing(.66),
  impact(.86),
  salute(1.24);

  const _Cue(this.duration);
  final double duration;
}

typedef _Pulse = ({_Cue cue, Offset at, double born, double facing});

/// 天幕和烟花都放在地形下，角色附近的脉冲记录世界坐标，不跟镜头滑动。
class RunLights extends Component {
  RunLights(this.game, LovePower power)
    : finale = LoveFinale(power),
      super(priority: -18);

  final MacaronGame game;
  final LoveFinale finale;
  late final _art = RunLightArt(LightInk(game.role));
  late final _sky = SongSky(game.worldIndex);
  final _pulses = <_Pulse>[];
  static const capacity = 18;

  double _clock = 0;
  double _energy = 0;
  double _stride = 0;
  bool _firstStride = true;
  double _nextBurst = 0;
  int _collected = 0;
  int _skills = 0;
  Offset? _last;
  Offset? _flag;
  bool get reduceMotion => finale.reduceMotion;
  set reduceMotion(bool value) {
    if (reduceMotion == value) return;
    _reset();
    finale.reduceMotion = value;
    if (isMounted) _sync(game.player.position.toOffset());
  }

  int get activeCount => _pulses.length;
  int get footsteps => _pulses.where((p) => p.cue == _Cue.foot).length;
  int get salutes => _pulses.where((p) => p.cue == _Cue.salute).length;
  double get energy => _energy;

  @override
  void onMount() {
    super.onMount();
    _sync(game.player.position.toOffset());
    if (!reduceMotion) {
      _energy = 1;
      final feet = _last!;
      _emit(_Cue.landing, feet);
      _welcome(feet, 80, .18);
    }
  }

  // 近景横屏的天空很矮，礼花中心要留在歌词栏之下。
  void _welcome(Offset feet, double lead, double delay) {
    final view = game.camera.visibleWorldRect;
    if (view.isEmpty || !view.isFinite) return;
    final x = feet.dx + lead * (game.player.facingRight ? 1 : -1);
    final y = math.max(feet.dy - 192, view.top + view.height * .29);
    final edge = view.width * .15;
    final center = Offset(x.clamp(view.left + edge, view.right - edge), y);
    _emit(_Cue.salute, center, delay: delay);
  }

  void _sync(Offset feet) {
    _last = feet;
    _collected = game.collected;
    _flag = game.spawnPoint.toOffset();
    _skills = _activeSkills();
  }

  void _reset() {
    _last = null;
    _pulses.clear();
    _stride = _energy = _nextBurst = 0;
  }

  void _emit(_Cue cue, Offset at, {double delay = 0}) {
    if (reduceMotion ||
        game.userPaused ||
        game.player.dead ||
        game.player.reachedGoal) {
      return;
    }
    if (_pulses.length == capacity) _pulses.removeAt(0);
    _pulses.add((
      cue: cue,
      at: at,
      born: _clock + delay,
      facing: game.player.facingRight ? 1.0 : -1.0,
    ));
  }

  void launch(Offset at) => _emit(_Cue.launch, at);
  void land(Offset at) => _emit(_Cue.landing, at);
  void impact(Offset at) => _emit(_Cue.impact, at);

  int _activeSkills() {
    var mask = 0;
    for (final skill in HeroSkill.values) {
      if (game.cooldownRatioOf(skill) > 0) mask |= 1 << skill.index;
    }
    return mask;
  }

  @override
  void update(double dt) {
    if (game.userPaused || dt <= 0 || !dt.isFinite) return;
    final p = game.player;
    final feet = p.position.toOffset();
    if (p.dead || p.reachedGoal || !feet.isFinite) {
      _reset();
      return;
    }
    final previous = _last;
    if (previous == null || (previous - feet).distanceSquared > 96 * 96) {
      _reset();
      _sync(feet);
      return;
    }
    _last = feet;
    final step = math.min(dt, 1 / 30);
    _clock += step;
    _energy = math.max(0, _energy - step * .67);
    _pulses.removeWhere((item) => _clock - item.born >= item.cue.duration);
    _steps(feet, (feet.dx - previous.dx).abs());
    _collect(feet);
    final current = _activeSkills();
    if (current & ~_skills != 0) {
      _energy = 1;
      _emit(_Cue.impact, feet.translate(0, -p.hitHeight * .68));
    }
    _skills = current;
    final flag = game.spawnPoint.toOffset();
    if (flag != _flag) {
      _flag = flag;
      _celebrate(flag, pair: true);
    }
  }

  void _steps(Offset feet, double distance) {
    final p = game.player;
    if (!p.visuallyGrounded ||
        p.bridgeHanging ||
        p.flying ||
        p.velocity.x.abs() < 42) {
      _stride = 0;
      return;
    }
    // 加载遮罩或剧情可能挡住进场礼花，把第二束留给玩家第一次起跑。
    if (_firstStride && distance > 0) {
      _firstStride = false;
      if (!reduceMotion) _welcome(feet, 156, 0);
    }
    if (reduceMotion) return;
    _stride += distance;
    const length = 62;
    if (_stride < length) return;
    _stride %= length;
    _emit(_Cue.foot, feet.translate(0, p.visualLift - 2));
  }

  void _collect(Offset feet) {
    final previous = _collected;
    _collected = game.collected;
    if (_collected <= previous) return;
    _energy = math.min(1, _energy + .48);
    _emit(_Cue.pickup, feet.translate(0, -game.player.hitHeight * .54));
    const reward = SongWorldTheme.rewardInterval;
    if (_collected ~/ reward > previous ~/ reward) {
      _celebrate(feet, pair: true);
    } else if (_collected ~/ 3 > previous ~/ 3 && _clock >= _nextBurst) {
      _celebrate(feet);
    }
  }

  void _celebrate(Offset at, {bool pair = false}) {
    _energy = 1;
    _nextBurst = _clock + .7;
    final side = game.player.facingRight ? 1.0 : -1.0;
    _emit(_Cue.salute, at.translate(-66 * side, -208));
    if (pair) _emit(_Cue.salute, at.translate(162 * side, -260), delay: .26);
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p.dead || p.reachedGoal || _last == null) return;
    final view = game.camera.visibleWorldRect;
    if (!view.isFinite || view.isEmpty) return;
    final stage = finale.power.stage;
    final lit = stage == LoveStage.airborne || stage == LoveStage.dance;
    if (reduceMotion) {
      _stillScene(canvas, view, lit);
      return;
    }
    _sky.paint(canvas, view, _clock, lit ? 1 : _energy);
    if (finale.active) {
      finale.paintBackdrop(canvas, view);
      return;
    }
    final bounds = view.inflate(196);
    for (final item in _pulses) {
      if (lit && item.cue == _Cue.salute) continue;
      if (_clock > item.born && bounds.contains(item.at)) {
        _drawPulse(canvas, item);
      }
    }
    if (lit) return;
    final speed = (p.velocity.x.abs() / GameConstants.runSpeed).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(p.x, p.y + p.visualLift);
    canvas.scale(p.facingRight ? _scale : -_scale, _scale);
    if (!p.ducking) {
      _art.satellites(canvas, _clock, speed, .75 + .25 * _energy);
    }
    if (speed > .78 || p.skillDashing || p.vehicleBoosting) {
      _art.rush(canvas, _clock, .78);
    }
    canvas.restore();
  }

  // 广角手机下世界坐标会缩到 56%，只补偿装饰线和徽章，保留原碰撞尺寸。
  double get _scale => (.82 / game.camera.viewfinder.zoom).clamp(1.0, 1.32);

  void _stillScene(Canvas canvas, Rect view, bool lit) {
    // 天幕固定在视口，镜头左右滚动也不会带动它漂移。
    canvas.save();
    canvas.translate(view.left, view.top);
    _sky.paint(canvas, Offset.zero & view.size, 1.2, .45);
    canvas.restore();
    if (finale.active) {
      finale.paintBackdrop(canvas, view);
      return;
    }
    final p = game.player;
    if (lit || p.ducking || p.bridgeHanging) return;
    canvas.save();
    canvas.translate(p.x, p.y + p.visualLift);
    canvas.scale(_scale);
    _art.steady(
      canvas,
      airborne: !p.visuallyGrounded || p.flying,
      charged: _energy > 0,
    );
    canvas.restore();
  }

  void _drawPulse(Canvas c, _Pulse item) {
    final t = (_clock - item.born) / item.cue.duration;
    c.save();
    c.translate(item.at.dx, item.at.dy);
    final scale = item.cue == _Cue.salute ? 1.0 : _scale;
    c.scale(item.facing * scale, scale);
    switch (item.cue) {
      case _Cue.foot:
        _art.footstep(c, t);
      case _Cue.pickup:
        _art.pluck(c, t);
      case _Cue.launch:
        _art.ring(c, t, rising: true);
      case _Cue.landing:
        _art.ring(c, t, rising: false);
      case _Cue.impact:
        _art.firework(c, t, 94);
      case _Cue.salute:
        _art.firework(c, t, 131);
    }
    c.restore();
  }

  @override
  void onRemove() {
    _reset();
    _sky.dispose();
    _art.ink.dispose();
    super.onRemove();
  }
}
