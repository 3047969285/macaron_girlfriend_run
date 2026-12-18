import 'dart:async';

import 'package:macaron_girlfriend_run/data/song_profile.dart';

abstract interface class SongPlayer {
  Future<void> play(int song, Duration position);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<Duration?> position();
}

class SongMusicController {
  SongMusicController({
    required this.player,
    required this.readPosition,
    required this.writePosition,
    required this.enabled,
  });

  final SongPlayer player;
  final Duration? Function(int song) readPosition;
  final Future<void> Function(int song, Duration position) writePosition;
  final bool Function() enabled;
  Future<void> _pending = Future.value();
  int _queued = 0;
  Future<void> _saving = Future.value();
  Object? _owner;
  int? _song;
  bool _loaded = false;
  bool _paused = true;
  bool _desiredPlaying = false;
  bool _acceptPositions = false;
  bool _rememberPosition = true;
  Duration? _position;
  Duration? _lastSaved;

  static Duration startOffset(int song) =>
      song == 1 ? const Duration(seconds: 33) : Duration.zero;

  int? get currentSong => _song;
  Duration? get currentPosition =>
      _loaded && !_paused && _desiredPlaying ? _position : null;
  bool get wantsPlayback => _owner != null && _desiredPlaying;
  bool get needsRetry => wantsPlayback && (!_loaded || _paused) && enabled();

  Future<void> _enqueue(
    Future<void> Function() operation, {
    bool immediateIfIdle = false,
  }) {
    // iOS 要在手势内起播，页面隐藏时也要在浏览器冻结页面前暂停。
    // 仅空闲时立即处理，已有切歌、暂停操作仍按顺序执行。
    final direct = immediateIfIdle && _queued == 0;
    _queued++;
    final task = direct ? operation() : _pending.then((_) => operation());
    final result = task.whenComplete(() {
      _queued--;
    });
    _pending = result.then((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }

  Future<void> start(
    int world,
    Object owner, {
    bool rememberPosition = true,
    bool fromGesture = false,
  }) {
    _owner = owner;
    _desiredPlaying = true;
    final song = SongProfile.songIndexOf(world);
    final direct = fromGesture && _queued == 0 && enabled();
    return _enqueue(() async {
      if (!identical(_owner, owner)) return;
      if (_song != song || _rememberPosition != rememberPosition) {
        if (direct) {
          // 网页播放器切换 src 时立即停止前曲。使用最近的 timeupdate 保存，
          // 不等存档完成，以免丢掉本次点击授予的播放机会。
          if (_loaded && _song != null && _position != null) {
            unawaited(_persist(_song!, _position!));
          }
        } else {
          await _saveCurrent();
          try {
            await player.stop();
          } catch (_) {}
        }
        _acceptPositions = false;
        _song = song;
        _loaded = false;
        _paused = true;
        _lastSaved = null;
        _rememberPosition = rememberPosition;
        _position = rememberPosition ? readPosition(song) : null;
      }
      if (!enabled()) return;
      await _resumeOrStart();
    }, immediateIfIdle: direct);
  }

  Future<void> _resumeOrStart() async {
    final song = _song;
    if (song == null || _owner == null || !_desiredPlaying || !enabled()) {
      return;
    }
    if (_loaded) {
      if (_paused) {
        try {
          await player.resume();
          _paused = false;
        } catch (_) {}
      }
      return;
    }
    final offset = startOffset(song);
    final position = _position != null && _position! >= offset
        ? _position!
        : offset;
    try {
      await player.play(song, position);
      _position = position;
      _loaded = true;
      _paused = false;
      _acceptPositions = true;
    } catch (_) {
      _loaded = false;
      _paused = true;
    }
  }

  Future<void> leave(Object? owner) {
    if (owner != null && !identical(_owner, owner)) return Future.value();
    _owner = null;
    _desiredPlaying = false;
    return _enqueue(() async {
      if (_owner != null) return;
      await _pauseAndSave();
    });
  }

  Future<void> pause() {
    _desiredPlaying = false;
    return _enqueue(_pauseAndSave, immediateIfIdle: true);
  }

  /// 关闭音乐只暂停声道并保存位置，是否允许恢复由关卡的暂停状态决定。
  Future<void> silence() => _enqueue(_pauseAndSave);

  Future<void> _pauseAndSave() async {
    if (!_loaded || _paused) return;
    await player.pause();
    _paused = true;
    await _saveCurrent();
  }

  Future<void> resume({bool fromGesture = false}) {
    _desiredPlaying = true;
    return _enqueue(_resumeOrStart, immediateIfIdle: fromGesture);
  }

  /// 系统暂停仍保留媒体、缓冲和进度。用户主动暂停由 pause 另行处理。
  void mediaPaused() {
    _paused = true;
  }

  /// 发生媒体错误后，允许手势或网络恢复时从最近的位置重新加载。
  void interrupted() {
    _acceptPositions = false;
    _loaded = false;
    _paused = true;
  }

  Future<void> retry({bool fromGesture = false}) {
    if (!needsRetry) return Future.value();
    return _enqueue(_resumeOrStart, immediateIfIdle: fromGesture);
  }

  Future<void> _saveCurrent() async {
    final song = _song;
    if (song == null) return;
    if (_loaded) {
      try {
        _position = await player.position() ?? _position;
      } catch (_) {}
    }
    final position = _position;
    if (position != null) {
      await _persist(song, position);
      _lastSaved = position;
    }
  }

  void onPosition(Duration position) {
    if (!_acceptPositions || !_loaded || _paused || _song == null) return;
    _position = position;
    if (_lastSaved == null ||
        (position - _lastSaved!).abs() >= const Duration(seconds: 3)) {
      final song = _song!;
      _lastSaved = position;
      unawaited(_persist(song, position));
    }
  }

  Future<void> onComplete() => _enqueue(() async {
    final song = _song;
    if (song == null ||
        !_loaded ||
        _paused ||
        _owner == null ||
        !_desiredPlaying ||
        !enabled()) {
      return;
    }
    _acceptPositions = false;
    _loaded = false;
    _paused = true;
    _position = startOffset(song);
    // 曲终重播不能等待磁盘。所有进度写入仍按顺序完成。
    unawaited(_persist(song, _position!));
    await _resumeOrStart();
  });

  Future<void> _persist(int song, Duration position) {
    if (!_rememberPosition) return Future.value();
    // 浏览器禁用存储时，保留内存位置，不让失败的写入打断下一首。
    _saving = _saving
        .then((_) => writePosition(song, position))
        .catchError((Object _) {});
    return _saving;
  }
}
