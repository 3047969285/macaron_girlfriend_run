import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/dawn_director_page.dart';
import 'package:macaron_girlfriend_run/ui/lost_bridge_page.dart';
import 'package:macaron_girlfriend_run/ui/quiet_garden_page.dart';
import 'package:macaron_girlfriend_run/ui/voice_detective_page.dart';
import 'package:macaron_girlfriend_run/ui/white_horse_ride_page.dart';
import 'package:macaron_girlfriend_run/ui/melody_postcard_page.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/song_world_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });

  testWidgets('歌曲世界的六张卡进入六个不同的玩法页面', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SongWorldPage()));
    const pages = [
      MelodyPostcardPage,
      WhiteHorseRidePage,
      VoiceDetectivePage,
      QuietGardenPage,
      DawnDirectorPage,
      LostBridgePage,
    ];
    for (var index = 0; index < pages.length; index++) {
      final card = find.byKey(ValueKey('song-world-chapter-$index'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byType(pages[index]), findsOneWidget);
      expect(find.byType(PlayPage), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SongWorldPage), findsOneWidget);
    }
  });

  testWidgets('全新开屏双入口；素颜首章可以创作两封独立留存的明信片', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MacaronApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('经典跑酷'), findsOneWidget);
    expect(find.text('歌曲世界'), findsOneWidget);

    await tester.tap(find.text('歌曲世界'));
    await tester.pumpAndSettle();
    expect(find.byType(SongWorldPage), findsOneWidget);
    expect(find.text('从《素颜》开始'), findsOneWidget);
    final firstChapter = find.byKey(const ValueKey('song-world-chapter-0'));
    for (var song = 0; song < 6; song++) {
      final chapter = find.byKey(ValueKey('song-world-chapter-$song'));
      expect(tester.widget<InkWell>(chapter).onTap, isNotNull);
    }
    expect(find.byType(PlayPage), findsNothing);

    await tester.tap(firstChapter);
    await tester.pumpAndSettle();
    expect(find.byType(MelodyPostcardPage), findsOneWidget);
    final play = find.byKey(const ValueKey('play-postcard'));
    final ending = find.byKey(const ValueKey('postcard-ending'));
    expect(tester.widget<FilledButton>(play).onPressed, isNull);
    final beatLength = Duration(
      milliseconds: (60000 / SongProfile.of(0).bpm).round(),
    );

    for (final degree in ['1', '2', '5', '6']) {
      await tester.tap(find.byKey(ValueKey('note-$degree')));
      await tester.pump();
    }
    await tester.tap(play);
    await tester.pump();
    expect(ending, findsNothing);
    for (var beat = 1; beat <= 4; beat++) {
      await tester.pump(beatLength);
      if (beat < 4) {
        expect(ending, findsNothing);
        expect(SaveService.instance.songWorldPostcard, isNull);
      }
    }
    expect(find.text('写给春风 · 1 · 2 · 5 · 6'), findsOneWidget);
    expect(SaveService.instance.songWorldPostcard, '1256');

    await tester.tap(find.byKey(const ValueKey('postcard-beat-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('note-6')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('postcard-beat-3')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('note-1')));
    await tester.pump();
    expect(ending, findsNothing);
    await tester.tap(play);
    await tester.pump();
    for (var beat = 0; beat < 4; beat++) {
      await tester.pump(beatLength);
    }
    expect(find.text('写给落日 · 6 · 2 · 5 · 1'), findsOneWidget);
    expect(SaveService.instance.songWorldPostcard, '6251');
    expect(SaveService.instance.unlockedGlobalIndex, 0);
    expect(SaveService.instance.starsOf(0), 0);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('已存一段旋律，随时可以改写。'), findsOneWidget);
    await tester.tap(firstChapter);
    await tester.pumpAndSettle();
    expect(find.text('写给落日 · 6 · 2 · 5 · 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('note-3')));
    await tester.pump();
    await tester.tap(play);
    await tester.pump(beatLength);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump(beatLength * 5);
    expect(SaveService.instance.songWorldPostcard, '6251');
    expect(tester.takeException(), isNull);
  });

  testWidgets('旧档的新玩法入口不改原键；经典跑酷继续原来的世界和关卡', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'unlocked_level': 17,
      'stars_map': '0:3;16:2',
      'best_score_map': '0:9480;16:3150',
      'last_world': 1,
      'last_level': 6,
      'wallet_coins': 147,
      'player_role_v2': 'lumei',
      'song_position_0': 53000,
      'song_position_1': 74000,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    final prefs = await SharedPreferences.getInstance();
    final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('歌曲世界'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('song-world-chapter-0')));
    await tester.pumpAndSettle();

    for (final degree in ['5', '5', '5', '5']) {
      await tester.tap(find.byKey(ValueKey('note-$degree')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('play-postcard')));
    await tester.pump();
    final beatLength = Duration(
      milliseconds: (60000 / SongProfile.of(0).bpm).round(),
    );
    for (var beat = 0; beat < 4; beat++) {
      await tester.pump(beatLength);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(SaveService.instance.songWorldPostcard, '5555');
    expect(prefs.getKeys().difference(before.keys.toSet()), {
      'song_world.suyan.postcard.v1',
    });
    for (final entry in before.entries) {
      expect(prefs.get(entry.key), entry.value, reason: entry.key);
    }

    await tester.tap(find.text('经典跑酷'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    final oldPlay = tester.widget<PlayPage>(find.byType(PlayPage));
    expect((oldPlay.worldIndex, oldPlay.levelIndex), (1, 6));
    expect(SaveService.instance.unlockedGlobalIndex, 17);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
