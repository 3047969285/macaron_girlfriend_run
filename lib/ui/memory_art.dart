import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';
import 'package:macaron_girlfriend_run/ui/neighbor_art.dart';
import 'package:macaron_girlfriend_run/ui/reunion_photo.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/story_vignette.dart';

/// 首张要亲手查看的物件和跑道上的是同一件。翻开后画面让给实景和回忆。
class MemoryArt extends StatelessWidget {
  const MemoryArt({
    super.key,
    required this.sequence,
    required this.card,
    required this.index,
    required this.onInspect,
    required this.small,
  });

  final MemorySequence sequence;
  final RunCard card;
  final int index;
  final VoidCallback onInspect;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final world = sequence.world;
    final illustration = card.illustration;
    final finalLetter = sequence.kind == MemoryKind.letter && world == 5;
    if (finalLetter && illustration != null) {
      return ReunionPhoto(page: illustration);
    }
    if (illustration != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        builder: (_, t, _) =>
            StoryVignette(world: world, page: illustration, progress: t),
      );
    }
    if (sequence.kind == MemoryKind.neighbor) {
      return NeighborArt(level: sequence.level, index: index);
    }
    final relic = StoryRelic(world, sequence.level);
    final fx = LoveEffects(world);
    final action = card.inspect;
    final shutter = finalLetter && action != null ? MemoryLens() : null;
    final art = RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? .54 : 0, end: still ? .54 : 1),
        duration: Duration(milliseconds: action != null ? 1300 : 2900),
        builder: (_, t, _) => CustomPaint(
          painter: shutter != null
              ? ShutterPainter(shutter, t)
              : _Light(relic, fx, t, card),
          size: Size.infinite,
        ),
      ),
    );
    if (action == null) return IgnorePointer(child: art);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 530),
        child: Column(
          children: [
            Expanded(child: _target(art, action)),
            _tag(action),
          ],
        ),
      ),
    );
  }

  Widget _target(Widget art, String action) => Semantics(
    button: true,
    label: action,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: const ValueKey('memory.relic'),
        onTap: onInspect,
        onHorizontalDragEnd: (event) => onInspect(),
        behavior: HitTestBehavior.opaque,
        child: art,
      ),
    ),
  );

  Widget _tag(String label) => TextButton.icon(
    onPressed: onInspect,
    icon: Icon(
      Icons.touch_app_outlined,
      size: small ? 16 : 22,
      color: const Color(0xffffd291),
    ),
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: const Color(0xeb281c2b),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xffe8c28f)),
        borderRadius: BorderRadius.circular(32),
      ),
      minimumSize: Size(48, small ? 38 : 52),
      padding: EdgeInsets.symmetric(horizontal: small ? 10 : 24),
    ),
    label: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: TextStyle(fontSize: small ? 13 : 18, letterSpacing: 1.4),
      ),
    ),
  );
}

class _Light extends CustomPainter {
  const _Light(this.relic, this.fx, this.time, this.card);
  final StoryRelic relic;
  final LoveEffects fx;
  final double time;
  final RunCard card;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 360;
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final waiting = card.inspect != null;
    if (waiting) {
      _orbit(canvas);
      relic.paint(canvas, width: 335, seconds: time, reveal: time * .68);
    } else if (card.speaker == '你' || card.speaker == '纸鸟捎来的话') {
      fx.reunion(canvas, Offset.zero, time * .76);
    } else if (card.speaker == '我') {
      fx.letter(canvas, Offset.zero, time * .72);
    } else {
      _glints(canvas);
    }
    canvas.restore();
  }

  void _orbit(Canvas c) {
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x99fff0be)
      ..strokeWidth = 1;
    c.drawCircle(Offset.zero, 143, rim);
    rim
      ..strokeWidth = 2.4
      ..color = const Color(0xfff8d38c);
    for (final side in [0, math.pi]) {
      c.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 150),
        side + time * .52,
        1.27,
        false,
        rim,
      );
    }
    _glints(c);
  }

  void _glints(Canvas canvas) {
    for (var i = 0; i < 26; i++) {
      final angle = i * 2.4 + .4 * time;
      final r = 89 + 67 * math.sin(i * 1.61);
      final x = r * math.cos(angle);
      final y = r * math.sin(angle) - time * 23;
      final light = (math.sin(time * 5 + i) * .5 + .5);
      canvas.drawCircle(
        Offset(x, y),
        1 + light * 3,
        Paint()..color = const Color(0xffffe8ad).withValues(alpha: light * .95),
      );
    }
  }

  @override
  bool shouldRepaint(_Light old) => old.time != time || old.card != card;
}
