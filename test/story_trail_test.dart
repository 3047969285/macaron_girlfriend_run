import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/story_trail.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('六十六关各有两处接信点，脚下都有地面，且在终点前', _sites);
  test('走过去能看主线，错过可在中段接，暂停和受伤时不会误接', _secondChance);
  for (final hz in [30, 60, 120]) {
    testWidgets('第一关实际跑跳接住合照，出现回话再接上主线 $hz Hz', (tester) => _jump(tester, hz));
  }
  testWidgets('扣时和加时不改变故事卡的阅读时长', _timer);
  testWidgets('走过合照不跳跃也能看到歌单，跳过收信不影响跑动', _walk);
  testWidgets('全主线从出生点向右跑，普通跳能接到首件信物', _everyStage);
}

Future<void> _everyStage(WidgetTester t) async {
  SharedPreferences.setMockInitialValues({
    'sound_on': false,
    'music_on': false,
  });
  await SaveService.instance.init();
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
      final game = MacaronGame(
        worldIndex: w,
        levelIndex: l,
        role: PlayerRole.lumei,
      );
      await t.pumpWidget(GameWidget(game: game));
      await t.pump(const Duration(milliseconds: 125));
      game.pauseEngine();
      final trail = StoryTrail(game);
      game.world.add(trail);
      for (var i = 0; i < 14; i++) {
        game.update(1 / 60);
      }
      _approachAndJump(game, 60);
      expect(trail.caught, isTrue, reason: game.level.title);
      await t.pumpWidget(const SizedBox.shrink());
    }
  }
}

void _sites() {
  const tile = GameConstants.tileSize;
  for (var w = 0; w < 6; w++) {
    for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
      final level = LevelCatalog.load(w, l);
      final sites = StorySites.forLevel(level);
      expect(sites, hasLength(2));
      expect(sites.first.dx / tile, inInclusiveRange(4, 13));
      expect(sites.last.dx / tile, inInclusiveRange(20, level.width - 3));
      for (final site in sites) {
        final column = (site.dx / tile).floor();
        expect(
          level.tileAt(column, level.height - 2),
          '#',
          reason: '$w/$l $site',
        );
      }
    }
  }
}

void _secondChance() {
  final game = MacaronGame(worldIndex: 0, levelIndex: 0, role: PlayerRole.lumei)
    ..level = LevelCatalog.load(0, 0)
    ..player = GirlfriendPlayer(role: PlayerRole.lumei);
  final trail = StoryTrail(game);
  final sites = StorySites.forLevel(game.level);
  game.player.onGround = true;
  game.player.position.setValues(sites.first.dx + 90, sites.first.dy + 185);
  trail.update(.016);
  expect(trail.passed, isTrue);
  expect(trail.caught, isFalse);
  game.player.onGround = false;
  game.player.position.setValues(sites.last.dx, sites.last.dy + 30);
  game.userPaused = true;
  trail.update(.016);
  expect(trail.caught, isFalse);
  game.userPaused = false;
  game.player.dead = true;
  trail.update(.016);
  expect(trail.caught, isFalse);
  game.player.dead = false;
  trail.update(.016);
  expect(trail.caught, isTrue);
  expect((game.collected, game.score), (0, 0));
}

Future<MacaronGame> _start(WidgetTester t) async {
  SharedPreferences.setMockInitialValues({
    'sound_on': false,
    'music_on': false,
    'haptic_on': false,
    'synced_lyrics_38053871': '[00:00.00]雨中老街',
  });
  await SaveService.instance.init();
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(844, 390);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    const MaterialApp(
      builder: macaronAppShell,
      home: PlayPage(worldIndex: 0, levelIndex: 0),
    ),
  );
  await t.pump(const Duration(milliseconds: 180));
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  game.pauseEngine();
  for (var i = 0; i < 12; i++) {
    game.update(1 / 60);
  }
  await _paint(t);
  expect(find.text(LetterStory.forStage(0, 0)!.opening), findsOneWidget);
  return game;
}

Future<void> _paint(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 410));
  expect(t.takeException(), isNull);
}

void _approachAndJump(MacaronGame game, int hz) {
  final site = StorySites.forLevel(game.level).first;
  game.rightPressed = true;
  for (var i = 0; i < hz * 2 && game.player.x < site.dx - 130; i++) {
    game.update(1 / hz);
  }
  game.setJumpHeld(true);
  for (var i = 0; i < hz ~/ 2; i++) {
    game.update(1 / hz);
  }
  game.rightPressed = false;
  game.setJumpHeld(false);
}

Future<void> _jump(WidgetTester t, int hz) async {
  final game = await _start(t);
  final trail = game.world.children.whereType<StoryTrail>().single;
  _approachAndJump(game, hz);
  expect(trail.caught, isTrue);
  expect(game.userPaused, isFalse);
  final reply = StoryEcho.forStage(0, 0)!;
  final discovery = LetterStory.forStage(0, 0)!.discovery;
  final seen = <String>[];
  for (var i = 0; i < 26; i++) {
    for (var j = 0; j < hz ~/ 2; j++) {
      game.update(1 / hz);
    }
    await _paint(t);
    for (final text in [reply, discovery]) {
      if (find.textContaining(text).evaluate().isNotEmpty &&
          (seen.isEmpty || seen.last != text)) {
        seen.add(text);
      }
    }
  }
  expect(seen, [reply, discovery]);
  expect(game.userPaused, isFalse);
  await _close(t);
}

Future<void> _timer(WidgetTester t) async {
  final game = await _start(t);
  final opening = LetterStory.forStage(0, 0)!.opening;
  for (var i = 0; i < 145; i++) {
    game.update(1 / 60);
  }
  game.timeLeft -= 2;
  game.onHudChanged!();
  await _paint(t);
  expect(find.text(opening), findsOneWidget);
  game.timeLeft += 20;
  for (var i = 0; i < 118; i++) {
    game.update(1 / 60);
  }
  await _paint(t);
  expect(find.text(opening), findsNothing);
  await _close(t);
}

Future<void> _walk(WidgetTester t) async {
  final game = await _start(t);
  game.rightPressed = true;
  for (var i = 0; i < 300; i++) {
    game.update(1 / 60);
  }
  await _paint(t);
  final trail = game.world.children.whereType<StoryTrail>().single;
  expect(trail.passed, isTrue);
  expect(trail.caught, isFalse);
  expect(find.textContaining(StoryEcho.forStage(0, 0)!), findsNothing);
  expect(find.text(LetterStory.forStage(0, 0)!.discovery), findsOneWidget);
  expect(game.userPaused, isFalse);
  await _close(t);
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 5));
}
