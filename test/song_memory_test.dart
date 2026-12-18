import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

final save = SaveService.instance;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      // 触控测试仅使用本地缓存，避免依赖联网获取首关歌词。
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
    });
    await save.init();
  });

  group('旋律与结局', _melody);
  group('存档分区', _saveSlots);
  group('相册', _album);
  group('触控', _albumControls);
  testWidgets('横屏小窗可翻相册，关掉重进仍能看到照片', _browseAlbum);
  testWidgets('只允许主动点播已找到的照片，静音和未解锁的照片没有播放按钮', (t) async {
    await save.init(slot: SaveSlot.album);
    await save.keepSnapshot(0);
    await save.setSoundEnabled(true);
    await t.pumpWidget(const MaterialApp(home: HomePage()));
    await t.tap(find.bySemanticsLabel('查看合照，已找回 0 首歌'));
    await t.pumpAndSettle();
    final first = find.byKey(const ValueKey('album.voice.0'));
    expect(first, findsOneWidget);
    expect(find.byKey(const ValueKey('album.voice.1')), findsNothing);
    await t.tap(first);
    await t.pump();
    await t.tap(find.byIcon(Icons.chevron_right));
    await t.pumpAndSettle();
    expect(first, findsNothing);
    await t.tap(find.text('收好合照'));
    await t.pumpAndSettle();
  });
}

