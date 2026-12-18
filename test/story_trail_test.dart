import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_run.dart';

void main() {
  for (final hz in [30, 60, 120]) {
    testWidgets('第一关跳过长椅也能读到一次题字 $hz Hz', (tester) => _jump(tester, hz));
  }
  testWidgets('扣时和加时不改变故事卡的阅读时长', _timer);
  testWidgets('沿地面跑过长椅，照样翻到黄伞和题字', _walk);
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
  expect(find.byType(MemoryScene), findsNothing);
  return game;
}

Future<void> _paint(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 410));
  expect(t.takeException(), isNull);
}

void _approachAndJump(MacaronGame game, int hz) {
  const bench = 8.6 * GameConstants.tileSize;
  game.rightPressed = true;
  for (var i = 0; i < hz * 2 && game.player.x < bench - 130; i++) {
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
  _approachAndJump(game, hz);
  expect(game.userPaused, isFalse);
  await _runToScene(t, game, hz);
  final seen = await readMemories(t);
  expect(seen.where((s) => s == StoryEcho.forStage(0, 0)), hasLength(1));
  expect(game.userPaused, isFalse);
  await _close(t);
}

Future<void> _runToScene(WidgetTester t, MacaronGame game, int hz) async {
  game.rightPressed = true;
  for (var i = 0; i < hz * 9 && !game.userPaused; i++) {
    game.update(1 / hz);
    if (i % 10 == 0) await t.pump();
  }
  await _paint(t);
  expect(game.userPaused, isTrue);
  expect(game.rightPressed, isFalse);
  expect(find.byType(MemoryScene), findsOneWidget);
}

Future<void> _timer(WidgetTester t) async {
  final game = await _start(t);
  await _runToScene(t, game, 60);
  for (final delta in [-2, 20]) {
    game.timeLeft += delta;
    game.onHudChanged!();
    await t.pump(const Duration(seconds: 20));
    expect(find.byKey(const ValueKey('memory.relic')), findsOneWidget);
  }
  await _close(t);
}

Future<void> _walk(WidgetTester t) async {
  final game = await _start(t);
  await _runToScene(t, game, 60);
  final seen = await readMemories(t);
  expect(seen.last, StoryEcho.forStage(0, 0));
  expect(seen, hasLength(4));
  expect(seen[1], contains('一小截黄伞'));
  expect(game.userPaused, isFalse);
  await _close(t);
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 5));
}
