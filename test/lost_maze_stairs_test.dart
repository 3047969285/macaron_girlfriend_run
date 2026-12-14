import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/lost_maze_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 62,
      'wallet_coins': 89,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(61, 3);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('迷宫高台 折梯、双门下廊、自选拾取 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 5, 7, hz, viewport: viewport);
          final g = r.game;
          final maze = g.world.children.whereType<LostMazeGate>().single;
          final e = g.enemies
              .where((enemy) => !identical(enemy, maze.guard))
              .toList();
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final heart = g.hearts.singleWhere(
            (h) => (h.x / tile).floor() == 103,
          );
          expect(maze.steps.every((s) => !s.solid), isTrue);
          if (way == 2) {
            await r.advance(10.2);
            await r.advance(14.55, jump: true, settle: .43);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          await r.approach(e[0], 197);
          await r.advance(29.0, jump: true, settle: .45);
          await r.advance(34.6, settle: .32);
          await r.advance(41.65, jump: true, settle: .44);
          await r.advance(46.65, settle: .32);
          await r.advance(53.3, jump: true, settle: .45);
          await r.approach(e[1], 185);
          await r.advance(65.2, jump: true, settle: .44);
          await r.advance(67.65, settle: .33);
          await r.advance(73.1, jump: true, settle: .44);
          if (way == 1) {
            await r.advance(75.45, jump: true, settle: .67);
            expect(g.player.y, closeTo(floor - 2 * tile, 4));
            await r.advance(79.49, jump: true, settle: .95);
            expect(maze.guard.dead, isTrue);
            expect(maze.unfolded, isTrue);
            expect(maze.steps.every((s) => s.solid), isTrue);
            await r.advance(82.1);
            for (final (start, end, rise) in [
              (84.45, 86.3, 4),
              (90.6, 92.35, 6),
              (96.55, 98.3, 8),
              (103.55, 105.25, 10),
            ]) {
              await r.advance(start, jump: true, settle: .66);
              expect(g.player.y, closeTo(floor - rise * tile, 4));
              await r.advance(end);
            }
            expect(heart.collected, isTrue);
            await r.advance(111.85, settle: .72);
            await r.advance(119.45, settle: .64);
          } else {
            await r.advance(89.65, settle: .32);
            await r.advance(95.85, jump: true, settle: .43);
            await r.advance(104.65, settle: .33);
            await r.advance(111.25, jump: true, settle: .43);
            expect(maze.guard.dead, isFalse);
            expect(maze.unfolded, isFalse);
            expect(maze.steps.every((s) => !s.solid), isTrue);
            await r.advance(119.45, settle: .64);
          }
          await r.approach(e[2], 184);
          await r.advance(129.6, jump: true, settle: .43);
          await r.advance(131.65, settle: .3);
          await r.advance(138.25, jump: true, settle: .45);
          await r.advance(147.25, duck: true, settle: .32);
          await r.advance(152.7, settle: .32);
          await r.advance(158.2, jump: true, settle: .43);
          await r.approach(e[3], 185);
          await r.advance(169.45, jump: true, settle: .46);
          if (way == 3) {
            await r.advance(170.1, settle: .34);
            await r.advance(173.5, jump: true, settle: .47);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(176.65, settle: .32);
          await r.advance(182.4, jump: true, settle: .44);
          await r.approach(e[4], 185);
          await r.advance(200.5, jump: true, settle: .42);
          await r.advance(200.66, settle: .31);
          await r.advance(207.95, jump: true, settle: .43);
          await r.advance(219.65, settle: .32);
          await r.advance(225.1, jump: true, settle: .44);
          await r.approach(e[5], 183);
          await r.advance(238.0, jump: true, settle: .43);
          await r.advance(239.65, settle: .31);
          await r.advance(246.3, jump: true, settle: .43);
          if (way == 4) {
            await r.advance(246.6, settle: .34);
            await r.advance(248.5, jump: true, settle: .47);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(266.7, settle: .33);
          await r.advance(273.55, jump: true, settle: .44);
          await r.approach(e[6], 187);
          await r.advance(287.65, jump: true, settle: .43);
          await r.advance(289.65, settle: .32);
          await r.advance(296.6, jump: true, settle: .45);
          await r.advance(297.65, settle: .32);
          await r.advance(303.2, jump: true, settle: .44);
          await r.approach(e[7], 188);
          await r.advance(323.65, jump: true, settle: .43);
          await r.advance(325.65, settle: .32);
          await r.advance(332.4, jump: true, settle: .43);
          await r.approach(e[8], 193);
          await r.advance(341.6, jump: true, settle: .43);
          await r.advance(349.65, settle: .32);
          await r.advance(353.5, jump: true, settle: .67);
          expect(g.player.reachedGoal, isTrue);
          expect(heart.collected, way == 1);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(g.lives, beforeLives + (way == 1 ? 1 : 0));
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 63);
          expect(SaveService.instance.walletCoins, 89 + g.collected);
          expect(SaveService.instance.starsOf(61), 3);
        });
      }
    }
  }
}
