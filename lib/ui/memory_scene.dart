import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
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
    this.finishing = false,
  });

  final MemorySequence sequence;
  final ValueChanged<bool?> onDone;
  final VoidCallback onExit;
  final bool finishing;

  @override
  State<MemoryScene> createState() => _MemorySceneState();
}

class _MemorySceneState extends State<MemoryScene>
    with SingleTickerProviderStateMixin {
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
    _focus.dispose();
    _turn.dispose();
    super.dispose();
  }

  // 每张必须实际出现。屏蔽上一个动作的连击、长按和松键，不设自动翻页。
  void _reveal() {
    _turn.duration = Duration(
      milliseconds: (380 + _current.text.runes.length * 11).clamp(540, 990),
    );
    _turn.forward(from: 0);
  }

  void _advance({bool inspect = false, bool? branch}) {
    if (_leaving || _finished || !_turn.isCompleted) return;
    if ((_current.inspect != null) != inspect) return;
    final fork = _current.choice;
    if ((fork != null) != (branch != null)) return;
    if (AudioService.instance.musicNeedsTap) {
      AudioService.instance.unlockAudio();
    }
    if (_last) {
      _finished = true;
      widget.onDone(_branch);
      return;
    }
    setState(() {
      if (fork != null && branch != null) {
        _branch = branch;
        final face = _current.portrait;
        _pages.add(
          RunCard(
            face?.speaker ?? '你',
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
      setState(() => _leaving = !_leaving);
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
      if (!popped && mounted) setState(() => _leaving = !_leaving);
    },
    child: Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: Material(
        color: const Color(0xff261926),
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
                onClose: () => setState(() => _leaving = true),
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
    color: const Color(0xee201322),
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
                    onPressed: () => setState(() => _leaving = false),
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
