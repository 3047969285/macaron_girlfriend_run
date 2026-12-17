import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/petal_step.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 31,
    });
    await SaveService.instance.init();
  });
  for (final hz in [30, 60, 120]) {
    testWidgets('马鞍断桥清屏后踩花瓣接回桥面 $hz', (t) => _bridge(t, hz));
    testWidgets('无名高塔清屏后三次接力上屋顶 $hz', (t) => _tower(t, hz));
  }
}

Future<void> _bridge(WidgetTester tester, int hz) async {
  final run = await PhoneRun.start(tester, 1, 3, hz);
  final g = run.game;
  final foal = g.enemies.first;
  final walker = g.enemies[1];
  final lives = g.lives;
  await run.advance(13.1);
  await run.advance(21.6, duck: true);
  await run.approach(walker, 140);
  await run.cast();
  await run.advance(36.7);
  await run.advance(44.9, jump: true, settle: .25);
  await run.advance(48.6);
  await run.advance(55.8, jump: true, settle: .24);
  await run.advance(62.3, jump: true, settle: .42);
  await run.advance(66.5, jump: true, settle: .61);
  await run.advance(hz == 30 ? 68.72 : hz == 120 ? 69.02 : 68.87);
  expect(foal.dead, isFalse);
  final hits = g.kills;
  expect(g.clearVisibleEnemiesForLove(), 1);
  expect(g.clearVisibleEnemiesForLove(), 0);
  expect(foal.dead, isTrue);
  await run.advance(77.7, jump: true);
  expect(g.player.velocity.y, lessThan(0));
  expect(g.kills, hits + 1);
  await run.advance(84.9, settle: .25);
  expect(g.world.children.whereType<PetalStep>(), isEmpty);
  expect(g.player.y, closeTo((g.level.height - 7) * GameConstants.tileSize, 4));
  expect(g.hearts.single.collected, isTrue);
  expect(g.lives, greaterThanOrEqualTo(lives));
  await run.release();
}

Future<void> _tower(WidgetTester tester, int hz) async {
  final run = await PhoneRun.start(tester, 2, 9, hz);
  final g = run.game;
  final lives = g.lives;
  await run.advance(14.95, settle: .32);
  await run.advance(18, jump: true, settle: .61);
  expect(g.clearVisibleEnemiesForLove(), 3);
  expect(g.blossomStepHint, contains('花瓣'));
  expect(g.clearVisibleEnemiesForLove(), 0);
  final score = g.score;
  await run.advance(23.45, jump: true, settle: .175);
  expect(g.world.children.whereType<PetalStep>(), hasLength(2));
  await run.advance(26.48, settle: .045);
  expect(g.world.children.whereType<PetalStep>(), hasLength(1));
  await run.advance(29.47, settle: .045);
  await run.advance(32.55, settle: .45);
  expect(g.player.y, closeTo((g.level.height - 9) * GameConstants.tileSize, 4));
  expect(g.kills, 3);
  expect(g.score, score);
  expect(g.lives, lives);
  expect(g.world.children.whereType<PetalStep>(), isEmpty);
  await run.release();
}
