import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';
import 'package:macaron_girlfriend_run/ui/anniversary_print.dart';
import 'package:macaron_girlfriend_run/ui/neighbor_art.dart';
import 'package:macaron_girlfriend_run/ui/reunion_photo.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/story_vignette.dart';

/// 每段回忆从亲手查看一件旧物开始。翻开后画面让给实景和回忆。
class MemoryArt extends StatelessWidget {
  const MemoryArt({
    super.key,
    required this.sequence,
    required this.card,
    required this.index,
    required this.onInspect,
  });

  final MemorySequence sequence;
  final RunCard card;
  final int index;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final world = sequence.world;
    final illustration = card.illustration;
    if (card.image case final image?) {
      final inspect = card.inspect;
      final prints = StreetPrints(
        runner: sequence.runner,
        image: image,
        onInspect: inspect == null ? null : onInspect,
      );
      return inspect == null ? prints : Semantics(button: true, label: inspect, child: prints);
    }
    if (world == 0 &&
        sequence.level == 0 &&
        sequence.kind == MemoryKind.encounter) {
      final photo = AnniversaryPrint(page: index, runner: sequence.runner);
      final inspect = card.inspect;
      return inspect == null ? photo : _target(photo, inspect);
    }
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
      if (world == 0 && sequence.level == 0 && TreatArt.ready) {
        return _firstMessage(still);
      }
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
    return _target(art, action);
  }

  // 两件熟悉的道具先同时出现，回答时只留下选过的那一件。
  Widget _firstMessage(bool still) {
    final choosing = card.choice != null;
    final answer = index >= sequence.cards.length;
    final photo =
        answer && sequence.cards.last.choice?.first.answer == card.text;
    final item = photo ? Treat.photo : Treat.headphones;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 530),
      curve: Curves.easeOutCubic,
      builder: (_, t, _) => CustomPaint(
        size: Size.infinite,
        painter: _MessageArt(item, choosing, t),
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
      relic.paint(canvas, width: 292, seconds: time, reveal: time * .68);
    } else if (card.speaker == '你') {
      fx.reunion(canvas, Offset.zero, time * .76);
    } else if (card.speaker == '我') {
      fx.letter(canvas, Offset.zero, time * .72);
    } else {
      _glints(canvas);
    }
    canvas.restore();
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

class _MessageArt extends CustomPainter {
  const _MessageArt(this.item, this.choosing, this.progress);
  final Treat item;
  final bool choosing;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final extent = size.shortestSide * (choosing ? .61 : .79);
    final rise = (1 - progress) * extent * .1;
    final center = size.center(Offset(0, rise));
    if (choosing) {
      final shift = extent * .23;
      TreatArt.draw(
        canvas,
        Treat.photo,
        center.translate(-shift, -shift),
        extent,
        height: extent * 1.06,
      );
      TreatArt.draw(
        canvas,
        item,
        center.translate(shift, shift),
        extent,
        height: extent * 1.06,
      );
    } else {
      TreatArt.draw(canvas, item, center, extent, height: extent * 1.06);
    }
  }

  @override
  bool shouldRepaint(_MessageArt old) =>
      item != old.item || choosing != old.choosing || progress != old.progress;
}
