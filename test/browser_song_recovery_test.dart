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
}

class _Session {
  _Session({bool aac = true, int deadline = 2000}) {
    _Media(element)
      ..readyState = 0
      ..canPlayType = ((JSString _) => (aac ? 'probably' : '').toJS).toJS
      ..pause = (() => pauses++).toJS
      ..play = (() {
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
      element: element,
      timeout: Duration(milliseconds: deadline),
    );
    addTearDown(player.stop);
  }

  final element = web.EventTarget() as web.HTMLAudioElement;
  late final BrowserSongPlayer player;
  final requests = <Completer<JSAny?>>[];
  int failures = 0, retries = 0, pauses = 0;
}

void main() {
  test('首包未到时同曲复用一次请求，AAC 缺失只回退一次，前一个播放结果失效', _fallback);
  test('不支持 AAC 时直接播放 MP3，拒播不会再次换源', _blocked);
  test('弱网首包超时不会永久阻止操作，联网后可以再试', _timeout);
  test('首包未到就暂停，晚到的播放不会影响新曲', _pause);
  test('播放中断流先退回 MP3，暂停后不会因联网偷播', _interruption);
}

Future<void> _fallback() async {
  final s = _Session();
  final start = s.player.play(0, Duration.zero);
  expect(s.element.src, 'assets/assets/audio/stream/bgm_suyan.m4a');
  expect(s.player.play(0, Duration.zero), same(start));
  expect(s.requests, hasLength(1));
  s.element.dispatchEvent(web.Event('error'));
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
  s.element.dispatchEvent(web.Event('error'));
  expect((s.failures, s.retries), (1, 1));
  final retry = s.player.play(0, Duration.zero);
  expect(s.element.src, endsWith('/bgm_suyan.mp3'));
  s.requests.last.complete(null);
  await retry;
  s.element.dispatchEvent(web.Event('error'));
  await s.player.pause();
  web.window.dispatchEvent(web.Event('online'));
  expect((s.failures, s.retries), (2, 1));
}
