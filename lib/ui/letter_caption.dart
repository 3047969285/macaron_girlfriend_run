import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/story_trail.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';

/// 在 HUD 更新时读取关卡时间。仅在淡入和淡出时重绘，不给游戏另开计时器。
class LetterCaption extends StatefulWidget {
  const LetterCaption({
    super.key,
    required this.story,
    required this.game,
    this.trail,
    this.obscured = false,
  });

  final StoryTrail? trail;
  final bool obscured;

  final LetterStory story;
  final MacaronGame game;

  @override
  State<LetterCaption> createState() => _LetterCaptionState();
}

class _LetterCaptionState extends State<LetterCaption>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );
  _Reading _reading = _Reading();
  String? _line;
  bool _answer = false;

  @override
  void initState() {
    super.initState();
    _readProgress();
  }

  @override
  void didUpdateWidget(LetterCaption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.game != oldWidget.game) {
      _reading = _Reading();
      _answer = false;
      _line = null;
      _fade.reset();
    }
    _readProgress();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  bool get _hidden {
    final game = widget.game;
    return !game.levelReady || game.userPaused || game.player.dead;
  }

  void _readProgress() {
    final game = widget.game;
    if (!game.levelReady) return;
    final visible = !_hidden && !widget.obscured;
    _reading.tick(game.timeLeft, visible);
    if (!visible) return;
    final next = _reading.read(game, widget.story, widget.trail);
    if (next == null) {
      if (_fade.isForwardOrCompleted) _fade.reverse();
    } else if (_line != next) {
      _line = next;
      _answer = _reading.answer;
      _fade.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: _hidden || _line == null
        ? const SizedBox.shrink()
        : AnimatedBuilder(
            animation: _fade,
            child: _Slip(_line!, _answer),
            builder: (_, child) {
              if (_fade.isDismissed) return const SizedBox.shrink();
              final t = Curves.easeOutCubic.transform(_fade.value);
              return Transform.translate(
                offset: Offset(0, (1 - t) * 6),
                child: Opacity(opacity: t, child: child),
              );
            },
          ),
  );
}

/// 两条线共用一个字幕位。翻过的句子不重读，跳高让出画面时停在原句。
class _Reading {
  static const _duration = 4.0;
  double? _remaining;
  bool _visible = false;
  double _elapsed = 0;
  double _since = 0;
  bool _found = false;
  bool _discovered = false;
  bool _heard = false;
  bool _pastMiddle = false;
  bool _remembered = false;
  bool _ended = false;
  String? _line;
  bool answer = false;

  void tick(double remaining, bool visible) {
    // 只累计可见的游戏时间。暂停、复活和关卡加时不倒放。
    if (visible && _visible && _remaining != null) {
      _elapsed += math.max(0, _remaining! - remaining);
    }
    _visible = visible;
    _remaining = remaining;
  }

  String? read(MacaronGame game, LetterStory story, StoryTrail? trail) {
    final fraction =
        game.player.x / math.max(1, game.level.width * GameConstants.tileSize);
    _found |= trail?.passed == true || game.collected >= 3 || fraction >= .35;
    _pastMiddle |= fraction >= .48;
    if (_line == null) return _show(story.opening);
    final age = _elapsed - _since;
    if (!_heard && trail?.caught == true && age >= 2.4) {
      _heard = true;
      final line = StoryEcho.forStage(game.worldIndex, game.levelIndex);
      if (line != null) return _show(line, reply: true);
    }
    if (age < _duration) return _line;
    if (age < _duration + .4) return null;
    if (_found && !_discovered) {
      _discovered = true;
      return _show(story.discovery);
    }
    if (_pastMiddle && !_remembered && story.memory != null) {
      _remembered = true;
      return _show(story.memory!);
    }
    if (!_ended && fraction >= .82 && game.boss?.dead != false) {
      _ended = true;
      return _show(story.ending);
    }
    return null;
  }

