import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/reflection_fountain.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 1100,
      'unlocked_level': 23,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(22, 3);
  });

  test('喷泉落在珍珠看台右边，普通地面跳不可能够到看台', () {
    final level = LevelCatalog.load(2, 1);
    final g = level.height - 3;
    expect(level.width, 194);
    expect(level.tileAt(ReflectionFountain.springColumn, g - 4), 'S');
    expect(level.tileAt(ReflectionFountain.heartColumn, g - 6), 'U');
    expect(level.tileAt(ReflectionFountain.heartColumn, g - 7), 'H');
    final speed = GameConstants.playerJumpVelocityFor(level.difficulty);
    expect(speed * speed / (2 * GameConstants.gravity), lessThan(7 * _tile));
    expect(level.rows[g + 1].substring(24, 44), '#' * 20);
  });

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    for (final portrait in [false, true]) {
      testWidgets('问号喷泉 ${portrait ? "逆跳取咖啡" : "直行等俯冲"} $viewport $hz Hz', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 2, 1, hz, viewport: viewport);
        final enemies = List.of(run.game.enemies);
        await _fountain(run, portrait);
        await _fountainExit(run, portrait, enemies[1], enemies.last);
      });
    }
  }
}

Future<void> _fountain(PhoneRun run, bool portrait) async {
  final game = run.game;
  final hz = run.hz;
  expect(game.role, PlayerRole.lumei);
  expect(game.enemies.map((e) => e.kind), [
    EnemyKind.swooper,
    EnemyKind.trapper,
    EnemyKind.bruiser,
  ]);
  final bird = game.enemies.first;
  final floor = (game.level.height - 2) * _tile;
  if (portrait) {
    await run.advance(40.3);
    await run.advance(37.5, left: true, jump: true, settle: .65);
    expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
    await run.advance(34.35, left: true, jump: true, settle: .28);
    for (var i = 0; i < hz && game.player.velocity.y >= -1090; i++) {
      game.update(1 / hz);
    }
    expect(game.player.velocity.y, lessThan(-1090));
    await run.advance(29.45, left: true, settle: .53);
    expect(game.player.position.y, closeTo(floor - 7 * _tile, 3));
    expect(
      game.player.position.y - LumeiArt.height,
      greaterThan(game.camera.visibleWorldRect.top),
    );
    expect(game.hearts.single.collected, isTrue);
    await run.advance(39, jump: true, settle: .3);
  }
  await _divingBird(run, portrait, floor, bird);
}

Future<void> _divingBird(
  PhoneRun run,
  bool portrait,
  double floor,
  SoftEnemy bird,
) async {
  final game = run.game;
  final hz = run.hz;
  final tester = run.tester;

  await run.advance(51.9);
  await run.advance(59.2, duck: true);
  expect(game.hearts.single.collected, portrait);
  expect(game.lives, portrait ? 5 : 4);
  if (portrait) {
    await run.advance(62.4);
    await run.advance(65.45, jump: true, settle: .7);
    expect(game.weaponVisible, isTrue);
    final fire = await tester.startGesture(
      tester.getCenter(find.text('快门').hitTestable()),
    );
    for (var i = 0; i < hz * 2 && !bird.dead; i++) {
      game.update(1 / hz);
    }
    await fire.up();
    expect(bird.dead, isTrue);
  } else {
    await run.advance(68.1, settle: .08);
    var dived = false;
    for (var i = 0; i < hz * 7; i++) {
      game.update(1 / hz);
      if (bird.position.y >= floor - 2) dived = true;
      if (dived && bird.position.y < floor - 70) break;
    }
    expect(dived, isTrue);
    expect(bird.position.y, lessThan(floor - 70));
    expect(bird.dead, isFalse);
    expect(game.weaponVisible, isFalse);
  }
}

Future<void> _fountainExit(
  PhoneRun run,
  bool portrait,
  SoftEnemy slug,
  SoftEnemy ram,
) async {
  final game = run.game;
  final hz = run.hz;
  final floor = (game.level.height - 2) * _tile;
  await run.advance(83.55);
  expect(game.spawnPoint.x, 83.5 * _tile);
  await run.advance(87.3);
  await run.advance(91.15, jump: true, settle: .47);
  expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
  StickyCandyPatch? trap;
  for (var i = 0; i < hz * 7 && trap == null; i++) {
    game.update(1 / hz);
    trap = game.world.children
        .whereType<StickyCandyPatch>()
        .where((patch) => patch.armed)
        .firstOrNull;
  }
  expect(trap, isNotNull, reason: '泉壶确实放了黏泥');
  await run.advance(101.4, jump: true, settle: .45);
  expect(trap!.spent, isFalse, reason: '从低檐起跳没有踩中黏泥');
  expect(slug.dead, isFalse);
  await run.advance(126.35);
  await run.advance(134.2, jump: true, settle: .36);
  await run.advance(157.3);
  await run.approach(ram, 170);
  await run.advance(174.15, jump: true, settle: .2);
  await run.advance(183, jump: true, settle: .2);
  await run.advance(190.99, settle: .2);
  expect(game.player.reachedGoal, isTrue);
  expect(game.lives, portrait ? 5 : 4);
  expect(game.bonusPickups, hasLength(3));
  expect(game.bonusPickups.every((p) => !p.collected), isTrue);
  await run.release();
  final save = SaveService.instance;
  expect(save.starsOf(22), 3);
  expect(save.starsOf(23), game.starRating());
  expect(save.unlockedGlobalIndex, 24);
  expect(save.walletCoins, 1100 + game.collected);
}
