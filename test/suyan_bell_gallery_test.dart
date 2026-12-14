import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/suyan_window_bell.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

/// 从实际当前钟弧找一个完整可走窗口。只等待真实时钟，不写玩家或机关状态。
Future<void> waitForOpenArc(
  PhoneRun run,
  SuyanWindowBell bell,
  double goalColumn, {
  required bool jump,
}) async {
  final g = run.game;
  final tile = GameConstants.tileSize;
  final speed = GameConstants.playerRunSpeedFor(g.level.difficulty);
  final vy = jump ? GameConstants.playerJumpVelocityFor(g.level.difficulty) : 0;
  final duration = (goalColumn * tile - g.player.x) / speed;
  for (var retry = 0; retry < (bell.period / .045).ceil() + 2; retry++) {
    var clear = true;
    for (var dt = 0.0; dt <= duration + .02; dt += .023) {
      final bx = g.player.x + speed * dt;
      final feet =
          g.player.y +
          math.min(0, vy * dt + .5 * GameConstants.gravity * dt * dt);
      final hit = Rect.fromCenter(
        center: Offset(bx, feet - g.player.hitHeight * .5),
        width: g.player.size.x * .65,
        height: g.player.hitHeight * .9,
      );
      final bob = bell.bobAfter(dt);
      final dx = bob.dx - bob.dx.clamp(hit.left, hit.right);
      final dy = bob.dy - bob.dy.clamp(hit.top, hit.bottom);
      if (dx * dx + dy * dy <= 26 * 26) {
        clear = false;
        break;
      }
    }
    if (clear) return;
    await run.coast(.045);
  }
  fail('正常钟摆有可读窗口：${bell.bobAfter()} / ${g.player.position}');
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 9,
      'wallet_coins': 64,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(8, 3);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('晨曦高塔 摆廊、塔基与可选拾取 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 0, 9, hz, viewport: viewport);
          final g = r.game;
          final bells = g.world.children.whereType<SuyanWindowBell>().toList();
          final e = List.of(g.enemies);
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final heart = g.hearts.singleWhere((h) => (h.x / tile).floor() == 41);
          if (way == 2) {
            await r.advance(6.4);
            await r.advance(10.5, jump: true, settle: .44);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          if (way == 1) {
            await r.advance(11.8, settle: .32);
            await r.advance(11.8, jump: true, settle: .085);
            await r.advance(12.07, settle: .65);
            expect(g.player.y, closeTo(floor - 2 * tile, 4));
            await waitForOpenArc(r, bells.first, 20.8, jump: false);
            await r.advance(20.8);
            expect(bells.first.clipped, isFalse);
            await r.advance(26.5, jump: true, settle: .47);
            expect(g.player.y, closeTo(floor - 5 * tile, 4));
            await r.advance(27.35, settle: .24);
            await waitForOpenArc(r, bells.last, 35.45, jump: true);
            await r.advance(35.45, jump: true, settle: .44);
            expect(bells.last.clipped, isFalse);
            expect(g.player.y, closeTo(floor - 5 * tile, 4));
            await r.advance(36.5);
            await r.advance(41.55, jump: true, settle: .49);
            expect(g.player.y, closeTo(floor - 8 * tile, 4));
            expect(heart.collected, isTrue);
            await r.advance(51.3, settle: .71);
          } else {
            await r.advance(20.65, settle: .31);
            await r.advance(20.65, jump: true, settle: .044);
            await r.advance(25.85, settle: .34);
            await r.advance(31.65, settle: .29);
            await r.advance(31.65, jump: true, settle: .046);
            await r.advance(37.35, settle: .34);
            await r.advance(43.65, settle: .32);
            await r.advance(49.8, jump: true, settle: .43);
            await r.advance(51.3, settle: .63);
          }
          await r.approach(e[0], 190);
          await r.advance(62.75, jump: true, settle: .43);
          await r.advance(64.65, settle: .32);
          await r.advance(70.75, jump: true, settle: .43);
          await r.advance(73.65, settle: .32);
          await r.advance(79.65, jump: true, settle: .43);
          await r.approach(e[1], 182);
          await r.advance(88.45, jump: true, settle: .44);
          await r.advance(94.65, settle: .32);
          await r.advance(101.15, jump: true, settle: .44);
          await r.advance(103.65, settle: .31);
          await r.advance(109.15, jump: true, settle: .44);
          await r.approach(e[2], 189);
          await r.advance(122.7, jump: true, settle: .43);
          await r.advance(122.9, settle: .32);
          await r.advance(129.2, jump: true, settle: .44);
          await r.advance(138.2, duck: true, settle: .33);
          if (way == 3) {
            await r.advance(138.5, settle: .35);
            await r.advance(141.55, jump: true, settle: .48);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(143.65, settle: .32);
          await r.advance(149.2, jump: true, settle: .5);
          await r.approach(e[3], 192);
          await r.advance(160.25, jump: true, settle: .42);
          await r.advance(161.65, settle: .32);
          await r.advance(168.25, jump: true, settle: .44);
          await r.advance(169.65, settle: .31);
          await r.advance(175.45, jump: true, settle: .44);
          await r.approach(e[4], 187);
          await r.advance(191.6, jump: true, settle: .43);
          await r.advance(192.65, settle: .32);
          await r.advance(199.1, jump: true, settle: .44);
          await r.approach(e[5], 188);
          await r.advance(215.25, jump: true, settle: .43);
          await r.advance(217.65, settle: .32);
          await r.advance(224.65, jump: true, settle: .44);
          await r.approach(e[6], 188);
          await r.advance(238.75, jump: true, settle: .44);
          if (way == 4) {
            await r.advance(239.1, settle: .33);
            await r.advance(242.5, jump: true, settle: .49);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(242.65, settle: .32);
          await r.advance(248.45, jump: true, settle: .43);
          await r.advance(255.65, settle: .32);
          await r.advance(262.3, jump: true, settle: .44);
          await r.approach(e[7], 183);
          await r.advance(276.6, jump: true, settle: .43);
          await r.advance(279.65, settle: .32);
          await r.advance(285.5, jump: true, settle: .43);
          await r.approach(e[8], 190);
          await r.advance(292.9, jump: true, settle: .44);
          await r.advance(293.65, settle: .32);
          await r.advance(299.1, jump: true, settle: .63);
          await r.advance(299.38, settle: .32);
          expect(g.player.reachedGoal, isTrue);
          expect(heart.collected, way == 1);
          expect(bells.every((b) => !b.clipped), isTrue);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(
            g.lives,
            (beforeLives + (way == 1 ? 1 : 0)).clamp(0, GameConstants.maxLives),
          );
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 10);
          expect(SaveService.instance.walletCoins, 64 + g.collected);
          expect(SaveService.instance.starsOf(8), 3);
        });
      }
    }
  }
}
