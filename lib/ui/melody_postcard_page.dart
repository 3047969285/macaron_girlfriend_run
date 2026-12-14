import 'dart:async';

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

enum _PostcardNote {
  doNote('Do', '1', AudioCue.postcardDo),
  re('Re', '2', AudioCue.postcardRe),
  mi('Mi', '3', AudioCue.postcardMi),
  sol('Sol', '5', AudioCue.postcardSol),
  la('La', '6', AudioCue.postcardLa);

  const _PostcardNote(this.name, this.degree, this.cue);
  final String name, degree;
  final AudioCue cue;
}

/// 四拍都由玩家谱写。音符可重复、顺序可改；没有唯一答案。
class MelodyPostcardPage extends StatefulWidget {
  const MelodyPostcardPage({super.key});

  @override
  State<MelodyPostcardPage> createState() => _MelodyPostcardPageState();
}

class _MelodyPostcardPageState extends State<MelodyPostcardPage>
    with WidgetsBindingObserver {
  static const _theme = SongWorldTheme.firstLove;
  final _audio = AudioService.instance;
  final _beats = List<_PostcardNote?>.filled(4, null);
  int _selected = 0;
  int? _playing;
  Timer? _phraseClock;
  bool _finished = false;
  bool _allNotesDispatched = true;
  bool _saveFailed = false;
  bool _listeningOriginal = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final postcard = SaveService.instance.songWorldPostcard;
    if (postcard != null && postcard.length == _beats.length) {
      final pitches = {
        for (final note in _PostcardNote.values) note.degree: note,
      };
      final stored = postcard.split('').map((pitch) => pitches[pitch]).toList();
      if (!stored.contains(null)) {
        _beats.setAll(0, stored);
        _finished = true;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _playing != null) {
      _phraseClock?.cancel();
      setState(() => _playing = null);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _phraseClock?.cancel();
    if (_listeningOriginal) unawaited(_audio.stopBgm(owner: this));
    super.dispose();
  }

  void _writeNote(_PostcardNote note) {
    _audio.auditionNote(note.cue);
    setState(() {
      _beats[_selected] = note;
      _selected = (_selected + 1) % _beats.length;
      _finished = false;
      _saveFailed = false;
    });
  }

  void _playPhrase() {
    if (_playing != null || _beats.contains(null)) return;
    if (_listeningOriginal) {
      unawaited(_audio.stopBgm(owner: this));
      _listeningOriginal = false;
    }
    final phrase = _beats.cast<_PostcardNote>().toList(growable: false);
    final beatLength = Duration(
      milliseconds: (60000 / SongProfile.of(0).bpm).round(),
    );
    _allNotesDispatched = _audio.auditionNote(phrase.first.cue);
    setState(() {
      _finished = false;
      _saveFailed = false;
      _playing = 0;
    });
    _phraseClock = Timer.periodic(beatLength, (clock) async {
      final former = _playing;
      if (former == null || !mounted) {
        clock.cancel();
        return;
      }
      final next = former + 1;
      if (next == phrase.length) {
        clock.cancel();
        setState(() {
          _finished = true;
          _playing = null;
        });
        final code = phrase.map((note) => note.degree).join();
        final saved = await SaveService.instance
            .saveSongWorldPostcard(code)
            .catchError((Object _) => false);
        if (!saved &&
            mounted &&
            _finished &&
            _beats.map((note) => note?.degree).join() == code) {
          setState(() => _saveFailed = true);
        }
      } else {
        final dispatched = _audio.auditionNote(phrase[next].cue);
        setState(() {
          _allNotesDispatched = _allNotesDispatched && dispatched;
          _playing = next;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = !_beats.contains(null);
    final playing = _playing != null;
    final exit = _finished
        ? switch (_beats.last!.index.compareTo(_beats.first!.index)) {
            1 => ('写给春风', '最后一拍比第一拍高，像把旋律送上了风。'),
            -1 => ('写给落日', '最后一拍慢慢落回去，像一天的温柔收尾。'),
            _ => ('写给此刻', '最后一拍回到开头，像轻轻回到同一句话。'),
          }
        : null;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _phraseClock?.cancel();
      },
      child: Scaffold(
        backgroundColor: const Color(0xfffff4ed),
        appBar: AppBar(
          backgroundColor: const Color(0xfffff4ed),
          foregroundColor: _theme.dark,
          title: const Text('素颜 · 旋律明信片'),
          actions: [
            TextButton.icon(
              onPressed: playing
                  ? null
                  : () {
                      setState(() => _listeningOriginal = !_listeningOriginal);
                      if (_listeningOriginal) {
                        unawaited(
                          _audio.startBgm(owner: this, rememberPosition: false),
                        );
                      } else {
                        unawaited(_audio.stopBgm(owner: this));
                      }
                    },
              icon: Icon(
                _listeningOriginal
                    ? Icons.pause_rounded
                    : Icons.headphones_rounded,
              ),
              label: Text(_listeningOriginal ? '暂停原曲' : '听原曲'),
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: Image(
                image: songLandscape(0),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xdbfff3eb), Color(0xabffe4ed)],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xfbfffcf9),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xffebc5c7)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2f7a4d57),
                            blurRadius: 30,
                            offset: Offset(0, 11),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(17),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '给你写四拍',
                              style: TextStyle(
                                color: MacaronColors.cocoa,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '点音符填满四拍；选中任意一拍就能改。明信片只存这台设备。',
                              style: TextStyle(
                                color: _theme.dark,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (var i = 0; i < _beats.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 6),
                                  Expanded(
                                    child: _beatPad(
                                      beat: i,
                                      note: _beats[i],
                                      playing: _playing == i,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                for (final note in _PostcardNote.values)
                                  OutlinedButton(
                                    key: ValueKey('note-${note.degree}'),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(48, 46),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                      ),
                                      foregroundColor: _theme.dark,
                                      side: const BorderSide(
                                        color: Color(0xffd8a6af),
                                      ),
                                    ),
                                    onPressed: playing
                                        ? null
                                        : () => _writeNote(note),
                                    child: Text(note.name),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                FilledButton.icon(
                                  key: const ValueKey('play-postcard'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _theme.dark,
                                    minimumSize: const Size(48, 46),
                                  ),
                                  onPressed: !ready || playing
                                      ? null
                                      : _playPhrase,
                                  icon: Icon(
                                    playing
                                        ? Icons.graphic_eq_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    playing
                                        ? '正在播放'
                                        : exit == null
                                        ? '试听并完成'
                                        : '重听明信片',
                                  ),
                                ),
                                TextButton(
                                  onPressed:
                                      playing ||
                                          _beats.every((beat) => beat == null)
                                      ? null
                                      : () => setState(() {
                                          _beats.fillRange(
                                            0,
                                            _beats.length,
                                            null,
                                          );
                                          _selected = 0;
                                          _finished = false;
                                        }),
                                  child: const Text('清空这段'),
                                ),
                              ],
                            ),
                            if (exit != null) ...[
                              const SizedBox(height: 8),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  '${exit.$1} · ${_beats.map((note) => note!.degree).join(' · ')}',
                                  key: const ValueKey('postcard-ending'),
                                  style: TextStyle(
                                    color: _theme.dark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(exit.$2),
                              if (_saveFailed) const Text('这次没有存好，可重听再试。'),
                            ],
                            if (!_audio.soundOn ||
                                (_finished && !_allNotesDispatched))
                              Text(
                                _audio.soundOn
                                    ? '部分琴音未能播放，可点重听。'
                                    : '现在没有音效，四拍会依次高亮。',
                                style: TextStyle(color: _theme.dark),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _beatPad({
    required int beat,
    required _PostcardNote? note,
    required bool playing,
  }) {
    final selected = _playing == null && _selected == beat;
    return Semantics(
      selected: selected || playing,
      label: '第 ${beat + 1} 拍，${note?.name ?? '待填'}',
      child: OutlinedButton(
        key: ValueKey('postcard-beat-$beat'),
        onPressed: _playing != null
            ? null
            : () => setState(() => _selected = beat),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          foregroundColor: _theme.dark,
          backgroundColor: selected ? const Color(0xffffe8ed) : null,
          disabledBackgroundColor: playing ? _theme.dark : null,
          disabledForegroundColor: playing ? Colors.white : _theme.dark,
          side: BorderSide(
            color: (selected || playing)
                ? _theme.dark
                : const Color(0xffefd1d5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${beat + 1} 拍', style: const TextStyle(fontSize: 10)),
            Text(
              note?.degree ?? '＋',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