  String _show(String line, {bool reply = false}) {
    _since = _elapsed;
    _line = line;
    answer = reply;
    return line;
  }
}

class _Slip extends StatelessWidget {
  const _Slip(this.line, this.answer);
  final String line;
  final bool answer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final large = width >= 630;
      final (size, inset) = switch (width) {
        >= 630 => (19.0, const EdgeInsets.fromLTRB(66, 12, 32, 12)),
        >= 285 => (15.0, const EdgeInsets.fromLTRB(42, 7, 16, 7)),
        >= 232 => (13.0, const EdgeInsets.fromLTRB(42, 7, 16, 7)),
        _ => (12.0, const EdgeInsets.fromLTRB(36, 2, 10, 2)),
      };
      final text = answer ? '“$line”' : line;
      final scale = MediaQuery.textScalerOf(
        context,
      ).clamp(maxScaleFactor: 1.12);
      final room = width - inset.horizontal;
      final spacing = large ? 1.2 : .3;
      final unit = scale.scale(size) + spacing;
      final count = text.runes.length;
      // 窄屏放不下一行时让上下两行接近等长，避免末尾只剩个标点。
      final limit = count * unit <= room
          ? room
          : math.min(room, ((count / 2).ceil() + 1.2) * unit);
      return Center(
        heightFactor: 1,
        child: CustomPaint(
          painter: _LetterInk(large),
          child: Padding(
            padding: inset,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.max(0, limit)),
              child: Text(
                text,
                textAlign: TextAlign.center,
                textScaler: scale,
                style: TextStyle(
                  fontFamily: 'LetterSerif',
                  fontFamilyFallback: const [
                    MacaronColors.fontFamily,
                    ...MacaronColors.fontFallback,
                  ],
                  fontSize: size,
                  height: 1.22,
                  letterSpacing: spacing,
                  fontWeight: FontWeight.w800,
                  color: answer
                      ? const Color(0xffffd389)
                      : const Color(0xfffff8e8),
                  shadows: const [
                    Shadow(color: Color(0xff261220), blurRadius: 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// 两侧墨色渐隐，信封的金线与火漆随字行居中。
class _LetterInk extends CustomPainter {
  const _LetterInk(this.large);
  final bool large;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00211527),
          Color(0xd6261424),
          Color(0xd6261424),
          Color(0x00211527),
        ],
        stops: [0, .10, .93, 1],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = const LinearGradient(
      colors: [
        Color(0x00ffd697),
        Color(0xcbffd697),
        Color(0x38ffe8b9),
        Color(0xa3ffc278),
        Color(0x00ffd697),
      ],
    ).createShader(rect);
    for (final y in [1.0, size.height - 1]) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint..strokeWidth = .85,
      );
    }
    canvas.save();
    canvas.translate(large ? 39 : 24, size.height / 2);
    canvas.rotate(-.12);
    if (large) canvas.scale(1.24);
    _envelope(canvas);
    canvas.restore();
  }

  void _envelope(Canvas canvas) {
    final ink = Paint()..color = const Color(0xffffd692);
    const rect = Rect.fromLTWH(-10, -6.5, 20, 13);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
      ink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-10, 5)
        ..lineTo(0, -1)
        ..lineTo(10, 5)
        ..lineTo(8, 6.5)
        ..lineTo(-8, 6.5),
      ink..color = const Color(0xffffebbf),
    );
    final flap = Path()
      ..moveTo(-10, -5.5)
      ..lineTo(0, 1.5)
      ..lineTo(10, -5.5);
    canvas.drawPath(flap, ink..color = const Color(0xfffffae6));
    canvas.drawPath(
      flap,
      ink
        ..color = const Color(0xffbb7440)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
    ink.style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(0, 1), 3, ink..color = MacaronColors.rose);
    canvas.drawCircle(
      const Offset(-.6, .4),
      1.3,
      ink..color = const Color(0xffffaaa4),
    );
  }

  @override
  bool shouldRepaint(_LetterInk oldDelegate) => large != oldDelegate.large;
}
