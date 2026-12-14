import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';
import 'package:web/web.dart' as web;

CueBank createCueBank() => _WebCues();

/// 浏览器测试将同一播放图渲染成 PCM，不绕过真实页面的用户手势限制。
@visibleForTesting
CueBank createOfflineCueBank(
  web.OfflineAudioContext context, {
  required Future<ByteData> Function(String) loadAsset,
  Duration assetDeadline = const Duration(seconds: 4),
}) => _WebCues(
  offlineContext: context,
  loadAsset: loadAsset,
  assetDeadline: assetDeadline,
);

/// 手机浏览器只用一个音效上下文，避免各播放器分别解锁、换源和等待 loadeddata。
class _WebCues implements CueBank {
  _WebCues({
    this.offlineContext,
    Future<ByteData> Function(String)? loadAsset,
    this.assetDeadline = const Duration(seconds: 4),
  }) : _loadAsset = loadAsset ?? rootBundle.load;

  final web.OfflineAudioContext? offlineContext;
  final Future<ByteData> Function(String) _loadAsset;
  final Duration assetDeadline;
  web.AudioContext? _liveContext;
  web.BaseAudioContext? _context;
  Future<void>? _warmTask;
  late final web.GainNode _sound;
  late final web.GainNode _music;
  final _buffers = <AudioCue, ({web.AudioBuffer buffer, double offset})>{};
  web.AudioBufferSourceNode? _theme;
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

      for (final cue in AudioCue.values) {
        final wav = switch (cue) {
          AudioCue.march => SynthWav.marchCue(),
          AudioCue.gum => SynthWav.gumCue(),
          AudioCue.kill => SynthWav.stomp(),
          _ => cue.synthesize!(),
        };
        _cachePcm(context, cue, wav);
      }
      // 不让慢请求或不支持的 MP4 编码阻塞拾取声。素材只替换还未触发的声音。
      await Future.wait([
        for (final cue in AudioCue.values)
          if (cue.asset case final asset?) _decode(context, cue, asset),
      ]);
    } catch (_) {
      // 浏览器禁用声音时仍可游玩，歌曲由独立的 HTML 播放器接管。
    }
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

  Future<void> _decode(
    web.BaseAudioContext context,
    AudioCue cue,
    String asset,
  ) async {
    try {
      final buffer = await _loadAsset('assets/$asset')
          .then((data) {
            // decodeAudioData 会转移 ArrayBuffer 所有权，不交出共享资源缓存。
            final bytes = Uint8List.fromList(Uint8List.sublistView(data));
            return context.decodeAudioData(bytes.buffer.toJS).toDart;
          })
          .timeout(assetDeadline);
      final offset = cue.offset.inMilliseconds / 1000;
      if (buffer.duration > offset) {
        _buffers[cue] = (buffer: buffer, offset: offset);
      }
    } catch (_) {
      // 解码超时或失败时保留已就绪的原创后备；不补响已过去的事件。
    }
  }

  @override
  void setVolumes(double sound, double music) {
    _soundVolume = sound;
    _musicVolume = music;
    if (_context == null) return;
    _sound.gain.value = sound;
    _music.gain.value = music;
  }

  @override
  void unlock() {
    final context = _liveContext;
    if (context == null || context.state == 'running') return;
    // 必须在原始触摸/键盘事件调用栈中唤醒，不能先等待 BGM。
    unawaited(
      context.resume().toDart.then<void>((_) {}, onError: (Object _) {}),
    );
  }

  @override
  bool play(AudioCue cue) {
    final context = _context;
    final clip = _buffers[cue];
    if (context == null ||
        (_liveContext != null && _liveContext!.state != 'running') ||
        clip == null) {
      return false;
    }
    final node = context.createBufferSource()
      ..buffer = clip.buffer
      ..loop = cue.loop;
    if (cue.loop) {
      stopTheme();
      _theme = node;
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
    return true;
  }

  @override
  void stopTheme() {
    _theme?.stop();
    _theme = null;
  }
}
