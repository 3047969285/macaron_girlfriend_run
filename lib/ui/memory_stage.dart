import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/memory_art.dart';
import 'package:macaron_girlfriend_run/ui/partner_art.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

const _gold = Color(0xffffde9e);
const _snow = Color(0xfffffaf2);
const _ink = Color(0xff28182a);
const _serif = TextStyle(
  fontFamily: 'LetterSerif',
  fontFamilyFallback: [MacaronColors.fontFamily, ...MacaronColors.fontFallback],
  fontWeight: FontWeight.w800,
  height: 1.56,
  letterSpacing: 1.1,
  color: _snow,
  shadows: [
    Shadow(blurRadius: 9, color: Color(0xad160e22), offset: Offset(0, 2)),
  ],
);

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
  bool get _normal => card.choice == null && card.inspect == null;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.22,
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
                final pad = bounds.maxWidth * (short ? .045 : .066);
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    short ? 0 : bounds.maxHeight * .036,
                    pad,
                    short ? 6 : bounds.maxHeight * .055,
                  ),
                  child: Column(
                    children: [
                      _heading(short),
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

  Widget _heading(bool small) {
    final world = sequence.world;
    final song = SongProfile.of(world).title;
    final place = LevelNames.of(world, sequence.level);
    return Row(
      children: [
        IconButton(
          tooltip: '离开本关',
          visualDensity: small ? VisualDensity.compact : VisualDensity.standard,
          color: _snow,
          onPressed: onClose,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$song   /   $place',
                style: _serif.copyWith(
                  fontSize: small ? 14 : 19,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${(index + 1).toString().padLeft(2, "0")}   /   ${count.toString().padLeft(2, "0")}',
          style: TextStyle(
            fontSize: small ? 12 : 15,
            color: _snow,
            letterSpacing: 1.3,
            shadows: _serif.shadows,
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
      small: small,
    );
  }

  Widget _content(bool small) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final textWidth = card.portrait == null ? 56 : 50;
        final fs = math
            .min(bounds.maxHeight * .089, bounds.maxWidth * .032)
            .clamp(small ? 14.0 : 17.0, 34.0);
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

  bool get _reply =>
      card.speaker == '你' ||
      card.speaker == '你的回信' ||
      (card.portrait != null && card.speaker != '我');
  String get _voice =>
      card.inspect != null &&
          card.portrait == null &&
          sequence.kind == MemoryKind.encounter
      ? StoryChapter.chapters[sequence.world].title
      : card.speaker;

  Widget _lines(BuildContext context, double fs) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: turn,
      builder: (_, child) {
        final t = reduce
            ? 1.0
            : Curves.easeOutCubic.transform((turn.value * 1.6).clamp(0, 1));
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 15),
            child: child,
          ),
        );
      },
      child: SingleChildScrollView(
        key: ValueKey(index),
        primary: false,
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: fs * 1.5,
                    height: 1.6,
                    color: _reply ? const Color(0xffffabb9) : _gold,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _voice,
                      style: _serif.copyWith(
                        fontSize: (fs * .76).clamp(13, 23),
                        letterSpacing: 3,
                        color: _reply ? const Color(0xffffc8cd) : _gold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: fs * .64),
              Text(card.text, style: _serif.copyWith(fontSize: fs)),
            ],
          ),
        ),
      ),
    );
  }

  String _hint(bool small) {
    if (card.portrait != null) return small ? '轻触或下滑' : '轻触人物  ·  向下滑动  ·  空格';
    return small ? '触碰发光的物件' : '点击物件  ·  空格调查';
  }

  Widget _footer(bool small) {
    final fork = card.choice;
    final size = small ? 13.0 : 17.0;
    if (fork != null) {
      return Row(
        children: [
          Expanded(child: _answer(1, fork.first.action, size)),
          SizedBox(width: small ? 10 : 24),
          Expanded(child: _answer(2, fork.second.action, size)),
        ],
      );
    }
    final label = last ? (finishing ? '读完这一幕' : '回到跑道') : '继续';
    return Row(
      children: [
        Expanded(child: _progress(small)),
        SizedBox(width: small ? 18 : 38),
        if (card.inspect == null)
          TextButton(
            key: const ValueKey('memory.next'),
            style: TextButton.styleFrom(
              foregroundColor: _snow,
              minimumSize: Size(90, small ? 42 : 56),
            ),
            onPressed: onNext,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: _serif.copyWith(fontSize: size, letterSpacing: 2),
                ),
                const SizedBox(width: 7),
                Icon(Icons.arrow_forward_rounded, size: size + 6, color: _gold),
              ],
            ),
          )
        else
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _hint(small),
                  style: _serif.copyWith(fontSize: size),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _progress(bool small) => SizedBox(
    height: small ? 39 : 54,
    child: Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: i == index ? 3 : 1.5,
              margin: const EdgeInsets.only(right: 5),
              color: i <= index ? _gold : Colors.white38,
            ),
          ),
      ],
    ),
  );

  Widget _answer(int number, String text, double fs) {
    return OutlinedButton(
      key: ValueKey('memory.path.$number'),
      onPressed: () => onChoose(number == 2),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: fs * .65, vertical: fs * .77),
        minimumSize: Size(0, fs * 3.25),
        side: const BorderSide(color: Color(0xd9ffe5b6)),
        backgroundColor: const Color(0xd02d1b2a),
        foregroundColor: _snow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Text(
              '0$number',
              style: _serif.copyWith(fontSize: fs * .85, color: _gold),
            ),
            SizedBox(width: fs),
            Text(text, style: _serif.copyWith(fontSize: fs)),
          ],
        ),
      ),
    );
  }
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
              stops: [0, .41, .77, 1],
              colors: [
                Color(0xe7150f1c),
                Color(0xbf1d1422),
                Color(0x33221920),
                Color(0x451b111c),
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
                Color(0x95201424),
                Colors.transparent,
                Colors.transparent,
                Color(0xd4140c19),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
