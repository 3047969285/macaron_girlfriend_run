import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/voice_detective_page.dart';

const _verify = Key('voice-verify');
final _beat = (60 * Duration.microsecondsPerSecond / SongProfile.of(2).bpm)
    .round();

class _DetectiveAudio implements AudioService {
  final notes = <String>[];
  int? world;
  Object? owner;
  Object? released;

  @override
  bool get musicOn => true;

  @override
  bool get musicNeedsTap => false;

  @override
  Future<void> click() async => notes.add('tap');

  @override
  Future<void> coin() async => notes.add('chime');

  @override
  Future<void> startBgm({
    int worldIndex = 0,
    int levelIndex = 0,
    bool boss = false,
    Object? owner,
    bool rememberPosition = true,
  }) async {
    world = worldIndex;
    this.owner = owner;
  }

  @override
  Future<void> stopBgm({Object? owner}) async => released = owner;

  @override
  Future<void> unlockAudio({bool force = false}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _mount(
  WidgetTester tester,
  _DetectiveAudio audio,
  Size size,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: MacaronColors.theme,
      home: VoiceDetectivePage(audio: audio),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Key key) async {
  final widget = find.byKey(key);
  await tester.ensureVisible(widget);
  await tester.pump();
  await tester.tap(widget);
  await tester.pump();
}

void main() {
  testWidgets('不能盲猜：声音相同或记号相同都不够，无声也能破案', (tester) async {
    final audio = _DetectiveAudio();
    await _mount(tester, audio, const Size(390, 844));
    await _tap(tester, const Key('voice-person-0'));
    expect(tester.widget<FilledButton>(find.byKey(_verify)).onPressed, isNull);

    await _tap(tester, const Key('voice-show-rhythm'));
    await _tap(tester, const Key('voice-compare'));
    expect(tester.widget<FilledButton>(find.byKey(_verify)).onPressed, isNull);
    await _tap(tester, const Key('voice-open-record'));
    await _tap(tester, _verify);
    expect(find.text('节拍对上了，但记号不同。'), findsOneWidget);
    expect(find.byKey(const Key('voice-next-case')), findsNothing);

    await _tap(tester, const Key('voice-person-2'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, _verify);
    expect(find.text('记号对上了，但声音顺序不同。'), findsOneWidget);
    await _tap(tester, const Key('voice-person-1'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, _verify);
    expect(find.text('两条线索都对上了，是小雨。'), findsOneWidget);
    expect(audio.notes, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('第二件有独立线索、不同声音与不同答案', (tester) async {
    await _mount(tester, _DetectiveAudio(), const Size(844, 390));
    await _tap(tester, const Key('voice-show-rhythm'));
    await _tap(tester, const Key('voice-open-record'));
    await _tap(tester, const Key('voice-person-1'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, _verify);
    await _tap(tester, const Key('voice-next-case'));
    expect(find.text('最后一盏灯'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(_verify)).onPressed, isNull);
    await _tap(tester, const Key('voice-show-rhythm'));
    await _tap(tester, const Key('voice-open-record'));
    await _tap(tester, const Key('voice-person-1'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, _verify);
    expect(find.text('记号对上了，但声音顺序不同。'), findsOneWidget);
    await _tap(tester, const Key('voice-person-2'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, _verify);
    expect(find.text('两条线索都对上了，是小白。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('重放按原顺序，从头开始，离场不留旧声音', (tester) async {
    final audio = _DetectiveAudio();
    await _mount(tester, audio, const Size(390, 844));
    await tester.tap(find.byTooltip('播放歌曲'));
    await tester.pump();
    expect(audio.world, 2);
    expect(audio.owner, isNotNull);

    await _tap(tester, const Key('voice-replay-scene'));
    expect(audio.released, same(audio.owner));
    expect(audio.notes, ['chime']);
    await tester.pump(Duration(microseconds: _beat * 2));
    expect(audio.notes, ['chime', 'tap']);
    await _tap(tester, const Key('voice-replay-scene'));
    await tester.pump(Duration(microseconds: _beat * 4));
    expect(audio.notes, ['chime', 'tap', 'chime', 'tap', 'chime']);

    await _tap(tester, const Key('voice-person-2'));
    await _tap(tester, const Key('voice-compare'));
    await _tap(tester, const Key('voice-replay-sample'));
    expect(audio.notes.last, 'tap');
    final before = audio.notes.length;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration(microseconds: _beat * 5));
    expect(audio.notes, hasLength(before));
  });
}
