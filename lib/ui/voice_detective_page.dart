import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

class VoiceDetectivePage extends StatefulWidget {
  const VoiceDetectivePage({super.key, this.audio});

  final AudioService? audio;

  @override
  State<VoiceDetectivePage> createState() => _VoiceDetectivePageState();
}

enum _Tone {
  tap('轻声', Icons.circle_outlined),
  chime('高声', Icons.music_note_outlined),
  rest('停', Icons.remove);

  const _Tone(this.label, this.icon);

  final String label;
  final IconData icon;
}

typedef _Person = ({String name, String mark, List<_Tone> pattern});
typedef _Case = ({
  String title,
  String scene,
  String record,
  String mark,
  List<_Tone> pattern,
  List<_Person> people,
});

const List<_Case> _cases = [
  (
    title: '窗边那封信',
    scene: '有人把信留在窗边。门外有四拍声，信背面还有一个记号。',
    record: '信背面是花的记号。',
    mark: '花',
    pattern: [_Tone.chime, _Tone.rest, _Tone.tap, _Tone.chime],
    people: [
      (
        name: '小月',
        mark: '星',
        pattern: [_Tone.chime, _Tone.rest, _Tone.tap, _Tone.chime],
      ),
      (
        name: '小雨',
        mark: '花',
        pattern: [_Tone.chime, _Tone.rest, _Tone.tap, _Tone.chime],
      ),
      (
        name: '小白',
        mark: '花',
        pattern: [_Tone.tap, _Tone.chime, _Tone.rest, _Tone.chime],
      ),
    ],
  ),
  (
    title: '最后一盏灯',
    scene: '关灯前有人在门口停了一下。门边留下四拍声，灯下留了一张卡。',
    record: '卡上是月亮的记号。',
    mark: '月亮',
    pattern: [_Tone.tap, _Tone.chime, _Tone.chime, _Tone.rest],
    people: [
      (
        name: '小月',
        mark: '星',
        pattern: [_Tone.tap, _Tone.chime, _Tone.chime, _Tone.rest],
      ),
      (
        name: '小雨',
        mark: '月亮',
        pattern: [_Tone.chime, _Tone.tap, _Tone.chime, _Tone.rest],
      ),
      (
        name: '小白',
        mark: '月亮',
        pattern: [_Tone.tap, _Tone.chime, _Tone.chime, _Tone.rest],
      ),
    ],
  ),
];

enum _Listen { scene, sample }

