import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_vignette.dart';

const _gold = Color(0xffffd68d);
const _ivory = Color(0xfffff8e9);
const _ink = Color(0xff301c30);

/// 在第一关真正挂载前读信，避免剧情期间倒计时或让角色受伤。
class ChapterEntry extends StatefulWidget {
  const ChapterEntry({super.key, required this.world, required this.game});

  final int world;
  final Widget game;

  @override
  State<ChapterEntry> createState() => _ChapterEntryState();
}

class _ChapterEntryState extends State<ChapterEntry> {
  bool _playing = false;

  void _start() {
    if (_playing) return;
    setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) => _playing
      ? widget.game
      : StoryReader(world: widget.world, onStart: _start);
}

/// 自动序章仅展示本章。首页的故事册还可从头回看，读到另一人的回信。
class StoryReader extends StatefulWidget {
  const StoryReader({super.key, this.world = 0, this.onStart});

  final int world;
  final VoidCallback? onStart;

  @override
  State<StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<StoryReader> with WidgetsBindingObserver {
  final _audio = AudioService.instance;
  late int _world = widget.world;
  int _page = 0;
  bool _leaving = false;
  bool _background = false;

  bool get _automatic => widget.onStart != null;
  int get _completed =>
      SaveService.instance.unlockedGlobalIndex ~/ GameConstants.levelsPerWorld;
  bool get _hasNext =>
      !_automatic &&
      _world < _completed &&
      _world + 1 < StoryChapter.chapters.length;
  bool get _hasReply => !_automatic && _world < _completed;
  StoryChapter get _story => StoryChapter.chapters[_world];
  bool get _reply => _page == _story.pages.length;
  int get _length => _story.pages.length + (_hasReply ? 1 : 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playSong();
  }

  void _playSong() {
    unawaited(
      _audio.startBgm(
        worldIndex: _world,
        owner: this,
        rememberPosition: _automatic,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_audio.stopBgm(owner: this));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_leaving || ModalRoute.of(context)?.isCurrent != true) return;
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (!_background) unawaited(_audio.pauseBgm());
      _background = true;
    } else if (state == AppLifecycleState.resumed && _background) {
      _background = false;
      unawaited(_audio.resumeBgm());
    }
  }

  void _remember() {
    final save = SaveService.instance;
    if (save.introSeen(_world)) return;
    // 只记录看完或明确跳过的序章，保存失败也可以开跑。
    unawaited(save.markIntroSeen(_world).catchError((Object _) {}));
  }

  void _close() {
    if (_leaving || !Navigator.canPop(context)) return;
    _leaving = true;
    if (_page + 1 >= _story.pages.length) _remember();
    Navigator.pop(context);
  }

  void _finish() {
    if (_leaving) return;
    if (!_automatic) return _close();
    _leaving = true;
    _remember();
    unawaited(_audio.unlockAudio());
    widget.onStart!();
  }

  void _chapter(int delta) {
    if (_leaving || _automatic) return;
    if (delta > 0 ? !_hasNext : _world == 0) return;
    if (_page + 1 >= _story.pages.length) _remember();
    setState(() {
      _world += delta;
      _page = 0;
    });
    _playSong();
  }

