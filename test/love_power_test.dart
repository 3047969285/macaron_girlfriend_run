import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/love_aura.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/terrain_renderer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final role in PlayerRole.values) {
    for (final hz in [30, 60, 120]) {
      test('${role.name} 在 $hz 帧下手动起舞，沿独立轨迹飞行再收翼', () {
        final path = _flight(role, hz);
        final boosted = _flight(role, hz, boost: true);
        final peaks = [
          for (var i = 1; i < path.length - 1; i++)
            if (path[i] > path[i - 1] && path[i] >= path[i + 1]) i,
        ];
        expect(peaks.length, switch (role) {
          PlayerRole.boyfriend => 1,
          PlayerRole.girlfriend => 2,
          PlayerRole.lumei => 3,
        });
        expect(boosted.reduce(_max), greaterThan(path.reduce(_max) + 18));
      });
    }
  }
  test('暂停、死亡和传送不会误放清屏技能', _reset);
  test('停止、按跳、按下和低顶能让出操作，载具与原飞行时间不受影响', _cancel);
  test('冲刺从起舞到收翼保留落点，降速或按跳不会被飞行接管', _precision);
  test('跑动和收集不触发技能，清屏冷却十二秒，停在原地也能用', _charge);
  test('飞行途中手动清屏，轨迹与正常飞行相同', _midFlight);
  test('三条线的飞行、收翼和落地字幕都能绘制', _render);
}

double _max(double a, double b) => a > b ? a : b;

LovePower _start([PlayerRole role = PlayerRole.boyfriend]) {
  final p = GirlfriendPlayer(role: role)
    ..onGround = true
    ..y = 650;
  p.velocity.x = 250;
  final g = MacaronGame(worldIndex: 0, levelIndex: 0, role: role)
    ..player = p
    ..rightPressed = true;
  return LovePower(g);
}

void _tick(LovePower skill, {int n = 1, int hz = 60}) {
  for (var i = 0; i < n; i++) {
    skill.update(1 / hz);
  }
}

List<double> _flight(PlayerRole role, int hz, {bool boost = false}) {
  final skill = _start(role);
  final p = skill.game.player;
  expect(skill.startFlight(), isTrue);
  expect(skill.stage, LoveStage.dance);
  for (var i = 0; i < 2 * hz && skill.stage == LoveStage.dance; i++) {
    _tick(skill, hz: hz);
  }
  expect(skill.stage, LoveStage.airborne);
  expect(skill.steeringFlight, isTrue);
  expect(p.velocity.y, isNegative);
  final samples = <double>[];
  p.onGround = false;
  skill.game.jumpHeld = boost;
  while (skill.stage == LoveStage.airborne && samples.length < 3 * hz) {
    p.velocity.y += GameConstants.gravity / hz;
    p.y += p.velocity.y / hz;
    samples.add(650 - p.y);
    _tick(skill, hz: hz);
  }
  expect(skill.stage, LoveStage.landing);
  expect(samples.length, closeTo(1.8 * hz, 2));
  expect(skill.game.planeTimer, 0);
  expect(p.velocity.x, 250);
  p.onGround = true;
  _tick(skill);
  expect(skill.stage, LoveStage.running);
  expect(skill.castBloom(), isTrue);
  expect(skill.stage, LoveStage.longing);
  _tick(skill, n: 190);
  expect(skill.castBloom(), isFalse);
  expect(skill.stage, LoveStage.running);
  expect(skill.cooldown, greaterThan(0));
  return samples;
}

void _reset() {
  final skill = _start();
  final game = skill.game;
  game.userPaused = true;
  expect(skill.castBloom(), isFalse);
  expect(skill.startFlight(), isFalse);
  game.userPaused = false;
  expect(skill.castBloom(), isTrue);
  _tick(skill, n: 5);
  game.userPaused = true;
  final before = (skill.cooldown, skill.age);
  _tick(skill, n: 400);
  expect((skill.cooldown, skill.age), before);
  game.userPaused = false;
  game.player.x += 240;
  _tick(skill);
  expect(skill.stage, LoveStage.running);
  game.player.dead = true;
  _tick(skill, n: 740);
  expect(skill.cooldown, 0);
  expect(skill.castBloom(), isFalse);
  expect(skill.startFlight(), isFalse);
}

