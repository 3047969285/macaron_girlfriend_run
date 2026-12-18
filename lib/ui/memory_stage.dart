import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/memory_art.dart';
import 'package:macaron_girlfriend_run/ui/partner_art.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

const _snow = Keepsake.paper;
const _ink = Keepsake.ink;

/// 画面铺满横屏。左侧预留给对白，右侧的实物是调查目标。
class MemoryStage extends StatelessWidget {
  const MemoryStage({
    super.key,
    required this.sequence,
    required this.card,
    required this.index,
    required this.count,
    required this.turn,
    required this.onInspect,
    required this.onNext,
    required this.onChoose,
    required this.onClose,
    this.voiceControl,
    required this.last,
    required this.finishing,
  });

  final MemorySequence sequence;
  final RunCard card;
  final int index, count;
  final Animation<double> turn;
  final VoidCallback onInspect, onNext, onClose;
  final ValueChanged<bool> onChoose;
  final bool last, finishing;
  final Widget? voiceControl;
  bool get _normal => card.choice == null && card.inspect == null;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.35,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _normal ? onNext : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Scenery(sequence: sequence),
          if (card.portrait case final portrait?)
            PartnerArt(frame: portrait, world: sequence.world, turn: turn),
          SafeArea(
            child: LayoutBuilder(
              builder: (_, bounds) {
                final short = bounds.maxHeight < 420;
                final pad =
                    bounds.maxWidth * (bounds.maxWidth < 960 ? .045 : .075);
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    short ? 2 : bounds.maxHeight * .036,
                    pad,
                    short ? 6 : bounds.maxHeight * .055,
                  ),
                  child: Column(
                    children: [
                      _heading(context, short),
                      Expanded(child: _content(short)),
                      _footer(short),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _heading(BuildContext context, bool small) {
    final song = SongProfile.of(sequence.world).title;
    final place = LevelNames.of(sequence.world, sequence.level);
    return Row(
      children: [
        IconButton(
          tooltip: '离开本关',
          color: _snow,
          onPressed: onClose,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        Expanded(
          child: Text(
            '$song   ·   $place',
            style: TextStyle(
              fontSize: small ? 13 : 16,
              letterSpacing: 1.3,
              color: _snow,
            ),
          ),
        ),
        if (voiceControl case final control?) control,
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: Keepsake.motion(context, 200),
            curve: Curves.easeOutCubic,
            height: 4,
            width: i == index ? 20 : 4,
            margin: const EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              color: i <= index ? _snow : Colors.white38,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }

  Widget _art(bool small) {
    if (card.portrait != null) {
      final action = card.inspect;
      if (action == null) return const SizedBox.expand();
      return UnveilTarget(action: action, onInspect: onInspect, small: small);
    }
    return MemoryArt(
      key: ValueKey(index),
      sequence: sequence,
      card: card,
      index: index,
      onInspect: onInspect,
    );
  }

  Widget _content(bool small) {
    return LayoutBuilder(
      builder: (context, bounds) {
        // 以安全区内的可用宽度排字，给手机留够一行完整短句的空间。
        final textWidth = card.portrait == null ? 61 : 50;
        final fs = math
            .min(
              bounds.maxHeight * .108,
              math.max(22.0, bounds.maxWidth * .035),
            )
            .clamp(19.0, 32.0);
        return Row(
          children: [
            Expanded(flex: textWidth, child: _lines(context, fs)),
            SizedBox(width: bounds.maxWidth * .025),
            Expanded(flex: 100 - textWidth, child: _art(small)),
          ],
        );
      },
    );
  }

  String get _voice =>
      card.inspect != null &&
          card.portrait == null &&
          sequence.kind == MemoryKind.encounter
      ? StoryChapter.chapters[sequence.world].title
      : card.speaker;

  Widget _lines(BuildContext context, double fs) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final letter = sequence.kind == MemoryKind.letter && card.portrait == null;
    final text = SingleChildScrollView(
      key: ValueKey(index),
      primary: false,
      child: Semantics(liveRegion: true, child: _paragraph(fs, letter)),
    );
    return AnimatedBuilder(
      animation: turn,
      builder: (_, child) {
        final t = reduce ? 1.0 : Curves.easeOutCubic.transform(turn.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 9),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: letter ? _letter(text, fs) : text,
      ),
    );
  }

  Widget _paragraph(double fs, bool letter) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          if (letter) ...[BlossomSeal(size: fs), SizedBox(width: fs * .6)],
          Expanded(
            child: Text(
              _voice,
              style: Keepsake.serif.copyWith(
                fontSize: (fs * .8).clamp(16.0, 22.0),
                letterSpacing: 1.8,
                color: letter ? Keepsake.rose : Keepsake.blush,
              ),
            ),
          ),
        ],
      ),
      SizedBox(height: fs * .46),
      Text(
        card.text,
        style: TextStyle(
          color: letter ? _ink : _snow,
          height: 1.49,
          letterSpacing: .25,
          fontWeight: FontWeight.w500,
          fontSize: fs,
          shadows: letter
              ? null
              : const [Shadow(blurRadius: 3, color: Color(0xb2101b24))],
        ),
      ),
    ],
  );

  Widget _letter(Widget text, double fs) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: fs * .84, vertical: fs * .68),
    decoration: const BoxDecoration(
      color: Keepsake.paper,
      borderRadius: BorderRadius.all(Radius.circular(3)),
      boxShadow: [
        BoxShadow(
          color: Color(0x37171e28),
          blurRadius: 24,
          offset: Offset(2, 7),
        ),
      ],
    ),
    child: text,
  );

