import 'dart:async';

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

enum _Cue {
  lamp('熄灯', Icons.lightbulb_outline),
  window('开窗', Icons.window_outlined),
  birds('放飞', Icons.flutter_dash),
  sun('日出', Icons.wb_sunny_outlined);

  const _Cue(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 《5点20AM》的导演玩法。每个镜头占四拍，顺序实际改变场景。
class DawnDirectorPage extends StatefulWidget {
  const DawnDirectorPage({super.key});

  @override
  State<DawnDirectorPage> createState() => _DawnDirectorPageState();
}

class _DawnDirectorPageState extends State<DawnDirectorPage> {
  static const _beat = Duration(milliseconds: 480);
  final _timeline = <_Cue>[];
  Timer? _clock;
  int _played = 0;
  bool _music = false;
  bool _windowOpen = false;
  bool _lampOn = true;
  bool _sunUp = false;
  bool _birdsOut = false;
  bool _caughtLight = false;
  String _frame = '窗还是关着的，桌上一盏灯。';
  String? _ending;

  bool get _playing => _clock?.isActive ?? false;

  void _toggleMusic() {
    final audio = AudioService.instance;
    if (_music) {
      unawaited(audio.stopBgm(owner: this));
    } else {
      unawaited(audio.unlockAudio());
      unawaited(
        audio.startBgm(worldIndex: 4, owner: this, rememberPosition: false),
      );
    }
    setState(() => _music = !_music);
  }

  @override
  void dispose() {
    _clock?.cancel();
    if (_music) unawaited(AudioService.instance.stopBgm(owner: this));
    super.dispose();
  }

  void _play() {
    if (_playing || _timeline.length != _Cue.values.length) return;
    setState(() {
      _played = 0;
      _windowOpen = false;
      _lampOn = true;
      _sunUp = false;
      _birdsOut = false;
      _caughtLight = false;
      _frame = '开场：桌灯还亮着，窗外没亮。';
      _ending = null;
      _clock = Timer.periodic(_beat * 4, (timer) {
        setState(() {
          _apply(_timeline[_played++]);
          if (_played == _timeline.length) {
            timer.cancel();
            _ending = switch ((_birdsOut, _caughtLight)) {
              (true, true) => '结尾：《迎光》。第一束晨光进了屋，鸟群也飞进同一轮日出。',
              (true, false) => '结尾：《迟来的清晨》。鸟最终飞出了窗，但第一束晨光没能及时进屋。',
              (false, true) => '结尾：《窗边来客》。晨光先进屋，小鸟却留在窗台上。',
              (false, false) => '结尾：《静物》。最早的阳光和鸟鸣都留在窗外。',
            };
          }
        });
      });
    });
  }

  void _apply(_Cue cue) {
    switch (cue) {
      case _Cue.lamp:
        _lampOn = false;
        _frame = _sunUp && _windowOpen ? '桌灯熄了，书页仍被晨光照着。' : '桌灯熄了，书页没入蓝灰。';
      case _Cue.window:
        _windowOpen = true;
        _frame = _sunUp ? '窗掀开时，太阳已升起。屋里慢慢变亮。' : '窗掀开，冷风吹动了纸角。';
      case _Cue.birds:
        _birdsOut = _windowOpen;
        _frame = _birdsOut ? '小鸟掠过打开的窗框，飞进天空。' : '窗关着。小鸟只跳到窗台，没能飞出去。';
      case _Cue.sun:
        _sunUp = true;
        _caughtLight = _windowOpen;
        _frame = _caughtLight ? '第一束斜斜的光穿过窗框，落在书页上。' : '日出落在窗外，合着的窗挡住了第一束光。';
    }
  }

  @override
  Widget build(BuildContext context) {
    const theme = SongWorldTheme.dawn;
    final light = _sunUp && _windowOpen
        ? const Color(0xFFF4B466)
        : _lampOn
        ? const Color(0xFF68504C)
        : const Color(0xFF3A4161);
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF5E6),
        foregroundColor: theme.dark,
        title: const Text('5点20AM · 清晨导演'),
        actions: [
          IconButton(
            tooltip: _music ? '停止播放《5点20AM》' : '播放《5点20AM》',
            onPressed: _toggleMusic,
            icon: Icon(_music ? Icons.music_off : Icons.music_note),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.dark,
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                          image: songLandscape(4),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 360),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: light.withValues(alpha: .89),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _lampOn
                                      ? Icons.lightbulb
                                      : Icons.lightbulb_outline,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 14),
                                Icon(
                                  _windowOpen
                                      ? Icons.open_in_full
                                      : Icons.window_outlined,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 14),
                                if (_birdsOut)
                                  const Icon(
                                    Icons.flutter_dash,
                                    color: Colors.white,
                                  ),
                                if (_sunUp)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 14),
                                    child: Icon(
                                      Icons.wb_sunny,
                                      color: Colors.white,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _frame,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('125 BPM · 每个镜头四拍。点选镜头安排顺序，点时间轴上的镜头可撤下重排。'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final cue in _Cue.values)
                          OutlinedButton.icon(
                            onPressed: _playing || _timeline.contains(cue)
                                ? null
                                : () => setState(() {
                                    _timeline.add(cue);
                                    _ending = null;
                                  }),
                            icon: Icon(cue.icon, size: 16),
                            label: Text(cue.label),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: List.generate(_Cue.values.length, (i) {
                        final cue = i < _timeline.length ? _timeline[i] : null;
                        final label = '${i * 4 + 1}拍：${cue?.label ?? '空镜'}';
                        return InputChip(
                          label: Text(label),
                          selected: _playing && i + 1 == _played,
                          deleteButtonTooltipMessage: cue == null
                              ? null
                              : '撤下${cue.label}',
                          onDeleted: _playing || cue == null
                              ? null
                              : () => setState(() {
                                  _timeline.removeAt(i);
                                  _ending = null;
                                }),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.dark,
                      ),
                      onPressed:
                          _playing || _timeline.length != _Cue.values.length
                          ? null
                          : _play,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(_playing ? '正在放映' : '放映时间轴'),
                    ),
                    if (_ending case final ending?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            ending,
                            style: const TextStyle(height: 1.55),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