void _cancel() {
  for (final stop in <void Function(MacaronGame)>[
    (g) => g.rightPressed = false,
    (g) => g.jumpHeld = true,
    (g) => g.duckPressed = true,
    (g) => g.player.isDriving = true,
    (g) => g.player.hasWhiteHorse = true,
    (g) => g.player.bridgeHanging = true,
    (g) => g.player.invincibleTimer = 1,
    (g) => g.terrain.add(
      const TerrainTile(
        rect: Rect.fromLTWH(-30, 520, 128, 28),
        isGround: false,
      ),
    ),
  ]) {
    final s = _start();
    expect(s.startFlight(), isTrue);
    stop(s.game);
    _tick(s, n: 124);
    expect(s.game.player.velocity.y, 0);
    expect(s.stage, LoveStage.running);
  }
  final s = _start();
  s.game.planeTimer = 7;
  expect(s.startFlight(), isFalse);
  _tick(s, n: 450);
  expect(s.game.planeTimer, 7);
  expect(s.stage, LoveStage.running);
  s.game.planeTimer = 0;
  expect(s.startFlight(), isTrue);
  _tick(s, n: 58);
  expect(s.stage, LoveStage.airborne);
  s.game.downPressed = true;
  _tick(s);
  expect(s.stage, LoveStage.landing);
}

void _precision() {
  for (final role in PlayerRole.values) {
    for (final sprintAtStart in [true, false]) {
      final s = _start(role);
      final g = s.game;
      g.runPressed = sprintAtStart;
      expect(s.startFlight(), isTrue);
      expect(s.stage, LoveStage.dance);
      g.runPressed = !sprintAtStart;
      _tick(s, n: 72);
      expect(s.stage, LoveStage.airborne);
      expect(s.steeringFlight, isFalse);
      expect(g.player.velocity.y, 0);
      g.jumpHeld = true;
      g.player.velocity.y = -720;
      _tick(s);
      expect(s.stage, LoveStage.landing);
      expect(g.player.velocity.y, -720);
    }
  }
}

void _charge() {
  for (final hz in [30, 60, 120]) {
    final s = _start();
    s.game.collected = 30;
    _tick(s, n: 18 * hz, hz: hz);
    expect(s.stage, LoveStage.running);
    expect(s.cooldown, 0);
    s.game.rightPressed = false;
    expect(s.castBloom(), isTrue);
    expect(s.cooldown, 12);
    _tick(s, n: 12 * hz - 1, hz: hz);
    expect(s.castBloom(), isFalse);
    _tick(s, hz: hz);
    expect(s.castBloom(), isTrue);
  }
}

void _midFlight() {
  for (final role in PlayerRole.values) {
    final normal = _start(role);
    final casting = _start(role);
    for (final skill in [normal, casting]) {
      expect(skill.startFlight(), isTrue);
      while (skill.stage == LoveStage.dance) {
        _tick(skill);
      }
      expect(skill.steeringFlight, isTrue);
      skill.game.player.onGround = false;
    }
    expect(casting.castBloom(), isTrue);
    expect(casting.stage, LoveStage.longing);
    for (var i = 0; i < 120; i++) {
      for (final skill in [normal, casting]) {
        final p = skill.game.player;
        p.velocity.y += GameConstants.gravity / 60;
        p.y += p.velocity.y / 60;
        _tick(skill);
      }
      expect(casting.game.player.position, normal.game.player.position);
      expect(casting.steeringFlight, normal.steeringFlight);
    }
    expect(casting.motion, LoveStage.landing);
  }
}

void _render() {
  for (final role in PlayerRole.values) {
    final s = _start(role);
    final aura = LoveAura(s);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final stage in LoveStage.values) {
      s
        ..motion = stage
        ..motionAge = .6;
      for (var i = 0; i < 24; i++) {
        s.game.player.x += 4;
        aura.update(1 / 30);
      }
      aura.paint(canvas, Offset.zero);
    }
    recorder.endRecording().dispose();
    aura.dispose();
  }
}
