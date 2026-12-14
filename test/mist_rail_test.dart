import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/mist_rail_course.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/mist_rail_signal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

/// 在路边看完一轮。测试刻意等到最危险的亮期，并不要求玩家都这么走。
void _awaitBright(PhoneRun run, MistRailSignal lamp, {bool? low}) {
  final wantsLow = low ?? lamp.low;
  var mayStart = !lamp.bright;
  for (var frame = 0; frame < run.hz * 12; frame++) {
    run.game.update(1 / run.hz);
    if (!lamp.bright) mayStart = true;
    if (mayStart && lamp.bright && lamp.low == wantsLow) return;
  }
  fail('等不到指定方向的雾灯发亮');
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 1520,
      'unlocked_level': 24,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(22, 3);
    await SaveService.instance.setStars(23, 2);
  });

  test('迷雾滑道的双灯在实地上，没有回头渡船，也不与终点缺口重叠', () {
    final level = LevelCatalog.load(2, 2);
    final ground = level.height - 3;
    expect(level.width, 212);
    for (final (x, width, _) in MistRailCourse.signals) {
      expect(level.rows[ground + 1].substring(x, x + width), '#' * width);
      expect(level.rows[ground + 2].substring(x, x + width), '#' * width);
    }
    expect(level.tileAt(199, ground + 1), ' ');
  });

  testWidgets('亮灯碰身真实减速，同一轮不叠加或扣生命', (tester) async {
    final run = await PhoneRun.start(tester, 2, 2, 60);
    final game = run.game;
    final lamp = game.world.children.whereType<MistRailSignal>().first;
    await run.advance(12.4);
    await run.advance(20.3, duck: true);
    await run.advance(26.2, settle: .1);
    _awaitBright(run, lamp);
    await run.advance(28);
    expect(lamp.pulsesCaught, 1);
    expect(
      game.player.velocity.x,
      lessThan(GameConstants.playerRunSpeedFor(game.level.difficulty) * .85),
    );
    await run.advance(29);
    expect(lamp.pulsesCaught, 1);
    expect(game.lives, 4);
    await run.release();
  });

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    for (final shield in [false, true]) {
      testWidgets('雾轨 ${shield ? "持盾穿双灯" : "看灯蹲跳"} $viewport $hz Hz', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 2, 2, hz, viewport: viewport);
        final game = run.game;
        final lamps = game.world.children.whereType<MistRailSignal>().toList();
        expect(lamps, hasLength(3));
        final floor = (game.level.height - 2) * _tile;
        final high = lamps[0], low = lamps[1], rotating = lamps[2];
        expect(game.role, PlayerRole.lumei);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.popper,
          EnemyKind.roller,
          EnemyKind.shell,
          EnemyKind.trapper,
        ]);
        final wave = game.enemies[0],
            roller = game.enemies[1],
            shell = game.enemies[2],
            slug = game.enemies.last;
        await run.advance(12.4);
        await run.advance(20.3, duck: true);
        if (shield) {
          await run.advance(26.04, settle: .12);
          _awaitBright(run, high);
          await run.advance(26.35);
          final entryTime = game.timeLeft;
          await run.cast();
          expect(game.player.isInvincible, isTrue);
          await run.advance(35.42);
          expect(game.player.isInvincible, isTrue);
          expect(entryTime - game.timeLeft, lessThan(1.3));
        } else {
          await run.advance(26.2, settle: .12);
          _awaitBright(run, high);
          final entryTime = game.timeLeft;
          expect(game.player.isInvincible, isFalse);
          await run.advance(30.58, duck: true);
          expect(low.bright, isTrue);
          await run.advance(35.55, jump: true, settle: .18);
          expect(entryTime - game.timeLeft, greaterThan(2));
        }
        expect(high.pulsesCaught, 0);
        expect(low.pulsesCaught, 0);
        await run.advance(37.58);
        expect(game.spawnPoint.x, 37.5 * _tile);

        await run.advance(57.8);
        await run.approach(wave, 190);
        await run.advance(70.4, jump: true, settle: .40);
        await run.advance(76.9);
        await run.approach(roller, 178);
        await run.advance(89.9, jump: true, settle: .40);
        await run.advance(97);
        await run.approach(shell, 175);
        await run.advance(110.1, jump: true, settle: .45);

        await run.advance(120.55, settle: .30);
        _awaitBright(run, rotating, low: shield);
        if (shield) {
          await run.advance(127.1, jump: true, settle: .30);
        } else {
          await run.advance(126.55, duck: true);
        }
        expect(rotating.pulsesCaught, 0);
        await run.advance(130.55, settle: .32);
        expect(game.spawnPoint.x, 130.5 * _tile);
        await run.advance(138.2);
        await run.approach(slug, 183);
        await run.advance(151.5, jump: true, settle: .38);
        await run.advance(197.5);
        await run.advance(203.6, jump: true, settle: .46);
        await run.advance(208.99);

        expect(game.player.reachedGoal, isTrue);
        expect(game.player.position.y, closeTo(floor, 5));
        expect(game.lives, 4);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(22), 3);
        expect(save.starsOf(23), 2);
        expect(save.starsOf(24), game.starRating());
        expect(save.unlockedGlobalIndex, 25);
        expect(save.walletCoins, 1520 + game.collected);
      });
    }
  }
}
