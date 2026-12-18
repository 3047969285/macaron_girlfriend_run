import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/paper_flight.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/road_speech.dart';
import 'package:macaron_girlfriend_run/ui/road_talk.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

import 'support/detail_assets.dart';

class _Bank extends Fake implements StoryCueBank {
  late final loaded = Completer<StartRecording>();
  final requests = <String>[];

  @override
  Future<StartRecording> prepareRecording(String asset) {
    requests.add(asset);
    return loaded.future;
  }
}

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  test('六章三位跑者的途中对话、回忆、题字、回信及明信片全部打包', _packaged);
  test('主动听相册和停步对白用不同人的声音，切出后未载入的回答不再发声', _replies);
  test('三位角色沿途说的每一句话去掉标点也不重复', _uniqueTurns);
  test('读过的台词跨人物和页面不自动重播，加载失败仍可重试，手动可点播', _noRepeat);
  const role = PlayerRole.girlfriend;
  final talk = RoadTalk.forStage(0, 5, role)!;
  late _Bank bank;
  late RoadSpeech road;
  late List<bool> mix;
  setUp(() {
    bank = _Bank();
    mix = [];
    road = RoadSpeech(StoryVoice(mix.add, browser: bank), role, talk);
  });
  tearDown(() => road.voice.dispose());

  testWidgets('跑动只请求一条音轨，准备好后才开始给两人切字幕', (t) async {
    road.update(0, .5, ready: false);
    expect(bank.requests, isEmpty);
    road.update(1, .5, ready: true);
    expect(bank.requests, ['audio/road/girlfriend_46c2c1a0.mp3']);
    expect(mix, isEmpty);
    await t.pump(const Duration(seconds: 1));
    bank.loaded.complete((end) => () {});
    await t.pump();
    road.update(1001, .5, ready: true);
    expect(mix, [true]);
    for (final (i, end) in talk.ends.indexed) {
      road.update(1000 + end, .5, ready: true);
      expect(road.caption, talk.lines[i]);
    }
    road.interrupt(7000);
    expect(mix, [true, false]);
    road.update(9400, .5, ready: true);
    expect(bank.requests, hasLength(1));
    expect(road.caption, isNull);
  });

  testWidgets('断网超时后仍有字幕，迟到的声音不会插进下一场', _offline);

  test('静音时字幕照常换行，停步回忆一局内不反复念', () {
    road.update(0, 0, ready: true);
    road.update(talk.ends[1], 0, ready: true);
    expect(road.caption, talk.lines[2]);
    expect(bank.requests, isEmpty);
    road.interrupt(3200);
    for (final now in [4000, 4800, 7200]) {
      road.update(now, .5, reply: '雨停了。', ready: false);
    }
    expect(bank.requests, hasLength(1));
  });
}

Future<void> _offline(WidgetTester t) async {
  const role = PlayerRole.lumei;
  final talk = RoadTalk.forStage(0, 5, role)!;
  final bank = _Bank();
  final mix = <bool>[];
  final road = RoadSpeech(StoryVoice(mix.add, browser: bank), role, talk);
  addTearDown(road.voice.dispose);
  road.update(0, .5, ready: true);
  await t.pump(const Duration(milliseconds: 1600));
  road.update(1600, .5, ready: true);
  expect(road.caption, talk.lines.first);
  var started = false;
  bank.loaded.complete((end) {
    started = true;
    return () {};
  });
  await t.pump();
  road.update(1600 + talk.ends.first, .5, ready: true);
  expect(road.caption, talk.lines[1]);
  road.update(1600 + talk.ends.last, .5, ready: true);
  expect(road.talking, isFalse);
  expect(started, isFalse);
  expect(mix, isEmpty);
}

