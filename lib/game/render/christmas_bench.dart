import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';
import 'package:macaron_girlfriend_run/game/render/santa_art.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

/// 与长椅共用街道坐标，坐在跑者身后。树顶的星只在打招呼时亮一次。
class ChristmasBench extends Component {
  ChristmasBench(this.game) : super(priority: 1);

  static const centerX = 8.6 * GameConstants.tileSize;
  static const treeBase = Offset(-109, -2);
  static const treeTip = Offset(0, -84);
  static const _duration = 1.8;

  final MacaronGame game;
  final _santa = SantaArt();
  late final _light = LightInk(game.role);
  late final _floor = (game.level.height - 2) * GameConstants.tileSize;
  late final _bounds = Rect.fromLTWH(centerX - 160, _floor - 233, 286, 238);
  double _clock = 0;
  double? _arrival;

  @override
  void update(double dt) {
    if (game.userPaused || !dt.isFinite || dt <= 0) return;
    final runner = game.player;
    if (runner.dead || runner.reachedGoal) return;
    _clock += math.min(dt, 1 / 30);
    final gap = centerX - runner.x;
    if (gap > 270) {
      _arrival = null;
    } else if (gap.abs() < 245) {
      _arrival ??= _clock;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!_bounds.overlaps(game.camera.visibleWorldRect)) return;
    final age = _clock - (_arrival ?? _clock);
    canvas.save();
    canvas.translate(centerX, _floor);
    if (age > .2 && age < 2.1) _passLight(canvas, (age - .2) / 1.9);
    _santa.paint(canvas, _clock, age / _duration);
    if (age > 0 && age < .76) {
      final t = age / .76;
      final light = math.sin(math.pi * t);
      final tip = treeBase + treeTip;
      _light.glow(canvas, tip, 45 * light, .74 * light);
      _light.spark(canvas, tip, 23 * light, light, .2 * t);
      for (var i = 0; i < 4; i++) {
        final at =
            tip + Offset.fromDirection(i * math.pi / 2 + .52, 10 + 35 * t);
        _light.spark(canvas, at, 6 * light, light, t);
      }
    }
    canvas.restore();
  }

  // 老人挥手时树上的星光沿弧线落进街灯，灯的暖色留到他放下手。
  void _passLight(Canvas c, double t) {
    const lamp = Offset(75, -143);
    final tip = treeBase + treeTip;
    final head = t * 1.68;
    for (var i = 0; i < 14; i++) {
      final k = head - i * .02;
      if (k < 0 || k > 1) continue;
      final p = WinterLights.cable(tip, lamp, -77, k);
      final a = 1 - i / 14;
      if (i == 0) {
        WinterLights.glint(c, p, 14, a);
        WinterLights.snowflake(c, p, 10, k * 3, a);
      } else {
        WinterLights.glow(
          c,
          p.translate(0, 3 * math.sin(12 * k + i)),
          8 * a,
          a,
        );
      }
    }
    final pulse = math.sin(math.pi * ((t - .52) / .48).clamp(0.0, 1.0));
    WinterLights.glow(c, lamp, 67 * pulse, pulse * .79);
    WinterLights.glint(c, lamp, 25 * pulse, pulse);
  }

  @override
  void onRemove() {
    _santa.dispose();
    _light.dispose();
    super.onRemove();
  }
}
