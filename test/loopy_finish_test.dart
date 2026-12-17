import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/ui/level_postcard.dart';
import 'package:macaron_girlfriend_run/ui/loopy_finish.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/audio_player_stub.dart';
import 'support/detail_assets.dart';
import 'support/memory_run.dart';

final _save = SaveService.instance;
final _finish = find.byType(LoopyFinish);

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await LumeiArt.preload();
    await LoopyFinish.preload();
  });
  setUp(() async {
    stubPlatformPlayer();
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
    });
    await _save.init(slot: SaveSlot.album);
    await _save.setPlayerRole(PlayerRole.lumei);
  });

  testWidgets('第一关碰旗，读完故事才跑向小蓝，相拥后结算一次', _first);
  testWidgets('相认后旧设置不再遮面，完整跑向小蓝', _replay);
  for (final reduced in [false, true]) {
    testWidgets('完整拥抱不受设备动画偏好影响 $reduced', (t) => _system(t, reduced));
  }
  testWidgets('拥抱途中销毁页面，不把上一局的回调带到新页面', _exit);
  testWidgets('歌曲深处也有拥抱，不影响主线星级', _depth);
  testWidgets('首领还在时不能越过终点锁提前拥抱', _locked);
}

Future<MacaronGame> _reach(WidgetTester t, {int level = 0}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(844, 390);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: level)),
  );
  await t.pump(const Duration(milliseconds: 100));
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  game.pauseEngine();
  game.update(1 / 60);
  game.player
    ..position.setFrom(game.goal!.position)
    ..velocity.setZero()
    ..onGround = true;
  game.update(1 / 60);
  await t.pump();
  await t.pump();
  return game;
}

Future<void> _afterStory(WidgetTester t) async {
  await readMemories(t);
  await t.pump();
  await t.pump();
  expect(_finish, findsOneWidget);
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
  expect(t.takeException(), isNull);
}

Future<void> _first(WidgetTester t) async {
  final game = await _reach(t);
  expect(game.player.reachedGoal, isTrue);
  expect(find.byType(MemoryScene), findsOneWidget);
  expect(_finish, findsNothing);
  expect(_save.unlockedGlobalIndex, 0);
  await _afterStory(t);
  final clip = t.widget<LoopyFinish>(_finish);
  expect(clip.masked, isTrue);
  expect(Partner.otter.nickname, '小蓝');
  await t.pump(const Duration(milliseconds: 510));
  expect(clip.progress.value, inExclusiveRange(0, LoopyFinish.contact));
  final points = _save.totalScore;
  expect(points, game.score);
  await t.tapAt(const Offset(412, 210));
  await t.pump(const Duration(milliseconds: 790));
  expect(clip.progress.value, inExclusiveRange(LoopyFinish.contact, 1));
  expect(find.byType(LevelPostcard), findsNothing);
  await t.pump(const Duration(milliseconds: 1200));
  await t.pump(const Duration(milliseconds: 400));
  expect(find.byType(LevelPostcard), findsOneWidget);
  expect(_save.unlockedGlobalIndex, 1);
  expect(_save.totalScore, points);
  expect(_save.hasSeenFace(PlayerRole.lumei), isFalse);
  await t.tap(find.text('下一关').hitTestable());
  await t.pump();
  await t.pump(const Duration(milliseconds: 700));
  await t.pump();
  expect(_finish, findsNothing);
  expect(t.widget<PlayPage>(find.byType(PlayPage)).levelIndex, 1);
  await _close(t);
}

Future<void> _system(WidgetTester t, bool reduced) async {
  t.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await _reach(t);
  await _afterStory(t);
  await t.pump(const Duration(milliseconds: 900));
  expect(t.widget<LoopyFinish>(_finish).progress.value, closeTo(.39, .025));
  await _close(t);
}

Future<void> _replay(WidgetTester t) async {
  await _save.rememberFace(PlayerRole.lumei);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('run_effects', 'gentle');
  await _reach(t);
  await _afterStory(t);
  final clip = t.widget<LoopyFinish>(_finish);
  expect(clip.masked, isFalse);
  await t.pump(const Duration(milliseconds: 900));
  expect(clip.progress.value, lessThan(LoopyFinish.contact));
  await t.pump(const Duration(milliseconds: 1550));
  await t.pump();
  expect(find.byType(LevelPostcard), findsOneWidget);
  await _close(t);
}

Future<void> _exit(WidgetTester t) async {
  await _reach(t);
  await _afterStory(t);
  await t.pump(const Duration(milliseconds: 200));
  await _close(t);
  expect(find.byType(LevelPostcard), findsNothing);
  expect(_save.unlockedGlobalIndex, 1);
}

Future<void> _depth(WidgetTester t) async {
  final game = await _reach(t, level: GameConstants.depthLevelIndex);
  expect(game.player.reachedGoal, isTrue);
  await _afterStory(t);
  await t.pump(const Duration(seconds: 3));
  await t.pump();
  expect(find.textContaining('到底了'), findsOneWidget);
  expect(_save.totalStars, 0);
  await _close(t);
}

Future<void> _locked(WidgetTester t) async {
  final game = await _reach(t, level: GameConstants.levelsPerWorld - 1);
  expect(game.boss!.dead, isFalse);
  expect(game.player.reachedGoal, isFalse);
  expect(_finish, findsNothing);
  await _close(t);
}
