import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';

/// 关底保留一张本曲的照片。矮屏只让说明区滚动，两个操作始终在安全区内。
class LevelPostcard extends StatelessWidget {
  const LevelPostcard({
    super.key,
    required this.world,
    required this.level,
    required this.result,
    required this.totalCoins,
    required this.message,
    this.reply,
    this.onReplay,
    this.resumeStory = false,
    required this.starTips,
    required this.select,
    required this.next,
  });

  final int world;
  final int level;
  final LevelResult result;
  final int totalCoins;
  final String message;
  final String? reply;
  final VoidCallback? onReplay;
  final bool resumeStory;
  final String starTips;
  final MacaronDialogAction select;
  final MacaronDialogAction next;

  String? get _ending => LetterStory.forStage(world, level)?.ending;

  @override
  Widget build(BuildContext context) => GameViewport(
    showHint: false,
    child: SafeArea(
      minimum: const EdgeInsets.all(10),
      child: Center(
        child: LayoutBuilder(
          builder: (_, bounds) {
            final width = math.min(636.0, bounds.maxWidth);
            final height = math.min(324.0, bounds.maxHeight);
            final compact = height < 292 || width < 550;
            return SizedBox(
              width: width,
              height: height,
              child: Material(
                color: const Color(0xfffff8f3),
                elevation: 0,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    if (width >= 410)
                      SizedBox(
                        width: math.min(width * .42, width - 274),
                        child: _photo(context, compact),
                      ),
                    Expanded(child: _summary(context, compact, width < 410)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _photo(BuildContext context, bool compact) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: MacaronColors.cocoa),
      Image(
        image: playLandscape(world, level, View.of(context).physicalSize),
        alignment: world == 0 ? const Alignment(.49, 0) : Alignment.center,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x9a231625),
              Color(0x24271b29),
              Color(0xbe251629),
              Color(0xf7241426),
            ],
            stops: [0, .3, .62, 1],
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.all(compact ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _photoText(
              '${SongProfile.of(world).title}    ·    ${world + 1} / ${(level + 1).toString().padLeft(2, '0')}',
              compact ? 12 : 15,
            ),
            Expanded(child: _photoMessage(compact)),
          ],
        ),
      ),
    ],
  );

  Widget _photoMessage(bool compact) => LayoutBuilder(
    builder: (_, bounds) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: bounds.maxHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _photoText(LevelNames.of(world, level), compact ? 21 : 28),
            if (_ending != null || reply != null) ...[
              Container(
                width: 30,
                height: 1.25,
                margin: EdgeInsets.symmetric(vertical: compact ? 6 : 10),
                color: const Color(0xffffd998),
              ),
              ..._letterLines(compact, onPhoto: true),
            ],
          ],
        ),
      ),
    ),
  );

  List<Widget> _letterLines(bool compact, {required bool onPhoto}) {
    final style = TextStyle(
      fontFamily: 'LetterSerif',
      fontFamilyFallback: const [
        MacaronColors.fontFamily,
        ...MacaronColors.fontFallback,
      ],
      color: onPhoto ? const Color(0xfffffaef) : MacaronColors.cocoa,
      fontWeight: FontWeight.w800,
      fontSize: compact ? 13 : 16,
      height: 1.35,
      shadows: onPhoto
          ? const [Shadow(blurRadius: 5, color: Color(0xff29152a))]
          : null,
    );
    return [
      if (_ending case final text?) Text(text, style: style),
      if (reply case final answer? when answer.trim().isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: compact ? 4 : 8),
          child: Text(
            answer,
            style: style.copyWith(
              color: onPhoto ? const Color(0xffffdd9c) : MacaronColors.rose,
              fontSize: compact ? 12 : 14,
            ),
          ),
        ),
    ];
  }

  Widget _photoText(String text, double size) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(
        color: Colors.white,
        fontSize: size,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w800,
        shadows: const [Shadow(blurRadius: 8, color: Colors.black54)],
      ),
    ),
  );

  Widget _summary(BuildContext context, bool compact, bool narrow) {
    final gap = compact ? 6.0 : 12.0;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 22,
        vertical: compact ? 10 : 18,
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _score(narrow ? LevelNames.of(world, level) : '过关', compact),
                  SizedBox(height: gap),
                  if (narrow) ..._letterLines(compact, onPhoto: false),
                  _numbers(),
                  if (onReplay != null) _replayButton(),
                  SizedBox(height: gap),
                  if (message.isNotEmpty)
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: compact ? 12 : 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (result.stars < 3) ...[
                    const SizedBox(height: 4),
                    Text(
                      starTips,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xff705666),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: gap),
          Row(
            children: [
              Expanded(flex: 2, child: _button(context, select)),
              const SizedBox(width: 10),
              Expanded(flex: 3, child: _button(context, next)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _replayButton() => TextButton.icon(
    onPressed: onReplay,
    icon: const Icon(Icons.auto_stories_outlined, size: 18),
    label: Text(resumeStory ? '接着读故事卡' : '回看故事卡'),
  );

  Widget _score(String title, bool compact) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: TextStyle(
              fontSize: compact ? 19 : 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      const SizedBox(width: 6),
      Flexible(
        flex: 2,
        child: FittedBox(
          child: Semantics(
            label: '${result.stars} 星',
            child: Row(
              children: [
                for (int i = 0; i < 3; i++)
                  Icon(
                    Icons.star_rounded,
                    color: i < result.stars
                        ? const Color(0xfff7ad37)
                        : const Color(0xffe9dad3),
                    size: (compact ? 30 : 38) + (i == 1 ? 6.0 : 0.0),
                    shadows: i < result.stars
                        ? const [
                            Shadow(
                              color: Color(0xffb25a24),
                              offset: Offset(0, 1.6),
                            ),
                          ]
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _numbers() {
    final stats = [
      ('分数', '${result.score}'),
      ('糖果', '${result.coins}/$totalCoins'),
      ('踩怪', '${result.kills}'),
      ('剩余', '${result.timeLeft} 秒'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: Color(0xffecdcd7)),
        ),
      ),
      child: Row(
        children: [
          for (final (label, value) in stats)
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xff775769),
                      ),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 17,
                        color: MacaronColors.rose,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, MacaronDialogAction action) {
    return SizedBox(
      height: 46,
      child: FilledButton(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          backgroundColor: action.primary
              ? MacaronColors.rose
              : const Color(0xfff2e5e5),
          foregroundColor: action.primary ? Colors.white : MacaronColors.cocoa,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => action.onPressed(context),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            action.label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
