import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'wallet_coins': 17,
    });
    await SaveService.instance.init();
  });
  for (final role in PlayerRole.values) {
    for (final sprint in [false, true]) {
      testWidgets(
        '首关 ${role.name} ${sprint ? "冲刺" : "慢跑"} 初次花散命中飞鸟',
        (tester) => _firstFlight(tester, role, sprint),
      );
    }
  }
  testWidgets('持续向前跑过第一段水洼，花散仍能击中飞鸟', _keepMoving);
  testWidgets('收翼后中断，飞鸟离场且不计击杀', _interrupted);
}

Future<void> _keepMoving(WidgetTester tester) async {
  final run = await PhoneRun.start(tester, 0, 0, 60);
  final game = run.game;
  final power = game.world.children.whereType<HeartDance>().single.power;
  final guards = [...game.enemies];
  // 演出会等旧街的回忆结束，先让页面完成真实的阅读和恢复。
  await run.advance(34.5);
  await run.steerUntil(
    input: () {
      final col = game.player.x / GameConstants.tileSize;
      return (60, col >= 35.5 && col < 39);
    },
    done: () => game.player.dead || game.kills > 0,
    limit: 8,
  );
  expect(game.player.dead, isFalse);
  expect(game.player.x / GameConstants.tileSize, greaterThan(37));
  expect(power.stage, LoveStage.longing);
  expect(power.age, closeTo(LovePower.bloomTime, 1 / run.hz));
  expect(game.kills, 1);
  expect(game.enemies, guards);
  await run.release();
}

Future<void> _interrupted(WidgetTester tester) async {
  final run = await PhoneRun.start(tester, 0, 0, 60);
  final game = run.game;
  final power = game.world.children.whereType<HeartDance>().single.power;
  final guards = [...game.enemies];
  await run.steerUntil(
    input: () => (power.stage == LoveStage.airborne ? 0 : 16, false),
    done: () => power.stage == LoveStage.longing,
    limit: 9,
  );
  await run.coast(.8);
  final bird = game.enemies.singleWhere((e) => !guards.contains(e));
  game.player.dead = true;
  game.update(1 / run.hz);
  game.update(1 / run.hz);
  expect(game.enemies, guards);
  expect(game.kills, 0);
  expect(bird.isMounted, isFalse);
  await run.release();
}

Future<void> _firstFlight(
  WidgetTester tester,
  PlayerRole role,
  bool sprint,
) async {
  final save = SaveService.instance;
  await save.setPlayerRole(role);
  final hz = [30, 60, 120][role.index];
  final run = await PhoneRun.start(tester, 0, 0, hz);
  final game = run.game;
  expect(game.role, role);
  final guards = [...game.enemies];
  final power = game.world.children.whereType<HeartDance>().single.power;
  await run.steerUntil(
    input: () {
      if (power.stage == LoveStage.airborne ||
          power.stage == LoveStage.landing) {
        return (0, false);
      }
      return (sprint ? 60 : 16, false);
    },
    done: () => power.stage == LoveStage.longing,
    limit: 9,
  );
  expect(power.stage, LoveStage.longing);
  final bird = game.enemies.singleWhere((e) => !guards.contains(e));
  expect(bird.kind, EnemyKind.swooper);
  await run.coast(1.25);
  expect(
    game.camera.visibleWorldRect.contains(bird.toAbsoluteRect().center),
    isTrue,
  );
  expect(game.kills, 0);
  expect(bird.dead, isFalse);
  await run.coast(.15);
  expect(bird.dead, isTrue);
  expect(game.kills, 1);
  expect(game.enemies, guards);
  expect(
    game.world.children.whereType<EnemyDeathVisual>().single.blossom,
    isTrue,
  );
  await run.coast(1.5);
  expect(game.lives, 3);
  expect(game.kills, 1);
  expect(game.enemies, guards);
  expect(save.walletCoins, 17);
  expect(save.unlockedGlobalIndex, 0);
  await run.release();
}
