import 'dart:async';
import 'dart:js_interop';

import 'package:macaron_girlfriend_run/data/browser_song.dart';
import 'package:web/web.dart' as web;

BrowserSongPlayer createBrowserSongPlayer(
  List<String> assets,
  void Function(Duration) onPosition,
  void Function() onEnded,
) => _HtmlSongPlayer(assets, onPosition, onEnded);

class _HtmlSongPlayer implements BrowserSongPlayer {
  _HtmlSongPlayer(
    this.assets,
    void Function(Duration) onPosition,
    void Function() onEnded,
  ) {
    _audio.preload = 'metadata';
    _audio.addEventListener(
      'timeupdate',
      ((web.Event _) {
        final time = _audio.currentTime;
        if (time.isFinite && _pendingStart == null) {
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
    _audio.addEventListener('ended', ((web.Event _) => onEnded()).toJS);
  }

  final List<String> assets;
  final web.HTMLAudioElement _audio = web.HTMLAudioElement();
  int? _current;
  double? _pendingStart;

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

  Future<void> _start() => _audio.play().toDart.then<void>((_) {});

  @override
  Future<void> play(int song, Duration position) {
    if (_current != song) {
      _current = song;
      _audio.src = 'assets/assets/${assets[song]}';
    }
    final time = position.inMilliseconds / 1000;
    _pendingStart = time > 0 ? time : null;
    if (time == 0 && _audio.readyState > 0) _seek(0);
    _applyPendingStart();
    return _start();
  }

  @override
  void playFromGesture() {
    if (_current == null) return;
    // The browser must see play() on the original click/keypress stack.
    unawaited(_start().catchError((Object _) {}));
  }

  @override
  Future<void> resume() => _start();

  @override
  Future<void> pause() async => _audio.pause();

  @override
  Future<void> stop() async {
    _audio.pause();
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
