import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/browser_song_interlude.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';
import 'package:web/web.dart' as web;

CueBank createCueBank() => _WebCues();

/// 手机浏览器可能忽略媒体元素的 volume。原曲和伴奏走同一个音乐增益，
/// 旁白仍走独立的人声通道。上下文尚未唤醒时保留媒体元素直出。
web.MediaElementAudioSourceNode? routeBrowserSong(
  CueBank? bank,
  web.HTMLAudioElement element,
) {
  if (bank is! _WebCues || bank._context == null) return null;
  final context = bank._liveContext;
  if (context == null || context.state != 'running') return null;
  try {
    return context.createMediaElementSource(element)..connect(bank._music);
  } catch (_) {
    return null;
  }
}

/// 浏览器测试将同一播放图渲染成 PCM，不绕过真实页面的用户手势限制。
@visibleForTesting
CueBank createOfflineCueBank(
  web.OfflineAudioContext context, {
  required Future<ByteData> Function(String) loadAsset,
  List<AudioCue>? cues,
  Duration assetDeadline = const Duration(seconds: 4),
}) => _WebCues(
  offlineContext: context,
  cues: cues,
  loadAsset: loadAsset,
  assetDeadline: assetDeadline,
);

/// 手机浏览器只用一个音效上下文，避免各播放器分别解锁、换源和等待 loadeddata。
class _WebCues
    implements VoiceCueBank, InterludeCueBank, StoryCueBank, RecordingWarmup {
  _WebCues({
    this.offlineContext,
    List<AudioCue>? cues,
    Future<ByteData> Function(String)? loadAsset,
    this.assetDeadline = const Duration(seconds: 4),
  }) : _cues = cues ?? AudioCue.gameplay,
       _loadAsset = loadAsset ?? rootBundle.load;

  final List<AudioCue> _cues;

  final web.OfflineAudioContext? offlineContext;
  final Future<ByteData> Function(String) _loadAsset;
  final Duration assetDeadline;
  web.AudioContext? _liveContext;
  web.BaseAudioContext? _context;
  Future<void>? _warmTask;
  late final web.GainNode _sound;
  late final web.GainNode _music;
  final _buffers = <AudioCue, ({web.AudioBuffer buffer, double offset})>{};
  web.AudioBufferSourceNode? _theme, _spoken;
  web.AudioBuffer? _waltz;
  web.AudioBufferSourceNode? _interlude;
  web.GainNode? _fader;
  double _startTime = 0;
  Future<void>? _gestureWake;
  int _gesture = 0;
  double _soundVolume = 1, _musicVolume = 1;

  @override
  Future<void> warm() => _warmTask ??= _prepare();

  Future<void> _prepare() async {
    try {
      final context =
          offlineContext ??
          (_liveContext = web.AudioContext(
            web.AudioContextOptions(latencyHint: 'interactive'.toJS),
          ));
      _sound = context.createGain()..connect(context.destination);
      _music = context.createGain()..connect(context.destination);
      _context = context;
      setVolumes(_soundVolume, _musicVolume);

      for (final cue in _cues) {
        final wav = switch (cue) {
          AudioCue.march => SynthWav.marchCue(),
          AudioCue.gum => SynthWav.gumCue(),
          AudioCue.kill => SynthWav.stomp(),
          _ => cue.synthesize!(),
        };
        _cachePcm(context, cue, wav);
      }
      // 浏览器先准备当前跑者的独白。菜单空闲时不下载整组长音效。
      if (offlineContext == null) {
        _loadVoice(context);
        return;
      }
      // 离线渲染在播放前解码本次需要的原片。
      await Future.wait([
        for (final cue in _cues)
          if (cue.asset case final asset?) _decode(context, cue, asset),
      ]);
    } catch (_) {
      // 浏览器禁用声音时仍可游玩，歌曲由独立的 HTML 播放器接管。
    }
  }

  final _voices = <AudioCue>{};

  void _loadVoice(web.BaseAudioContext context) {
    if (_soundVolume <= 0) return;
    final voice = AudioCue.voiceOf(SaveService.instance.playerRole);
    if (_voices.add(voice)) unawaited(_decode(context, voice, voice.asset!));
  }

  void _cachePcm(web.BaseAudioContext context, AudioCue cue, Uint8List wav) {
    final samples = Int16List.sublistView(wav, 44);
    final hz = ByteData.sublistView(wav).getUint32(24, Endian.little);
    final buffer = context.createBuffer(1, samples.length, hz);
    final floats = Float32List(samples.length);
    for (var i = 0; i < samples.length; i++) {
      floats[i] = samples[i] / 32768;
    }
    buffer.copyToChannel(floats.toJS, 0);
    _buffers[cue] = (buffer: buffer, offset: 0);
  }

  Future<web.AudioBuffer> _readBuffer(
    web.BaseAudioContext context,
    String asset,
  ) async {
    final data = await _loadAsset('assets/$asset');
    // decodeAudioData 会转移 ArrayBuffer 所有权，不交出共享资源缓存。
    final bytes = Uint8List.fromList(Uint8List.sublistView(data));
    return context.decodeAudioData(bytes.buffer.toJS).toDart;
  }

  // 一次只留当前场景附近的原声。并发预取和重听共享解码，失败不污染下一次请求。
  final _recordings =
      <String, ({Stopwatch loading, Future<web.AudioBuffer> clip})>{};

  Future<web.AudioBuffer> _recording(
    web.BaseAudioContext context,
    String asset,
  ) {
    final cached = _recordings.remove(asset);
    // 只在重新请求时判断挂起的传输是否过期。预取本身不留下跨场景计时器。
    if (cached != null &&
        (!cached.loading.isRunning ||
            cached.loading.elapsed < const Duration(seconds: 15))) {
      _recordings[asset] = cached;
      return cached.clip;
    }
    if (_recordings.length >= 6) _recordings.remove(_recordings.keys.first);
    final loading = Stopwatch()..start();
    final pending = _readBuffer(context, asset);
    _recordings[asset] = (loading: loading, clip: pending);
    unawaited(
      pending.then<void>(
        (_) => loading.stop(),
        onError: (Object _) {
          if (_recordings[asset]?.clip == pending) _recordings.remove(asset);
        },
      ),
    );
    return pending;
  }

  @override
  void prefetch(String asset) {
    if (_soundVolume <= 0) return;
    unawaited(warm());
    final context = _context;
    if (context != null) unawaited(_recording(context, asset));
  }

  @override
  Future<StartRecording> prepareRecording(String asset) async {
    final ready = warm();
    // 重听按钮也是一次有效手势，必须在第一个 await 前唤醒。
    if (!contextReady) unlock();
    await ready;
    final context = _context;
    if (context == null) throw StateError('浏览器音频不可用');
    final buffer = await _recording(context, asset);
    return (finish) {
      if (!contextReady ||
          _soundVolume <= 0 ||
          (offlineContext == null && web.document.hidden)) {
        throw StateError('当前页面无法播放人声');
      }
      // 复用已解锁的音效通道及玩家音量，不为每页单独创建媒体播放器。
      final source = context.createBufferSource()..buffer = buffer;
      void onEnd(web.Event event) => finish();
      source.onended = onEnd.toJS;
      source.connect(_sound);
      source.start();
      return () {
        source.onended = null;
        source.stop();
        source.disconnect();
      };
    };
  }

  Future<void> _decode(
    web.BaseAudioContext context,
    AudioCue cue,
    String asset,
  ) async {
    try {
      final buffer = await _readBuffer(context, asset).timeout(assetDeadline);
      final offset = cue.offset.inMilliseconds / 1000;
      if (buffer.duration > offset) {
        _buffers[cue] = (buffer: buffer, offset: offset);
      }
    } catch (_) {
      // 超时后保留合成后备，下次角色切换或手势允许重新加载独白。
      if (cue.spoken) _voices.remove(cue);
    }
  }

  @override
  void setVolumes(double sound, double music) {
    if (sound <= 0) stopVoice();
    if (music <= 0) stopInterlude();
    _soundVolume = sound;
    _musicVolume = music;
    if (_context == null) return;
    _sound.gain.value = sound;
    _music.gain.value = music;
  }

  @override
  void unlock() {
    final context = _liveContext;
    final gesture = ++_gesture;
    _gestureWake = null;
    if (context == null) return;
    if (context.state != 'running') _resume(context, gesture);
    _loadVoice(context);
  }

  void _resume(web.AudioContext context, int gesture) {
    // 必须在原始触摸/键盘事件调用栈中唤醒，不能先等待 BGM。
    _gestureWake = context.resume().toDart.then<void>(
      (_) {},
      onError: (Object _) {},
    );
    // 只允许本次手势同步触发的短音跟随唤醒，不收集后续帧发生的事件。
    scheduleMicrotask(() {
      if (_gesture == gesture) _gestureWake = null;
    });
  }

  @override
  bool get contextReady =>
      offlineContext != null || _liveContext?.state == 'running';

  @override
  bool get interludePlaying =>
      _interlude != null && contextReady && _context!.currentTime >= _startTime;

  web.AudioBuffer _piano(web.BaseAudioContext context) {
    final track = SongInterlude.render();
    final buffer = context.createBuffer(
      1,
      track.length,
      SongInterlude.sampleRate,
    );
    buffer.copyToChannel(track.toJS, 0);
    return buffer;
  }

  @override
  void startInterlude() {
    final context = _context;
    if (_interlude != null || context == null || _musicVolume <= 0) return;
    // 短缓冲不必抢进第一拍。用音频时钟排程，标签页降帧也不会把旋律切碎。
    final node = context.createBufferSource()
      ..buffer = _waltz ??= _piano(context)
      ..loop = true;
    final fade = context.createGain()..connect(_music);
    _startTime = context.currentTime + .25;
    fade.gain
      ..setValueAtTime(0, _startTime)
      ..linearRampToValueAtTime(1, _startTime + .15);
    node.connect(fade);
    node.start(_startTime);
    _interlude = node;
    _fader = fade;
  }

  @override
  void stopInterlude({bool fade = false}) {
    final node = _interlude;
    if (node == null) return;
    final fader = _fader!;
    final now = _context!.currentTime;
    if (fade && interludePlaying) {
      final gain = fader.gain.value;
      fader.gain
        ..cancelScheduledValues(now)
        ..setValueAtTime(gain, now)
        ..linearRampToValueAtTime(0, now + .2);
      node.stop(now + .2);
    } else {
      node.stop();
      node.disconnect();
      fader.disconnect();
    }
    _interlude = null;
    _fader = null;
  }

  @override
  bool play(AudioCue cue) {
    final context = _context;
    final clip = _buffers[cue];
    if (context == null || clip == null) return false;
    if (_liveContext != null && context.state != 'running') {
      final wake = _gestureWake;
      if (wake != null &&
          !cue.spoken &&
          !cue.loop &&
          cue.length == null &&
          cue.pitchHz == null) {
        _gestureWake = null;
        final gesture = _gesture;
        final age = Stopwatch()..start();
        unawaited(
          wake.then((_) {
            // 跳过慢唤醒、后续手势和切后台，避免冷却中或切关后补响。
            if (_gesture == gesture &&
                age.elapsedMilliseconds < 40 &&
                context.state == 'running' &&
                !web.document.hidden &&
                _soundVolume > 0) {
              play(cue);
            }
          }),
        );
      }
      return false;
    }
    _start(context, cue, clip);
    return true;
  }

  void _start(
    web.BaseAudioContext context,
    AudioCue cue,
    ({web.AudioBuffer buffer, double offset}) clip,
  ) {
    final node = context.createBufferSource()
      ..buffer = clip.buffer
      ..loop = cue.loop;
    if (cue.loop) {
      stopTheme();
      _theme = node;
    }
    if (cue.isFinale) {
      stopVoice();
      _spoken = node;
    }
    final length = cue.length;
    if (cue == AudioCue.mamba && length != null) {
      final fade = context.createGain()..connect(_sound);
      final end = context.currentTime + length.inMilliseconds / 1000;
      fade.gain
        ..setValueAtTime(1, end - 0.6)
        ..linearRampToValueAtTime(0, end);
      node.connect(fade);
    } else {
      node.connect(cue.loop ? _music : _sound);
    }
    if (length == null) {
      node.start();
    } else {
      node.start(0, clip.offset, length.inMilliseconds / 1000);
    }
  }

  @override
  void stopVoice() {
    _spoken?.stop();
    _spoken = null;
  }

  @override
  void stopTheme() {
    _theme?.stop();
    _theme = null;
  }
}
