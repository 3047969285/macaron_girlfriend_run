import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';

CueBank createCueBank() => _NativeCues();

/// 每种音效有自己的固定声道。连吃糖果不会挤掉下一次载具/强化的声音。
class _NativeCues implements VoiceCueBank {
  final _voices = <AudioCue, List<_Voice>>{};
  _Voice? _theme, _spoken;
  double _sound = 1, _music = 1;

  @override
  Future<void> warm() async {
    if (_voices.isNotEmpty) return;
    final jobs = <Future<void>>[];
    for (final cue in AudioCue.values) {
      final source = cue.asset == null
          ? BytesSource(cue.synthesize!())
          : AssetSource(cue.asset!);
      final voices = _voices[cue] = [];
      for (var i = 0; i < cue.voices; i++) {
        final voice = _Voice(cue);
        voices.add(voice);
        jobs.add(voice.prepare(source, cue.loop ? _music : _sound));
      }
    }
    await Future.wait(jobs);
  }

  @override
  void setVolumes(double sound, double music) {
    if (sound <= 0) stopVoice();
    _sound = sound;
    _music = music;
    for (final pool in _voices.values) {
      for (final voice in pool) {
        voice.setVolume(voice.cue.loop ? music : sound);
      }
    }
  }

  @override
  void unlock() {}

  @override
  bool play(AudioCue cue) {
    final voices = _voices[cue];
    if (voices == null) return false;
    for (final voice in voices) {
      if (!voice.ready) continue;
      if (cue.loop) {
        stopTheme();
        _theme = voice;
      }
      if (cue.isFinale) {
        stopVoice();
        _spoken = voice;
      }
      voice.play();
      return true;
    }
    // 同类声音全在响时合并这一击，不在事件处理里临时创建播放器。
    return false;
  }

  @override
  void stopVoice() {
    final voice = _spoken;
    _spoken = null;
    if (voice != null && !voice.ready) unawaited(voice.reset());
  }

  @override
  void stopTheme() {
    final voice = _theme;
    _theme = null;
    if (voice != null) unawaited(voice.reset());
  }
}

class _Voice {
  _Voice(this.cue);

  final AudioCue cue;
  final _player = AudioPlayer()..positionUpdater = null;
  bool ready = false;
  double _volume = 1;
  Duration _offset = Duration.zero;
  Timer? _fade, _end;

  Future<void> prepare(Source source, double volume) async {
    _volume = volume;
    try {
      await _player.setReleaseMode(
        cue.loop ? ReleaseMode.loop : ReleaseMode.stop,
      );
      try {
        await _player.setSource(source);
        _offset = cue.offset;
      } catch (_) {
        if (cue.asset == null || cue.synthesize == null) rethrow;
        await _player.setSource(BytesSource(cue.synthesize!()));
      }
      if (_offset != Duration.zero) await _player.seek(_offset);
      await _player.setVolume(_volume);
      if (!cue.loop && cue.length == null) {
        _player.onPlayerComplete.listen(
          (_) => ready = true,
          onError: (Object _) {},
        );
      }
      ready = true;
    } catch (_) {
      // 某一素材不可用不阻塞其它音效和 BGM。
      await _player.dispose().catchError((Object _) {});
    }
  }

  void setVolume(double volume) {
    _volume = volume;
    if (_player.state != PlayerState.disposed) {
      unawaited(_player.setVolume(volume).catchError((Object _) {}));
    }
  }

  void play() {
    ready = false;
    unawaited(_player.resume().catchError((Object _) => reset()));
    final duration = cue.length;
    if (duration == null) return;
    if (cue == AudioCue.mamba) {
      _fade = Timer(duration - const Duration(milliseconds: 600), () {
        unawaited(_player.setVolume(_volume * 0.35).catchError((Object _) {}));
      });
    }
    _end = Timer(duration, reset);
  }

  /// 收尾就归位；下次触发只调用 resume，不再 stop、换源或 seek。
  Future<void> reset() async {
    _end?.cancel();
    _fade?.cancel();
    try {
      await _player.stop();
      if (_offset != Duration.zero) await _player.seek(_offset);
      if (_player.volume != _volume) await _player.setVolume(_volume);
      ready = true;
    } catch (_) {}
  }
}
