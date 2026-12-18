import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BloomRun extends MacaronGame {
  _BloomRun(PlayerRole runner)
    : super(worldIndex: 0, levelIndex: 0, role: runner);

  int blooms = 0;

  @override
  int clearVisibleEnemiesForLove() {
    blooms++;
    return super.clearVisibleEnemiesForLove();
  }
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });
  for (final role in PlayerRole.values) {
    testWidgets('${role.name} 晨雾小径实跑起舞和落地，原有暂停和重力仍有效', (t) => _run(t, role));
  }
}

Future<void> _run(WidgetTester tester, PlayerRole role) async {
  final g = _BloomRun(role);
  await tester.pumpWidget(GameWidget(game: g));
  await tester.pump(const Duration(milliseconds: 110));
  g.pauseEngine();
  final dance = HeartDance(g);
  g.world.add(dance);
  for (var i = 0; i < 20; i++) {
    g.update(1 / 60);
  }
  final floor = g.player.y;
  final visited = <LoveStage>{};
  double height = 0;
  g.rightPressed = true;
  for (var i = 0; i < 500; i++) {
    if (g.collected >= 3 && !visited.contains(LoveStage.dance)) dance.tap();
    if (visited.contains(LoveStage.landing) &&
        dance.power.stage == LoveStage.running) {
      expect(g.blooms, 0);
      expect(dance.castBloom(), isTrue);
      break;
    }
    g.update(1 / 60);
    final stage = dance.power.stage;
    if (visited.add(stage) && stage == LoveStage.airborne) {
      final at = g.player.position.clone();
      final age = dance.power.age;
      g.userPaused = true;
      g.update(.3);
      expect(g.player.position, at);
      expect(dance.power.age, age);
      g.userPaused = false;
    }
    if (stage == LoveStage.airborne) {
      if (floor - g.player.y > height) height = floor - g.player.y;
      if (height > 70) g.rightPressed = false;
    }
    expect(stage, isNot(LoveStage.longing));
  }
  visited.add(dance.power.stage);
  expect(visited, containsAllInOrder(LoveStage.values));
  expect(g.collected, greaterThanOrEqualTo(3));
  expect(height, greaterThan(70));
  expect(g.planeTimer, 0);
  expect(g.player.visuallyGrounded, isTrue);
  expect(g.player.dead, isFalse);
  _expectOneBloom(g, dance);
  await tester.pumpWidget(const SizedBox.shrink());
  dance.prompt.dispose();
}

void _expectOneBloom(_BloomRun game, HeartDance dance) {
  final step = 1 / [30, 60, 120][game.role.index];
  final power = dance.power;
  while (power.age + step < LovePower.bloomTime &&
      power.stage == LoveStage.longing) {
    game.update(step);
  }
  expect(power.stage, LoveStage.longing);
  expect(game.blooms, 0);
  game.userPaused = true;
  game.update(.4);
  expect(game.blooms, 0);
  game.userPaused = false;
  game.update(step);
  expect(game.blooms, 1);
  for (var i = 0; i < 180; i++) {
    game.update(step);
  }
  expect(game.blooms, 1);
}