Future<void> _browseAlbum(WidgetTester t) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(667, 320);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await save.init(slot: SaveSlot.album);
  await save.keepSnapshot(0);
  await t.pumpWidget(const MaterialApp(home: HomePage()));
  for (var i = 0; i < 2; i++) {
    expect(find.text('翻开相册  1 / 18'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('查看合照，已找回 0 首歌'));
    await t.pumpAndSettle();
    expect(find.text(LyricWorld.snapshots.first), findsOneWidget);
    expect(find.byKey(const ValueKey('album.voice.0')), findsNothing);
    expect(find.text(LyricWorld.snapshots[1]), findsNothing);
    await t.tap(find.byIcon(Icons.chevron_right));
    await t.pumpAndSettle();
    expect(find.textContaining('身骑白马'), findsOneWidget);
    await t.tap(find.text('收好合照'));
    await t.pumpAndSettle();
    expect(find.text('经典跑酷').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  }
}

void _melody() {
  test('起跳改变三个音的走向，夜路依次答出同一段，不重复发声', () {
    for (var pattern = 0; pattern < 8; pattern++) {
      final call = MemoryPhrase();
      final notes = [
        for (var i = 0; i < 3; i++)
          call.pickup(airborne: pattern & (1 << i) != 0),
      ];
      expect(call.pattern, pattern);
      expect(call.pickup(airborne: true), isNull);
      final response = MemoryPhrase(reply: call.pattern);
      expect([
        for (var i = 0; i < 3; i++) response.pickup(airborne: false),
      ], notes);
      expect(response.pickup(airborne: true), isNull);
      expect(notes.toSet().length, greaterThan(1));
      expect(notes, everyElement(isA<AudioCue>()));
    }
  });

  test('完整的第一段旋律只记一次，清进度才移除，保留其他作品', () async {
    await save.saveSongWorldPostcard('0241');
    await save.rememberPhrase(null);
    await save.rememberPhrase(8);
    expect(save.firstPhrase, isNull);
    await save.rememberPhrase(0);
    await save.rememberPhrase(7);
    await save.init();
    expect(save.firstPhrase, 0);
    await save.resetProgress();
    expect(save.firstPhrase, isNull);
    expect(save.songWorldPostcard, '0241');
  });

  test('六首歌的结局在第66关之后，额外地图不计入，旧档仍然可读', () async {
    expect(SongProfile.storyLevels, 66);
    expect(LyricWorld.memories, hasLength(SongProfile.songs.length));
    expect(LyricWorld.memories.map((m) => m.ending).toSet(), hasLength(6));
    await save.setStars(0, 1);
    await save.unlockThrough(65);
    expect(save.isAllLevelsCleared, isFalse);
    await save.unlockThrough(66);
    expect(save.isAllLevelsCleared, isTrue);
    expect(
      save.achievements().singleWhere((a) => a.title == '蜜月终章').unlocked,
      isTrue,
    );
    await save.unlockThrough(GameConstants.totalLevels);
    expect(save.isAllLevelsCleared, isTrue);
    expect(HomePage.playTarget, (5, 10));
  });
}

const _oldProgress = <String, Object>{
  'unlocked_level': 98,
  'stars_map': '0:3',
  'best_score_map': '0:2900',
  'total_score': 90000,
  'total_coins': 310,
  'wallet_coins': 120,
  'clear_count': 11,
  'enemy_kills': 180,
  'boss_clears': 2,
  'world_clear_bonus_0': true,
  'last_world': 4,
  'last_level': 5,
  'owned_cosmetics': 'special',
  'equipped_cosmetic': 'special',
  'tutorial_done': true,
  'all_clear_seen': true,
  'song_position_0': 30000,
  'music_volume': .3,
  'control_scale': 1.2,
  'sound_on': false,
  'song_world.suyan.postcard.v1': '1222',
};

void _saveSlots() {
  test('首次进入新篇章人人从零开始，第二次启动保留新分数和设置', () async {
    SharedPreferences.setMockInitialValues(_oldProgress);
    await save.init(slot: SaveSlot.album);
    expect(save.continuePlayTarget(), (0, 0));
    expect(save.unlockedGlobalIndex, 0);
    expect([
      save.walletCoins,
      save.totalCoins,
      save.totalStars,
      save.totalScore,
      save.bestScoreOverall,
      save.bossClears,
      save.clearCount,
      save.enemyKills,
    ], everyElement(0));
    expect(save.ownedCosmeticIds, isNot(contains('special')));
    expect(save.equippedCosmeticId, isNot('special'));
    expect(save.songPosition(0), isNull);
    expect(save.tutorialDone || save.allClearCelebrated, isFalse);
    expect(save.soundEnabled, isFalse);
    expect(save.musicVolume, .3);
    expect(save.controlScale, 1.2);
    expect(save.songWorldPostcard, '1222');
    expect(await save.grantWorldClearBonus(0), 60);
    await save.unlockThrough(1);
    await save.setStars(0, 2);
    await save.setBestScore(0, 1200);
    await save.setSongPosition(0, const Duration(seconds: 7));
    await save.init(slot: SaveSlot.album);
    expect(save.unlockedGlobalIndex, 1);
    expect(save.starsOf(0), 2);
    expect(save.bestScoreOf(0), 1200);
    expect(save.walletCoins, 60);
    expect(await save.grantWorldClearBonus(0), 0);
    expect(save.songPosition(0), const Duration(seconds: 7));
    await save.resetProgress();
    expect(save.unlockedGlobalIndex, 0);
    expect(save.songPosition(0), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('unlocked_level'), 98);
    expect(prefs.getInt('wallet_coins'), 120);
  });
}

void _album() {
  test('六十六关都有足够的收集品，每一章可补齐一张照片', () async {
    final indices = <int>{};
    for (var w = 0; w < SongProfile.songs.length; w++) {
      for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
        final level = LevelCatalog.load(w, l);
        final count = 'C'.allMatches(level.rows.join()).length;
        expect(
          count,
          greaterThanOrEqualTo(LyricWorld.snapshotTarget(l)),
          reason: '$w/$l',
        );
        indices.add(LyricWorld.snapshotIndex(w, l));
      }
    }
    expect(indices, hasLength(18));
    expect(LyricWorld.snapshots.toSet(), hasLength(indices.length));
    for (final i in indices) {
      expect(await save.keepSnapshot(i), isTrue);
      expect(await save.keepSnapshot(i), isFalse);
    }
    await save.init();
    expect(indices.every(save.hasSnapshot), isTrue);
    expect(save.snapshotIndices, orderedEquals(indices));
    expect(await save.keepSnapshot(18), isFalse);
    expect(await save.keepSnapshot(-1), isFalse);
    await save.resetProgress();
    expect(indices.any(save.hasSnapshot), isFalse);
    expect(save.snapshotIndices, isEmpty);
  });
}

void _albumControls() {
  testWidgets('摇杆走过长椅不触发拾取，屋檐前三张相片仍可奏出三个音', (t) async {
    await save.init(slot: SaveSlot.album);
    final run = await PhoneRun.start(t, 0, 0, 60);
    expect(run.game.photoDeveloped, isFalse);
    await run.advance(14);
    expect(run.game.collected, 0);
    expect(run.game.phrase.count, 0);
    await run.advance(23);
    expect(run.game.phrase.count, 3);
    expect(run.game.photoDeveloped, isTrue);
    expect(run.game.fx.stars.count, greaterThan(0));
    expect(save.hasSnapshot(0), isFalse);
    expect(save.firstPhrase, isNull);
    await run.release();
  });

  testWidgets('小屏能读到主题、开启跑酷和打开原有菜单', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(667, 320);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(const MaterialApp(home: HomePage()));
    expect(find.text('遗失的六首歌'), findsOneWidget);
    expect(find.text('已通关 0 / 66'), findsOneWidget);
    expect(find.textContaining('晨雾小径'), findsOneWidget);
    expect(find.text('经典跑酷').hitTestable(), findsOneWidget);
    expect(find.text('设置').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
