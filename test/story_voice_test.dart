import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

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
  test('六章三条人物线的每一页、两种答复和通关回信都能对应打包录音', _allRecordings);
  testWidgets('翻页取消未载入的声音，五秒内未就绪仍能重听', _loadDeadline);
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
    test('重玩车票一幕保留选择和两种答复的声音 $role', () => _replay(role));
    test('素颜首关保留原声，其他关卡按角色配音，选择和重玩都不串线 $role', () => _route(role));
  }
}

Iterable<MemorySequence> _scenes(PlayerRole role, int world, int level) sync* {
  const options = [null, false, true];
  for (final previous in options) {
    for (final first in options) {
      for (final revealed in [false, true]) {
        final story = RunStory(
          world,
          level,
          role: role,
          previous: previous,
          firstChoice: first,
          recognized: revealed,
        );
        while (true) {
          final scene = story.take(won: true);
          if (scene == null) break;
          yield scene;
        }
      }
    }
  }
}

Future<void> _allRecordings() async {
  final recorded = <String, String>{};
  void check(MemorySequence scene, int index, String line, [bool? answer]) {
    final path = scene.recording(scene.runner, index, answer);
    if (path == null) fail('缺少录音 $line');
    final file = 'assets/$path';
    if (recorded.putIfAbsent(file, () => line) != line) {
      fail('不同台词共用同一条录音 $file');
    }
  }

  for (final role in PlayerRole.values) {
    for (var w = 0; w < StoryChapter.chapters.length; w++) {
      for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
        for (final scene in _scenes(role, w, l)) {
          for (final (i, card) in scene.cards.indexed) {
            check(scene, i, card.text);
            if (card.choice case final fork?) {
              check(scene, i + 1, fork.first.answer, false);
              check(scene, i + 1, fork.second.answer, true);
            }
          }
        }
      }
    }
  }
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final assets = manifest.listAssets().where(
    (path) =>
        path.startsWith('assets/audio/story/') ||
        path.startsWith('assets/audio/suyan/'),
  );
  expect(recorded.keys.toSet(), assets.toSet());
  expect(recorded.length, 1505);
}

Future<void> _loadDeadline(WidgetTester tester) async {
  final a = _Player(), b = _Player();
  final queue = [a, b];
  final voice = StoryVoice(
    (_) => fail('未开声时不应改变配乐'),
    open: () => queue.removeAt(0),
  );
  addTearDown(voice.dispose);
  final old = voice.play('a.mp3', .5);
  final next = voice.play('b.mp3', .5);
  expect(a.disposed, isTrue);
  expect(voice.value, isTrue);
  await tester.pump(const Duration(seconds: 5));
  expect(voice.value, isFalse);
  expect(b.disposed, isTrue);
  a.ready.complete();
  b.ready.complete();
  await Future.wait([old, next]);
  expect(a.played || b.played, isFalse);
}

Future<void> _route(PlayerRole role) async {
  final story = RunStory(0, 0, role: role);
  final encounter = story.take(won: false)!;
  final neighbor = story.take(won: false)!;
  final repeat = RunStory(
    0,
    0,
    role: role,
    lastRead: story.path,
  ).take(won: false)!;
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
  expect(encounter.cards.length, 4);
  expect(encounter.recording(role, 4, null), isNull);
  expect(encounter.recording(role, 4, false), isNull);
  expect(encounter.recording(role, -1, null), isNull);
  expect(neighbor.recording(role, 2, null), isNull);
  expect(repeat.recording(role, 0, null), names[5]);
  expect(repeat.recording(role, 1, true), names.last);
  for (final other in [RunStory(1, 0), RunStory(0, 1)]) {
    expect(
      other.take(won: false)!.recording(role, 0, null),
      startsWith('audio/story/${role.name}_'),
    );
  }
  for (final asset in names) {
    final audio = await rootBundle.load('assets/$asset');
    expect(audio.lengthInBytes, greaterThan(12000), reason: asset);
    expect(audio.getUint8(0), anyOf(73, 255), reason: asset);
  }
}

void _replay(PlayerRole role) {
  final tickets = RunStory(1, 4, role: role)..take(won: false);
  final full = tickets.take(won: false)!;
  final short = RunStory(
    1,
    4,
    role: role,
    lastRead: tickets.path,
    recognized: true,
  ).take(won: false)!;
  expect(short.cards, hasLength(1));
  expect(full.recording(role, 1, null), short.recording(role, 0, null));
  for (final branch in [false, true]) {
    expect(full.recording(role, 2, branch), short.recording(role, 1, branch));
  }
  expect(short.recording(role, 1, null), isNull);
  expect(short.recording(role, 2, true), isNull);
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
