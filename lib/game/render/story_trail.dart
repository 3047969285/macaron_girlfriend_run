import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart'
    show TextPainter, TextSpan, TextStyle, FontWeight;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 故事物件放在跑道上空。第一处错过后，在关卡中段还可以再接一次。
/// 只观察角色的位置，不增加碰撞体，也不改变关卡的糖果、伤害和跳跃。
class StoryTrail extends Component {
  StoryTrail(this.game, {this.onCatch}) : super(priority: 23);

  final void Function(Offset)? onCatch;

  final MacaronGame game;
  late final _art = StoryRelic(game.worldIndex, game.levelIndex);
  late final _sites = StorySites.forLevel(game.level);
  late final _hint = _jumpHint();
  double _seconds = 0;
  double _caughtAt = 0;
  Offset? _found;
  bool passed = false;

  /// 局内可阅读的时间独立于关卡倒计时，机关扣秒和道具加时不改变翻卡速度。
  double get elapsed => _seconds;

  bool get caught => _found != null;

  @override
  void update(double dt) {
    final p = game.player;
    if (dt <= 0 || game.userPaused || p.dead || p.reachedGoal) return;
    _seconds += math.min(dt, 1 / 30);
    if (caught) return;
    if (p.x >= _sites.first.dx) passed = true;
    if (p.onGround || p.bridgeHanging) return;
    final center = Offset(p.x, p.y - p.hitHeight / 2);
    for (final site in _sites) {
      final gap = center - site;
      if (gap.dx.abs() <= 66 && gap.dy.abs() <= 84) {
        _found = site;
        _caughtAt = _seconds;
        onCatch?.call(site);
        passed = true;
        break;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (game.player.dead || game.player.reachedGoal) return;
    if (_found case final site?) {
      final t = (_seconds - _caughtAt) / 1.16;
      if (t < 1) _unfold(canvas, site, t);
      return;
    }
    final view = game.camera.visibleWorldRect.inflate(96);
    for (final site in _sites) {
      if (!view.contains(site)) continue;
      canvas.save();
      canvas.translate(site.dx, site.dy + 5 * math.sin(_seconds * 2.8));
      _art.paint(canvas, width: 122, seconds: _seconds, reveal: 0);
      _drawHint(canvas);
      canvas.restore();
    }
  }

  void _unfold(Canvas canvas, Offset site, double t) {
    final p = game.player;
    final end = Offset(p.x, p.y - p.hitHeight - 38);
    // 先在拾取处展开，在角色上方收拢，避免跨传送点拉出飞行轨迹。
    if ((end - site).distanceSquared > 720 * 720) return;
    final k = ((t - .21) / .79).clamp(0.0, 1.0);
    final center = Offset.lerp(site, end, k)!;
    final arc = math.sin(math.pi * t);
    canvas.save();
    canvas.translate(center.dx, center.dy - arc * 78);
    _art.paint(
      canvas,
      width: (122 + 48 * arc) * (1 - k * k * k),
      seconds: _seconds,
      reveal: (t * 1.6).clamp(0, 1),
    );
    canvas.restore();
  }

  TextPainter _jumpHint() => TextPainter(
    text: const TextSpan(
      text: '跳起接信',
      style: TextStyle(
        fontFamily: MacaronColors.fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
        color: Color(0xfffff5d5),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _drawHint(Canvas c) {
    final y = 46 + 3 * math.sin(_seconds * 5);
    final label = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, y),
        width: _hint.width + 24,
        height: _hint.height + 5,
      ),
      const Radius.circular(18),
    );
    c.drawRRect(label, Paint()..color = const Color(0xdf452038));
    c.drawRRect(
      label,
      Paint()
        ..color = const Color(0xffffda8e)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _hint.paint(c, Offset(-_hint.width / 2, y - _hint.height / 2));
  }

  @override
  void onRemove() {
    _hint.dispose();
    super.onRemove();
  }
}

/// 从起跑区和中段的落脚点中选择净空较多的位置。只在关卡加载时查图。
abstract final class StorySites {
  static const _tile = GameConstants.tileSize;

  static List<Offset> forLevel(LevelData level) {
    final second = (level.width * .52).round();
    return [_choose(level, 8, 4), _choose(level, second, 18)];
  }

  static Offset _choose(LevelData level, int target, int range) {
    final floor = level.height - 2;
    var best = double.infinity;
    var result = Offset((target + .5) * _tile, (floor - 3.8) * _tile);
    for (var x = target - range; x <= target + range; x++) {
      if (x < 4 || x >= level.width - 3) continue;
      if (level.tileAt(x, floor) != '#') continue;
      final penalty = (x - target).abs().toDouble() + (x < 7 ? 4 : 0);
      if (penalty >= best) continue;
      final score = penalty + _obstacles(level, x, floor);
      if (score >= best) continue;
      best = score;
      result = Offset((x + .5) * _tile, (floor - 3.8) * _tile);
    }
    return result;
  }

  static int _obstacles(LevelData level, int x, int floor) {
    var cost = 0;
    // 起跳也需要净空，避免把线索放在低平台后、逼玩家顶着平台跳。
    for (var c = x - 3; c <= x + 1; c++) {
      if (level.tileAt(c, floor) != '#') cost += 16;
      for (var y = floor - 5; y < floor - 1; y++) {
        final tile = level.tileAt(c, y);
        if (tile == '.' || tile == ' ') continue;
        if (c < x - 1 && tile != '=' && tile != '?' && tile != '#') continue;
        cost += tile == 'C' ? 3 : 8;
      }
    }
    return cost;
  }
}