  void _turn(int delta) {
    if (_leaving) return;
    final next = _page + delta;
    if (next < _length) unawaited(_audio.unlockAudio());
    if (next < 0) return _chapter(-1);
    if (next < _length) {
      setState(() => _page = next);
    } else if (_hasNext) {
      _chapter(1);
    } else {
      _finish();
    }
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight ||
          LogicalKeyboardKey.space ||
          LogicalKeyboardKey.enter:
        _turn(1);
      case LogicalKeyboardKey.arrowLeft:
        _turn(-1);
      case LogicalKeyboardKey.escape:
        _automatic ? _finish() : _close();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String get _action {
    if (_page + 1 < _story.pages.length) return '下一页';
    if (_automatic) return '出发';
    if (_hasReply && !_reply) return '拆开回信';
    return _hasNext ? '下一章' : '回到首页';
  }

  @override
  Widget build(BuildContext context) => GameViewport(
    showHint: false,
    child: Material(
      color: _ink,
      child: Focus(
        autofocus: true,
        onKeyEvent: _key,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (event) {
            final speed = event.primaryVelocity ?? 0;
            if (speed.abs() > 100) _turn(speed < 0 ? 1 : -1);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Backdrop(world: _world),
              SafeArea(child: LayoutBuilder(builder: _layout)),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    final compact = bounds.maxHeight < 475 || bounds.maxWidth < 760;
    final dx = math.min(114.0, bounds.maxWidth * (compact ? .052 : .078));
    final dy = math.min(65.0, bounds.maxHeight * (compact ? .016 : .055));
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dx, vertical: dy),
      child: Column(
        children: [
          _top(compact),
          Expanded(child: _scene(compact)),
          _bottom(compact),
        ],
      ),
    );
  }

  Widget _top(bool compact) => SizedBox(
    height: compact ? 44 : 60,
    child: Row(
      children: [
        IconButton(
          tooltip: '返回',
          onPressed: _close,
          color: _ivory,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        Expanded(
          child: Text(
            _automatic ? '故事序章' : '我们的故事',
            style: TextStyle(
              color: _ivory,
              fontSize: compact ? 14 : 18,
              letterSpacing: 2,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (_automatic)
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: _ivory),
            onPressed: _finish,
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('跳过'),
          )
        else ...[
          _switchChapter(-1),
          Text(
            '${_world + 1} / ${StoryChapter.chapters.length}',
            style: TextStyle(color: _ivory, fontSize: compact ? 14 : 17),
          ),
          _switchChapter(1),
        ],
      ],
    ),
  );

  Widget _switchChapter(int delta) {
    final enabled = delta > 0 ? _hasNext : _world > 0;
    return IconButton(
      tooltip: delta > 0 ? '后一章' : '前一章',
      onPressed: enabled ? () => _chapter(delta) : null,
      color: _ivory,
      disabledColor: Colors.white30,
      icon: Icon(delta > 0 ? Icons.chevron_right : Icons.chevron_left),
    );
  }

  Widget _scene(bool compact) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey((_world, _page)),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 570),
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      child: _StoryText(
        world: _world,
        title: _reply ? '你的回信' : _story.title,
        words: _reply ? _story.reply : _story.pages[_page],
        compact: compact,
      ),
      builder: (_, t, child) => Row(
        children: [
          Expanded(
            flex: 53,
            child: Opacity(
              opacity: Curves.easeOut.transform(t),
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - t)),
                child: child,
              ),
            ),
          ),
          const Spacer(flex: 3),
          Expanded(
            flex: 44,
            child: StoryVignette(
              world: _world,
              page: _reply ? 2 : _page,
              progress: t,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottom(bool compact) => SizedBox(
    height: compact ? 48 : 70,
    child: Row(
      children: [
        IconButton(
          tooltip: '上一页',
          onPressed: _page > 0 || !_automatic && _world > 0
              ? () => _turn(-1)
              : null,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 17),
          color: _ivory,
          disabledColor: Colors.white30,
        ),
        for (int i = 0; i < _length; i++)
          Container(
            height: 3,
            width: compact ? 23 : 37,
            margin: const EdgeInsets.only(right: 6),
            color: i <= _page ? _gold : Colors.white30,
          ),
        const Spacer(),
        FilledButton.icon(
          onPressed: () => _turn(1),
          style: FilledButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: compact ? 15 : 26),
            minimumSize: Size(compact ? 110 : 154, compact ? 42 : 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
            textStyle: TextStyle(
              fontFamily: MacaronColors.fontFamily,
              fontSize: compact ? 15 : 18,
              fontWeight: FontWeight.w700,
            ),
            foregroundColor: _ink,
            backgroundColor: _gold,
          ),
          iconAlignment: IconAlignment.end,
          icon: Icon(
            _reply || _hasReply && _page == 2
                ? Icons.mail_outline
                : Icons.arrow_forward_rounded,
            size: 20,
          ),
          label: Text(_action),
        ),
      ],
    ),
  );
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.world});
  final int world;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image(
        image: playLandscape(world, 0, View.of(context).physicalSize),
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(color: _ink),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xef241322), Color(0xcf281727), Color(0x4928202a)],
            stops: [0, .4, .91],
          ),
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x99312631), Colors.transparent, Color(0xca171122)],
            stops: [0, .46, 1],
          ),
        ),
      ),
    ],
  );
}

class _StoryText extends StatelessWidget {
  const _StoryText({
    required this.world,
    required this.title,
    required this.words,
    required this.compact,
  });

  final int world;
  final String title, words;
  final bool compact;
  static const _type = TextStyle(
    color: _ivory,
    fontFamily: 'LetterSerif',
    fontWeight: FontWeight.w800,
    fontFamilyFallback: [
      MacaronColors.fontFamily,
      ...MacaronColors.fontFallback,
    ],
    shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final font = math.min(25.0, math.max(15.0, box.maxWidth / 21));
      final narrow = box.maxHeight < 199;
      return Center(
        child: SingleChildScrollView(
          primary: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _song(),
              SizedBox(
                height: narrow
                    ? 5
                    : compact
                    ? 9
                    : 20,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: _type.copyWith(
                    height: 1.18,
                    letterSpacing: 2,
                    fontSize: narrow ? 27 : math.min(75, box.maxWidth / 7.5),
                  ),
                ),
              ),
              SizedBox(
                height: narrow
                    ? 8
                    : compact
                    ? 16
                    : 30,
              ),
              _paragraph(font, narrow),
            ],
          ),
        ),
      );
    },
  );

  Widget _paragraph(double font, bool narrow) {
    final spacing = compact ? .3 : 1.1;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: (font + spacing) * 18.7),
      child: Text(
        words,
        style: _type.copyWith(
          fontSize: font,
          height: narrow ? 1.48 : 1.79,
          letterSpacing: spacing,
        ),
      ),
    );
  }

  Widget _song() => Row(
    children: [
      Container(width: compact ? 21 : 36, height: 1.3, color: _gold),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          '第${"一二三四五六"[world]}章    ${SongProfile.of(world).title}',
          style: _type.copyWith(
            color: _gold,
            fontSize: compact ? 13 : 18,
            letterSpacing: 1.4,
            height: 1.15,
          ),
        ),
      ),
    ],
  );
}
