@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/browser_song.dart';
import 'package:macaron_girlfriend_run/data/browser_song_web.dart';
import 'package:web/web.dart' as web;

// 通过真实 DOM 事件和可控的播放 Promise 模拟断流，避免测试依赖公网延迟。
extension type _Media(JSObject _) implements JSObject {
  external set play(JSFunction fn);
  external set pause(JSFunction fn);
  external set canPlayType(JSFunction fn);
  external set readyState(int state);
  external set error(JSObject? value);
  external set paused(bool value);
  external set ended(bool value);
}

@JS('Promise.reject')
external JSPromise<JSAny?> _denied(web.DOMException error);

class _Session {
  _Session({bool aac = true, int deadline = 2000, String? firstError}) {
    _Media(element)
      ..readyState = 0
      ..paused = false
      ..ended = false
      ..canPlayType = ((JSString _) => (aac ? 'probably' : '').toJS).toJS
      ..pause = (() => pauses++).toJS
      ..play = (() {
        // Dart Future.toJS 会把异常包成普通 Error。这里使用浏览器原生的拒绝对象。
        if (firstError != null && starts++ == 0) {
          return _denied(web.DOMException('play', firstError));
        }
        final request = Completer<JSAny?>();
        requests.add(request);
        return request.future.toJS;
      }).toJS;
    player = createBrowserSongPlayer(
      ['audio/bgm_suyan.mp3', 'audio/bgm_lost.mp3'],
      (_) {},
      () {},
      () => failures++,
      () => retries++,
      onBuffering: buffering.add,
      element: element,
      timeout: Duration(milliseconds: deadline),
    );
    addTearDown(player.stop);
  }

  void mediaError() {
    _Media(element).error = JSObject();
    element.dispatchEvent(web.Event('error'));
    _Media(element).error = null;
  }

  final buffering = <bool>[];
  final element = web.EventTarget() as web.HTMLAudioElement;
  late final BrowserSongPlayer player;
  final requests = <Completer<JSAny?>>[];
  int starts = 0, failures = 0, retries = 0, pauses = 0;
}

void main() {
  test('首包未到时同曲复用一次请求，AAC 缺失只回退一次，前一个播放结果失效', _fallback);
  test('不支持 AAC 时直接播放 MP3，拒播不会再次换源', _blocked);
  test('弱网首包超时不会永久阻止操作，联网后可以再试', _timeout);
  test('首包未到就暂停，晚到的播放不会影响新曲', _pause);
  test('播放中断流先退回 MP3，暂停后不会因联网偷播', _interruption);
  test('旧来源的迟到错误不切源，短暂停顿收到进度后取消重试', _lateError);
  test('来电暂停可在后续手势恢复，主动暂停不会再次请求恢复', _systemPause);
  test('媒体解码失败的 Promise 早于 DOM 错误事件，MP3 接管后保持存档音量', _unsupported);
}

Future<void> _fallback() async {
  final s = _Session();
  final start = s.player.play(0, Duration.zero);
  expect(s.element.src, 'assets/assets/audio/stream/bgm_suyan.m4a');
  expect(s.player.play(0, Duration.zero), same(start));
  expect(s.requests, hasLength(1));
  s.mediaError();
  expect(s.element.src, 'assets/assets/audio/bgm_suyan.mp3');
  expect(s.requests, hasLength(2));
  s.requests.first.complete(null);
  await Future<void>.delayed(Duration.zero);
  expect(s.player.starting, isTrue);
  s.requests.last.complete(null);
  await start;
  expect(s.player.starting, isFalse);
  expect(s.failures, 0);
}

Future<void> _blocked() async {
  final s = _Session(aac: false);
  final start = s.player.play(0, Duration.zero);
  expect(s.element.src, 'assets/assets/audio/bgm_suyan.mp3');
  s.requests.first.completeError(StateError('NotAllowedError'));
  await expectLater(start, throwsA(anything));
  expect(s.requests, hasLength(1));
  expect(s.failures, 0);
  expect(s.player.starting, isFalse);
}

Future<void> _timeout() async {
  final s = _Session(deadline: 18);
  await expectLater(s.player.play(0, Duration.zero), throwsStateError);
  expect(s.requests, hasLength(2));
  expect(s.player.starting, isFalse);
  expect(s.failures, 1);
  web.window.dispatchEvent(web.Event('online'));
  web.window.dispatchEvent(web.Event('online'));
  expect(s.retries, 1);
  final retry = s.player.play(0, Duration.zero);
  s.requests.last.complete(null);
  await retry;
}

Future<void> _pause() async {
  final s = _Session();
  final start = s.player.play(0, Duration.zero);
  final interrupted = expectLater(start, throwsStateError);
  await s.player.pause();
  await interrupted;
  final next = s.player.play(1, Duration.zero);
  s.requests.first.complete(null);
  await Future<void>.delayed(Duration.zero);
  expect(s.element.src, endsWith('/bgm_lost.m4a'));
  expect(s.player.starting, isTrue);
  s.requests.last.complete(null);
  await next;
  expect(s.pauses, 1);
  expect(s.failures, 0);
}

Future<void> _interruption() async {
  final s = _Session();
  final start = s.player.play(0, Duration.zero);
  s.requests.first.complete(null);
  await start;
  s.mediaError();
  expect((s.failures, s.retries), (1, 1));
  final retry = s.player.play(0, Duration.zero);
  expect(s.element.src, endsWith('/bgm_suyan.mp3'));
  s.requests.last.complete(null);
  await retry;
  s.mediaError();
  await s.player.pause();
  web.window.dispatchEvent(web.Event('online'));
  expect((s.failures, s.retries), (2, 1));
}

Future<void> _lateError() async {
  final s = _Session(deadline: 50);
  final start = s.player.play(0, Duration.zero);
  s.element.dispatchEvent(web.Event('error'));
  expect(s.requests, hasLength(1));
  expect(s.player.buffering, isTrue);
  s.requests.single.complete(null);
  await start;
  s.element.dispatchEvent(web.Event('waiting'));
  expect(s.player.buffering, isTrue);
  s.element.currentTime = 1.45;
  s.element.dispatchEvent(web.Event('timeupdate'));
  await Future<void>.delayed(const Duration(milliseconds: 90));
  expect(s.buffering, [true, false, true, false]);
  expect(s.failures, 0);
  expect(s.retries, 0);
  expect(s.requests, hasLength(1));
}

Future<void> _systemPause() async {
  final s = _Session();
  final start = s.player.play(0, Duration.zero);
  s.requests.single.complete(null);
  await start;
  _Media(s.element).paused = true;
  s.element.dispatchEvent(web.Event('pause'));
  expect(s.failures, 1);
  expect(s.player.buffering, isTrue);
  final resume = s.player.resume();
  s.requests.last.complete(null);
  await resume;
  expect(s.player.buffering, isFalse);
  await s.player.pause();
  s.element.dispatchEvent(web.Event('pause'));
  expect(s.failures, 1);
  expect(s.player.buffering, isFalse);
}

Future<void> _unsupported() async {
  final s = _Session(firstError: 'NotSupportedError');
  s.player.setVolume(.42);
  final start = s.player.play(0, Duration.zero);
  await Future<void>.delayed(Duration.zero);
  expect(s.starts, 2);
  expect(s.requests, hasLength(1));
  s.element.dispatchEvent(web.Event('error'));
  s.requests.last.complete(null);
  await start;
  expect(s.element.src, endsWith('/bgm_suyan.mp3'));
  expect(s.element.muted, isFalse);
  expect(s.element.volume, closeTo(.42, .001));
  expect(s.player.buffering, isFalse);
}
