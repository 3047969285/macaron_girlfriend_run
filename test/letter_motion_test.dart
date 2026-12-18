import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/letter_motion.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
    });
    await SaveService.instance.init();
  });
  for (final hz in [30, 60, 120]) {
    testWidgets('跑动留光，静止收净，暂停冻结，轨迹数量受限 $hz Hz', (t) => _running(t, hz));
  }
  testWidgets('普通跳与二段展翼区分，冷却不重复，传送、死亡不留旧轨迹', _leap);
  testWidgets('击败时只在原地绽一次花，连续击败数有上限', _blooms);
  testWidgets('清屏时各个落点依次开花，不叠加撞击烟花', _cleared);
}

Future<LetterMotion> _start(
  WidgetTester t, {
  void Function(Offset)? impact,
}) async {
  final game = MacaronGame(
    worldIndex: 0,
    levelIndex: 0,
    role: PlayerRole.lumei,
  );
  await t.pumpWidget(GameWidget(game: game));
  await t.pump(const Duration(milliseconds: 100));
  expect(game.levelReady, isTrue);
  game.pauseEngine();
  final motion = LetterMotion(game, onImpact: impact);
  game.world.add(motion);
  for (var i = 0; i < 15; i++) {
    game.update(1 / 60);
  }
  expect(motion.isMounted, isTrue);
  expect(game.player.visuallyGrounded, isTrue);
  return motion;
}

void _advance(MacaronGame game, double seconds, {int hz = 60}) {
  for (var i = 0; i < (hz * seconds).round(); i++) {
    game.update(1 / hz);
  }
}

Future<void> _running(WidgetTester t, int hz) async {
  final motion = await _start(t);
  final game = motion.game;
  game.rightPressed = game.runPressed = true;
  _advance(game, .85, hz: hz);
  // 长椅前是空街，先确认没有拾取也会留光，再跑到花店验证拾取后的轨迹。
  expect(game.collected, 0);
  expect(motion.trailLength, inInclusiveRange(12, 24));
  _advance(game, 1.9, hz: hz);
  expect(game.collected, greaterThan(0));
  final samples = motion.trailLength;
  expect(samples, inInclusiveRange(12, 24));
  final feet = game.player.position.toOffset();
  final size = game.player.size.clone();
  final behind = feet.translate(-116, -35);
  final area = await t.runAsync(() => _pixels(motion, behind));
  expect(area, greaterThan(230));
  expect(game.player.position.toOffset(), feet);
  expect(game.player.size, size);
  game.setPaused(true);
  _advance(game, 1);
  expect(motion.trailLength, samples);
  game.setPaused(false);
  game.pauseEngine();
  _advance(game, 1, hz: hz);
  expect(motion.trailLength, 0);
}

Future<void> _leap(WidgetTester t) async {
  final motion = await _start(t);
  final game = motion.game;
  game.setJumpHeld(true);
  _advance(game, .24);
  expect(game.player.velocity.y, isNegative);
  expect(motion.airborne, isFalse);
  expect(motion.trailLength, greaterThan(3));
  game.activateSkill(HeroSkill.airHop);
  _advance(game, .26);
  expect(motion.airborne, isTrue);
  final left = game.player.position.toOffset().translate(-84, -60);
  expect(await t.runAsync(() => _pixels(motion, left)), greaterThan(500));
  _advance(game, .38);
  game.activateSkill(HeroSkill.airHop);
  _advance(game, .2);
  expect(motion.airborne, isFalse);
  game.player.x += 420;
  game.update(1 / 60);
  expect(motion.trailLength, 0);
  game.player.kill();
  _advance(game, .1);
  expect(motion.trailLength, 0);
  expect(motion.blooms, 0);
}

Future<void> _blooms(WidgetTester t) async {
  final motion = await _start(t);
  final game = motion.game;
  final enemy = game.enemies.first;
  final origin = enemy.position.toOffset();
  expect(enemy.takeStomp(), isTrue);
  enemy.removeWithFade();
  _advance(game, .18);
  expect(motion.blooms, 1);
  expect(await t.runAsync(() => _pixels(motion, origin)), greaterThan(500));
  expect(
    await t.runAsync(() => _pixels(motion, game.player.position.toOffset())),
    0,
  );
  // 首关怪物较少，追加同一帧的消散事件来验证上限。
  for (var i = 0; i < 5; i++) {
    game.world.add(EnemyDeathVisual(enemy));
  }
  _advance(game, .12);
  expect(motion.blooms, 3);
  _advance(game, .65);
  expect(motion.blooms, 0);
}

Future<void> _cleared(WidgetTester t) async {
  var impacts = 0;
  final motion = await _start(t, impact: (_) => impacts++);
  final game = motion.game;
  final enemy = game.enemies.first;
  final points = List.generate(5, (i) => Offset(192.0 * i + 160, 290));
  for (final at in points) {
    final hit = EnemyDeathVisual(enemy, blossom: true);
    hit.position.setValues(at.dx, at.dy + hit.height * .5);
    game.world.add(hit);
  }
  _advance(game, .15);
  expect(impacts, 0);
  expect(motion.blooms, 0);
  for (final at in points) {
    expect(await t.runAsync(() => _pixels(motion, at)), greaterThan(120));
  }
  final first = await t.runAsync(() => _pixels(motion, points.first));
  game.userPaused = true;
  _advance(game, .8);
  expect(await t.runAsync(() => _pixels(motion, points.first)), first);
  game.userPaused = false;
  _advance(game, .25);
  final next = await t.runAsync(() => _pixels(motion, points.first));
  expect(next, isNot(equals(first)));
  _advance(game, .4);
  for (final at in points) {
    expect(await t.runAsync(() => _pixels(motion, at)), 0);
  }
}

Future<int> _pixels(LetterMotion motion, Offset point) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..translate(48 - point.dx, 48 - point.dy);
  final depth = canvas.getSaveCount();
  motion.render(canvas);
  expect(canvas.getSaveCount(), depth);
  final picture = recorder.endRecording();
  final image = await picture.toImage(96, 96);
  final bytes = await image.toByteData();
  picture.dispose();
  image.dispose();
  var area = 0;
  for (var i = 3; i < bytes!.lengthInBytes; i += 4) {
    if (bytes.getUint8(i) > 96) area++;
  }
  return area;
}
