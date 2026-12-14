import 'dart:async';

import 'package:flame/game.dart';
// Flame 1.38 没有公开的独立重绘限速入口。在此适配，不改 GameWidget 生命周期。
// ignore: implementation_imports
import 'package:flame/src/game/game_render_box.dart';
import 'package:flutter/rendering.dart';

/// 保留每次浏览器供帧的游戏 update，只按需令 Flame 图层重绘。
mixin VisualFramePacing on FlameGame {
  static final _pacedLoops = Expando<bool>();

  int get renderFrameLimit;

  @override
  void attach(PipelineOwner owner, GameRenderBox gameRenderBox) {
    super.attach(owner, gameRenderBox);
    final limit = renderFrameLimit;
    if (limit <= 0) return;
    final pacing = RenderCadence(limit);
    // Flame 在 game.attach 返回后才安好 GameLoop。让初始布局完成，再接入。
    scheduleMicrotask(() {
      final loop = gameRenderBox.gameLoop;
      if (!gameRenderBox.attached ||
          !identical(gameRenderBox.game, this) ||
          loop == null ||
          _pacedLoops[loop] == true) {
        return;
      }
      _pacedLoops[loop] = true;
      final updateAndPaint = loop.callback;
      loop.callback = (dt) {
        if (pacing.shouldPaint(dt)) {
          updateAndPaint(dt);
        } else {
          update(dt);
        }
      };
    });
  }
}

/// 以供帧时间判断是否重画。补偿小幅时钟抖动，不累计后台卡顿的欠帧。
class RenderCadence {
  RenderCadence(this.framesPerSecond) : assert(framesPerSecond > 0);

  final int framesPerSecond;
  double _credit = 0;
  bool _first = true;

  bool shouldPaint(double dt) {
    if (_first || dt <= 0 || dt > .1) {
      _first = false;
      _credit = 0;
      return true;
    }
    _credit += dt * framesPerSecond;
    // 接近到期时可提前 0.65ms，并保留余量，避免 60Hz/120Hz 因微秒取整掉帧。
    if (_credit < 1 - .00065 * framesPerSecond) return false;
    _credit -= _credit >= 1 ? _credit.floor() : 1;
    return true;
  }
}
