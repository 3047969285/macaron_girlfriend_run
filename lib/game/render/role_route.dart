import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/role_route_art.dart';
import 'package:macaron_girlfriend_run/game/render/role_route_plan.dart';

/// 上层支路是可选的，每一组三个落点。只挂在当前游戏，不写入相册或选关存档。
class RoleRoute extends Component {
  RoleRoute(this.game) : super(priority: 14);

  final MacaronGame game;
  bool reduceMotion = false;
  final _steps = <_RouteDeck>[];
  final _tokens = <Offset>[];
  final _claimed = <int>{};
  late RoleRouteArt _art;
  double _age = 0;

  int get claimed => _claimed.length;

  @override
  void onMount() {
    super.onMount();
    _art = RoleRouteArt(game.role, game.songTheme.light);
    final plan = RoleRoutePlan(game.level, game.role);
    for (final path in plan.decks()) {
      for (final point in path) {
        _steps.add(_RouteDeck(this, _steps.length, point));
      }
    }
    if (_steps.isEmpty) _tokens.addAll(plan.keepsakes());
    // 与原机关走同一落脚判定。可见性及美术由这里统一管理，不重复挂进世界。
    game.stagePlatforms.addAll(_steps);
  }

  @override
  void onRemove() {
    game.stagePlatforms.removeWhere(_steps.contains);
    _steps.clear();
    _tokens.clear();
    _claimed.clear();
    _art.dispose();
    super.onRemove();
  }

  @override
  void update(double dt) {
    final p = game.player;
    if (dt <= 0 || game.userPaused || p.dead || p.reachedGoal) return;
    if (!reduceMotion) _age += math.min(dt, 1 / 30);
    if (_tokens.isEmpty) return;
    final center = Offset(p.x, p.y - p.hitHeight * .5);
    for (var i = 0; i < _tokens.length; i++) {
      final at = _tokens[i];
      if ((center - at).distanceSquared < 54 * 54) _claim(i, at);
    }
  }

  void _claim(int index, Offset marker) {
    if (!_claimed.add(index)) return;
    final first = index ~/ 3 * 3;
    var count = 0;
    for (var i = first; i < first + 3; i++) {
      if (_claimed.contains(i)) count++;
    }
    final notes = switch (game.role) {
      PlayerRole.boyfriend => const [
        AudioCue.postcardRe,
        AudioCue.postcardMi,
        AudioCue.postcardLa,
      ],
      PlayerRole.girlfriend => const [
        AudioCue.postcardDo,
        AudioCue.postcardSol,
        AudioCue.postcardLa,
      ],
      PlayerRole.lumei => const [
        AudioCue.postcardSol,
        AudioCue.postcardMi,
        AudioCue.postcardLa,
      ],
    };
    AudioService.instance.collectNote(notes[count - 1]);
    final at = Vector2(marker.dx, marker.dy);
    if (!reduceMotion) game.fx.coinSparkle(at);
    final label = switch (game.role) {
      PlayerRole.boyfriend => '信送到了',
      PlayerRole.girlfriend => '花开了',
      PlayerRole.lumei => '接住星星',
    };
    final completed = count == 3;
    const bonus = 3 * GameConstants.coinScore;
    if (completed) game.score += bonus;
    final text = completed ? '$label +$bonus' : '$count / 3';
    game.fx.heroCallout(text, at - Vector2(0, 68));
  }

  @override
  void render(Canvas canvas) {
    final view = game.camera.visibleWorldRect.inflate(116);
    for (final step in _steps) {
      final top = step.rect.topCenter;
      if (!view.contains(top)) continue;
      _art.platform(canvas, top, open: step.open);
      _showToken(canvas, step.index, top.translate(0, -48), step.open);
    }
    for (var i = 0; i < _tokens.length; i++) {
      final at = _tokens[i];
      if (view.contains(at)) _showToken(canvas, i, at, true);
    }
  }

  void _showToken(Canvas c, int i, Offset at, bool open) {
    if (_claimed.contains(i)) return;
    _art.charm(c, at, reduceMotion ? 0 : _age * 2.8 + i, open: open);
  }
}

class _RouteDeck extends StagePlatform {
  _RouteDeck(this.route, this.index, Offset start)
    : super(
        position: Vector2(start.dx, start.dy),
        tiles: 2,
        kind: StagePlatformKind.oneWay,
      );

  final RoleRoute route;
  final int index;
  bool get _last => index % 3 == 2;
  // 主路跳落时可能穿过支路中段。踩到入口才铺开这一组，花径再逐朵开放。
  bool get open {
    final first = index ~/ 3 * 3;
    if (index == first) return true;
    final previous = route.game.role == PlayerRole.girlfriend
        ? index - 1
        : first;
    return route._claimed.contains(previous);
  }

  @override
  void step(
    double dt, {
    bool lowering = false,
    bool nudge = false,
    double balance = 0,
  }) {
    final game = route.game;
    final p = game.player;
    // 按下可回原路，飞行载具与下砸不被新平台截住。
    solid =
        open &&
        !game.downPressed &&
        !game.duckPressed &&
        !p.pounding &&
        !p.flying &&
        !p.isDriving;
    carriedDx = 0;
    if (game.role != PlayerRole.boyfriend ||
        _last ||
        !route._claimed.contains(index)) {
      return;
    }
    final previous = x;
    x = math.min(origin.x + 2 * GameConstants.tileSize, x + 116 * dt);
    carriedDx = x - previous;
  }

  @override
  void noteLanding(double dt) {
    final game = route.game;
    final p = game.player;
    if (!solid ||
        game.userPaused ||
        p.dead ||
        p.reachedGoal ||
        route._claimed.contains(index)) {
      return;
    }
    route._claim(index, rect.topCenter.translate(0, -48));
    // 第一次顺着糖星跑才回弹。原地、回头和已点亮的落点都能正常站立。
    if (game.role == PlayerRole.lumei &&
        !_last &&
        game.rightPressed &&
        !game.leftPressed &&
        !p.skillDashing &&
        p.velocity.x > 0) {
      // 快跑和慢跑的水平速度不同。按到下一颗星的时间反推起跳速度，
      // 使用游戏每帧先加重力、再移动的顺序，方向仍由玩家控制。
      final next = route._steps[index + 1].rect.topCenter;
      final flight = ((next.dx - p.x) / p.velocity.x).clamp(.30, .55);
      final fall = (next.dy - y) / flight;
      p.velocity.y = fall - GameConstants.gravity * (flight + dt) * .5;
      p.onGround = false;
      p.coyoteTimer = 0;
    }
  }
}
