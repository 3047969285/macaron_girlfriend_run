import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';

/// 一张卡片对应一条预录音轨。载入下一页时，上一页的异步回调可能还在路上。
class StoryVoice extends ValueNotifier<bool> {
  StoryVoice(
    this._mix, {
    this.browser,
    Set<String>? heard,
    AudioPlayer Function() open = AudioPlayer.new,
  }) : _open = open,
       _heard = heard ?? <String>{},
       super(false);

  final AudioPlayer Function() _open;
  final ValueChanged<bool> _mix;
  final Set<String> _heard;
  final StoryCueBank? browser;
  Object? _request;
  VoidCallback? _stopRecording;
  AudioPlayer? _current;
  StreamSubscription<void>? _end;
  Timer? _guard;
  bool _speaking = false;
  static const defaultWait = Duration(seconds: 5);

  bool get loading => value && !_speaking;

  Future<void> play(
    String asset,
    double volume, {
    String? automaticText,
    Duration loadTimeout = defaultWait,
  }) async {
    // 同一句换人念也算听过。手动重听不传文本，静音或加载失败不占用机会。
    if (automaticText != null && _heard.contains(automaticText)) return;
    stop();
    if (volume <= 0) return;
    final request = _request = Object();
    value = true;
    void finish() {
      if (_request == request) stop();
    }

    _guard = Timer(loadTimeout, finish);
    try {
      if (browser case final bank?) {
        final start = await bank.prepareRecording(asset);
        if (_request != request) return;
        final stopRecording = start(finish);
        if (_request != request) {
          stopRecording();
          return;
        }
        _stopRecording = stopRecording;
      } else {
        final player = _current = _open();
        _end = player.onPlayerComplete.listen(
          (_) => finish(),
          onError: (Object _) => finish(),
        );
        await player.setSource(AssetSource(asset, mimeType: 'audio/mpeg'));
        if (_request != request) return;
        await player.setVolume(volume);
        if (_request != request) return;
        await player.resume();
        if (_request != request) return;
      }
      // 只在出声后让配乐退下。系统中断丢失结束事件时也能恢复。
      _guard?.cancel();
      _guard = Timer(const Duration(seconds: 25), finish);
      _speaking = true;
      notifyListeners();
      if (automaticText != null) _heard.add(automaticText);
      _mix(true);
    } catch (_) {
      finish();
    }
  }

  void stop() {
    if (_request == null) return;
    _request = null;
    final player = _current;
    _current = null;
    _guard?.cancel();
    unawaited(_end?.cancel());
    _end = null;
    // 媒体中断时浏览器可能已释放音源。清理异常不能把音乐留在低音量。
    try {
      _stopRecording?.call();
    } catch (_) {}
    _stopRecording = null;
    if (_speaking) _mix(false);
    _speaking = false;
    value = false;
    unawaited(player?.dispose().catchError((Object _) {}));
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
