import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 只回放打开时已经收下的信，不接管关卡的音频、存档或暂停状态。
Future<void> showCardReplay(
  BuildContext context,
  List<RunCard> cards, {
  int initialIndex = 0,
}) async {
  if (cards.isEmpty) return;
  final album = List<RunCard>.unmodifiable(cards);
  await showDialog<void>(
    context: context,
    useSafeArea: false,
    requestFocus: true,
    barrierDismissible: false,
    barrierColor: const Color(0xe61e1627),
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => GameViewport(
      showHint: false,
      child: _Replay(album, initialIndex.clamp(0, album.length - 1)),
    ),
  );
}

const _paper = Color(0xfffff7e9);
const _serif = TextStyle(
  fontFamily: 'LetterSerif',
  fontFamilyFallback: [MacaronColors.fontFamily, ...MacaronColors.fontFallback],
  fontWeight: FontWeight.w800,
  color: MacaronColors.cocoa,
);

class _Replay extends StatefulWidget {
  const _Replay(this.album, this.initial);
  final List<RunCard> album;
  final int initial;

  @override
  State<_Replay> createState() => _ReplayState();
}

class _ReplayState extends State<_Replay> {
  late int _index = widget.initial;
  int _direction = 0;
  double _drag = 0;

  void _turn(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.album.length) return;
    setState(() {
      _index = next;
      _direction = delta;
    });
  }

  void _close() {
    if (ModalRoute.isCurrentOf(context) == true) Navigator.pop(context);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.handled;
    switch (key) {
      case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.pageUp:
        _turn(-1);
      case LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.pageDown:
        _turn(1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.space:
        // Tab 选中按钮时保留其原有键盘操作。
        if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
        _turn(1);
      case LogicalKeyboardKey.escape:
        _close();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840, maxHeight: 466),
        child: Material(
          type: MaterialType.transparency,
          child: Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: (_) => _drag = 0,
                    onHorizontalDragUpdate: (e) => _drag += e.primaryDelta!,
                    onHorizontalDragEnd: (e) {
                      final speed = e.primaryVelocity!;
                      if (_drag.abs() >= 32 || speed.abs() >= 220) {
                        _turn((_drag.abs() >= 32 ? _drag : speed) < 0 ? 1 : -1);
                      }
                    },
                    child: _stack(),
                  ),
                ),
                _controls(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _stack() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final card = widget.album[_index];
    final face = _Postcard(key: ValueKey(_index), card: card);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          if (_index > 0) _behind(-1, const Color(0xffdac9b9)),
          if (_index + 1 < widget.album.length)
            _behind(1, const Color(0xffecd7cf)),
          if (reduce)
            face
          else
            TweenAnimationBuilder<double>(
              key: ValueKey(_index),
              duration: const Duration(milliseconds: 280),
              tween: Tween(begin: 0, end: 1),
              curve: Curves.easeOutCubic,
              builder: (_, t, child) => Transform.translate(
                offset: Offset((1 - t) * _direction * 26, 5 * (1 - t)),
                child: Transform.rotate(
                  angle: _direction * .042 * (1 - t),
                  child: child,
                ),
              ),
              child: face,
            ),
        ],
      ),
    );
  }

  Widget _behind(int side, Color color) => Transform.translate(
    offset: Offset(side * 8, 4),
    child: Transform.rotate(
      angle: -.021 * side,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(5),
        elevation: 6,
      ),
    ),
  );

  Widget _controls() => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.24,
    child: LayoutBuilder(
      builder: (_, bounds) {
        final tiny = bounds.maxWidth < 415;
        final style = TextButton.styleFrom(
          foregroundColor: _paper,
          disabledForegroundColor: Colors.white38,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(
            fontFamily: MacaronColors.fontFamily,
            fontFamilyFallback: MacaronColors.fontFallback,
            fontSize: bounds.maxWidth >= 630 ? 16 : 14,
          ),
          padding: EdgeInsets.symmetric(horizontal: tiny ? 4 : 12),
        );
        return Row(
          children: [
            TextButton.icon(
              style: style,
              onPressed: _close,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('返回'),
            ),
            const Spacer(),
            _pageButton(-1, style, tiny),
            Text(
              '${_index + 1} / ${widget.album.length}',
              style: _serif.copyWith(
                color: const Color(0xffffdbab),
                fontSize: 15,
              ),
            ),
            _pageButton(1, style, tiny),
          ],
        );
      },
    ),
  );

  Widget _pageButton(int step, ButtonStyle style, bool tiny) {
    final next = step > 0;
    final label = next ? '下一张' : '上一张';
    final enabled = next ? _index + 1 < widget.album.length : _index > 0;
    final arrow = Icon(next ? Icons.chevron_right : Icons.chevron_left);
    final onPressed = enabled ? () => _turn(step) : null;
    if (tiny) {
      return IconButton(
        style: style,
        tooltip: label,
        onPressed: onPressed,
        icon: arrow,
      );
    }
    return TextButton.icon(
      style: style,
      onPressed: onPressed,
      icon: arrow,
      iconAlignment: next ? IconAlignment.end : IconAlignment.start,
      label: Text(label),
    );
  }
}

