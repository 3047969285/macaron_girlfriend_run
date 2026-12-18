import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/christmas_bench.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';
import 'package:macaron_girlfriend_run/game/render/love_motion.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/run_light_art.dart';
import 'package:macaron_girlfriend_run/game/render/run_lights.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/dance_button.dart';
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
    testWidgets('实跑触发脚步、三次拾取的微光、起舞与收翼，暂停及重绘不改落点 $hz Hz', (t) => _play(t, hz));
  }
  testWidgets('收翼、暂停、再拾取都保留照片进度，不插播题字', _caption);
  testWidgets('圣诞老人坐在长椅上，跑近才挥手点星，暂停、停留与折返均可重现', _benchVisit);
  testWidgets('同帧连续命中只绘制最新的光点', _latestImpact);
  testWidgets('手机实际起跑时亮起微光，跑跳和拾取都能看到光效', _phoneFull);
  testWidgets('手机开启减少动画也完整展翼，爱心与题字持续推进', _phoneFlight);
  testWidgets('手机拾取与三拍、伴飞、花雨持续变化', _movingRewards);
  testWidgets('花开有信中切到手机近景，首字不会被主角挡住', _closeTitle);
  testWidgets('八次拾取、存档旗和技能触发后衰减，连发有上限', _events);
  testWidgets('拾取不会重复触发，传送、死亡、重新进入清除旧光点', _clear);
  testWidgets('起跳和落地分别只触发一次，在地面回弹的帧也能触发', _jump);
  testWidgets('起跳向上卷起花瓣，落地光向两侧铺开，脚步不会盖住落点', _petals);
  testWidgets('双鹤从两侧靠近，合拢时开花，动画结束和无效进度无残影', _birds);
  testWidgets('手机空中集齐一组，暂停冻结，下一次拾取不打断相遇', _airReward);
  testWidgets('飞行中获得护盾仍然收翼，字幕已出现时下蹲和暂停不截断题字', _shield);
}

Future<RunLights> _open(
  WidgetTester t, {
  bool reduced = false,
  bool phone = false,
}) async {
  if (phone) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(844, 390);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
  }
  t.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await t.pumpWidget(
    const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
  );
  await t.pump(const Duration(milliseconds: 160));
  final g = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  if (phone && find.byKey(moveWheelKey).hitTestable().evaluate().isEmpty) {
    await t.tapAt(const Offset(420, 180));
    await t.pump();
    await t.pump(const Duration(milliseconds: 180));
  }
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

Future<void> _benchVisit(WidgetTester t) async {
  final lights = await _open(t, phone: true);
  final g = lights.game;
  final visit = g.world.children.whereType<ChristmasBench>().single;
  expect(visit.priority, inExclusiveRange(0, g.player.priority));
  final floor = (g.level.height - 2) * GameConstants.tileSize;
  final tip =
      Offset(ChristmasBench.centerX, floor) +
      ChristmasBench.treeBase +
      ChristmasBench.treeTip;
  void star(Canvas c) {
    c.clipRect(Rect.fromCircle(center: tip, radius: 28));
    visit.render(c);
  }

  Future<int> glow() async {
    final frame = await t.runAsync(() => _pixels(lights, star));
    return frame!.count;
  }

  void step(int frames) {
    for (var i = 0; i < frames; i++) {
      g.update(1 / 60);
    }
  }

  final seated = await t.runAsync(() => _pixels(lights, visit.render));
  expect(seated!.count, greaterThan(2300));
  expect(await glow(), 0);
  g.rightPressed = true;
  step(34);
  g.rightPressed = false;
  expect(await glow(), greaterThan(60));
  final wave = await t.runAsync(() => _pixels(lights, visit.render));
  g.userPaused = true;
  step(60);
  expect(await t.runAsync(() => _pixels(lights, visit.render)), wave);
  g.userPaused = false;
  step(135);
  expect(await glow(), 0);
  g.leftPressed = true;
  step(40);
  g.leftPressed = false;
  g.rightPressed = true;
  step(42);
  expect(await glow(), greaterThan(10));
  step(58);
  expect(g.player.x, greaterThan(ChristmasBench.centerX));
  expect(g.player.dead, isFalse);
  expect(g.collected, 0);
  await _close(t);
}

