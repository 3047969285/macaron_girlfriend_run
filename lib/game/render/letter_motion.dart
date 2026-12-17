import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/letter_wings.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';

/// 在玩家、怪物和拾取物背后绘制。只读游戏状态，不参与碰撞和计分。
class LetterMotion extends Component {
  LetterMotion(this.game, {this.onImpact}) : super(priority: 38);

  final void Function(Offset)? onImpact;
  bool reduceMotion = false;

  final MacaronGame game;
  late final _wings = LetterWings(game.songTheme);
  late final _silk = _Silk(game.songTheme, game.role);
  final _flowers = <({Offset at, double birth})>[];
  final _blossoms = <({Offset at, double birth})>[];
  LoveSilk? _petals;
  static const _wingTime = .8;
  static const _flowerTime = .62;
  double _clock = 0;
  double _takeoff = double.negativeInfinity;
  double _chargedUntil = 0;
  int _collected = 0;
  bool _cooling = false;
  Offset? _last;

  @visibleForTesting
  int get trailLength => _silk.samples.length;
  @visibleForTesting
  int get blooms => _flowers.length;
  @visibleForTesting
  bool get airborne => _clock - _takeoff < _wingTime;

  @override
  void onMount() {
    super.onMount();
    game.world.children.register<EnemyDeathVisual>();
    _collected = game.collected;
    _cooling = game.cooldownRatioOf(HeroSkill.airHop) > 0;
  }

  @override
  void onRemove() {
    _petals?.dispose();
    _petals = null;
    _blossoms.clear();
    super.onRemove();
  }

  @override
  void update(double dt) {
    if (dt <= 0 || game.userPaused) return;
    final p = game.player;
    _clock += dt.clamp(0.0, 1 / 30);
    final feet = p.position.toOffset();
    final cooling = game.cooldownRatioOf(HeroSkill.airHop) > 0;
    final takeoff = cooling && !_cooling;
    _cooling = cooling;
    final previous = _collected;
    _collected = game.collected;

    // 传送与重生两端不能连成横跨整屏的光线。
    final reset =
        p.dead ||
        p.reachedGoal ||
        _last != null && (feet - _last!).distanceSquared > 96 * 96;
    _last = reset ? null : feet;
    if (reset) {
      _blossoms.clear();
    } else {
      _impacts();
    }
    if (reset || reduceMotion) {
      _silk.samples.clear();
      _flowers.clear();
      _takeoff = double.negativeInfinity;
      _chargedUntil = 0;
      return;
    }
    if (takeoff) _takeoff = _clock;
    if (p.visuallyGrounded || p.flying || p.bridgeHanging) {
      _takeoff = double.negativeInfinity;
    }
    if (_collected > previous) {
      const interval = SongWorldTheme.rewardInterval;
      final reward = _collected ~/ interval > previous ~/ interval;
      _chargedUntil = math.max(_chargedUntil, _clock + (reward ? 1.5 : .48));
    }
    final speed = p.velocity;
    final moving = speed.x.abs() > 75 || speed.y.abs() > 110 || airborne;
    final back = feet.translate(0, p.visualLift - p.hitHeight * .45);
    _silk.follow(_clock, moving && !p.bridgeHanging ? back : null);
  }

  void _impacts() {
    _flowers.removeWhere((flower) => _clock - flower.birth >= _flowerTime);
    _blossoms.removeWhere((flower) => _clock - flower.birth >= _flowerTime);
    // 先于优先级 40 的消散动画更新，仅读取其第一帧。远程击败也能落在原处。
    for (final hit in game.world.children.query<EnemyDeathVisual>()) {
      if (hit.age != 0) continue;
      final at = hit.position.toOffset();
      if (hit.blossom) {
        // 保留每个被击中目标的原位，避开常规击杀大花朵和烟花的叠加。
        _blossoms.add((at: at.translate(0, -hit.height * .5), birth: _clock));
        continue;
      }
      if (reduceMotion) continue;
      if (_flowers.length == 3) _flowers.removeAt(0);
      onImpact?.call(at);
      _flowers.add((at: at, birth: _clock));
    }
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p.dead || p.reachedGoal) return;
    for (final flower in _blossoms) {
      final silk = _petals ??= LoveSilk(game.role);
      final t = reduceMotion ? 0.0 : (_clock - flower.birth) / _flowerTime;
      final gust = t * t;
      final at = flower.at.translate(26 * gust, -32 * t);
      silk.bloom(canvas, at, 21, 1, gust);
    }
    if (reduceMotion) return;
    final charge = ((_chargedUntil - _clock) * 3).clamp(0.0, 1.0);
    _silk.paint(canvas, _clock, charge);
    for (final flower in _flowers) {
      _wings.impact(canvas, flower.at, (_clock - flower.birth) / _flowerTime);
    }
    if (airborne) {
      _wings.unfold(
        canvas,
        p.position.toOffset(),
        (_clock - _takeoff) / _wingTime,
      );
    }
  }
}

typedef _Knot = ({Offset at, double born});

