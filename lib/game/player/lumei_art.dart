import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';
import 'package:macaron_girlfriend_run/game/render/lumei_look.dart';

enum LumeiAction { idle, stride, jump, land, turn, brake }

class LumeiPose {
  const LumeiPose(this.action, [this.progress = 0]);

  final LumeiAction action;
  final double progress;
}

/// 从真实位移和脚底接触取样。不会反过来写入速度、朝向或碰撞盒。
class LumeiAnimator {
  double _strideDistance = 0;
  double _airTime = 0;
  double _landing = 0;
  double _turning = 0;
  double _braking = 0;
  bool? _right;
  bool _moved = false;

  static const _strideLength = 118.0;
  static const _landingDuration = .19;
  static const _turnDuration = .15;
  static const _brakeDuration = .16;

  void advance({
    required double dt,
    required double distance,
    required bool grounded,
    required bool running,
    required bool facingRight,
  }) {
    _landing = math.max(0, _landing - dt);
    _turning = math.max(0, _turning - dt);
    _braking = math.max(0, _braking - dt);
    final moved = grounded && running && distance.abs() > .15;
    if (!grounded) {
      _airTime += dt;
      _landing = _braking = _turning = 0;
    } else {
      if (_airTime > .055) _landing = _landingDuration;
      _airTime = 0;
      if (_right != null && _right != facingRight) {
        _turning = _turnDuration;
      } else if (!moved && _moved && _landing == 0) {
        _braking = _brakeDuration;
      }
    }
    if (moved) {
      _strideDistance = (_strideDistance + distance.abs()) % _strideLength;
      _braking = 0;
    }
    _moved = moved;
    _right = facingRight;
  }

  LumeiPose pose({
    required bool grounded,
    required double velocityY,
    required bool stride,
  }) {
    if (!grounded) {
      // 速度由向上过渡至向下；越过最高点时不切换、重头播另一帧。
      return LumeiPose(LumeiAction.jump, (0.5 + velocityY / 1320).clamp(0, 1));
    }
    if (_landing > 0 || _airTime > .055) {
      return LumeiPose(
        LumeiAction.land,
        _landing > 0 ? 1 - _landing / _landingDuration : 0,
      );
    }
    if (_turning > 0) {
      return LumeiPose(LumeiAction.turn, 1 - _turning / _turnDuration);
    }
    if (_braking > 0) {
      return LumeiPose(LumeiAction.brake, 1 - _braking / _brakeDuration);
    }
    if (stride && _moved) {
      return LumeiPose(LumeiAction.stride, _strideDistance / _strideLength);
    }
    return const LumeiPose(LumeiAction.idle);
  }
}

/// 顺序与图集一致。每格等比绘制，以脚底、悬挂时的手心对齐。
enum LumeiFrame {
  contact(90),
  push(87),
  stretch(78, lift: 12),
  plant(90),
  highKnee(87),
  bound(78, lift: 12),
  stand(91),
  crouch(73),
  rise(91),
  soar(84),
  fall(84),
  brace(83),
  wave(92),
  back(92),
  blush(90),
  smile(91),
  hang(102),
  turn(92),
  fly(66, lift: 14),
  slide(62),
  sit(77);

  const LumeiFrame(this.height, {this.lift = 0});
  final double height, lift;

  static const _spin = [wave, turn, back, turn, wave, blush];
  static LumeiFrame dance(int beat, double phase) => switch (beat) {
    1 => phase < .24 ? crouch : wave,
    2 => _spin[(phase * _spin.length).floor().clamp(0, _spin.length - 1)],
    _ =>
      phase < .15
          ? crouch
          : phase < .66
          ? hang
          : blush,
  };

  static LumeiFrame resolve(LumeiPose pose, bool blink) {
    final t = pose.progress;
    return switch (pose.action) {
      LumeiAction.idle => blink ? smile : stand,
      LumeiAction.stride => values[(t * 6).floor() % 6],
      LumeiAction.jump =>
        t < .35
            ? rise
            : t < .65
            ? soar
            : fall,
      LumeiAction.land =>
        t < .5
            ? crouch
            : t < .8
            ? brace
            : stand,
      LumeiAction.turn =>
        t < .32
            ? brace
            : t < .78
            ? turn
            : highKnee,
      LumeiAction.brake => t < .63 ? brace : stand,
    };
  }
}

abstract final class LumeiArt {
  static const asset = 'assets/character/loopy.webp';
  static const height = 91.0;
  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  static final _steps = GameSheet.character('loopy_steps');
  static bool get ready => _steps.image != null;
  static Future<void> preload() => _steps.load();

  static void draw(
    Canvas canvas, {
    required LumeiPose pose,
    required bool blink,
    LumeiFrame? frame,
    double clearance = double.infinity,
  }) {
    final image = _steps.image;
    if (image == null) {
      LumeiLook.paint(canvas, clearance: clearance);
      return;
    }
    final step = frame ?? LumeiFrame.resolve(pose, blink);
    final edge = image.width / 7;
    final x = step.index % 7 * edge;
    final y = step.index ~/ 7 * edge;
    // 脚底统一贴着格子下边，横向图按实际画高取景，滑行不会穿进地面。
    final content = switch (step) {
      LumeiFrame.fly => 155.0,
      LumeiFrame.slide => 170.0,
      _ => edge - 8,
    };
    final source = Rect.fromLTWH(x, y + edge - 4 - content, edge, content);
    final size = clearance.clamp(0.0, step.height);
    final width = size * edge / content;
    final dest = Rect.fromLTWH(-width / 2, -size - step.lift, width, size);
    canvas.drawImageRect(image, source, dest, _paint);
  }
}
