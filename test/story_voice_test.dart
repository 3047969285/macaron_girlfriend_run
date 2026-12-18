import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';

import 'support/detail_assets.dart';

class _Player extends Fake implements AudioPlayer {
  final complete = StreamController<void>.broadcast(sync: true);
  final ready = Completer<void>();
  late AssetSource asset;
  bool played = false;
  bool disposed = false;
  bool rejected = false;
  @override
  double volume = 0;

  @override
  Stream<void> get onPlayerComplete => complete.stream;

  @override
  Future<void> setSource(Source source) {
    asset = source as AssetSource;
    return ready.future;
  }

  @override
  Future<void> setVolume(double value) async => volume = value;

  @override
  Future<void> resume() async {
    if (rejected) throw StateError('需要手势');
    played = true;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await complete.close();
  }
}

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  test('翻页后才到的旧声音不会抢走新声音，读完恢复配乐', _stale);
  test('静音、文件载入失败或未解锁都不压低配乐，手动重听后可以停止', () async {
    final mix = <bool>[];
    final players = <_Player>[];
    final voice = StoryVoice(mix.add, open: () => players.removeAt(0));
    addTearDown(voice.dispose);
    await voice.play('mute.mp3', 0);
    final broken = _Player();
    players.add(broken);
    final pending = voice.play('broken.mp3', .8);
    broken.ready.completeError(StateError('断网'));
    await pending;
    final blocked = _Player()..rejected = true;
    players.add(blocked);
    blocked.ready.complete();
    await voice.play('locked.mp3', .8);
    expect(mix, isEmpty);
    expect(voice.value, isFalse);
    final replay = _Player();
    players.add(replay);
    replay.ready.complete();
    await voice.play('locked.mp3', .8);
    voice.stop();
    voice.stop();
    expect(replay.played, isTrue);
    expect(replay.disposed, isTrue);
    expect(mix, [true, false]);
  });

  testWidgets('播放中断或事件迟迟不来都能恢复歌曲音量', (t) async {
    final mix = <bool>[];
    final players = [_Player(), _Player()];
    final voice = StoryVoice(mix.add, open: () => players.removeAt(0));
    addTearDown(voice.dispose);
    final first = players.first;
    first.ready.complete();
    await voice.play('first.mp3', .8);
    first.complete.addError(StateError('音频被中断'));
    expect(voice.value, isFalse);
    players.first.ready.complete();
    await voice.play('last.mp3', .8);
    await t.pump(const Duration(seconds: 30));
    expect(mix, [true, false, true, false]);
    expect(voice.value, isFalse);
  });

  for (final role in PlayerRole.values) {
    test('素颜只在第一关按本局角色配音，错过照片、选择和重玩都不串线 $role', () => _route(role));
  }
}

Future<void> _route(PlayerRole role) async {
  final story = RunStory(0, 0, role: role);
  final encounter = story.take(won: false, caught: true)!;
  final neighbor = story.take(won: false, caught: true)!;
  final early = RunStory(0, 0, role: role).take(won: false, caught: false)!;
  final repeat = RunStory(
    0,
    0,
    role: role,
    lastRead: story.path,
  ).take(won: false, caught: false)!;
  final names = [
    for (final i in encounter.cards.asMap().keys)
      encounter.recording(role, i, null),
    for (final i in neighbor.cards.asMap().keys)
      neighbor.recording(role, i, null),
    for (final branch in [false, true])
      neighbor.recording(role, neighbor.cards.length, branch),
  ];
  const scenes = [
    'bag',
    'print',
    'wait',
    'echo',
    'seat',
    'question',
    'picture',
    'song',
  ];
  expect(names, [
    for (final scene in scenes) 'audio/suyan/${role.name}_$scene.mp3',
  ]);
  expect(early.cards.length, 3);
  expect(early.recording(role, 3, null), isNull);
  expect(early.recording(role, -1, null), isNull);
  expect(neighbor.recording(role, 2, null), isNull);
  expect(repeat.recording(role, 0, null), names[5]);
  expect(repeat.recording(role, 1, true), names.last);
  for (final other in [RunStory(1, 0), RunStory(0, 1)]) {
    expect(
      other.take(won: false, caught: true)!.recording(role, 0, null),
      isNull,
    );
  }
  for (final asset in names) {
    final audio = await rootBundle.load('assets/$asset');
    expect(audio.lengthInBytes, greaterThan(12000), reason: asset);
    expect(audio.getUint8(0), anyOf(73, 255), reason: asset);
  }
}

Future<void> _stale() async {
  final a = _Player(), b = _Player();
  final players = [a, b];
  final mix = <bool>[];
  final voice = StoryVoice(mix.add, open: () => players.removeAt(0));
  addTearDown(voice.dispose);
  final first = voice.play('a.mp3', .8);
  b.ready.complete();
  await voice.play('b.mp3', .4);
  a.ready.complete();
  await first;
  expect(a.disposed, isTrue);
  expect(a.played, isFalse);
  expect(b.asset.path, 'b.mp3');
  expect(b.asset.mimeType, 'audio/mpeg');
  expect(b.volume, .4);
  expect(b.played, isTrue);
  expect(voice.value, isTrue);
  expect(mix, [true]);
  b.complete.add(null);
  expect(mix, [true, false]);
  expect(voice.value, isFalse);
  expect(b.disposed, isTrue);
}