  Widget _footer(bool small) {
    final fork = card.choice;
    final size = small ? 17.0 : 19.0;
    if (fork != null) {
      return Row(
        children: [
          Expanded(child: _answer(1, fork.first.action, size)),
          SizedBox(width: small ? 12 : 22),
          Expanded(child: _answer(2, fork.second.action, size)),
        ],
      );
    }
    final action = card.inspect;
    final next = last ? (finishing ? '读完这一幕' : '回到跑道') : '继续';
    final unveiling = action != null && card.portrait != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (unveiling)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '轻触人物或向下滑动',
              style: TextStyle(fontSize: size, color: _snow),
            ),
          )
        else
          Flexible(
            child: TextButton(
              key: ValueKey(action == null ? 'memory.next' : 'memory.inspect'),
              style: TextButton.styleFrom(
                foregroundColor: action == null ? _snow : _ink,
                backgroundColor: action == null ? Colors.transparent : _snow,
                minimumSize: Size(94, small ? 44 : 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: EdgeInsets.symmetric(horizontal: small ? 16 : 22),
              ),
              onPressed: action == null ? onNext : onInspect,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action ?? next,
                      style: TextStyle(fontSize: size, letterSpacing: 1.2),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.east_rounded, size: size + 4),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _answer(int number, String text, double fs) => OutlinedButton(
    key: ValueKey('memory.path.$number'),
    onPressed: () => onChoose(number == 2),
    style: OutlinedButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: fs * .7, vertical: fs * .48),
      minimumSize: Size(0, fs * 2.8),
      side: const BorderSide(color: Color(0x9cfffaf1)),
      backgroundColor: const Color(0xdb17272e),
      foregroundColor: _snow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    ),
    child: Row(
      children: [
        Text(
          '0$number',
          style: TextStyle(
            fontSize: fs * .8,
            letterSpacing: 1.1,
            color: Keepsake.blush,
          ),
        ),
        SizedBox(width: fs * .6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: fs, height: 1.25, letterSpacing: .4),
          ),
        ),
      ],
    ),
  );
}

class _Scenery extends StatelessWidget {
  const _Scenery({required this.sequence});
  final MemorySequence sequence;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: playLandscape(
            sequence.world,
            sequence.level,
            View.of(context).physicalSize,
          ),
          fit: BoxFit.cover,
          alignment: const Alignment(.1, 0),
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: _ink),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [0, .56, .82, 1],
              colors: [
                Color(0xe5122027),
                Color(0xc1172831),
                Color(0x30242931),
                Color(0x3529383a),
              ],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, .22, .67, 1],
              colors: [
                Color(0x9b14232a),
                Colors.transparent,
                Colors.transparent,
                Color(0xbd101e26),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
