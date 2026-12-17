import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/love_crescendo.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';
import 'package:macaron_girlfriend_run/game/render/love_wings.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 光迹沿实际飞行位置铺开，展翅和舞步都不会影响角色碰撞体。
class LoveAura {
  LoveAura(this.power);
  final LovePower power;
  bool reduceMotion = false;
  PlayerRole get _role => power.game.role;
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _trail = <Offset>[];
  double _sample = 0;
  TextPainter? _caption;
  String? _words;
  late final _crescendo = LoveCrescendo(_role);
  LoveSilk get _silk => _crescendo.silk;
  LoveWings? _wings;
  final _wash = Paint();
  Picture? _stillHeart;
  Size _stillSize = Size.zero;

  static final _heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-18, -3, -6, -13, 0, -5)
    ..cubicTo(6, -13, 18, -3, 0, 7);

  void dispose() {
    _stillHeart?.dispose();
    _wings?.dispose();
    _crescendo.dispose();
    _caption?.dispose();
    _wash.shader?.dispose();
  }

  void update(double dt) {
    if (power.stage != LoveStage.airborne || reduceMotion) {
      _trail.clear();
      _sample = 0;
      return;
    }
    _sample += dt;
    if (_sample < .023) return;
    _sample %= .023;
    if (_trail.length >= 19) _trail.removeAt(0);
    _trail.add(power.game.player.position.toOffset());
  }

  void paint(Canvas c, Offset at) {
    final stage = power.stage;
    final t = power.age;
    if (stage == LoveStage.running && power.hearts == 0) return;
    if (!reduceMotion && _trail.length > 1) _ribbons(c);
    if (stage == LoveStage.longing) {
      final camera =
          CameraComponent.currentCamera ??
          (power.game.levelReady ? power.game.camera : null);
      final view = camera?.visibleWorldRect;
      if (view != null && view.isFinite && !view.isEmpty) {
        if (reduceMotion) {
          _paintStillHeart(c, view);
        } else {
          _crescendo.paintFinale(c, view, t);
        }
        return;
      }
    }
    c.save();
    c.translate(at.dx, at.dy);
    final h = _role == PlayerRole.lumei ? 104.0 : 133.0;
    switch (stage) {
      case LoveStage.running:
        for (var i = 0; i < power.hearts; i++) {
          _heartLight(c, 20 * (i - (power.hearts - 1) / 2), -h);
        }
      case LoveStage.dance:
        _crescendo.dance(c, reduceMotion ? .52 : t / _role.danceLength);
        _say(c, '爱的力量', -h - 28);
      case LoveStage.airborne:
        _wings ??= LoveWings(_role, _silk);
        _wings!.paint(c, t, h, still: reduceMotion);
        _say(c, power.steeringFlight ? _role.moveName : '贴地展翼', -h - 30);
      case LoveStage.landing:
        if (!reduceMotion && t < .58) _fallingPetals(c, t / .58);
      case LoveStage.longing:
        _heartLight(c, 0, -h - 44);
        _say(c, '恋语花散', -h - 12);
    }
    c.restore();
  }

  // 轻柔模式不必逐帧重新计算花瓣和曲线，镜头大小改变时才重录绘制指令。
  void _paintStillHeart(Canvas c, Rect view) {
    if (_stillHeart == null ||
        (_stillSize.width - view.width).abs() > .01 ||
        (_stillSize.height - view.height).abs() > .01) {
      _stillHeart?.dispose();
      _stillSize = view.size;
      final recorder = PictureRecorder();
      _crescendo.paintFinale(
        Canvas(recorder),
        Offset.zero & _stillSize,
        LovePower.bloomTime,
      );
      _stillHeart = recorder.endRecording();
    }
    c.save();
    c.translate(view.left, view.top);
    c.drawPicture(_stillHeart!);
    c.restore();
  }

  void _heartLight(Canvas c, double x, double y) {
    c.save();
    c.translate(x, y);
    c.scale(.83);
    _silk.halo(c, Offset.zero, 19, .8);
    c.drawPath(_heart, _fill..color = _silk.shade);
    c.drawPath(
      _heart,
      _stroke
        ..color = LoveSilk.ivory
        ..strokeWidth = 1.6,
    );
    c.restore();
  }

  void _say(Canvas canvas, String words, double y) {
    if (_words != words) {
      _words = words;
      _caption?.dispose();
      _caption = TextPainter(
        text: TextSpan(
          text: words,
          style: const TextStyle(
            color: LoveSilk.ivory,
            fontFamily: MacaronColors.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 19,
            letterSpacing: 3,
            shadows: [
              Shadow(
                color: Color(0xff351e39),
                blurRadius: 3,
                offset: Offset(0, 1.5),
              ),
              Shadow(color: Color(0xd725182c), blurRadius: 8),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    final label = _caption!;
    _wash.shader ??= Gradient.radial(
      Offset.zero,
      1,
      const [Color(0xb5321b32), Color(0x86321b32), Color(0x00321b32)],
      const [0, .45, 1],
    );
    canvas.save();
    canvas.translate(0, y);
    canvas.scale(label.width * .93, 28);
    canvas.drawCircle(Offset.zero, 1, _wash);
    canvas.restore();
    label.paint(canvas, Offset(-label.width / 2, y - label.height / 2));
  }

  void _fallingPetals(Canvas c, double t) {
    for (var i = 0; i < 11; i++) {
      final point = Offset(
        (75 + 32 * t + i * 4) * math.cos(i * 3.39),
        -103 + 34 * math.sin(i * 2) + 68 * t * t,
      );
      _silk.petal(c, point, 8.5, i + t, math.sin(3 * t + i), 1 - t);
    }
  }

  void _ribbons(Canvas c) {
    for (final strand in const [-1.0, 1.0]) {
      Offset? last;
      for (var i = 0; i < _trail.length; i++) {
        final f = (i + 1) / _trail.length;
        final y = strand * math.sin(i * .34 + power.age * 4) * 12;
        final here = _trail[i].translate(0, y - 32);
        if (last != null) {
          _stroke
            ..strokeWidth = 11 * f
            ..color = _silk.color.withValues(alpha: f * .23);
          c.drawLine(last, here, _stroke);
          _stroke
            ..strokeWidth = 1.95 * f
            ..color = LoveSilk.ivory.withValues(alpha: f * .83);
          c.drawLine(last, here, _stroke);
        }
        last = here;
      }
    }
  }
}
