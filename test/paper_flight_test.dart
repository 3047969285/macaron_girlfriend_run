import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/paper_flight.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
    });
    await SaveService.instance.init();
  });
  testWidgets('第一关画出三星航线，返回原地继续且只发一次护盾', _deliver);
  testWidgets('E 键起飞、空格翻面成功，原关跳跃没有粘键', _keyboard);
  testWidgets('窄屏飞行漏接，重试和退出不扣命、不写主线进度', _retry);
  testWidgets('转屏放开旧触点，切后台时纸鸟停在原地', _rotate);
}

const _surface = ValueKey('flight-paper');

Future<MacaronGame> _open(WidgetTester t, Size size, {bool key = false}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    const MaterialApp(
      builder: macaronAppShell,
      home: PlayPage(worldIndex: 0, levelIndex: 0),
    ),
  );
  await t.pump(const Duration(milliseconds: 150));
  await t.pump(const Duration(milliseconds: 300));
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(game.levelReady, isTrue);
  if (key) {
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
  } else {
    await t.tap(find.textContaining('纸鸟').first);
  }
  await t.pump();
  await t.pump(const Duration(milliseconds: 350));
  expect(find.byKey(_surface), findsOneWidget);
  expect(game.userPaused, isTrue);
  return game;
}

Future<void> _fly(WidgetTester t, int steps) async {
  for (var i = 0; i < steps; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _returned(WidgetTester t, MacaronGame game) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  expect(game.userPaused, isFalse);
  expect(find.byType(PaperFlight), findsNothing);
  expect(t.takeException(), isNull);
}

Future<void> _deliver(WidgetTester t) async {
  final game = await _open(t, const Size(844, 390));
  final start = game.player.position.clone();
  final clock = game.timeLeft;
  final rect = t.getRect(find.byKey(_surface));
  Offset at(double x, double y) =>
      rect.topLeft + Offset(rect.width * x, rect.height * y);
  final pen = await t.startGesture(at(.07, .30));
  for (final (x, y) in [
    (.17, .38),
    (.29, .30),
    (.50, .66),
    (.74, .70),
    (.88, .34),
  ]) {
    await pen.moveTo(at(x, y));
  }
  await pen.up();
  await _fly(t, 150);
  expect(find.text('收到了你的回信'), findsOneWidget);
  expect(find.textContaining('6 秒'), findsOneWidget);
  expect(game.player.position, start);
  expect(game.timeLeft, clock);
  await t.tap(find.text('继续跑'));
  await _returned(t, game);
  expect(game.player.invincibleTimer, closeTo(5.6, .05));
  expect(game.cooldownRatioOf(HeroSkill.shield), 0);
  await t.sendKeyEvent(LogicalKeyboardKey.keyE);
  await t.pump();
  expect(find.byType(PaperFlight), findsNothing);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _keyboard(WidgetTester t) async {
  final game = await _open(t, const Size(1624, 998), key: true);
  await t.sendKeyEvent(LogicalKeyboardKey.enter);
  await _fly(t, 43);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await _fly(t, 110);
  expect(find.text('收到了你的回信'), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.enter);
  await _returned(t, game);
  expect(game.jumpHeld, isFalse);
  expect(game.player.invincibleTimer, closeTo(2.6, .05));
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _retry(WidgetTester t) async {
  final game = await _open(t, const Size(568, 260));
  final lives = game.lives;
  final unlocked = SaveService.instance.unlockedGlobalIndex;
  await t.tap(find.text('起飞'));
  await _fly(t, 154);
  await t.tap(find.text('再飞一次'));
  await t.pump();
  expect(find.byKey(_surface), findsOneWidget);
  await t.tap(find.byTooltip('返回跑酷'));
  await _returned(t, game);
  expect(game.lives, lives);
  expect(SaveService.instance.unlockedGlobalIndex, unlocked);
  expect(game.player.invincibleTimer, 0);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _rotate(WidgetTester t) async {
  final game = await _open(t, const Size(844, 390));
  final finger = await t.startGesture(const Offset(180, 105));
  t.view.physicalSize = const Size(390, 844);
  await t.pump();
  await finger.up();
  await t.pump();
  expect(find.text('起飞'), findsOneWidget);
  await t.tap(find.text('起飞'));
  await t.pump();
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  await _fly(t, 150);
  expect(find.byKey(_surface), findsOneWidget);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _fly(t, 4);
  expect(find.text('翻面'), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await _returned(t, game);
  await t.pumpWidget(const SizedBox.shrink());
  // 回到前台时音效库会预热四段原声，浏览器测试宿主没有原片，推进到资源超时。
  await t.pump(const Duration(seconds: 4));
}