/// 相纸上的地点与邮戳指向同一关。长信只滚动正文，保留署名和翻页键。
class _Postcard extends StatelessWidget {
  const _Postcard({required super.key, required this.card});
  final RunCard card;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, bounds) {
      final compact = bounds.maxHeight < 254 || bounds.maxWidth < 580;
      final inset = compact ? 12.0 : 26.0;
      final ink = card.answer
          ? MacaronColors.rose
          : SongWorldTheme.forWorld(card.world).dark;
      return Material(
        elevation: 10,
        color: card.answer ? const Color(0xfffff1ed) : _paper,
        borderRadius: BorderRadius.circular(5),
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: Row(
            children: [
              if (bounds.maxWidth >= 388 && bounds.maxHeight >= 120) ...[
                Expanded(flex: 36, child: _photo(context, compact, ink)),
                SizedBox(width: inset * 1.5),
              ],
              Expanded(
                flex: 58,
                child: _letter(compact, ink, bounds.maxHeight),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _photo(BuildContext context, bool compact, Color ink) {
    final edge = compact ? 5.0 : 9.0;
    return Transform.rotate(
      angle: card.answer ? .038 : -.046,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            padding: EdgeInsets.all(edge),
            decoration: const BoxDecoration(
              color: Color(0xfffffdf7),
              boxShadow: [
                BoxShadow(
                  color: Color(0x403e2734),
                  blurRadius: 6,
                  offset: Offset(1, 3),
                ),
              ],
            ),
            child: _photoPrint(context, edge, ink),
          ),
          Positioned(
            top: -edge,
            child: Transform.rotate(
              angle: .055,
              child: Container(
                width: edge * 11,
                height: edge * 2.6,
                color: const Color(0xb9ecd4ac),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoPrint(BuildContext context, double edge, Color ink) => Column(
    children: [
      Expanded(
        child: Image(
          image: playLandscape(
            card.world,
            card.level,
            View.of(context).physicalSize,
          ),
          fit: BoxFit.cover,
          width: double.infinity,
          excludeFromSemantics: true,
        ),
      ),
      SizedBox(height: edge),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          LevelNames.of(card.world, card.level),
          style: _serif.copyWith(
            fontSize: edge + 8,
            letterSpacing: 2,
            color: ink,
          ),
        ),
      ),
    ],
  );

  Widget _letter(bool compact, Color ink, double height) {
    final size = (height * .075).clamp(15.0, compact ? 18.0 : 25.0);
    final seal = (height * .25).clamp(30.0, 78.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                card.speaker,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _serif.copyWith(
                  color: ink,
                  fontSize: size * .9,
                  letterSpacing: 2,
                ),
              ),
            ),
            CustomPaint(
              size: Size(seal * 1.6, seal),
              painter: _Stamp(card, ink),
            ),
          ],
        ),
        Divider(color: ink.withValues(alpha: .38), height: 10),
        Expanded(child: _message(compact, ink, size)),
      ],
    );
  }

  Widget _message(bool compact, Color ink, double fontSize) {
    final leading = compact ? 1.43 : 1.66;
    final style = _serif.copyWith(
      fontSize: fontSize,
      height: leading,
      letterSpacing: .6,
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final size = MediaQuery.textScalerOf(context).scale(fontSize);
        final lineHeight = size * leading;
        final width = storyLineWidth(card.text, bounds.maxWidth, size + .6);
        return SingleChildScrollView(
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: bounds.maxHeight),
            child: CustomPaint(
              painter: _Rules(ink, lineHeight),
              child: Semantics(
                liveRegion: true,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: Text(card.text, style: style),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 横线和正文共用相同的行距，在大字模式下也随信纸一起滚动。
class _Rules extends CustomPainter {
  const _Rules(this.ink, this.pitch);
  final Color ink;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    if (pitch <= 0) return;
    final line = Paint()
      ..color = ink.withValues(alpha: .17)
      ..strokeWidth = .8;
    for (var y = pitch - 1; y < size.height; y += pitch) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_Rules old) => old.ink != ink || old.pitch != pitch;
}

/// 将路上遇到的信物印作圆形邮戳。
class _Stamp extends CustomPainter {
  const _Stamp(this.card, this.ink);
  final RunCard card;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas.save();
    canvas.translate(size.width - h / 2, h / 2);
    canvas.scale(h / 100);
    canvas.rotate(-.13);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = ink.withValues(alpha: .65);
    for (final y in [-9.0, 0.0, 9.0]) {
      final path = Path()
        ..moveTo(-105, y)
        ..relativeCubicTo(24, -16, 39, 16, 67, 0);
      canvas.drawPath(path, line);
    }
    canvas.drawCircle(Offset.zero, 46, line);
    canvas.drawCircle(Offset.zero, 42, line);
    StoryRelic(
      card.world,
      card.level,
    ).paint(canvas, width: 90, seconds: 0, reveal: 1);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Stamp old) => old.card != card || old.ink != ink;
}
