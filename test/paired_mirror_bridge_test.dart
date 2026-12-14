import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/mirror_balance_deck.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 30,
      'wallet_coins': 61,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(29, 3);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('倒影平台 成对斜面、水岸及自选道具 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 2, 8, hz, viewport: viewport);
          final g = r.game;
          final decks = g.stagePlatforms
              .whereType<MirrorBalanceDeck>()
              .toList();
          final e = List.of(g.enemies);
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final heart = g.hearts.singleWhere((h) => (h.x / tile).floor() == 39);
          if (way == 2) {
            await r.advance(7.7);
            await r.advance(11.55, jump: true, settle: .43);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          await r.advance(16.6, settle: .32);
          if (way == 1) {
            await r.advance(20.15, jump: true, settle: .54);
            expect(g.player.y, closeTo(decks.first.topAt(g.player.x), 4));
            await r.advance(23.85, settle: .23);
            expect(g.player.y, closeTo(decks.first.topAt(g.player.x), 4));
            expect(decks.first.grade, greaterThan(.15));
            expect(decks.last.grade, closeTo(-decks.first.grade, .001));
            await r.advance(30.2, jump: true, settle: .52);
            expect(g.player.y, closeTo(decks.last.topAt(g.player.x), 4));
            await r.advance(33.75);
            await r.advance(39.45, jump: true, settle: .53);
            expect(g.player.y, closeTo(floor - 7 * tile, 4));
            expect(heart.collected, isTrue);
            await r.advance(46.55, settle: .64);
          } else {
            await r.advance(16.6, jump: true, settle: .05);
            await r.advance(22.5, settle: .32);
            await r.advance(27.65, settle: .26);
            await r.advance(27.65, jump: true, settle: .05);
            await r.advance(33.45, settle: .36);
            expect(g.player.y, closeTo(floor, 4));
            expect(decks.every((d) => d.grade.abs() < .001), isTrue);
            await r.advance(38.7, settle: .3);
            await r.advance(44.9, jump: true, settle: .45);
            await r.advance(46.55, settle: .64);
          }
          await r.approach(e[0], 188);
          await r.advance(58.95, jump: true, settle: .45);
          await r.advance(64.65, settle: .3);
          await r.advance(71.1, jump: true, settle: .45);
          await r.advance(76.65, settle: .32);
          await r.advance(83.15, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(83.6, settle: .34);
            await r.advance(86.5, jump: true, settle: .45);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.approach(e[1], 188);
          await r.advance(96.6, jump: true, settle: .43);
          await r.advance(99.65, settle: .32);
          await r.advance(105.75, jump: true, settle: .44);
          await r.advance(111.25, duck: true, settle: .34);
          await r.advance(115.65, settle: .32);
          await r.advance(121.8, jump: true, settle: .44);
          await r.approach(e[2], 190);
          await r.advance(133.95, jump: true, settle: .43);
          await r.advance(136.65, settle: .32);
          await r.advance(143.1, jump: true, settle: .45);
          await r.approach(e[3], 190);
          await r.advance(165.15, jump: true, settle: .43);
          await r.advance(168.65, settle: .31);
          await r.advance(175.15, jump: true, settle: .43);
          await r.advance(179.6, settle: .31);
          await r.advance(185.1, jump: true, settle: .45);
          await r.approach(e[4], 186);
          await r.advance(209.65, jump: true, settle: .43);
          await r.advance(212.65, settle: .31);
          await r.advance(218.8, jump: true, settle: .46);
          await r.advance(220.65, settle: .3);
          await r.advance(226.5, jump: true, settle: .43);
          await r.approach(e[5], 187);
          await r.advance(240.5, jump: true, settle: .43);
          await r.advance(248.65, settle: .32);
          await r.advance(254.85, jump: true, settle: .45);
          if (way == 4) {
            await r.advance(255.35, settle: .33);
            await r.advance(257.45, jump: true, settle: .52);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(258.6, settle: .32);
          await r.advance(264.5, jump: true, settle: .45);
          await r.approach(e[6], 195);
          await r.advance(277.6, jump: true, settle: .44);
          await r.advance(284.65, settle: .32);
          await r.advance(290.85, jump: true, settle: .44);
          await r.approach(e[7], 210);
          await r.cast();
          await r.advance(303.55, jump: true, settle: .43);
          await r.advance(309.65, settle: .31);
          await r.advance(317.0, jump: true, settle: .68);
          expect(g.player.reachedGoal, isTrue);
          expect(heart.collected, way == 1);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(g.lives, beforeLives + (way == 1 ? 1 : 0));
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 31);
          expect(SaveService.instance.walletCoins, 61 + g.collected);
          expect(SaveService.instance.starsOf(29), 3);
        });
      }
    }
  }
}