class _VoiceDetectivePageState extends State<VoiceDetectivePage>
    with WidgetsBindingObserver {
  static const _world = 2;
  static final _cadence = Duration(
    microseconds:
        (60 * Duration.microsecondsPerSecond / SongProfile.of(_world).bpm)
            .round(),
  );
  static final _ink = SongWorldTheme.reflection.dark;
  final _owner = Object();
  Timer? _playback;
  _Listen? _listening;
  int _playhead = -1;
  int _caseIndex = 0;
  int? _selected;
  bool _signalRead = false;
  bool _recordRead = false;
  bool _compared = false;
  bool _solved = false;
  bool _song = false;
  bool _retrySong = false;
  String _feedback = '';

  AudioService get _audio => widget.audio ?? AudioService.instance;
  _Case get _case => _cases[_caseIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    if (_listening != null || _song) {
      setState(_clearPlayback);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clearPlayback();
    super.dispose();
  }

  void _clearPlayback() {
    _playback?.cancel();
    _playback = null;
    _listening = null;
    _playhead = -1;
    if (_song) {
      _song = _retrySong = false;
      unawaited(_audio.stopBgm(owner: _owner).catchError((Object _) {}));
    }
  }

  Future<void> _toggleSong() async {
    if (_song && !_retrySong) {
      setState(_clearPlayback);
      return;
    }
    if (!_audio.musicOn) {
      setState(() => _feedback = '音乐已关闭，还能查看声音线索。');
      return;
    }
    final starting = !_song;
    setState(() {
      if (starting) _clearPlayback();
      _song = true;
    });
    try {
      final play = starting
          ? _audio.startBgm(
              worldIndex: _world,
              owner: _owner,
              rememberPosition: false,
            )
          : Future<void>.value();
      await Future.wait([play, _audio.unlockAudio(force: true)]);
      if (mounted && _song) setState(() => _retrySong = _audio.musicNeedsTap);
    } catch (_) {
      if (mounted && _song) setState(() => _retrySong = true);
    }
  }

  void _listen(_Listen source, List<_Tone> pattern) {
    setState(() {
      _clearPlayback();
      _listening = source;
      if (source == _Listen.scene) _signalRead = true;
    });
    unawaited(_audio.unlockAudio().catchError((Object _) {}));

    // These are short existing game sounds, not speech or guesses about the recording.
    void note(int index) {
      setState(() => _playhead = index);
      final sound = switch (pattern[index]) {
        _Tone.tap => _audio.click(),
        _Tone.chime => _audio.coin(),
        _Tone.rest => null,
      };
      if (sound != null) unawaited(sound.catchError((Object _) {}));
    }

    note(0);
    _playback = Timer.periodic(_cadence, (timer) {
      if (timer.tick < pattern.length) {
        note(timer.tick);
      } else {
        setState(_clearPlayback);
      }
    });
  }

  void _verify() {
    final person = _case.people[_selected!];
    final sameRhythm = listEquals(person.pattern, _case.pattern);
    final sameRecord = person.mark == _case.mark;
    setState(() {
      _clearPlayback();
      _solved = sameRhythm && sameRecord;
      _feedback = _solved
          ? '两条线索都对上了，是${person.name}。'
          : sameRhythm
          ? '节拍对上了，但记号不同。'
          : sameRecord
          ? '记号对上了，但声音顺序不同。'
          : '声音和记号都不同，再看看线索。';
    });
  }

  Widget _evidence() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EvidencePanel(
          title: '01  声音线索',
          children: [
            if (_signalRead)
              _SoundStrip(
                tones: _case.pattern,
                active: _listening == _Listen.scene ? _playhead : -1,
              )
            else
              const Text('可以听，也可以直接查看这四拍。'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  key: const Key('voice-replay-scene'),
                  onPressed: () => _listen(_Listen.scene, _case.pattern),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('重放线索'),
                ),
                if (!_signalRead)
                  TextButton(
                    key: const Key('voice-show-rhythm'),
                    onPressed: () => setState(() => _signalRead = true),
                    child: const Text('查看拍点'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        _EvidencePanel(
          title: '02  现场记录',
          children: [
            if (_recordRead)
              Text(_case.record)
            else
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('voice-open-record'),
                  icon: const Icon(Icons.description_outlined),
                  onPressed: () => setState(() => _recordRead = true),
                  label: const Text('查看记录'),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _investigate() {
    final selected = _selected;
    final canVerify =
        selected != null && _signalRead && _recordRead && _compared;
    return _EvidencePanel(
      title: '03  比对人物',
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 3,
          children: [
            for (var i = 0; i < _case.people.length; i++)
              ChoiceChip(
                key: ValueKey('voice-person-$i'),
                label: Text(_case.people[i].name),
                selected: selected == i,
                onSelected: _solved
                    ? null
                    : (_) => setState(() {
                        _clearPlayback();
                        _selected = i;
                        _compared = false;
                        _feedback = '';
                      }),
              ),
          ],
        ),
        if (selected != null) ...[
          Text('人物记号：${_case.people[selected].mark}'),
          if (_compared)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _SoundStrip(
                tones: _case.people[selected].pattern,
                active: _listening == _Listen.sample ? _playhead : -1,
              ),
            ),
          if (!_solved)
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  key: const Key('voice-compare'),
                  onPressed: _signalRead
                      ? () => setState(() => _compared = true)
                      : null,
                  child: const Text('比对拍点'),
                ),
                if (_compared)
                  TextButton.icon(
                    key: const Key('voice-replay-sample'),
                    onPressed: () =>
                        _listen(_Listen.sample, _case.people[selected].pattern),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('重放样本'),
                  ),
              ],
            ),
        ],
        if (_feedback.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _feedback,
                style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        if (_solved)
          FilledButton(
            key: const Key('voice-next-case'),
            onPressed: () => setState(() {
              _clearPlayback();
              _caseIndex = (_caseIndex + 1) % _cases.length;
              _selected = null;
              _signalRead = _recordRead = _compared = _solved = false;
              _feedback = '';
            }),
            child: Text(_caseIndex == _cases.length - 1 ? '再看第一件' : '下一件'),
          )
        else ...[
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('voice-verify'),
            onPressed: canVerify ? _verify : null,
            child: const Text('核对答案'),
          ),
          if (!canVerify)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('先看两条线索，再比对一个人的拍点。'),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MacaronColors.cream,
        title: const Text('谁 · 声音侦探'),
        actions: [
          IconButton(
            tooltip: _retrySong ? '再点一下播放歌曲' : (_song ? '关闭歌曲' : '播放歌曲'),
            icon: Icon(
              _song && !_retrySong
                  ? Icons.music_note
                  : Icons.music_note_outlined,
            ),
            onPressed: _toggleSong,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: LayoutBuilder(
              builder: (context, size) {
                final head = ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/worlds/reflection.webp',
                          fit: BoxFit.cover,
                          cacheWidth: 1050,
                        ),
                      ),
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: Color(0xBF231C32)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '声音手记 · ${_caseIndex + 1} / ${_cases.length}',
                              style: const TextStyle(
                                color: MacaronColors.sky,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _case.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: MacaronColors.softWhite,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _case.scene,
                              style: const TextStyle(
                                color: MacaronColors.softWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                  children: [
                    head,
                    const SizedBox(height: 10),
                    if (size.maxWidth >= 660)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _evidence()),
                          const SizedBox(width: 10),
                          Expanded(child: _investigate()),
                        ],
                      )
                    else ...[
                      _evidence(),
                      const SizedBox(height: 8),
                      _investigate(),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidencePanel extends StatelessWidget {
  const _EvidencePanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MacaronColors.softWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD8DEE5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 7),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SoundStrip extends StatelessWidget {
  const _SoundStrip({required this.tones, required this.active});

  final List<_Tone> tones;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < tones.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(
                label: '第 ${i + 1} 拍，${tones[i].label}',
                selected: active == i,
                excludeSemantics: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: active == i
                        ? const Color(0xFFC8DEE7)
                        : const Color(0xFFF0F2F4),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: active == i
                          ? SongWorldTheme.reflection.dark
                          : Colors.transparent,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Icon(
                          tones[i].icon,
                          size: 19,
                          color: SongWorldTheme.reflection.dark,
                        ),
                        Text(
                          tones[i].label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: MacaronColors.cocoa,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
