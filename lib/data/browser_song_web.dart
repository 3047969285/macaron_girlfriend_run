import 'dart:async';
import 'dart:js_interop';

import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_cues_web.dart';
import 'package:macaron_girlfriend_run/data/browser_song.dart';
import 'package:web/web.dart' as web;

BrowserSongPlayer createBrowserSongPlayer(
  List<String> assets,
  void Function(Duration) onPosition,
  void Function() onEnded,
  void Function() onInterrupted,
  void Function() onRetry, {
  void Function(bool)? onBuffering,
  CueBank? mixer,
  void Function()? onMediaPause,
  web.HTMLAudioElement? element,
  Duration timeout = const Duration(seconds: 8),
}) => _HtmlSongPlayer(
  assets,
  onPosition,
  onEnded,
  onInterrupted,
  onRetry,
  onBuffering,
  mixer,
  onMediaPause ?? onInterrupted,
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
    this._onBuffering,
    this._mixer,
    this._onMediaPause,
    this._audio,
    this._timeout,
  ) {
    _audio.preload = 'metadata';
    _audio.addEventListener(
      'timeupdate',
      ((web.Event _) {
        final time = _audio.currentTime;
        if (!_playing || !time.isFinite) return;
        if (time > _lastTime) _playingAgain();
        _lastTime = time;
        if (_pendingStart == null) {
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
        _setBuffering(false);
        onEnded();
      }).toJS,
    );
    _listenForInterruptions();
  }

  void _listenForInterruptions() {
    // 切换 src 会清空 error，旧来源排队的事件不能把新歌判成加载失败。
    _audio.addEventListener(
      'error',
      ((web.Event _) {
        if (_audio.error != null) _failed();
      }).toJS,
    );
    for (final event in ['waiting', 'stalled']) {
      _audio.addEventListener(
        event,
        ((web.Event _) {
          if (!_playing || _audio.readyState >= 3) return;
          _setBuffering(true);
          _timer ??= Timer(_timeout, _failed);
        }).toJS,
      );
    }
    _audio.addEventListener(
      'playing',
      ((web.Event _) {
        if (_playing) _playingAgain();
      }).toJS,
    );
    _audio.addEventListener(
      'pause',
      ((web.Event _) {
        // 电话、蓝牙切换等系统中断也会暂停媒体。主动暂停先清掉了 _playing。
        if (!_playing || !_audio.paused || _audio.ended) return;
        _playing = false;
        _cancelTimer();
        _onMediaPause();
        _setBuffering(true);
      }).toJS,
    );
  }

  final List<String> assets;
  final CueBank? _mixer;
  final void Function() _onMediaPause;
  web.MediaElementAudioSourceNode? _source;
  final web.HTMLAudioElement _audio;
  final Duration _timeout;
  final void Function() _onInterrupted, _onRetry;
  final void Function(bool)? _onBuffering;
  double _lastTime = 0;
  double _requestedTime = 0;
  int _retries = 0;
  bool _buffering = false;

  @override
  bool get buffering => _buffering;

  void _setBuffering(bool value) {
    if (_buffering == value) return;
    _buffering = value;
    _onBuffering?.call(value);
  }

  void _playingAgain() {
    _cancelTimer();
    _retries = 0;
    _setBuffering(false);
  }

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
    _lastTime = 0;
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
            _setBuffering(false);
          },
          onError: (Object error) {
            if (_attempt != attempt) return;
            _playFailed(error);
          },
        ),
      );
    } catch (error) {
      _playFailed(error);
    }
  }

  void _playFailed(Object error) {
    // 有的浏览器先拒绝 Promise，稍后才设置 error。权限拒绝不切大文件。
    final name = error.toString();
    if (_audio.error != null ||
        name.contains('NotSupportedError') ||
        name.contains('NetworkError')) {
      _failed();
    } else {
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
      _pendingStart = _requestedTime > 0 ? _requestedTime : null;
      _changeSource();
      _attemptPlay();
      return;
    }
    _playing = false;
    _reject(StateError('音乐暂时无法载入'));
    _audio.pause();
    _onInterrupted();
    _setBuffering(true);
    if (fallback) {
      _onRetry();
    } else {
      web.window.addEventListener('online', _online);
      // 抖动的移动网络可能没有 offline/online 事件。有限次退避，避免无限下载。
      const delays = [3, 12, 30];
      if (_retries < delays.length) {
        _timer = Timer(Duration(seconds: delays[_retries++]), () {
          _cancelRecovery();
          _onRetry();
        });
      }
    }
  }

  Future<void> _start() {
    final pending = _request;
    if (pending != null) return pending.future;
    _cancelRecovery();
    final request = _request = Completer<void>();
    if (_reload || _audio.error != null) _changeSource();
    _attemptPlay();
    _setBuffering(true);
    return request.future;
  }

  @override
  Future<void> play(int song, Duration position) {
    final pending = _request;
    if (_current == song && pending != null) return pending.future;
    if (_current != song) {
      _retries = 0;
      _reject(StateError('已切换歌曲'));
      _playing = false;
      _current = song;
      _compact = _aac && assets[song].endsWith('.mp3');
      _changeSource();
    }
    final time = position.inMilliseconds / 1000;
    _requestedTime = time;
    _pendingStart = time > 0 ? time : null;
    if (!_reload && _audio.error == null) {
      if (time == 0 && _audio.readyState > 0) _seek(0);
      _applyPendingStart();
    }
    return _start();
  }

  @override
  Future<void> resume() {
    _requestedTime = _pendingStart ?? _lastTime;
    return _start();
  }

  @override
  Future<void> pause() async {
    _playing = false;
    _cancelRecovery();
    _setBuffering(false);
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
    // 一个元素只能创建一次媒体源。切歌复用它，避免音乐增益重复相乘。
    _source ??= routeBrowserSong(_mixer, _audio);
    try {
      _audio.volume = _source == null ? volume.clamp(0.0, 1.0) : 1;
    } catch (_) {}
  }
}
