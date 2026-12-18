import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_bay.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 458,
      'unlocked_level': 1,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
  });

  test('二段相片台之间的距离超过一次普通平地跳跃，岸边始终有保底', _checkDocks);

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    for (final sky in [false, true]) {
      testWidgets('清水湾 ${sky ? "空中二段取心" : "贴岸穿行"} $viewport $hz Hz', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 0, 1, hz, viewport: viewport);
        final game = run.game;
        final [water, boat, reed] = game.enemies;
        await _crossDocks(run, sky);
        await _passOtter(run, water, sky);
        await _finishBay(run, boat, reed, sky);
      });
    }
  }
}

void _checkDocks() {
  final level = LevelCatalog.load(0, 1);
  final g = level.height - 3;
  expect(level.width, 158);
  expect(level.tileAt(SuyanBay.jumpDock, g - 2), 'U');
  expect(level.tileAt(SuyanBay.landingDock, g - 6), 'X');
  expect(level.tileAt(SuyanBay.heartColumn, g - 7), 'H');
  final velocity = GameConstants.playerJumpVelocityFor(level.difficulty).abs();
  const gravity = GameConstants.gravity;
  const rise = 4 * _tile;
  final travelTime =
      (velocity + math.sqrt(velocity * velocity - 2 * gravity * rise)) /
      gravity;
  final range = travelTime * GameConstants.playerRunSpeedFor(level.difficulty);
  expect(
    (SuyanBay.landingDock - (SuyanBay.jumpDock + 5) - 1) * _tile,
    greaterThan(range),
  );
  expect(level.rows[g + 1].substring(23, 49), '#' * 26);
}

Future<void> _crossDocks(PhoneRun run, bool sky) async {
  final game = run.game;
  final floor = (game.level.height - 2) * _tile;
  expect(game.role, PlayerRole.lumei);
  expect(game.enemies.map((e) => e.kind), [
    EnemyKind.popper,
    EnemyKind.roller,
    EnemyKind.hopper,
  ]);
  expect(game.songTheme.signatureSkill, HeroSkill.airHop);
  final postcard = game.stagePlatforms.singleWhere(
    (p) => p.origin.x == SuyanBay.landingDock * _tile,
  );
  if (sky) {
    await run.advance(22.4);
    await run.advance(27.1, jump: true, settle: .28);
    expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
    await run.advance(28.85);
    await run.advance(33.55, jump: true);
    expect(game.player.onGround, isFalse);
    await run.cast();
    await run.advance(41.35);
    expect(postcard.crumbleRatio, greaterThan(0));
    expect(game.hearts.single.collected, isTrue);
    expect(game.player.position.y, closeTo(floor - 7 * _tile, 3));
  }
  if (!sky) {
    await run.advance(37.7);
    await run.bloom();
  }
  await run.advance(48.55, settle: .38);
  expect(game.spawnPoint.x, 48.5 * _tile);
  expect(game.hearts.single.collected, sky);
}

Future<void> _passOtter(PhoneRun run, SoftEnemy water, bool sky) async {
  final game = run.game;
  final hz = run.hz;
  await run.advance(50.2, settle: .12);
  expect(water.dead, !sky, reason: '贴岸时水獭在花开有信范围内，空中路线的水獭仍在远处');
  CandyShockwave? wave;
  for (var i = 0; i < hz * 7 && wave == null; i++) {
    game.update(1 / hz);
    wave = game.world.children
        .whereType<CandyShockwave>()
        .where((item) => item.direction < 0 && !item.spent)
        .firstOrNull;
  }
  expect(wave, sky ? isNotNull : isNull, reason: '只有仍在场的水獭能拍出左向涟漪');
  await run.advance(57.05, jump: true, settle: .28);
  await run.advance(60.5);
  expect(water.dead, isTrue);
}

Future<void> _finishBay(
  PhoneRun run,
  SoftEnemy boat,
  SoftEnemy reed,
  bool sky,
) async {
  final game = run.game;
  await run.approach(boat, 176);
  await run.advance(76.35, jump: true, settle: .38);
  await run.advance(82.2);
  await run.advance(91.2, duck: true);
  await run.advance(109.45);
  await run.advance(116.2, jump: true, settle: .39);
  await run.advance(118);
  await run.advance(124.25, jump: true, settle: .46);
  await run.advance(135);
  await run.approach(reed, 182);
  await run.advance(146.5, jump: true, settle: .31);
  await run.advance(154.99, settle: .2);

  expect(game.player.reachedGoal, isTrue);
  expect(game.lives, sky ? 4 : 3);
  expect(game.bonusPickups, hasLength(3));
  expect(game.bonusPickups.every((p) => !p.collected), isTrue);
  await run.release();
  final save = SaveService.instance;
  expect(save.starsOf(0), 3);
  expect(save.starsOf(1), game.starRating());
  expect(save.unlockedGlobalIndex, 2);
  expect(save.walletCoins, 458 + game.collected);
}