/// 沿真实轨迹取样。两缕绸带沿法线交织，尾端收尖，停步后从最早的点开始消退。
class _Silk {
  _Silk(SongWorldTheme theme, PlayerRole role)
    : _rose = Color.lerp(theme.light, switch (role) {
        PlayerRole.boyfriend => const Color(0xff1c88fc),
        PlayerRole.girlfriend => const Color(0xffff236c),
        PlayerRole.lumei => const Color(0xfff23986),
      }, .85)!,
      _gold = switch (role) {
        PlayerRole.boyfriend => const Color(0xff63f2ff),
        PlayerRole.girlfriend => const Color(0xffce93ff),
        PlayerRole.lumei => const Color(0xffffc134),
      };

  final Color _rose;
  final Color _gold;
  static const _ivory = Color(0xfffff8da);
  static const _life = .68;
  final samples = <_Knot>[];
  final _body = Path();
  final _seam = Path();
  final _edge = <Offset>[];
  final _paint = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _diamond = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.07, -.1, .68, 0)
    ..quadraticBezierTo(.07, .1, 0, 1)
    ..quadraticBezierTo(-.07, .1, -.68, 0)
    ..quadraticBezierTo(-.07, -.1, 0, -1);

  void follow(double now, Offset? back) {
    while (samples.isNotEmpty && now - samples.first.born >= _life) {
      samples.removeAt(0);
    }
    if (back == null) return;
    if (samples.isNotEmpty) {
      final last = samples.last;
      if (now - last.born > .12) samples.clear();
      if (now - last.born < .027 || (last.at - back).distanceSquared < 16) {
        return;
      }
    }
    if (samples.length == 24) samples.removeAt(0);
    samples.add((at: back, born: now));
  }

  void paint(Canvas c, double now, double charge) {
    if (samples.length < 3) return;
    final fade = (1 - (now - samples.last.born) / _life).clamp(0.0, 1.0);
    final alpha = fade * math.min(1.0, samples.length / 6);
    for (final side in const [-1.0, 1.0]) {
      _ribbon(now, side, charge);
      final tint = side < 0 ? _rose : _gold;
      _line
        ..strokeWidth = (side < 0 ? 22 : 14) * (1 + charge * .35)
        ..color = tint.withValues(alpha: alpha * .2);
      c.drawPath(_seam, _line);
      c.drawPath(_body, _paint..color = tint.withValues(alpha: alpha * .86));
      _line
        ..strokeWidth = side < 0 ? 2.1 : 1.3
        ..color = _ivory.withValues(alpha: alpha * (.74 + charge * .26));
      c.drawPath(_seam, _line);
    }
    _dust(c, now, alpha, charge);
  }

  void _ribbon(double now, double side, double charge) {
    _body.reset();
    _seam.reset();
    _edge.clear();
    for (var i = 0; i < samples.length; i++) {
      final sample = samples[i];
      final a = samples[i == 0 ? 0 : i - 1].at;
      final b = samples[i == samples.length - 1 ? i : i + 1].at;
      final d = b - a;
      final normal = Offset(-d.dy, d.dx) / math.max(1, d.distance);
      final age = (now - sample.born) / _life;
      final wave = math.sin(10 * age + now * 5);
      final sway = wave * (15 + 8 * charge) * side * math.min(1, age * 6);
      final mid = sample.at + normal * sway;
      final width = (side < 0 ? 8.4 : 5.2) * (1 - age) * (1 + charge * .46);
      final outer = mid + normal * width;
      if (i == 0) {
        _body.moveTo(outer.dx, outer.dy);
        _seam.moveTo(mid.dx, mid.dy);
      } else {
        _body.lineTo(outer.dx, outer.dy);
        _seam.lineTo(mid.dx, mid.dy);
      }
      _edge.add(mid - normal * width);
    }
    for (var i = _edge.length - 1; i >= 0; i--) {
      _body.lineTo(_edge[i].dx, _edge[i].dy);
    }
    _body.close();
  }

  void _dust(Canvas c, double now, double alpha, double charge) {
    for (final knot in samples) {
      final age = (now - knot.born) / _life;
      final seed = knot.born * 161;
      final shine = math.sin(math.pi * age);
      final glow = alpha * shine;
      final point = knot.at.translate(
        12 * age * math.sin(seed * .6),
        (13 + age * 26) * math.cos(seed) - age * 18,
      );
      final r = (2 + charge + 2 * math.sin(seed * .4)) * shine;
      c.drawCircle(
        point,
        r * 1.7,
        _paint..color = _gold.withValues(alpha: .4 * glow),
      );
      _paint.color = _ivory.withValues(alpha: glow);
      if (math.cos(seed * 2) > .25) {
        c.save();
        c.translate(point.dx, point.dy);
        c.rotate(age * 2);
        c.scale(r * 2.6);
        c.drawPath(_diamond, _paint);
        c.restore();
      } else {
        c.drawCircle(point, r * .7, _paint);
      }
    }
  }
}
