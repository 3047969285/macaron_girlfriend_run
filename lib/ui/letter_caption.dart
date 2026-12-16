import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/story_trail.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';

/// 关内卡片随游戏时间翻页，跑道上的方向与跳跃操作始终可以穿过卡面。
class LetterCaption extends StatefulWidget {
  const LetterCaption({
    super.key,
    required this.story,
    required this.game,
    this.trail,
    this.obscured = false,
    this.deck,
    this.onAnswer,
  });

  final StoryTrail? trail;
  final bool obscured;
  final LetterStory story;
  final MacaronGame game;
  final RunStory? deck;
  final VoidCallback? onAnswer;

  @override
  State<LetterCaption> createState() => _LetterCaptionState();
}

class _LetterCaptionState extends State<LetterCaption> {
  RunStory? _local;
  RunCard? _card;

  @override
  void initState() {
    super.initState();
    _advance();
  }

  @override
  void didUpdateWidget(LetterCaption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.game != oldWidget.game || widget.story != oldWidget.story) {
      _local = null;
      _card = null;
    }
    _advance();
  }

  bool get _hidden {
    final game = widget.game;
    return !game.levelReady || game.userPaused || game.player.dead;
  }

  void _advance() {
    final game = widget.game;
    if (!game.levelReady) return;
    final deck =
        widget.deck ??
        (_local ??= RunStory(game.worldIndex, game.levelIndex, widget.story));
    final next = deck.read(
      elapsed: widget.trail?.elapsed ?? -game.timeLeft,
      visible: !_hidden && !widget.obscured,
      fraction:
          game.player.x /
          math.max(1, game.level.width * GameConstants.tileSize),
      found: widget.trail?.passed == true || game.collected >= 3,
      caught: widget.trail?.caught == true,
      bossAlive: game.boss?.dead == false,
    );
    if (_hidden || widget.obscured) return;
    if (_card != next && next?.answer == true) widget.onAnswer?.call();
    _card = next;
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden) return const SizedBox.shrink();
    final reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 330),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: _turn,
        child: _card == null ? const SizedBox.shrink() : _Note(_card!),
      ),
    );
  }

  static Widget _turn(Widget child, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final turn = animation.status == AnimationStatus.reverse ? -1 : 1;
        final lift = 1 - animation.value;
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(32 * lift * turn, -8 * lift),
            child: Transform.rotate(angle: lift * turn * .064, child: child),
          ),
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  _Note(this.card) : super(key: ObjectKey(card));
  final RunCard card;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final large = width >= 630;
      final narrow = width < 232;
      final size = switch (width) {
        >= 630 => 19.0,
        >= 285 => 15.0,
        >= 232 => 13.0,
        _ => 11.5,
      };
      final (stamp, margin) = switch (width) {
        >= 630 => (82.0, 23.0),
        < 232 => (34.0, 7.0),
        _ => (56.0, 13.0),
      };
      final room = math.max(0.0, width - stamp - margin);
      final text = card.answer ? '“${card.text}”' : card.text;
      final scale = MediaQuery.textScalerOf(
        context,
      ).clamp(maxScaleFactor: 1.12);
      final unit = scale.scale(size) + (large ? .65 : .2);
      final limit = storyLineWidth(text, room, unit);
      final ink = card.answer
          ? const Color(0xfffff0ce)
          : const Color(0xff402234);
      return Center(
        heightFactor: 1,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _Stationery(card, stamp),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: large
                    ? 57
                    : narrow
                    ? 36
                    : 43,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _seal(stamp, large, ink),
                  _words(text, limit, size, scale, ink, large, narrow),
                  SizedBox(width: margin),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _words(
    String text,
    double width,
    double size,
    TextScaler scale,
    Color ink,
    bool large,
    bool narrow,
  ) {
    return Container(
      constraints: BoxConstraints(maxWidth: width),
      padding: EdgeInsets.symmetric(
        vertical: large
            ? 10
            : narrow
            ? 3
            : 5,
      ),
      child: Text(
        text,
        textScaler: scale,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'LetterSerif',
          fontFamilyFallback: const [
            MacaronColors.fontFamily,
            ...MacaronColors.fontFallback,
          ],
          fontWeight: FontWeight.w800,
          letterSpacing: large ? .65 : .2,
          height: 1.16,
          color: ink,
          fontSize: size,
        ),
      ),
    );
  }

  Widget _seal(double width, bool large, Color ink) {
    final mini = width < 40;
    final side = card.speaker.length > 2;
    final muted = card.answer
        ? const Color(0xffffd391)
        : const Color(0xff993957);
    return SizedBox(
      width: width,
      child: Padding(
        padding: EdgeInsets.only(left: mini ? 1 : 4, right: mini ? 5 : 11),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              card.speaker,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: muted,
                height: 1.08,
                fontWeight: FontWeight.w800,
                fontSize: side
                    ? (large ? 14 : 10)
                    : (large
                          ? 17
                          : mini
                          ? 11
                          : 13),
              ),
            ),
            if (card.parts > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= card.parts; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.2),
                        width: card.part == i ? 8 : 4,
                        height: 3,
                        color: i == card.part
                            ? muted
                            : ink.withValues(alpha: .35),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 像摞起来的车票，沿裁线盖上说话人的名字。
class _Stationery extends CustomPainter {
  const _Stationery(this.card, this.stamp);
  final RunCard card;
  final double stamp;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final reply = card.answer;
    final edge = reply ? const Color(0xfff8cb82) : const Color(0xffb56763);
    final sheet = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final paint = Paint();
    canvas.drawShadow(
      Path()..addRRect(sheet),
      const Color(0x990f0815),
      4,
      false,
    );
    _back(canvas, size, sheet, paint);
    paint.shader = LinearGradient(
      colors: reply
          ? const [Color(0xff58233d), Color(0xff381d35)]
          : card.parts == 3
          ? const [Color(0xffffdfbd), Color(0xfffff5dd)]
          : const [Color(0xfffff3d6), Color(0xfffffaf0)],
    ).createShader(rect);
    canvas.drawRRect(sheet, paint);
    paint
      ..shader = null
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    canvas.drawRRect(sheet.deflate(2.4), paint);
    final x = stamp - (stamp < 40 ? 3 : 7);
    for (double y = 6; y < size.height - 5; y += 4) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 1.7), paint);
    }
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, 2.5), 2.4, paint);
    canvas.drawCircle(Offset(x, rect.bottom - 2.5), 2.4, paint);
  }

  void _back(Canvas c, Size size, RRect sheet, Paint p) {
    c.save();
    c.translate(4, 3 + size.width * .005);
    c.rotate(-.009);
    c.drawRRect(sheet, p..color = const Color(0xff8d4053));
    c.drawRRect(
      sheet.shift(const Offset(-7, -2)),
      p..color = const Color(0xffebbb8d),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_Stationery old) => card != old.card || stamp != old.stamp;
}
