import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

part 'holiday_fir.dart';

/// 雪和灯经过一阵微风后静下来，换人时再动。静态松枝不随动画重绘。
class HolidayCover extends StatefulWidget {
  const HolidayCover({super.key, required this.runner});
  final PlayerRole runner;

  @override
  State<HolidayCover> createState() => _HolidayCoverState();
}

class _HolidayCoverState extends State<HolidayCover>
    with SingleTickerProviderStateMixin {
  late final _wind = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wind.value = 1;
    } else if (!_wind.isAnimating) {
      _wind.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(HolidayCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.runner != oldWidget.runner &&
        !MediaQuery.disableAnimationsOf(context)) {
      _wind.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
          child: CustomPaint(painter: _StreetTree(), isComplex: true),
        ),
        RepaintBoundary(child: CustomPaint(painter: _Breeze(_wind))),
      ],
    ),
  );
}

class _StreetTree extends CustomPainter {
  const _StreetTree();

  static void place(Canvas c, Size s) {
    final tall = s.height / s.width > .76;
    final height = math.min(s.height * .67, s.width * .464);
    c.translate(
      s.width * (tall ? .56 : .55),
      s.height * (tall ? .745 : .806) - height,
    );
    c.scale(height / 400);
  }

  @override
  void paint(Canvas c, Size s) {
    c.save();
    place(c, s);
    _Fir().paint(c);
    c.restore();
    final u = s.height / 540;
    // 悬挂在店檐间，避开左右的标题与相册。
    final from = Offset(.23 * s.width, -16 * u);
    final to = Offset(.76 * s.width, -13 * u);
    final dips = 61 * u;
    WinterLights.garland(c, from, to, dips, 22, 2.6 * u);
    for (final t in const [.21, .29, .76, .83]) {
      final knot = WinterLights.cable(from, to, dips, t);
      final length = (t == .21 || t == .76 ? 34 : 21) * u;
      final end = knot.translate(0, length);
      c.drawLine(
        knot,
        end,
        Paint()
          ..color = const Color(0xb3edcb80)
          ..strokeWidth = u,
      );
      if (t == .21 || t == .76) {
        WinterLights.star(c, end, 8.7 * u);
      } else {
        WinterLights.snowflake(c, end, 6.8 * u, .54, .98);
      }
    }
  }

  @override
  bool shouldRepaint(_StreetTree oldDelegate) => false;
}

class _Breeze extends CustomPainter {
  _Breeze(this.progress) : super(repaint: progress);
  final Animation<double> progress;
  @override
  void paint(Canvas c, Size s) {
    final time = 14 * progress.value;
    WinterLights.snow(c, s, time, cover: true);
    c.save();
    _StreetTree.place(c, s);
    final beat = math.sin(time * 2.5);
    WinterLights.glow(c, _Fir.crown, 52 + 8 * beat, .38);
    WinterLights.glint(c, _Fir.crown, 10 + 4 * beat, .55);
    for (var i = 0; i < 20; i++) {
      final y = 61 + i * 14.36;
      final x = (y - 30) * .31 * math.cos(i * 2.4);
      final light = math.max(0.0, math.cos(time * 2.8 - i * 1.96));
      final p = Offset(x, y);
      WinterLights.glow(c, p, 11 + 7 * light, .54 + .44 * light);
      WinterLights.glint(c, p, 7 * light, light * .95);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Breeze oldDelegate) => progress != oldDelegate.progress;
}
