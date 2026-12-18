import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/ui/flight_picture.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/paper_route.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

const _gold = Color(0xffffdb94);
const _ink = Color(0xff301e36);
const _paper = Color(0xfffff8e9);
const _script = TextStyle(
  fontFamily: 'LetterSerif',
  fontFamilyFallback: MacaronColors.serifFallback,
  fontWeight: FontWeight.w800,
  fontSize: 23,
  color: _paper,
  shadows: [Shadow(color: Colors.black54, offset: Offset(0, 1), blurRadius: 4)],
);

/// 完成后把信交还本关。关内的飞行成绩不写入主线星级。
enum FlightResult {
  missed,
  single,
  paired,
  perfect;

  bool get delivered => this == paired || this == perfect;

  String answer(int world) {
    if (this == missed) return '墨水化开了。这次，信上只有雨声。';
    if (this == single) return '收到半颗心。另一半，我替你留着。';
    return const [
      '伞下还有一半，留给你。',
      '听见铃声了吗？我也在赶路。',
      '雾散之前，我把心的另一半画好了。',
      '不用再练了。我也喜欢你。',
      '五点二十了，陪我等一次日出吧。',
      '我认得这只纸鸟。回头，我就在这里。',
    ][world];
  }
}

class PaperFlight extends StatefulWidget {
  const PaperFlight({super.key, required this.world, required this.level, this.onReply});
  final int world, level;
  final ValueChanged<String>? onReply;

  @override
  State<PaperFlight> createState() => _PaperFlightState();
}

