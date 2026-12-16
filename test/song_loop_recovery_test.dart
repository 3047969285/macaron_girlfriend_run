import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_music_controller.dart';

import 'song_music_controller_test.dart' show FakeSongPlayer;

void main() {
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
