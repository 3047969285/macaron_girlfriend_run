import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_motion.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/run_lights.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/audio_player_stub.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    stubPlatformPlayer();
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
    });
    await SaveService.instance.init();
  });

  for (final hz in [30, 60, 120]) {
    testWidgets('实跑触发脚步、三糖烟火、起舞与收翼，暂停及重绘不改落点 $hz Hz', (t) => _play(t, hz));
  }
  testWidgets('八颗糖、存档旗和技能触发后衰减，连发有上限', _events);
  testWidgets('减少动画、传送、死亡、重新进入不会重放旧烟火', _clear);
  testWidgets('起跳和落地分别只触发一次，在地面回弹的帧也能触发', _jump);
  testWidgets('飞行中获得护盾仍然收翼，字幕已出现时下蹲和暂停不截断题字', _shield);
}

Future<RunLights> _open(WidgetTester t) async {
  t.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: false);
  addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await t.pumpWidget(
    const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
  );
  await t.pump(const Duration(milliseconds: 160));
  final g = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  g.pauseEngine();
  for (var i = 0; i < 16; i++) {
    g.update(1 / 60);
  }
  final lights = g.world.children.whereType<RunLights>().single;
  expect(lights.finale.isMounted, isTrue);
  expect(lights.priority, lessThan(0));
  expect(lights.finale.priority, lessThan(g.player.priority));
  return lights;
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _play(WidgetTester t, int hz) async {
  final lights = await _open(t);
  final g = lights.game;
  final power = g.world.children.whereType<HeartDance>().single.power;
  expect(lights.salutes, 1);
  g.rightPressed = true;
  var steps = false, fireworks = false;
  for (var i = 0; i < hz * 5; i++) {
    g.update(1 / hz);
    steps |= lights.footsteps > 0;
    fireworks |= g.collected >= 3 && lights.salutes > 0;
    if (power.stage == LoveStage.airborne) break;
  }
  expect(steps, isTrue);
  expect(fireworks, isTrue);
  expect(power.stage, LoveStage.airborne);
  g.rightPressed = false;
  for (var i = 0; i < hz * 4 && !lights.finale.active; i++) {
    g.update(1 / hz);
  }
  expect(lights.finale.active, isTrue);
  for (var i = 0; i < (hz * 1.58).round(); i++) {
    g.update(1 / hz);
  }
  final before = (g.player.position.clone(), g.score, g.collected, power.age);
  g.userPaused = true;
  g.update(.45);
  final on = await t.runAsync(() => _pixels(lights));
  expect(on, greaterThan(1000));
  lights.reduceMotion = true;
  expect(await t.runAsync(() => _pixels(lights)), 0);
  expect((g.player.position, g.score, g.collected, power.age), before);
  g.userPaused = false;
  await _close(t);
}

Future<int> _pixels(RunLights lights) async {
  final view = lights.game.camera.visibleWorldRect;
  final recorder = PictureRecorder();
  final c = Canvas(recorder)
    ..scale(640 / view.width, 360 / view.height)
    ..translate(-view.left, -view.top);
  final saves = c.getSaveCount();
  final transform = c.getTransform();
  lights.finale.render(c);
  expect(c.getSaveCount(), saves);
  expect(c.getTransform(), orderedEquals(transform));
  final picture = recorder.endRecording();
  final image = await picture.toImage(640, 360);
  final bytes = Uint8List.sublistView((await image.toByteData())!);
  image.dispose();
  picture.dispose();
  var count = 0;
  for (var i = 3; i < bytes.length; i += 4) {
    if (bytes[i] > 96) count++;
  }
  return count;
}

Future<void> _events(WidgetTester t) async {
  final fx = await _open(t);
  final g = fx.game;
  for (var i = 0; i < 120; i++) {
    fx.update(1 / 60);
  }
  expect(fx.activeCount, 0);
  g.collected = 8;
  fx.update(1 / 60);
  expect(fx.salutes, 2);
  g.spawnPoint.x += 96;
  fx.update(1 / 60);
  expect(fx.salutes, 4);
  fx.update(1 / 60);
  expect(fx.salutes, 4);
  final count = fx.activeCount;
  g.activateSkill(HeroSkill.shield);
  fx.update(1 / 60);
  fx.update(1 / 60);
  expect(fx.activeCount, count + 1);
  for (var i = 0; i < 100; i++) {
    fx.impact(g.player.position.toOffset());
  }
  expect(fx.activeCount, RunLights.capacity);
  for (var i = 0; i < 120; i++) {
    fx.update(1 / 60);
  }
  expect(fx.energy, 0);
  expect(fx.activeCount, 0);
  await _close(t);
}

Future<void> _clear(WidgetTester t) async {
  final fx = await _open(t);
  final p = fx.game.player;
  fx.reduceMotion = true;
  fx.game.collected = 18;
  fx.update(.03);
  expect(fx.activeCount, 0);
  fx.reduceMotion = false;
  fx.update(.03);
  expect(fx.activeCount, 0);
  fx.impact(p.position.toOffset());
  p.x += 200;
  fx.update(.03);
  expect(fx.activeCount, 0);
  fx.impact(p.position.toOffset());
  p.kill();
  fx.update(.03);
  expect(fx.activeCount, 0);
  await _close(t);
  final other = await _open(t);
  expect(other.salutes, 1);
  expect(other, isNot(same(fx)));
  await _close(t);
}

Future<void> _jump(WidgetTester t) async {
  final fx = await _open(t);
  final g = fx.game;
  var up = 0, down = 0;
  final observer = LoveMotion(g, onLaunch: (_) => up++, onLand: (_) => down++);
  for (var i = 0; i < 60; i++) {
    g.update(1 / 60);
    observer.update(1 / 60);
    if (!g.player.onGround && g.player.visuallyGrounded) break;
  }
  g.setJumpHeld(true);
  for (var i = 0; i < 100; i++) {
    g.update(1 / 60);
    observer.update(1 / 60);
    if (i == 11) g.setJumpHeld(false);
  }
  expect((up, down), (1, 1));
  await _close(t);
}

Future<void> _shield(WidgetTester t) async {
  final fx = await _open(t);
  final g = fx.game;
  final s = fx.finale.power;
  g.rightPressed = true;
  for (var i = 0; i < 260 && s.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  expect(s.stage, LoveStage.airborne);
  g.rightPressed = false;
  g.activateSkill(HeroSkill.shield);
  g.update(1 / 60);
  expect(s.stage, LoveStage.landing);
  for (var i = 0; i < 100 && !fx.finale.active; i++) {
    g.update(1 / 60);
  }
  expect(fx.finale.active, isTrue);
  g.setDuckPressed(true);
  g.update(.016);
  expect(fx.finale.active, isTrue);
  final age = s.age;
  g.userPaused = true;
  g.update(.7);
  expect(s.age, age);
  g.userPaused = false;
  for (var i = 0; i < 170; i++) {
    g.update(1 / 60);
  }
  expect(fx.finale.active, isFalse);
  await _close(t);
}
