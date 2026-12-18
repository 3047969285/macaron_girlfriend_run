import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// 一张卡片对应一条预录音轨。载入下一页时，上一页的异步回调可能还在路上。
class StoryVoice extends ValueNotifier<bool> {
  StoryVoice(this._mix, {AudioPlayer Function() open = AudioPlayer.new})
    : _open = open,
      super(false);

  final AudioPlayer Function() _open;
  final ValueChanged<bool> _mix;
  AudioPlayer? _current;
  StreamSubscription<void>? _end;
  Timer? _guard;
  bool _speaking = false;

  Future<void> play(String asset, double volume) async {
    stop();
    if (volume <= 0) return;
    final AudioPlayer player;
    try {
      player = _open();
    } catch (_) {
      return;
    }
    _current = player;
    value = true;
    void finish() {
      if (_current == player) stop();
    }

    try {
      _end = player.onPlayerComplete.listen(
        (_) => finish(),
        onError: (Object _) => finish(),
      );
      await player
          .setSource(AssetSource(asset, mimeType: 'audio/mpeg'))
          .timeout(const Duration(seconds: 5));
      if (_current != player) return;
      await player.setVolume(volume);
      if (_current != player) return;
      // 浏览器阻止自动播放时，保留重听入口，不让配乐一直被压低。
      _guard = Timer(const Duration(seconds: 25), finish);
      await player.resume().timeout(const Duration(seconds: 3));
      if (_current != player) return;
      _speaking = true;
      _mix(true);
    } catch (_) {
      finish();
    }
  }

  void stop() {
    final player = _current;
    if (player == null) return;
    _current = null;
    _guard?.cancel();
    unawaited(_end?.cancel());
    if (_speaking) _mix(false);
    _speaking = false;
    value = false;
    unawaited(player.dispose().catchError((Object _) {}));
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
