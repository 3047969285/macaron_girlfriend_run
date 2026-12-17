import 'dart:async';
import 'dart:js_interop';

import 'package:macaron_girlfriend_run/data/browser_song.dart';
import 'package:web/web.dart' as web;

BrowserSongPlayer createBrowserSongPlayer(
  List<String> assets,
  void Function(Duration) onPosition,
  void Function() onEnded,
  void Function() onInterrupted,
  void Function() onRetry, {
  web.HTMLAudioElement? element,
  Duration timeout = const Duration(seconds: 8),
}) => _HtmlSongPlayer(
  assets,
  onPosition,
  onEnded,
  onInterrupted,
  onRetry,
  element ?? web.HTMLAudioElement(),
  timeout,
);

class _HtmlSongPlayer implements BrowserSongPlayer {
  _HtmlSongPlayer(
    this.assets,
    void Function(Duration) onPosition,
    void Function() onEnded,
    this._onInterrupted,
    this._onRetry,
    this._audio,
    this._timeout,
  ) {
    _audio.preload = 'metadata';
    _audio.addEventListener(
      'timeupdate',
      ((web.Event _) {
        final time = _audio.currentTime;
        if (time.isFinite && _pendingStart == null && _playing) {
          onPosition(Duration(milliseconds: (time * 1000).round()));
        }
      }).toJS,
    );
    for (final event in ['loadedmetadata', 'canplay', 'progress']) {
      _audio.addEventListener(
        event,
        ((web.Event _) => _applyPendingStart()).toJS,
      );
    }
    _audio.addEventListener(
      'ended',
      ((web.Event _) {
        if (!_playing) return;
        _playing = false;
        _cancelTimer();
        onEnded();
      }).toJS,
    );
    _audio.addEventListener('error', ((web.Event _) => _failed()).toJS);
    _audio.addEventListener(
      'waiting',
      ((web.Event _) {
        if (_playing) _timer ??= Timer(_timeout, _failed);
      }).toJS,
    );
    _audio.addEventListener(
      'playing',
      ((web.Event _) {
        if (_playing) _cancelTimer();
      }).toJS,
    );
  }

  final List<String> assets;
  final web.HTMLAudioElement _audio;
  final Duration _timeout;
  final void Function() _onInterrupted, _onRetry;
  late final _online = ((web.Event _) {
    _cancelRecovery();
    _onRetry();
  }).toJS;
  late final _aac = _audio
      .canPlayType('audio/mp4; codecs="mp4a.40.2"')
      .isNotEmpty;
  int? _current;
  double? _pendingStart;
  Completer<void>? _request;
  Timer? _timer;
  int _attempt = 0;
  bool _compact = false;
  bool _reload = false;
  bool _playing = false;

  @override
  bool get starting => _request != null;

  void _seek(double time) {
    final length = _audio.duration;
    _audio.currentTime = length.isFinite && time >= length ? 0 : time;
  }

  void _applyPendingStart() {
    final time = _pendingStart;
    if (time == null || _audio.readyState == 0) return;
    final target = _audio.duration.isFinite && time >= _audio.duration
        ? 0.0
        : time;
    final ranges = _audio.seekable;
    for (var i = 0; i < ranges.length; i++) {
      if (target < ranges.start(i) || target > ranges.end(i)) continue;
      _pendingStart = null;
      _seek(target);
      return;
    }
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _cancelRecovery() {
    _cancelTimer();
    web.window.removeEventListener('online', _online);
  }

  void _changeSource() {
    final original = assets[_current!];
    final file = original.split('/').last.replaceFirst('.mp3', '.m4a');
    final path = _compact ? 'audio/stream/$file' : original;
    _reload = false;
    _audio.src = 'assets/assets/$path';
  }

  // 同一手势只创建一个播放请求。切换来源、暂停后晚到的 Promise 不再生效。
  void _attemptPlay() {
    final attempt = ++_attempt;
    _timer = Timer(_timeout, _failed);
    try {
      final play = _audio.play().toDart;
      unawaited(
        play.then<void>(
          (_) {
            if (_attempt != attempt) return;
            _cancelTimer();
            _playing = true;
            _request!.complete();
            _request = null;
          },
          onError: (Object error) {
            if (_attempt != attempt) return;
            // 手势不足不会因换成大文件而改善。只在媒体本身出错时切源。
            if (_audio.error != null) {
              _failed();
            } else {
              _reject(error);
            }
          },
        ),
      );
    } catch (error) {
      _reject(error);
    }
  }

  void _reject(Object error) {
    _attempt++;
    _cancelTimer();
    _request?.completeError(error);
    _request = null;
  }

  // 首包超时、解码失败和播放途中断流都要释放控制器的队列。AAC 仅回退一次。
  void _failed() {
    if (!starting && !_playing) return;
    _cancelTimer();
    final fallback = _compact;
    _compact = false;
    _reload = true;
    if (starting && fallback) {
      _changeSource();
      _attemptPlay();
      return;
    }
    _playing = false;
    _reject(StateError('音乐暂时无法载入'));
    _audio.pause();
    _onInterrupted();
    if (fallback) {
      _onRetry();
    } else {
      web.window.addEventListener('online', _online);
    }
  }

  Future<void> _start() {
    final pending = _request;
    if (pending != null) return pending.future;
    _cancelRecovery();
    final request = _request = Completer<void>();
    if (_reload || _audio.error != null) _changeSource();
    _attemptPlay();
    return request.future;
  }

  @override
  Future<void> play(int song, Duration position) {
    final pending = _request;
    if (_current == song && pending != null) return pending.future;
    if (_current != song) {
      _reject(StateError('已切换歌曲'));
      _playing = false;
      _current = song;
      _compact = _aac && assets[song].endsWith('.mp3');
      _changeSource();
    }
    final time = position.inMilliseconds / 1000;
    _pendingStart = time > 0 ? time : null;
    if (!_reload && _audio.error == null) {
      if (time == 0 && _audio.readyState > 0) _seek(0);
      _applyPendingStart();
    }
    return _start();
  }

  @override
  Future<void> resume() => _start();

  @override
  Future<void> pause() async {
    _playing = false;
    _cancelRecovery();
    _reject(StateError('播放已暂停'));
    _audio.pause();
  }

  @override
  Future<void> stop() async {
    await pause();
    _pendingStart = null;
    if (_audio.readyState > 0) _seek(0);
  }

  @override
  Future<Duration?> position() async =>
      _current == null || _audio.readyState == 0 || _pendingStart != null
      ? null
      : Duration(milliseconds: (_audio.currentTime * 1000).round());

  @override
  void setVolume(double volume) {
    _audio.muted = volume <= 0;
    _audio.volume = volume.clamp(0.0, 1.0);
  }
}
