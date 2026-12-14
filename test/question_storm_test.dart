import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/storm_question_crate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 29,
      'wallet_coins': 59,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(28, 3);
  });

  test('真踏面落下、落稳后再生效，地面波同一只箱至多伤一次', () async {
    final crate = StormQuestionCrate(col: 80, floor: 576, rise: 270);
    final ceiling = crate.tread.y;
    final body = Rect.fromLTRB(crate.x - 201, 520, crate.x - 178, 574);
    final cases = <StormCrateEvent>[];
    expect(
      crate.advance(1 / 60, body, grounded: false, flying: false),
      StormCrateEvent.none,
    );
    expect(
      crate.advance(1 / 60, body, grounded: true, flying: true),
      StormCrateEvent.none,
    );
    expect(
      crate.advance(1 / 60, body, grounded: true, flying: false),
      StormCrateEvent.warning,
    );
    for (var i = 0; i < 90; i++) {
      final event = crate.advance(
        1 / 60,
        body.shift(const Offset(78, 0)),
        grounded: true,
        flying: false,
      );
      cases.add(event);
      if (crate.tread.y > ceiling && !crate.seated) {
        expect(crate.tread.solid, isFalse);
      }
    }
    expect(cases.where((e) => e == StormCrateEvent.impact), hasLength(1));
    expect(cases.where((e) => e == StormCrateEvent.caught), hasLength(1));
    expect(crate.tread.y, greaterThan(ceiling));
    expect(crate.tread.solid, isTrue);
    crate.reset();
    expect(crate.tread.y, ceiling);
    expect(crate.armed, isFalse);
    final recorder = PictureRecorder();
    crate.render(Canvas(recorder)..translate(245, 338));
    final picture = recorder.endRecording();
    final image = await picture.toImage(301, 350);
    final pixels = await image.toByteData();
    expect(pixels!.buffer.asUint8List().any((n) => n > 0), isTrue);
    image.dispose();
    picture.dispose();
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        testWidgets('疑问风暴 沉箱、悬箱、自选拾取 $viewport $hz $way', (t) async {
          final r = await PhoneRun.start(t, 2, 7, hz, viewport: viewport);
          final g = r.game;
          final crates = g.world.children
              .whereType<StormQuestionCrate>()
              .toList();
          final e = List.of(g.enemies);
          final beforeLives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final heart = g.hearts.singleWhere((h) => (h.x / tile).floor() == 81);
          if (way == 2) {
            await r.advance(14.1);
            await r.advance(18.55, jump: true, settle: .43);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          await r.approach(e[0], 195);
          await r.advance(30.85, jump: true, settle: .43);
          await r.advance(36.7, settle: .31);
          await r.advance(43.3, jump: true, settle: .44);
          await r.advance(45.75, settle: .32);
          await r.advance(51.0, jump: true, settle: .43);
          await r.approach(e[1], 185);
          await r.advance(62.35, jump: true, settle: .43);
          await r.advance(63.7, settle: .32);
          await r.advance(70.25, jump: true, settle: .43);
          if (way == 1) {
            await r.advance(74.5, jump: true, settle: .43);
            expect(g.player.y, closeTo(floor - 3 * tile, 4));
            await r.advance(76.55);
            await r.advance(80.9, jump: true, settle: .48);
            expect(g.player.y, closeTo(crates.first.tread.y, 4));
            expect(crates.first.armed, isFalse);
            await r.advance(87.1, jump: true, settle: .42);
            expect(g.player.y, closeTo(floor - 7 * tile, 4));
            await r.advance(89.25);
            await r.advance(95.0, jump: true, settle: .48);
            expect(g.player.y, closeTo(crates.last.tread.y, 4));
            expect(crates.last.armed, isFalse);
            await r.advance(101.1, jump: true, settle: .43);
            await r.advance(109.2, settle: .66);
          } else {
            await r.advance(76.65, settle: .085);
            expect(crates.first.armed, isTrue);
            expect(crates.first.seated, isFalse);
            await r.advance(81.1, jump: true, settle: .51);
            expect(crates.first.seated, isTrue);
            expect(g.player.y, closeTo(crates.first.tread.y, 4));
            expect(heart.collected, isTrue);
            await r.advance(89.9, settle: .37);
            await r.advance(90.48, settle: .085);
            expect(crates.last.armed, isTrue);
            await r.advance(95.15, jump: true, settle: .48);
            expect(crates.last.seated, isTrue);
            expect(g.player.y, closeTo(crates.last.tread.y, 4));
            await r.advance(100.65, settle: .43);
            await r.advance(107.25, jump: true, settle: .44);
            await r.advance(109.2, settle: .5);
          }
          await r.approach(e[2], 182);
          await r.advance(120.3, jump: true, settle: .44);
          await r.advance(124.65, settle: .31);
          await r.advance(130.4, jump: true, settle: .44);
          await r.advance(139.1, duck: true, settle: .34);
          await r.approach(e[3], 189);
          await r.advance(152.35, jump: true, settle: .43);
          await r.advance(152.75, settle: .32);
          await r.advance(157.6, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(162.15, settle: .35);
            await r.advance(166.55, jump: true, settle: .47);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(169.75, settle: .3);
          await r.advance(175.4, jump: true, settle: .45);
          await r.advance(178.65, settle: .31);
          await r.advance(184.8, jump: true, settle: .44);
          await r.approach(e[4], 191);
          await r.advance(199.3, jump: true, settle: .46);
          await r.advance(219.65, settle: .33);
          await r.advance(225.55, jump: true, settle: .45);
          await r.approach(e[5], 186);
          await r.advance(241.45, jump: true, settle: .45);
          if (way == 4) {
            await r.advance(243.6, settle: .33);
            await r.advance(247.5, jump: true, settle: .47);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(250.65, settle: .32);
          await r.advance(256.65, jump: true, settle: .44);
          await r.approach(e[6], 191);
          await r.advance(276.3, jump: true, settle: .43);
          await r.advance(277.75, settle: .3);
          await r.advance(283.2, jump: true, settle: .46);
          await r.approach(e[7], 188);
          await r.advance(292.2, jump: true, settle: .42);
          await r.advance(292.65, settle: .34);
          await r.advance(299.55, jump: true, settle: .65);
          expect(g.player.reachedGoal, isTrue);
          expect(crates.any((c) => c.caughtRunner), isFalse);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(heart.collected, way != 1);
          expect(g.lives, beforeLives + (way == 1 ? 0 : 1));
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 30);
          expect(SaveService.instance.walletCoins, 59 + g.collected);
          expect(SaveService.instance.starsOf(28), 3);
        });
      }
    }
  }
}
