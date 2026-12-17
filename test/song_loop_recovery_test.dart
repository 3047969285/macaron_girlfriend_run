import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_music_controller.dart';

import 'song_music_controller_test.dart' show FakeSongPlayer;

void main() {
  test('进入关卡的点击同步发起播放，随后页面接管同一请求', _gesture);
  test('播放中断后按上次位置恢复，手动暂停、静音和退出不自动恢复', _recover);

  test('写入进度失败时仍播下一轮，跨歌也能正常切换', () async {
    final player = FakeSongPlayer();
    final music = SongMusicController(
      player: player,
      readPosition: (_) => null,
      writePosition: (_, _) async => throw StateError('storage unavailable'),
      enabled: () => true,
    );
    await music.start(0, Object());
    await music.onComplete();
    expect(player.events.where((e) => e == 'play:0:0'), hasLength(2));
    await music.start(1, Object());
    expect(player.events.last, 'play:1:33');
  });

  test('曲终时保存尚未完成也能立即开始下一轮', () async {
    final player = FakeSongPlayer();
    final gate = Completer<void>();
    final music = SongMusicController(
      player: player,
      readPosition: (_) => null,
      writePosition: (_, _) => gate.future,
      enabled: () => true,
    );
    await music.start(1, Object());
    final done = music.onComplete();
    await Future<void>.delayed(Duration.zero);
    final attempts = player.events.where((e) => e == 'play:1:33').length;
    gate.complete();
    await done;
    expect(attempts, 2);
  });
}

Future<void> _gesture() async {
  final player = FakeSongPlayer()..gate = Completer<void>();
  final music = SongMusicController(
    player: player,
    readPosition: (song) => song == 0 ? const Duration(seconds: 12) : null,
    writePosition: (_, _) async {},
    enabled: () => true,
  );
  final start = music.start(0, Object(), fromGesture: true);
  expect(player.events, ['play:0:12']);
  final next = music.start(0, Object());
  player.gate!.complete();
  await Future.wait([start, next]);
  expect(player.events, ['play:0:12']);
  final change = music.start(1, Object(), fromGesture: true);
  expect(player.events.last, 'play:1:33');
  await change;
}

Future<void> _recover() async {
  final player = FakeSongPlayer();
  var enabled = true;
  final music = SongMusicController(
    player: player,
    readPosition: (_) => null,
    writePosition: (_, _) async {},
    enabled: () => enabled,
  );
  final page = Object();
  await music.start(0, page);
  music.onPosition(const Duration(seconds: 82));
  music.interrupted();
  expect(music.needsRetry, isTrue);
  enabled = false;
  await music.retry();
  expect(player.events.last, 'play:0:0');
  enabled = true;
  final recovery = music.retry(fromGesture: true);
  expect(player.events.last, 'play:0:82');
  await recovery;
  expect(music.needsRetry, isFalse);
  await music.pause();
  music.interrupted();
  await music.retry();
  expect(player.events.last, 'pause');
  await music.leave(page);
  await music.retry();
  expect(player.events.last, 'pause');
}
