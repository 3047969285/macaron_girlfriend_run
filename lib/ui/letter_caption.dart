import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';

/// 在 HUD 更新时读取关卡时间。仅在淡入和淡出时重绘，不给游戏另开计时器。
class LetterCaption extends StatefulWidget {
  const LetterCaption({super.key, required this.story, required this.game});

  final LetterStory story;
  final MacaronGame game;

  @override
  State<LetterCaption> createState() => _LetterCaptionState();
}

class _LetterCaptionState extends State<LetterCaption>
    with SingleTickerProviderStateMixin {
  static const _readSeconds = 4.0;
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );
  double? _remaining;
  double _played = 0;
  double? _discoveredAt;
  bool _found = false;
  String? _line;

  @override
  void initState() {
    super.initState();
    _readProgress();
  }

  @override
  void didUpdateWidget(LetterCaption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.game != oldWidget.game) {
      _remaining = null;
      _played = 0;
      _discoveredAt = null;
      _found = false;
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
    if (_hidden) return;
    final game = widget.game;
    final now = game.timeLeft;
    // 黎明奖励和超时复活都会加时，信中已经读过的句子无需倒放。
    _played += math.max(0, (_remaining ?? now) - now);
    _remaining = now;
    _found =
        _found ||
        game.collected >= 3 ||
        game.player.x >= game.level.width * GameConstants.tileSize * .35;
    if (_found && _played >= _readSeconds + .4) {
      _discoveredAt ??= _played;
    }
    final start = _discoveredAt;
    final next = _played < _readSeconds
        ? widget.story.opening
        : start != null && _played - start < _readSeconds
        ? widget.story.discovery
        : null;
    if (next == null) {
      if (_fade.isForwardOrCompleted) _fade.reverse();
    } else if (_line != next) {
      _line = next;
      _fade.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: _hidden || _line == null
        ? const SizedBox.shrink()
        : AnimatedBuilder(
            animation: _fade,
            child: _Slip(_line!),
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

class _Slip extends StatelessWidget {
  const _Slip(this.line);
  final String line;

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
      return Center(
        heightFactor: 1,
        child: CustomPaint(
          painter: _LetterInk(large),
          child: Padding(
            padding: inset,
            child: Text(
              line,
              textAlign: TextAlign.center,
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.12),
              style: TextStyle(
                fontFamily: 'LetterSerif',
                fontFamilyFallback: const [
                  MacaronColors.fontFamily,
                  ...MacaronColors.fontFallback,
                ],
                fontSize: size,
                height: 1.22,
                letterSpacing: large ? 1.2 : .3,
                fontWeight: FontWeight.w800,
                color: const Color(0xfffff8e8),
                shadows: const [
                  Shadow(color: Color(0xff261220), blurRadius: 3),
                ],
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
