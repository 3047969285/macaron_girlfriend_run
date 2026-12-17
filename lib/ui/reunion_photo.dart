import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';

/// 按快门前后的六件信物共用轨道，在两张卡的交界处连成一次曝光。
class MemoryLens {
  final camera = StoryRelic(5, 5);
  final photo = StoryRelic(5, 10);
  final street = StoryRelic(5, 0);
  final objects = [
    for (var song = 0; song < 6; song++) StoryRelic(song, song == 4 ? 1 : 0),
  ];

  void gather(Canvas c, double openness) {
    if (openness <= .01) return;
    final radius = 124 * openness;
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = const Color(0xabffd68f);
    c.drawCircle(Offset.zero, radius, gold);
    for (final (i, object) in objects.indexed) {
      final angle = (i - 1.5) * math.pi / 3 + (1 - openness) * .52;
      c.save();
      c.translate(radius * math.cos(angle), radius * math.sin(angle));
      object.paint(c, width: 93 * openness, seconds: openness, reveal: .8);
      c.restore();
    }
  }
}

class ShutterPainter extends CustomPainter {
  const ShutterPainter(this.lens, this.t);
  final MemoryLens lens;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 360);
    lens.gather(canvas, .9 + .1 * Curves.easeOut.transform(t));
    lens.camera.paint(canvas, width: 191, seconds: t, reveal: t);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ShutterPainter old) => old.t != t;
}

class ReunionPhoto extends StatelessWidget {
  const ReunionPhoto({super.key, required this.page});
  final int page;

  @override
  Widget build(BuildContext context) {
    final lens = MemoryLens();
    final still = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1040),
        builder: (_, t, _) =>
            CustomPaint(size: Size.infinite, painter: _Develop(lens, page, t)),
      ),
    );
  }
}

class _Develop extends CustomPainter {
  const _Develop(this.lens, this.page, this.t);
  final MemoryLens lens;
  final int page;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 360);
    if (page == 0) {
      lens.gather(c, 1 - Curves.easeIn.transform((t * 2.5).clamp(0, 1)));
      final light = Curves.easeOut.transform(((t - .21) * 1.6).clamp(0, 1));
      lens.photo.paint(c, width: 330 * light, seconds: t, reveal: light);
    } else if (page == 1) {
      lens.street.paint(c, width: 286, seconds: t, reveal: .5 + t * .5);
    } else {
      _prints(c);
    }
    c.restore();
  }

  void _prints(Canvas c) {
    c.save();
    c.translate(-76, -27);
    c.rotate(-.135);
    lens.objects.first.paint(c, width: 239, seconds: t, reveal: 1);
    c.restore();
    final toward = Curves.easeOutCubic.transform(t);
    c.translate(74 + 30 * (1 - toward), 31 + 46 * (1 - toward));
    c.rotate(.23 - .08 * toward);
    lens.photo.paint(c, width: 263, seconds: t, reveal: toward);
  }

  @override
  bool shouldRepaint(_Develop old) => old.t != t || old.page != page;
}