Future<void> _packaged() async {
  final expected = <String>{};
  final scripts = <String>{};
  for (final runner in PlayerRole.values) {
    final partner = Partner.of(runner).name;
    for (var w = 0; w < StoryChapter.chapters.length; w++) {
      for (final result in FlightResult.values) {
        expected.add(lineRecording('road', partner, result.answer(w)));
      }
      for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
        final talk = RoadTalk.forStage(w, l, runner)!;
        expect(scripts.add(talk.lines.join('\n')), isTrue);
        expect(talk.lines.length, inInclusiveRange(2, 4));
        expect(talk.ends.length, talk.lines.length);
        var at = 0;
        for (final (i, end) in talk.ends.indexed) {
          expect(talk.caption(at), talk.lines[i]);
          expect(end - at, greaterThan(450));
          at = end;
        }
        expect(talk.caption(at), isNull);
        expected.add(talk.asset(runner));
        expected.add(lineRecording('road', partner, StoryEcho.onFoot(w, l)!));
        final photo = LyricWorld.snapshots[LyricWorld.snapshotIndex(w, l)];
        expected.add(lineRecording('road', runner.name, photo));
        if (l < GameConstants.levelsPerWorld - 1) {
          final letter = LetterStory.forStage(w, l)!;
          expected.add(lineRecording('road', runner.name, letter.ending));
        }
      }
    }
    expect(RoadTalk.forStage(-1, 0, runner), isNull);
    expect(RoadTalk.forStage(0, -1, runner), isNull);
    expect(RoadTalk.forStage(0, GameConstants.depthLevelIndex, runner), isNull);
    expect(RoadTalk.forStage(StoryChapter.chapters.length, 0, runner), isNull);
  }
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final paths = manifest.listAssets().where(
    (s) => s.startsWith('assets/audio/road/'),
  );
  expect(expected, hasLength(654));
  expect(paths, unorderedEquals(expected.map((s) => 'assets/$s')));
}

Future<void> _replies() async {
  for (final role in PlayerRole.values) {
    final bank = _Bank();
    final mix = <bool>[];
    final road = RoadSpeech(StoryVoice(mix.add, browser: bank), role, null);
    final photo = LyricWorld.snapshots.first;
    final echo = StoryEcho.onFoot(0, 0)!;
    final answer = FlightResult.paired.answer(0);
    final ending = LetterStory.forStage(0, 0)!.ending;
    road.read(photo, .7);
    road.update(5020, .7, reply: echo, ready: true);
    road.read(answer, .7, reply: true);
    road.read(ending, .7);
    road.interrupt(5120);
    bank.loaded.complete((end) => () {});
    await Future<void>.delayed(Duration.zero);
    final other = Partner.of(role).name;
    expect(bank.requests, [
      lineRecording('road', role.name, photo),
      lineRecording('road', other, echo),
      lineRecording('road', other, answer),
      lineRecording('road', role.name, ending),
    ]);
    expect(mix, isEmpty);
    road.voice.dispose();
  }
}

void _uniqueTurns() {
  final words = <String>{};
  final punctuation = RegExp(r'[，。？！、…“”\s]');
  for (final role in PlayerRole.values) {
    for (var w = 0; w < StoryChapter.chapters.length; w++) {
      for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
        final talk = RoadTalk.forStage(w, l, role)!;
        for (final text in talk.lines) {
          expect(
            words.add(text.replaceAll(punctuation, '')),
            isTrue,
            reason: text,
          );
        }
      }
    }
  }
}

Future<void> _noRepeat() async {
  final heard = <String>{};
  final mix = <bool>[];
  final first = _Bank();
  final next = _Bank();
  final a = StoryVoice(mix.add, browser: first, heard: heard);
  final b = StoryVoice(mix.add, browser: next, heard: heard);
  addTearDown(a.dispose);
  addTearDown(b.dispose);
  final attempt = a.play('old.mp3', .5, automaticText: '我到了。');
  first.loaded.completeError(StateError('离线'));
  await attempt;
  expect(heard, isEmpty);
  next.loaded.complete(
    (end) =>
        () => throw StateError('音源已被系统释放'),
  );
  await b.play('new.mp3', .5, automaticText: '我到了。');
  b.stop();
  await a.play('other.mp3', .5, automaticText: '我到了。');
  expect(first.requests, ['old.mp3']);
  await b.play('new.mp3', .5);
  b.stop();
  expect(next.requests, ['new.mp3', 'new.mp3']);
  expect(mix, [true, false, true, false]);
}