Future<void> _caption(WidgetTester t) async {
  final lights = await _open(t, phone: true);
  final g = lights.game;
  final power = lights.finale.power;
  expect(g.photoDeveloped, isFalse);
  g.rightPressed = true;
  for (var i = 0; i < 480 && g.collected < 3; i++) {
    g.update(1 / 60);
  }
  await t.tap(find.byType(DanceButton));
  for (var i = 0; i < 300 && power.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  g.rightPressed = false;
  expect(g.photoDeveloped, isTrue);
  expect(power.stage, LoveStage.airborne);
  for (var i = 0; i < 520 && power.stage != LoveStage.running; i++) {
    expect(g.photoDeveloped, isTrue);
    g.update(1 / 60);
  }
  for (var i = 0; i < 30; i++) {
    g.update(1 / 60);
  }
  final note = LyricWorld.snapshots.first;
  expect(g.photoDeveloped, isTrue);
  await t.pump();
  expect(find.text(note), findsNothing);
  g.userPaused = true;
  for (var i = 0; i < 300; i++) {
    g.update(1 / 60);
  }
  expect(g.photoDeveloped, isTrue);
  g.userPaused = false;
  for (var i = 0; i < 300; i++) {
    g.update(1 / 60);
  }
  await t.pump();
  expect(g.photoDeveloped, isTrue);
  expect(find.text(note), findsNothing);
  g.collected++;
  g.update(1 / 60);
  expect(g.photoDeveloped, isTrue);
  await _close(t);
}

Future<void> _latestImpact(WidgetTester t) async {
  final lights = await _open(t);
  final center = lights.game.player.position.toOffset().translate(0, -66);
  Future<({int count, int hash})?> frame(List<Offset> hits) async {
    final trial = RunLights(lights.game, lights.finale.power)..update(.016);
    for (final hit in hits) {
      trial.impact(hit);
    }
    trial.update(.025);
    final image = await t.runAsync(() => _pixels(trial, trial.render));
    trial.onRemove();
    trial.finale.onRemove();
    return image;
  }

  final left = center.translate(-84, 0);
  final last = await frame([center]);
  expect(last!.count, greaterThan(0));
  expect(await frame([left]), isNot(last));
  expect(await frame([left, center]), last);
  await _close(t);
}

Future<void> _play(WidgetTester t, int hz) async {
  final lights = await _open(t);
  final g = lights.game;
  final power = g.world.children.whereType<HeartDance>().single.power;
  expect(lights.salutes, 1);
  g.rightPressed = true;
  var steps = false, fireworks = false;
  for (var i = 0; i < hz * 5 && g.collected < 3; i++) {
    g.update(1 / hz);
    steps |= lights.footsteps > 0;
  }
  await t.tap(find.byType(DanceButton));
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
  final skill = g.world.children.whereType<HeartDance>().single.power;
  for (var i = 0; i < 440 && skill.stage != LoveStage.running; i++) {
    g.update(1 / hz);
  }
  expect(skill.stage, LoveStage.running);
  await t.tap(find.byKey(bloomButtonKey).hitTestable());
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
  final on = await t.runAsync(() => _pixels(lights, lights.finale.render));
  expect(on!.count, greaterThan(1000));
  expect(await t.runAsync(() => _pixels(lights, lights.finale.render)), on);
  expect((g.player.position, g.score, g.collected, power.age), before);
  g.userPaused = false;
  await _close(t);
}

Future<({int count, int hash})> _pixels(
  RunLights lights,
  void Function(Canvas) draw, {
  int threshold = 96,
}) async {
  final view = lights.game.camera.visibleWorldRect;
  final recorder = PictureRecorder();
  final c = Canvas(recorder)
    ..scale(640 / view.width, 360 / view.height)
    ..translate(-view.left, -view.top);
  final saves = c.getSaveCount();
  final transform = c.getTransform();
  draw(c);
  expect(c.getSaveCount(), saves);
  expect(c.getTransform(), orderedEquals(transform));
  final picture = recorder.endRecording();
  final image = await picture.toImage(640, 360);
  final bytes = Uint8List.sublistView((await image.toByteData())!);
  image.dispose();
  picture.dispose();
  var count = 0;
  for (var i = 3; i < bytes.length; i += 4) {
    if (bytes[i] > threshold) count++;
  }
  return (count: count, hash: Object.hashAll(bytes));
}

Future<void> _phoneFull(WidgetTester t) async {
  final fx = await _open(t, phone: true);
  final g = fx.game;
  expect(fx.salutes, 1);
  final start = await t.runAsync(() => _pixels(fx, fx.render));
  expect(start!.count, greaterThan(800));
  // 模拟读完开场提示才开始跑。
  for (var i = 0; i < 120; i++) {
    g.update(1 / 60);
  }
  expect(fx.activeCount, 0);
  final jump = await t.startGesture(t.getCenter(find.text('跳')));
  for (var i = 0; i < 8; i++) {
    g.update(1 / 60);
  }
  expect(g.player.velocity.y, isNegative);
  expect(fx.activeCount, greaterThan(0));
  await jump.up();
  for (var i = 0; i < 90; i++) {
    g.update(1 / 60);
  }
  final wheel = await t.startGesture(t.getCenter(find.byKey(moveWheelKey)));
  await wheel.moveBy(const Offset(18, 0));
  var steps = false;
  // 先等脚步和出发光亮出现，长椅旁留白，见到首张相片时光亮已淡出。
  for (var i = 0; i < 38; i++) {
    g.update(1 / 60);
    steps |= fx.footsteps > 0;
  }
  expect(fx.salutes, 1);
  expect(g.collected, 0);
  for (var i = 0; i < 140 && g.collected == 0; i++) {
    g.update(1 / 60);
    steps |= fx.footsteps > 0;
  }
  expect(g.collected, 1);
  g.update(1 / 60);
  expect(fx.energy, greaterThan(0));
  expect(fx.salutes, 0);
  expect(steps, isTrue);
  await wheel.up();
  await _close(t);
}

Future<void> _phoneFlight(WidgetTester t) async {
  final fx = await _open(t, phone: true, reduced: true);
  final g = fx.game;
  final dance = g.world.children.whereType<HeartDance>().single;
  final idle = await t.runAsync(() => _pixels(fx, fx.render));
  expect(idle!.count, greaterThan(800));
  fx.update(.03);
  expect(await t.runAsync(() => _pixels(fx, fx.render)), isNot(idle));
  final wheel = await t.startGesture(t.getCenter(find.byKey(moveWheelKey)));
  await wheel.moveBy(const Offset(18, 0));
  for (var i = 0; i < 480 && g.collected < 3; i++) {
    g.update(1 / 60);
  }
  await t.tap(find.byType(DanceButton));
  for (var i = 0; i < 300 && dance.power.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  expect(dance.power.stage, LoveStage.airborne);
  expect(g.collected, greaterThanOrEqualTo(3));
  expect(fx.activeCount, lessThanOrEqualTo(RunLights.capacity));
  await wheel.up();
  final skill = g.world.children.whereType<HeartDance>().single.power;
  for (var i = 0; i < 440 && skill.stage != LoveStage.running; i++) {
    g.update(1 / 60);
  }
  expect(skill.stage, LoveStage.running);
  await t.tap(find.byKey(bloomButtonKey).hitTestable());
  for (var i = 0; i < 240 && !fx.finale.active; i++) {
    g.update(1 / 60);
  }
  expect(fx.finale.active, isTrue);
  for (var i = 0; i < 84; i++) {
    g.update(1 / 60);
  }
  final heart = await t.runAsync(() => _pixels(fx, dance.render));
  final words = await t.runAsync(() => _pixels(fx, fx.finale.render));
  expect(heart!.count, greaterThan(8000));
  expect(words!.count, greaterThan(1000));
  for (var i = 0; i < 24; i++) {
    g.update(1 / 60);
  }
  expect(await t.runAsync(() => _pixels(fx, dance.render)), isNot(heart));
  expect(await t.runAsync(() => _pixels(fx, fx.finale.render)), isNot(words));
  for (var i = 0; i < 90; i++) {
    g.update(1 / 60);
  }
  expect(fx.finale.active, isFalse);
  expect(g.userPaused, isFalse);
  await _close(t);
}

Future<void> _closeTitle(WidgetTester t) async {
  await SaveService.instance.setPlayerRole(PlayerRole.lumei);
  final fx = await _open(t, phone: true, reduced: true);
  final g = fx.game;
  g.rightPressed = true;
  for (var i = 0; i < 480 && g.collected < 3; i++) {
    g.update(1 / 60);
  }
  await t.tap(find.byType(DanceButton));
  for (var i = 0; i < 300 && fx.finale.power.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  g.rightPressed = false;
  final skill = g.world.children.whereType<HeartDance>().single.power;
  for (var i = 0; i < 440 && skill.stage != LoveStage.running; i++) {
    g.update(1 / 60);
  }
  expect(skill.stage, LoveStage.running);
  await t.tap(find.byKey(bloomButtonKey).hitTestable());
  for (var i = 0; i < 240 && !fx.finale.active; i++) {
    g.update(1 / 60);
  }
  expect(fx.finale.active, isTrue);
  final dance = g.world.children.whereType<HeartDance>().single;
  for (var i = 0; i < 96; i++) {
    g.update(1 / 60);
  }
  final wide = await t.runAsync(() => _pixels(fx, dance.render));
  g.setCloseCamera(true);
  expect(g.camera.viewfinder.zoom, greaterThan(1));
  final near = await t.runAsync(() => _pixels(fx, dance.render));
  expect(near!.count, closeTo(wide!.count, wide.count * .04));
  final p = g.player.position.toOffset();
  final body = Rect.fromLTRB(p.dx - 36, p.dy - 88, p.dx + 38, p.dy);
  final hidden = await t.runAsync(
    () => _pixels(fx, (c) {
      c.save();
      c.clipRect(body);
      fx.finale.render(c);
      c.restore();
    }, threshold: 224),
  );
  expect(hidden!.count, 0);
  final shown = await t.runAsync(
    () => _pixels(fx, fx.finale.render, threshold: 224),
  );
  expect(shown!.count, greaterThan(450));
  await _close(t);
}

Future<void> _movingRewards(WidgetTester t) async {
  final fx = await _open(t, phone: true, reduced: true);
  final g = fx.game;
  final dance = g.world.children.whereType<HeartDance>().single;
  final idle = await t.runAsync(() => _pixels(fx, fx.render));
  g.collected++;
  fx.update(1 / 60);
  fx.update(1 / 60);
  final pickup = await t.runAsync(() => _pixels(fx, fx.render));
  expect(pickup!.count, greaterThan(90));
  expect(pickup, isNot(idle));
  for (var i = 0; i < 12; i++) {
    fx.update(1 / 60);
  }
  expect(await t.runAsync(() => _pixels(fx, fx.render)), isNot(pickup));
  for (var i = 0; i < 45; i++) {
    fx.update(1 / 60);
  }
  expect(await t.runAsync(() => _pixels(fx, fx.render)), isNot(idle));
  for (var i = 0; i < 65; i++) {
    fx.update(1 / 60);
  }
  expect(fx.activeCount, 0);
  for (var beat = 0; beat < 3; beat++) {
    expect(dance.tap(), isNotNull);
    dance.update(.03);
    final effect = await t.runAsync(() => _pixels(fx, dance.render));
    expect(effect!.count, greaterThan(100));
    for (var i = 0; i < 32; i++) {
      dance.update(1 / 60);
    }
    expect(await t.runAsync(() => _pixels(fx, dance.render)), isNot(effect));
  }
  // 先等最后一拍的心形退场，再单独比对追糖成功后的花朵。
  for (var i = 0; i < 60; i++) {
    dance.update(1 / 60);
  }
  expect(dance.cue, DanceCue.collect);
  g.collected += 3;
  dance.update(1 / 60);
  expect(dance.cue, DanceCue.rain);
  dance.update(.03);
  final flowers = await t.runAsync(() => _pixels(fx, dance.render));
  expect(flowers!.count, greaterThan(180));
  for (var i = 0; i < 30; i++) {
    dance.update(1 / 60);
  }
  expect(await t.runAsync(() => _pixels(fx, dance.render)), isNot(flowers));
  await _close(t);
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
  fx.game.collected = 18;
  fx.update(.03);
  final bursts = fx.activeCount;
  expect(bursts, greaterThan(0));
  fx.update(.03);
  expect(fx.activeCount, bursts);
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

Future<int> _detailArea(
  WidgetTester t,
  RunLights fx,
  Rect region,
  void Function(Canvas) draw,
) async {
  final center = fx.game.camera.visibleWorldRect.center;
  final frame = await t.runAsync(
    () => _pixels(fx, (c) {
      c.save();
      c.translate(center.dx, center.dy);
      c.clipRect(region);
      draw(c);
      c.restore();
    }),
  );
  return frame!.count;
}

Future<void> _petals(WidgetTester t) async {
  final fx = await _open(t, phone: true);
  final g = fx.game;
  final feet = g.player.position.toOffset();
  final art = RunLightArt(LightInk(g.role), g.songTheme);
  addTearDown(art.dispose);
  Future<int> area(Rect rect, bool rising) =>
      _detailArea(t, fx, rect, (c) => art.ring(c, .56, rising: rising));

  const above = Rect.fromLTRB(-65, -95, 65, -48);
  const edge = Rect.fromLTRB(55, -45, 113, 0);
  expect(await area(above, true), greaterThan(8));
  expect(await area(above, false), 0);
  expect(await area(edge, false), greaterThan(8));
  expect(await area(edge, true), 0);
  fx.land(feet);
  g.rightPressed = true;
  for (var i = 0; i < 32; i++) {
    g.update(1 / 60);
  }
  expect(g.player.x - feet.dx, greaterThan(88));
  expect(fx.footsteps, 0);
  for (var i = 0; i < 24; i++) {
    g.update(1 / 60);
  }
  expect(fx.footsteps, greaterThan(0));
  await _close(t);
}

Future<void> _birds(WidgetTester t) async {
  final fx = await _open(t);
  final art = RunLightArt(LightInk(fx.game.role), fx.game.songTheme);
  addTearDown(art.dispose);
  Future<int> area(
    void Function(Canvas, double) draw,
    double time,
    Rect rect,
  ) => _detailArea(t, fx, rect, (c) => draw(c, time));

  const middle = Rect.fromLTRB(-31, -40, 31, 40);
  for (final x in [-103.0, 103.0]) {
    final side = Rect.fromCenter(center: Offset(x, 0), width: 80, height: 120);
    expect(await area(art.meet, .25, side), greaterThan(18));
  }
  expect(await area(art.meet, .25, middle), 0);
  expect(await area(art.meet, .91, middle), greaterThan(12));
  expect(await area(art.flower, .32, middle), greaterThan(100));
  for (final time in [-.1, 1.0, double.nan]) {
    expect(await area(art.meet, time, middle), 0);
    expect(await area(art.flower, time, middle), 0);
  }
  await _close(t);
}

Future<void> _airReward(WidgetTester t) async {
  final fx = await _open(t, phone: true);
  final g = fx.game;
  // 等进场的微光退完，单独观察空中的奖励。
  for (var i = 0; i < 65; i++) {
    g.update(1 / 60);
  }
  expect(fx.salutes, 0);
  g.setJumpHeld(true);
  for (var i = 0; i < 21; i++) {
    g.update(1 / 60);
  }
  expect(g.player.visuallyGrounded, isFalse);
  g.collected = 8;
  void advance(int frames) {
    for (var i = 0; i < frames; i++) {
      fx.update(1 / 60);
    }
  }

  advance(18);
  expect(fx.salutes, 2);
  final meeting = await t.runAsync(() => _pixels(fx, fx.render));
  g.userPaused = true;
  advance(100);
  expect(await t.runAsync(() => _pixels(fx, fx.render)), meeting);
  g.userPaused = false;
  advance(39);
  g.collected++;
  advance(1);
  expect(fx.salutes, 1);
  expect(await t.runAsync(() => _pixels(fx, fx.render)), isNot(meeting));
  advance(60);
  expect(fx.salutes, 0);
  expect(g.collected, 9);
  await _close(t);
}

Future<void> _shield(WidgetTester t) async {
  final fx = await _open(t);
  final g = fx.game;
  final s = fx.finale.power;
  g.rightPressed = true;
  for (var i = 0; i < 480 && g.collected < 3; i++) {
    g.update(1 / 60);
  }
  await t.tap(find.byType(DanceButton));
  for (var i = 0; i < 260 && s.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  expect(s.stage, LoveStage.airborne);
  g.rightPressed = false;
  g.activateSkill(HeroSkill.shield);
  g.update(1 / 60);
  expect(s.stage, LoveStage.landing);
  final skill = g.world.children.whereType<HeartDance>().single.power;
  for (var i = 0; i < 440 && skill.stage != LoveStage.running; i++) {
    g.update(1 / 60);
  }
  expect(skill.stage, LoveStage.running);
  await t.tap(find.byKey(bloomButtonKey).hitTestable());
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