class _PaperFlightState extends State<PaperFlight>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _route = PaperRoute(widget.world, widget.level);
  late final _picture = FlightPicture(
    _route,
    SongWorldTheme.forWorld(widget.world),
  );
  late final Ticker _ticker;
  Duration? _last;
  int? _pointer;
  bool _hidden = false;
  bool _closed = false;
  final _controls = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick)..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _hidden = state != AppLifecycleState.resumed;
    _clearSteering();
  }

  @override
  void didChangeMetrics() => _clearSteering();

  void _clearSteering() {
    _pointer = null;
    _last = null;
    _route.steer(0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _route.dispose();
    _controls.dispose();
    super.dispose();
  }

  void _tick(Duration stamp) {
    if (_hidden || _closed) return;
    final prev = _last;
    _last = stamp;
    if (prev == null) return;
    final before = (_route.hearts, _route.stars, _route.hurt);
    _route.advance((stamp - prev).inMicroseconds * 1e-6);
    if (_route.finished) {
      _ticker.stop();
      if (_route.paired) AudioService.instance.surprise();
      widget.onReply?.call(_result!.answer(widget.world));
      setState(() {});
    } else if (before != (_route.hearts, _route.stars, _route.hurt)) {
      final note = _route.hurt
          ? AudioCue.postcardDo
          : _route.hearts > before.$1
          ? AudioCue.postcardSol
          : AudioCue.postcardMi;
      unawaited(AudioService.instance.collectNote(note));
      setState(() {});
    }
  }

  FlightResult? get _result {
    if (!_route.finished) return null;
    if (_route.perfect) return FlightResult.perfect;
    if (_route.paired) return FlightResult.paired;
    return _route.hearts == 1 ? FlightResult.single : FlightResult.missed;
  }

  void _return() {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop(_result);
  }

  void _flightAction() {
    if (_route.finished) {
      _return();
      return;
    }
    _controls.requestFocus();
    setState(() {
      if (_route.flying) {
        _route.flip();
      } else {
        _route.launch();
      }
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final down = event is KeyDownEvent;
    final up = event is KeyUpEvent;
    if (down && key == LogicalKeyboardKey.escape) {
      _return();
    } else if (down && key == LogicalKeyboardKey.space) {
      if (_route.finished) {
        _return();
      } else {
        setState(_route.flip);
      }
    } else if (down && key == LogicalKeyboardKey.enter) {
      _flightAction();
    } else if (down || up) {
      final direction = switch (key) {
        LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => -1,
        LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => 1,
        _ => 0,
      };
      if (direction != 0) setState(() => _route.steer(up ? 0 : direction));
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => GameViewport(
    showHint: false,
    onGeometryChanged: _clearSteering,
    child: Material(
      color: _ink,
      child: Focus(
        focusNode: _controls,
        autofocus: true,
        onKeyEvent: _key,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _River(world: widget.world, level: widget.level),
            SafeArea(
              child: LayoutBuilder(
                builder: (_, bounds) => _scene(bounds.biggest),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _scene(Size size) {
    final compact = size.height < 400 || size.width < 650;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!_route.finished) _surface(size),
        if (!_route.finished)
          Align(alignment: Alignment.topCenter, child: _header(compact)),
        if (!_route.finished)
          Align(
            alignment: Alignment.bottomCenter,
            child: _instructions(compact),
          ),
        if (_result case final result?) _letter(result, compact),
      ],
    );
  }

  Widget _surface(Size size) {
    void plot(Offset p) =>
        _route.draw(Offset(p.dx / size.width, p.dy / size.height));
    return Listener(
      key: const ValueKey('flight-paper'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_pointer != null) return;
        _pointer = e.pointer;
        plot(e.localPosition);
      },
      onPointerMove: (e) {
        if (_pointer == e.pointer) plot(e.localPosition);
      },
      onPointerCancel: (e) {
        if (_pointer == e.pointer) _clearSteering();
      },
      onPointerUp: (e) {
        if (_pointer != e.pointer) return;
        _pointer = null;
        if (!_route.flying && _route.path.last.dx > .21) _flightAction();
      },
      child: RepaintBoundary(child: CustomPaint(painter: _picture)),
    );
  }

  Widget _header(bool compact) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 10 : 28,
      vertical: compact ? 2 : 14,
    ),
    child: Row(
      children: [
        Text('纸鸟来信', style: _script.copyWith(fontSize: compact ? 17 : 26)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 22),
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                _route.trick,
                style: TextStyle(
                  color: _gold,
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const Icon(Icons.favorite_rounded, color: Color(0xffff8aaf), size: 19),
        Text('  ${_route.hearts} / 2', style: const TextStyle(color: _paper)),
        const SizedBox(width: 20),
        const Icon(Icons.star_rounded, color: _gold, size: 21),
        Text('  ${_route.stars} / 3', style: const TextStyle(color: _paper)),
        const SizedBox(width: 10),
        IconButton(
          tooltip: '返回跑酷',
          onPressed: _return,
          icon: const Icon(Icons.close_rounded, color: _paper),
        ),
      ],
    ),
  );

  Widget _instructions(bool compact) => Padding(
    padding: EdgeInsets.fromLTRB(14, 0, 14, compact ? 5 : 22),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: IgnorePointer(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _route.flying
                    ? '上下拖动或按 ↑ ↓ 调整  ·  空格翻面躲开墨团'
                    : '向右画线穿过两半心，松手起飞  ·  也可按 ↑ ↓ 操控',
                style: TextStyle(
                  fontSize: compact ? 13 : 17,
                  color: _paper,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        _button(_route.flying ? '翻面' : '起飞', _flightAction),
      ],
    ),
  );

  Widget _letter(FlightResult result, bool compact) => Container(
    color: const Color(0x800f1027),
    padding: const EdgeInsets.all(10),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result.delivered ? '收到了你的回信' : '只差一点',
              style: _script.copyWith(fontSize: 18, color: _gold),
            ),
            const SizedBox(height: 12),
            Text(
              result.answer(widget.world),
              style: _script.copyWith(fontSize: compact ? 20 : 30),
            ),
            const SizedBox(height: 12),
            Text(
              result.delivered
                  ? '星光  ${_route.stars} / 3    ·    回到跑道，护盾保护你 ${result == FlightResult.perfect ? 6 : 3} 秒'
                  : '试试在两半心之间翻面，别碰到黑色的墨团。',
              style: const TextStyle(color: _paper),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!result.delivered)
                  TextButton(
                    onPressed: _retry,
                    child: const Text('再飞一次', style: TextStyle(color: _gold)),
                  ),
                const SizedBox(width: 12),
                _button('继续跑', _return),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  void _retry() {
    _clearSteering();
    _route.reset();
    _ticker.start();
    _controls.requestFocus();
    setState(() {});
  }

  Widget _button(String label, VoidCallback tap) => FilledButton(
    style: FilledButton.styleFrom(
      foregroundColor: _ink,
      backgroundColor: _gold,
      minimumSize: const Size(96, 40),
      shape: const StadiumBorder(),
    ),
    onPressed: tap,
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
  );
}

class _River extends StatelessWidget {
  const _River({required this.world, required this.level});
  final int world, level;

  @override
  Widget build(BuildContext context) {
    final photo = playLandscape(world, level, View.of(context).physicalSize);
    final image = Image(
      image: photo,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      alignment: const Alignment(0, .29),
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              Expanded(child: SizedBox.expand(child: image)),
              Expanded(
                child: SizedBox.expand(
                  child: Transform.flip(flipY: true, child: image),
                ),
              ),
            ],
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xd51d162d),
                  Color(0x773e223d),
                  Color(0x702f223a),
                  Color(0x93203863),
                  Color(0x9a1e2453),
                  Color(0xee130f2e),
                ],
                stops: [0, .23, .498, .502, .74, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
