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
      test('${role.name} 在 $hz 帧下自动起舞，沿独立轨迹飞行再收翼', () {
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
  test('暂停、死亡、手动三拍和传送不会积攒心情或留下光轨', _reset);
  test('停止、按跳、按下和低顶能让出操作，载具与原飞行时间不受影响', _cancel);
  test('冲刺从起舞到收翼保留落点，降速或按跳不会被飞行接管', _precision);
  test('跑者要在五秒内接上下一颗，持续跑动也能攒满心情', _charge);
  test('三条线的飞行和落地字幕都能绘制，减少动态效果保留台词', _render);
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

void _tick(LovePower skill, {int n = 1, int candy = 0, int hz = 60}) {
  for (var i = 0; i < n; i++) {
    skill.update(1 / hz, candy: i == 0 ? candy : 0, manual: false);
  }
}

List<double> _flight(PlayerRole role, int hz, {bool boost = false}) {
  final skill = _start(role);
  final p = skill.game.player;
  _tick(skill, candy: 3, hz: hz);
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
  expect(skill.stage, LoveStage.longing);
  _tick(skill, n: 190);
  _tick(skill, candy: 5);
  expect(skill.stage, LoveStage.running);
  expect(skill.hearts, 0);
  return samples;
}

void _reset() {
  final skill = _start();
  final game = skill.game;
  _tick(skill, candy: 2);
  game.userPaused = true;
  _tick(skill, n: 400, candy: 3);
  expect(skill.hearts, 2);
  game.userPaused = false;
  _tick(skill, candy: 1);
  expect(skill.stage, LoveStage.dance);
  game.player.x += 240;
  _tick(skill);
  expect(skill.hearts, 0);
  skill.update(.01, candy: 4, manual: true);
  expect(skill.stage, LoveStage.running);
  _tick(skill, candy: 3);
  game.player.dead = true;
  _tick(skill);
  expect(skill.hearts, 0);
  expect(skill.stage, LoveStage.running);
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
    _tick(s, candy: 3);
    stop(s.game);
    _tick(s, n: 124);
    expect(s.game.player.velocity.y, 0);
    expect(s.stage, LoveStage.running);
  }
  final s = _start();
  s.game.planeTimer = 7;
  _tick(s, n: 450, candy: 3);
  expect(s.game.planeTimer, 7);
  expect(s.stage, LoveStage.running);
  s.game.planeTimer = 0;
  _tick(s, candy: 3);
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
      _tick(s, candy: 3);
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
  final s = _start();
  _tick(s, candy: 2, n: 305);
  _tick(s, candy: 1);
  expect(s.hearts, 1);
  _tick(s, n: 120);
  expect(s.stage, LoveStage.dance);
}

void _render() {
  for (final role in PlayerRole.values) {
    final s = _start(role);
    final aura = LoveAura(s);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final reduced in [true, false]) {
      aura.reduceMotion = reduced;
      for (final stage in LoveStage.values) {
        s
          ..stage = stage
          ..hearts = 2
          ..age = .6;
        for (var i = 0; i < 24; i++) {
          s.game.player.x += 4;
          aura.update(1 / 30);
        }
        aura.paint(canvas, Offset.zero);
      }
    }
    recorder.endRecording().dispose();
    aura.dispose();
  }
}
