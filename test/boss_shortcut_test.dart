import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });
  for (var world = 0; world < GameConstants.worldCount; world++) {
    testWidgets('第 ${world + 1} 世界首领巡逻有地面，两个回程落点安全且不能重复触发', (t) async {
      final game = await _open(t, world);
      final boss = game.boss!;
      const tile = GameConstants.tileSize;
      for (var x = boss.leftBound; x <= boss.rightBound; x += tile) {
        final y = game.level.height - 2;
        expect(game.level.tileAt((x / tile).floor(), y), '#');
      }
      expect(game.bossShortcut, isNull);
      game.player.position.setFrom(game.goal!.position);
      game.update(1 / 60);
      expect(game.player.reachedGoal, isFalse);
      expect(game.takeBossShortcut(BossShortcut.flag), isFalse);
      game.setPaused(true);
      expect(game.takeBossShortcut(BossShortcut.arena), isFalse);
      game.setPaused(false);
      game.pauseEngine();
      _land(game, BossShortcut.arena);
      expect(game.player.x, lessThan(boss.leftBound - tile));
      expect(game.player.facingRight, isTrue);
      expect(boss.hp, boss.maxHp);
      while (!boss.dead) {
        boss.stompHit();
      }
      _land(game, BossShortcut.flag);
      expect(game.player.x, lessThan(game.goal!.x - tile));
      expect(game.player.reachedGoal, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
  for (final high in [false, true]) {
    testWidgets('下砸首领在同一层才结算最后一击，隔层 $high', (t) => _pound(t, high));
  }
  testWidgets('恋语花散只清除当前镜头内的敌人，保护四边外、已死和暂停时的目标', _mixed);
  testWidgets('恋语花散清掉露出一角的狂暴首领，保留掉落和终点判定', _rushingBoss);
}

Future<MacaronGame> _open(WidgetTester tester, int world) async {
  final game = MacaronGame(
    worldIndex: world,
    levelIndex: GameConstants.levelsPerWorld - 1,
    role: PlayerRole.values[world % PlayerRole.values.length],
  );
  await tester.pumpWidget(GameWidget(game: game));
  await tester.pump(const Duration(milliseconds: 100));
  game.pauseEngine();
  return game;
}

void _land(MacaronGame game, BossShortcut target) {
  expect(game.takeBossShortcut(target), isTrue);
  expect(game.takeBossShortcut(target), isFalse);
  final hero = game.player;
  const tile = GameConstants.tileSize;
  final foot = (hero.y / tile).round();
  final col = (hero.x / tile).floor();
  expect(game.level.tileAt(col, foot), '#');
  expect(game.level.tileAt(col, foot - 1), isNot('#'));
  final landing = hero.position.clone();
  for (var i = 0; i < 20; i++) {
    game.update(1 / 60);
  }
  expect(hero.dead, isFalse);
  expect(hero.position.x, landing.x);
  expect(hero.position.y, closeTo(landing.y, 4));
}

Future<void> _pound(WidgetTester tester, bool high) async {
  final game = await _open(tester, 4);
  final boss = game.boss!;
  final hero = game.player;
  while (boss.hp > 1) {
    boss.stompHit();
  }
  final coins = game.totalCoins;
  hero.position.setValues(boss.x + 65, boss.y - (high ? 190 : 0));
  hero.onGround = true;
  game.activateSkill(HeroSkill.pound);
  expect(boss.hp, high ? 1 : 0);
  expect(game.kills, high ? 0 : 1);
  expect(game.totalCoins, coins + (high ? 0 : 6));
  expect(game.player.reachedGoal, isFalse);
  await tester.pumpWidget(const SizedBox.shrink());
}

SoftEnemy _spawn(
  MacaronGame game,
  Offset feet, [
  EnemyKind kind = EnemyKind.walker,
]) {
  final enemy = SoftEnemy(
    position: Vector2(feet.dx, feet.dy),
    leftBound: feet.dx - 160,
    rightBound: feet.dx + 160,
    difficulty: 3,
    kind: kind,
  );
  game.enemies.add(enemy);
  game.world.add(enemy);
  return enemy;
}

List<SoftEnemy> _wave(MacaronGame game, Rect view) {
  final wave = [
    for (final kind in EnemyKind.values) _spawn(game, view.center, kind),
  ];
  for (final foe in wave) {
    if (foe.kind == EnemyKind.swooper) foe.update(1 / 60);
    if (foe.kind == EnemyKind.shell || foe.kind == EnemyKind.bruiser) {
      foe
        ..targetX = foe.x + 110
        ..targetY = foe.y
        ..update(6)
        ..update(1)
        ..update(1 / 60);
    }
  }
  expect(wave[EnemyKind.shell.index].isGuarding, isTrue);
  expect(wave[EnemyKind.bruiser.index].x, greaterThan(view.center.dx));
  expect(wave[EnemyKind.swooper.index].y, lessThan(view.center.dy));
  return [
    ...wave,
    _spawn(game, view.centerLeft.translate(-20, 0)),
    _spawn(game, view.centerRight.translate(20, 0)),
    _spawn(game, view.topCenter.translate(0, 1)),
    _spawn(game, view.bottomCenter.translate(0, 35)),
  ];
}

Future<void> _mixed(WidgetTester tester) async {
  final game = await _open(tester, 0);
  game.camera.viewfinder
    ..zoom = .74
    ..position = Vector2(2000, -650);
  final view = game.camera.visibleWorldRect;
  final targets = _wave(game, view);
  final dead = _spawn(game, view.center)..takeStomp();
  final outside = [
    _spawn(game, view.centerLeft.translate(-100, 0)),
    _spawn(game, view.centerRight.translate(100, 0)),
    _spawn(game, view.topCenter.translate(0, -5)),
    _spawn(game, view.bottomCenter.translate(0, 110)),
  ];
  game.setPaused(true);
  expect(game.clearVisibleEnemiesForLove(), 0);
  game.setPaused(false);
  game.pauseEngine();
  game.player.dead = true;
  expect(game.clearVisibleEnemiesForLove(), 0);
  game.player.dead = false;
  expect(game.clearVisibleEnemiesForLove(), targets.length);
  expect(game.clearVisibleEnemiesForLove(), 0);
  expect(game.kills, targets.length);
  expect(game.comboCount, GameConstants.maxEnemyCombo);
  // 红胖的基础分是双份，连击保留封顶计分。
  final bonus = List.generate(
    targets.length,
    (i) => GameConstants.enemyComboBonusFor(i + 1),
  );
  expect(
    game.score,
    (targets.length + 1) * GameConstants.enemyScore +
        bonus.reduce((a, b) => a + b),
  );
  expect(game.boss!.hp, 3);
  expect(targets.every((e) => e.dead && !game.enemies.contains(e)), isTrue);
  expect(game.enemies, contains(dead));
  expect(outside.every((e) => !e.dead && game.enemies.contains(e)), isTrue);
  game.update(1 / 60);
  final fades = game.world.children.whereType<EnemyDeathVisual>();
  expect(fades.where((v) => v.blossom), hasLength(targets.length));
  await tester.pumpWidget(const SizedBox.shrink());
}

Future<void> _rushingBoss(WidgetTester tester) async {
  final game = await _open(tester, 1);
  final boss = game.boss!;
  boss.stompHit();
  for (var i = 0; i < 120 && !boss.isRushing; i++) {
    boss.update(1 / 60);
  }
  expect(boss.isRushing, isTrue);
  game.camera.viewfinder.zoom = 5;
  final half = game.camera.visibleWorldRect.width / 2;
  game.camera.viewfinder.position = Vector2(
    boss.x + half + boss.width / 2 - 1,
    boss.y - 20,
  );
  final coins = game.totalCoins;
  final powers = game.powers.length;
  final remaining = boss.hp;
  expect(game.clearVisibleEnemiesForLove(), 1);
  expect(game.clearVisibleEnemiesForLove(), 0);
  expect(boss.hp, 0);
  expect(game.score, remaining * GameConstants.enemyScore + 1200);
  expect(game.kills, 1);
  expect(game.totalCoins, coins + 6);
  expect(game.powers, hasLength(powers + 1));
  expect(game.player.reachedGoal, isFalse);
  game.player.position.setFrom(game.goal!.position);
  game.update(1 / 60);
  expect(game.player.reachedGoal, isTrue);
  expect(game.clearVisibleEnemiesForLove(), 0);
  await tester.pumpWidget(const SizedBox.shrink());
}
