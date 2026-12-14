import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/white_horse_ride_page.dart';

final _beat = (60 * Duration.microsecondsPerSecond / SongProfile.of(1).bpm)
    .round();
const _start = Key('white-horse-start');
const _stride = Key('white-horse-stride');

class _RideAudio implements AudioService {
  int? world;
  Object? owner;
  Object? releasedOwner;
  int clicks = 0;

  @override
  bool get musicOn => true;

  @override
  bool get musicNeedsTap => false;

  @override
  Future<void> click() async => clicks++;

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
  Future<void> stopBgm({Object? owner}) async => releasedOwner = owner;

  @override
  Future<void> unlockAudio({bool force = false}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _page(
  WidgetTester tester,
  _RideAudio audio, {
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: MacaronColors.theme,
      home: WhiteHorseRidePage(audio: audio),
    ),
  );
}

void main() {
  testWidgets('驿道宽判定，走完整段才得驿站印记', (tester) async {
    await _page(tester, _RideAudio());
    expect(find.textContaining('130.5 BPM'), findsOneWidget);
    await tester.tap(find.byKey(_start));
    await tester.pump();

    for (var i = 0; i < 6; i++) {
      await tester.pump(
        Duration(microseconds: _beat * 4 - (i == 0 ? 150000 : 0)),
      );
      await tester.tap(find.byKey(_stride));
      await tester.pump();
    }
    expect(find.text('到达驿站'), findsOneWidget);
    expect(find.text('跟上 6 / 6 拍'), findsOneWidget);
    expect(find.text('获得驿站印记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('同样偏早的按法在山路错拍，撑不到最后会停下', (tester) async {
    await _page(tester, _RideAudio(), size: const Size(844, 390));
    await tester.tap(find.byKey(const Key('white-horse-mountain')));
    await tester.pump();
    await tester.tap(find.byKey(_start));
    await tester.pump();
    await tester.pump(Duration(microseconds: _beat * 4 - 150000));
    await tester.tap(find.byKey(_stride));
    await tester.pump();
    expect(find.text('这一拍错过了。'), findsOneWidget);
    await tester.pump(Duration(microseconds: _beat * 5));
    expect(find.text('停在山口'), findsOneWidget);
    expect(find.text('跟上 0 / 8 拍'), findsOneWidget);
    expect(find.text('获得山顶印记'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('山路连拍走完获山顶印记，暂停不吞拍', (tester) async {
    await _page(tester, _RideAudio());
    await tester.tap(find.byKey(const Key('white-horse-mountain')));
    await tester.pump();
    await tester.tap(find.byKey(_start));
    await tester.pump();
    await tester.pump(Duration(microseconds: _beat * 2));
    await tester.tap(find.text('暂停'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('骑行已暂停'), findsOneWidget);
    await tester.tap(find.byKey(_stride));
    await tester.pump();

    var previous = 2;
    for (final beat in [4, 7, 8, 11, 12, 15, 19, 20]) {
      await tester.pump(Duration(microseconds: _beat * (beat - previous)));
      await tester.tap(find.byKey(_stride));
      await tester.pump();
      previous = beat;
    }
    expect(find.text('越过山口'), findsOneWidget);
    expect(find.text('跟上 8 / 8 拍'), findsOneWidget);
    expect(find.text('获得山顶印记'), findsOneWidget);
  });

  testWidgets('歌曲和节拍是可选的，离开只释放本页的歌曲', (tester) async {
    final audio = _RideAudio();
    await _page(tester, audio);
    expect(audio.world, isNull);
    await tester.tap(find.byTooltip('播放歌曲'));
    await tester.pump();
    expect(audio.world, 1);
    expect(audio.owner, isNotNull);
    await tester.tap(find.byTooltip('开启节拍声'));
    await tester.pump();
    await tester.tap(find.byKey(_start));
    await tester.pump();
    await tester.pump(Duration(microseconds: _beat));
    expect(audio.clicks, greaterThan(1));
    await tester.pumpWidget(const SizedBox());
    expect(audio.releasedOwner, same(audio.owner));
  });
}
