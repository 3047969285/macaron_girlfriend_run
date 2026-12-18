import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/memory_stage.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 挂在 PlayPage 当前的横屏视口上，保留跑道、音乐和翻到的那一张。
class MemoryScene extends StatefulWidget {
  const MemoryScene({
    super.key,
    required this.sequence,
    required this.onDone,
    required this.onExit,
    this.runner,
    this.finishing = false,
  });

  final MemorySequence sequence;
  final PlayerRole? runner;
  final ValueChanged<bool?> onDone;
  final VoidCallback onExit;
  final bool finishing;

  @override
  State<MemoryScene> createState() => _MemorySceneState();
}

class _MemorySceneState extends State<MemoryScene>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _voiceWait = Duration(seconds: 15);
  late final _voice = AudioService.instance.createStoryVoice();
  final _focus = FocusNode();
  late final _turn = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _pages = [...widget.sequence.cards];
  int _page = 0;
  bool? _branch;
  bool _leaving = false;
  bool _finished = false;
  bool _warming = false;
  RunCard get _current => _pages[_page];
  bool get _last => _page + 1 == _pages.length && _current.choice == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.requestFocus();
    _reveal();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warming) return;
    _warming = true;
    final art = <String>{
      for (final page in _pages)
        if (page.portrait case final face?) face.who.asset(face.hidden),
    };
    for (final path in art) {
      precacheImage(AssetImage(path), context, onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voice.dispose();
    _focus.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _voice.stop();
  }

  void _showExit(bool show) {
    if (show) _voice.stop();
    setState(() => _leaving = show);
  }

  String? get _recording {
    final role = widget.runner;
    final save = SaveService.instance;
    if (role == null || !save.soundEnabled || save.soundVolume <= 0) {
      return null;
    }
    return widget.sequence.recording(role, _page, _branch);
  }

  Widget? _voiceControl() {
    final asset = _recording;
    if (asset == null) return null;
    return ValueListenableBuilder<bool>(
      valueListenable: _voice,
      builder: (_, reading, _) => IconButton(
        key: const ValueKey('memory.voice'),
        tooltip: _voice.loading
            ? '正在加载配音，点击取消'
            : reading
            ? '停止人声'
            : '重听这一页',
        color: Colors.white,
        onPressed: reading
            ? _voice.stop
            : () => _voice.play(
                asset,
                SaveService.instance.soundVolume,
                loadTimeout: _voiceWait,
              ),
        icon: _voice.loading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(
                reading ? Icons.volume_up_rounded : Icons.replay_rounded,
                size: 22,
              ),
      ),
    );
  }

  // 每张必须实际出现。屏蔽上一个动作的连击、长按和松键，不设自动翻页。
  void _reveal() {
    _turn.duration = Duration(
      milliseconds: _current.inspect != null ? 430 : 340,
    );
    _turn.forward(from: 0);
    _voice.stop();
    if (_recording case final asset?) {
      unawaited(
        _voice.play(
          asset,
          SaveService.instance.soundVolume,
          automaticText: _current.text,
          loadTimeout: _voiceWait,
        ),
      );
      final role = widget.runner!;
      final sequence = widget.sequence;
      AudioService.instance.prepareLines([
        for (var offset = 1; offset <= 2; offset++)
          sequence.recording(role, _page + offset, null),
        if (_current.choice != null)
          for (final answer in [false, true])
            sequence.recording(role, _page + 1, answer),
      ]);
    }
  }

  void _advance({bool inspect = false, bool? branch}) {
    if (_leaving || _finished || !_turn.isCompleted) return;
    if ((_current.inspect != null) != inspect) return;
    final fork = _current.choice;
    if ((fork != null) != (branch != null)) return;
    if (AudioService.instance.musicNeedsTap) {
      AudioService.instance.unlockAudio();
    }
    if (_current.image == MemoryPrint.stepCloser) {
      unawaited(AudioService.instance.checkpoint());
    }
    if (_last) {
      _finished = true;
      _voice.stop();
      widget.onDone(_branch);
      return;
    }
    setState(() {
      if (fork != null && branch != null) {
        _branch = branch;
        final face = _current.portrait;
        _pages.add(
          RunCard(
            face?.speaker ?? '回音',
            fork.pick(branch).answer,
            portrait: face,
          ),
        );
      }
      _page++;
      _reveal();
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.tab) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.handled;
    if (key == LogicalKeyboardKey.escape) {
      _showExit(!_leaving);
    } else if (!_leaving) {
      _readKey(key, node.hasPrimaryFocus);
    }
    return KeyEventResult.handled;
  }

  void _readKey(LogicalKeyboardKey key, bool primary) {
    if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) {
      _advance(branch: false);
    } else if (key == LogicalKeyboardKey.digit2 ||
        key == LogicalKeyboardKey.numpad2) {
      _advance(branch: true);
    } else if (key == LogicalKeyboardKey.keyE) {
      _advance(inspect: true);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _advance();
    } else if (primary &&
        (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter)) {
      _advance(inspect: _current.inspect != null);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && mounted) _showExit(!_leaving);
    },
    child: Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: Material(
        color: const Color(0xff18272e),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeFocus(
              excluding: _leaving,
              child: MemoryStage(
                sequence: widget.sequence,
                card: _current,
                index: _page,
                count: _pages.length + (_pages.last.choice == null ? 0 : 1),
                turn: _turn,
                onInspect: () => _advance(inspect: true),
                onNext: () => _advance(),
                onChoose: (other) => _advance(branch: other),
                onClose: () => _showExit(true),
                voiceControl: _voiceControl(),
                last: _last,
                finishing: widget.finishing,
              ),
            ),
            if (_leaving) _exitPrompt(),
          ],
        ),
      ),
    ),
  );

  Widget _exitPrompt() => ColoredBox(
    color: const Color(0xec18272e),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '现在离开，本关不会通关。',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                children: [
                  TextButton(
                    onPressed: widget.onExit,
                    child: const Text(
                      '离开本关',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => _showExit(false),
                    child: const Text('留下来'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
