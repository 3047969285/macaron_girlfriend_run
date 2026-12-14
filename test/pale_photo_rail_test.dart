import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/photo_impact_pad.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 8,
      'wallet_coins': 48,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(7, 3);
  });

  test('走路不弹，下降能量变强，必须真实落在垫上，离开才可重新压簧', () {
    final pad = PhotoImpactPad(col: 20, atY: 600);
    final x = pad.x;
    expect(
      pad.press(x: x, before: 600, feet: 600, speed: 55, contact: true),
      0,
    );
    expect(
      pad.press(x: x, before: 590, feet: 596, speed: 600, contact: false),
      0,
    );
    final slow = pad.press(
      x: x,
      before: 590,
      feet: 600,
      speed: 450,
      contact: true,
    );
    expect(slow, greaterThan(1000));
    expect(
      pad.press(x: x, before: 590, feet: 600, speed: 980, contact: true),
      0,
    );
    pad.press(x: x + 50, before: 590, feet: 600, speed: 980, contact: true);
    final fast = pad.press(
      x: x,
      before: 590,
      feet: 600,
      speed: 980,
      contact: true,
    );
    expect(fast, greaterThan(slow));
    expect(pad.impacts, 2);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('浅色滑轨 两次落压回弹、低巷以及可选 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 0, 8, hz, viewport: viewport);
          final g = r.game;
          final pads = g.world.children.whereType<PhotoImpactPad>().toList();
          final e = List.of(g.enemies);
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final heart = g.hearts.singleWhere((h) => (h.x / tile).floor() == 41);
          if (way == 2) {
            await r.advance(6.05);
            await r.advance(10.55, jump: true, settle: .45);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          if (way == 1) {
            await r.advance(16.3, settle: .27);
            await r.advance(20.55, jump: true, settle: .51);
            expect(pads.first.impacts, 1);
            await r.advance(26.62, settle: .43);
            expect(g.player.y, closeTo(floor - 5 * tile, 4));
            await r.advance(28.45);
            await r.advance(32.52, jump: true, settle: .51);
            expect(pads.last.impacts, 1);
            await r.advance(38.65, settle: .44);
            expect(g.player.y, closeTo(floor - 11 * tile, 4));
            await r.advance(43.0);
            expect(heart.collected, isTrue);
            await r.advance(51.4, settle: .65);
          } else {
            await r.advance(23.65, settle: .29);
            expect(pads.first.impacts, 0, reason: '走过第一块弹垫，不该被强制弹起');
            expect(g.player.y, closeTo(floor, 4));
            await r.advance(30.3, jump: true, settle: .44);
            await r.advance(33.65, settle: .32);
            await r.advance(40.0, jump: true, settle: .44);
            await r.advance(43.65, settle: .32);
            await r.advance(50.4, jump: true, settle: .44);
            await r.advance(51.4, settle: .65);
            expect(pads.last.impacts, 0);
          }
          await r.approach(e[0], 191);
          await r.advance(63.6, jump: true, settle: .43);
          await r.advance(64.65, settle: .31);
          await r.advance(71.25, jump: true, settle: .44);
          await r.advance(77.65, settle: .31);
          await r.advance(83.25, jump: true, settle: .44);
          await r.approach(e[1], 188);
          await r.advance(93.75, jump: true, settle: .43);
          await r.advance(97.65, settle: .32);
          await r.advance(104.1, jump: true, settle: .44);
          await r.advance(106.65, settle: .31);
          await r.advance(112.6, jump: true, settle: .44);
          await r.approach(e[2], 190);
          await r.advance(127.4, jump: true, settle: .43);
          await r.advance(131.65, settle: .32);
          await r.advance(137.9, jump: true, settle: .43);
          await r.advance(146.4, duck: true, settle: .33);
          if (way == 3) {
            await r.advance(147.45, settle: .34);
            await r.advance(144.5, jump: true, settle: .46, left: true);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.approach(e[3], 188);
          await r.advance(161.6, jump: true, settle: .44);
          await r.advance(166.65, settle: .32);
          await r.advance(173.25, jump: true, settle: .44);
          await r.approach(e[4], 190);
          await r.advance(188.5, jump: true, settle: .44);
          await r.advance(192.65, settle: .32);
          await r.advance(199.4, jump: true, settle: .43);
          await r.advance(204.65, settle: .32);
          await r.advance(210.55, jump: true, settle: .43);
          await r.approach(e[5], 190);
          await r.advance(229.25, jump: true, settle: .43);
          await r.advance(230.65, settle: .31);
          await r.advance(236.8, jump: true, settle: .44);
          if (way == 4) {
            await r.advance(238.6, settle: .32);
            await r.advance(241.5, jump: true, settle: .53);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(244.65, settle: .33);
          await r.advance(250.2, jump: true, settle: .44);
          await r.approach(e[6], 190);
          await r.advance(259.5, jump: true, settle: .44);
          await r.approach(e[7], 190);
          await r.advance(274.6, jump: true, settle: .44);
          await r.advance(274.65, settle: .31);
          await r.advance(281.0, jump: true, settle: .67);
          await r.advance(281.38, settle: .38);
          expect(
            g.player.reachedGoal,
            isTrue,
            reason: "${g.player.position} / ${g.goal!.position}",
          );
          expect(heart.collected, way == 1);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(g.lives, beforeLives + (way == 1 ? 1 : 0));
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 9);
          expect(SaveService.instance.walletCoins, 48 + g.collected);
          expect(SaveService.instance.starsOf(7), 3);
        });
      }
    }
  }
}
