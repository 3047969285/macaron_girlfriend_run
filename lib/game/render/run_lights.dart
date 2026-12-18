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

enum _Layer { ground, touch, sky }

enum _Cue {
  foot(.36, _Layer.ground),
  pickup(.46, _Layer.touch),
  launch(.56, _Layer.ground),
  landing(.64, _Layer.ground),
  impact(.48, _Layer.touch),
  salute(.96, _Layer.sky),
  duet(.76, _Layer.sky),
  flower(.78, _Layer.sky);

  const _Cue(this.duration, this.layer);
  final double duration;
  final _Layer layer;
}

typedef _Pulse = ({_Cue cue, Offset at, double born, double facing});

/// 天幕和光痕都放在地形下，角色附近的脉冲记录世界坐标，不跟镜头滑动。
class RunLights extends Component {
  RunLights(this.game, LovePower power)
    : finale = LoveFinale(power),
      super(priority: -18);

  final MacaronGame game;
  final LoveFinale finale;
  late final _art = RunLightArt(LightInk(game.role), game.songTheme);
  late final _sky = SongSky(game.worldIndex, levelIndex: game.levelIndex);
  final _pulses = <_Pulse>[];
  static const capacity = 18;
  static const _hudFraction = .16;

  double _clock = 0;
  double _energy = 0;
  double _stride = 0;
  bool _firstStride = true;
  double _nextBurst = 0;
  int _collected = 0;
  int _skills = 0;
  Offset? _last;
  Offset? _flag;
  int get activeCount => _pulses.length;
  int get footsteps => _pulses.where((p) => p.cue == _Cue.foot).length;
  int get salutes => _pulses.where((p) => p.cue.layer == _Layer.sky).length;
  double get energy => _energy;

  @override
  void onMount() {
    super.onMount();
    _sync(game.player.position.toOffset());
    _energy = 1;
    final feet = _last!;
    _welcome(feet, 80, .18);
  }

  // 近景横屏的天空很矮，光点要留在歌词栏之下。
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
    if (game.userPaused || game.player.dead || game.player.reachedGoal) {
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
    // 进场余光已消退时才在起步补一次，避免叠在同一片天空。
    if (_firstStride && distance > 0) {
      _firstStride = false;
      if (salutes == 0) _welcome(feet, 136, 0);
    }
    _stride += distance;
    const length = 88;
    if (_stride < length) return;
    _stride %= length;
    // 跑动落地的第一步可能只隔一帧，让脚边的落地动画先收完。
    if (_pulses.any((item) => item.cue == _Cue.landing)) return;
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
    final side = game.player.facingRight ? 1.0 : -1.0;
    if (!pair) {
      _nextBurst = _clock + .7;
      _emit(_Cue.salute, at.translate(-66 * side, -208));
      return;
    }
    final view = game.camera.visibleWorldRect;
    if (view.isEmpty || !view.isFinite) return;
    // 纸鹤向跑动方向靠拢。空中拾取时，移到身后给脸和前方的路让位。
    final top = view.top + view.height * _hudFraction + 61 * _scale;
    final high = at.dy - 179 < top;
    final lead = high
        ? -150 * side
        : (game.player.velocity.x * .55).clamp(-144.0, 144.0);
    final margin = math.min(136.0, view.width * .25);
    final x = (at.dx + lead).clamp(view.left + margin, view.right - margin);
    var center = Offset(x, math.max(at.dy - 179, top));
    // 纸鹤画在地形后。触发时挑一块开阔处，避免落在雨棚、浮台里面。
    for (final rise in const [0.0, 80.0, 144.0]) {
      final target = Offset(x, math.max(center.dy - rise, top));
      final space = Rect.fromCenter(
        center: target,
        width: 210 * _scale,
        height: 88 * _scale,
      );
      if (!game.terrain.any((tile) => space.overlaps(tile.rect)) &&
          !game.stagePlatforms.any((p) => p.solid && space.overlaps(p.rect))) {
        center = target;
        break;
      }
      if (target.dy == top) break;
    }
    _nextBurst = _clock + _Cue.duet.duration + _Cue.flower.duration;
    _emit(_Cue.duet, center);
    _emit(_Cue.flower, center, delay: _Cue.duet.duration);
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p.dead || p.reachedGoal || _last == null) return;
    final view = game.camera.visibleWorldRect;
    if (!view.isFinite || view.isEmpty) return;
    final stage = finale.power.stage;
    final lit = stage == LoveStage.airborne || stage == LoveStage.dance;
    // 心跳同频与花开有信各自占用主画面，普通装饰不争抢视线。
    if (finale.active) {
      finale.paintBackdrop(canvas, view);
      return;
    }
    if (lit || stage == LoveStage.landing) return;
    _sky.paint(canvas, view, _clock, _energy);
    final bounds = view.inflate(105);
    // 同一位置只显示最近的反馈。延迟中的光点不会遮住已经出现的那一拍。
    var visible = 0;
    for (var i = _pulses.length - 1; i >= 0; i--) {
      final item = _pulses[i];
      if (_clock < item.born || !bounds.contains(item.at)) continue;
      final layer = 1 << item.cue.layer.index;
      if ((visible & layer) != 0) continue;
      visible |= layer;
      _drawPulse(canvas, item, view);
    }
  }

  // 广角手机下世界坐标会缩到 56%，只补偿装饰线和徽章，保留原碰撞尺寸。
  double get _scale => (.82 / game.camera.viewfinder.zoom).clamp(1.0, 1.32);

  void _drawPulse(Canvas c, _Pulse item, Rect view) {
    final t = (_clock - item.born) / item.cue.duration;
    c.save();
    if (item.cue.layer == _Layer.sky) {
      final top = view.top + view.height * _hudFraction;
      c.clipRect(Rect.fromLTRB(view.left, top, view.right, view.bottom));
    }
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
        _art.impact(c, t);
      case _Cue.salute:
        _art.glimmer(c, t);
      case _Cue.duet:
        _art.meet(c, t);
      case _Cue.flower:
        _art.flower(c, t);
    }
    c.restore();
  }

  @override
  void onRemove() {
    _reset();
    _sky.dispose();
    _art.dispose();
    super.onRemove();
  }
}
