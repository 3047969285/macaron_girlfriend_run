import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/lost_wayfinder.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/lost_wayfinder_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, int left, int width) async {
  await run.advance(left - .44);
  await run.advance(left + .31, jump: true);
  await run.advance(left + width + 1.4, settle: .49);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 318,
      'unlocked_level': 63,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(62, 3);
  });

  test('桥台原地不动，没点灯或跳过落脚不发奖励', () {
    final stage = LevelCatalog.load(5, 8);
    final g = stage.height - 3;
    expect(LyricWorld.chapterFor(5, 8).name, '远去的灯光');
    expect(stage.tileAt(stage.width - 3, g), 'F');
    final lamp = LostWayfinderLamp(240);
    const steps = LostWayfinder.steps;
    double xOf(int i) => (steps[i].$1 + 1) * _tile;
    double yOf(int i) =>
        lamp.y + (LostWayfinder.booth.rise - steps[i].$3) * _tile;
    expect(lamp.observe(xOf(0), yOf(0), grounded: true), isFalse);
    expect(lamp.visited(0), isFalse);
    expect(lamp.observe(lamp.x, lamp.y, grounded: false), isFalse);
    expect(lamp.lit, isFalse);
    expect(lamp.observe(lamp.x, lamp.y, grounded: true), isFalse);
    expect(lamp.lit, isTrue);
    for (final i in [0, 2, 3, 4]) {
      expect(lamp.observe(xOf(i), yOf(i), grounded: true), isFalse);
    }
    expect(lamp.visited(1), isFalse);
    expect(lamp.complete, isFalse);
    expect(lamp.observe(xOf(1), yOf(1), grounded: true), isTrue);
    expect(lamp.complete, isTrue);
    expect(lamp.observe(xOf(1), yOf(1), grounded: true), isFalse);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [false, true]) {
        testWidgets('指路之桥 ${upper ? "沿光桥取心" : "沿水渠到旗"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            5,
            8,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final lamp = game.world.children
              .whereType<LostWayfinderLamp>()
              .single;
          final floor = (game.level.height - 2) * _tile;
          final seededHearts = List<LifeHeart>.of(game.hearts);
          final decks = [
            for (final (x, _, rise) in LostWayfinder.steps)
              game.stagePlatforms.singleWhere(
                (d) => d.x == x * _tile && d.y == floor - rise * _tile,
              ),
          ];
          final initialTops = decks.map((d) => d.rect).toList();
          expect(decks.every((d) => d.solid), isTrue);
          expect(game.role, PlayerRole.lumei);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 22, 2);
          await _hop(run, 57, 1);
          await _hop(run, 77, 2);
          if (upper) {
            await run.advance(82.05, jump: true, settle: .55);
            await run.coast(.44);
            expect(game.player.y, closeTo(floor - _tile, 6));
            await run.advance(86.65, jump: true, settle: .55);
            expect(game.player.y, closeTo(lamp.y, 6));
            expect(lamp.lit, isTrue);
            expect(game.hearts, seededHearts);
            await run.advance(91.45);
            await run.advance(98.1, jump: true, settle: .46);
            expect(lamp.visited(0), isTrue);
            await run.advance(99.35);
            await run.advance(104.45, jump: true, settle: .48);
            expect(lamp.visited(1), isTrue);
            await run.advance(105.35);
            await run.advance(109.55, jump: true, settle: .55);
            await run.coast(.35);
            expect(lamp.visited(2), isTrue);
            await run.advance(111.4);
            await run.advance(116.1, jump: true, settle: .49);
            expect(lamp.visited(3), isTrue);
            await run.advance(116.7);
            await run.advance(122.8, settle: .55);
            await run.coast(.46);

            expect(lamp.visited(4), isTrue);
            expect(lamp.complete, isTrue);
            await run.advance(124.7, settle: .15);
            expect(
              game.hearts
                  .singleWhere((heart) => !seededHearts.contains(heart))
                  .collected,
              isTrue,
            );
          } else {
            await run.advance(128.3, settle: .55);
            expect(game.player.y, closeTo(floor, 5));
            expect(lamp.lit, isFalse);
            expect(game.hearts, seededHearts);
          }
          expect(decks.every((d) => d.solid), isTrue);
          expect(decks.map((d) => d.rect).toList(), initialTops);
          await _hop(run, 134, 1);
          await run.advance(143.75);
          await run.advance(154.9, jump: true, settle: .42);
          await _hop(run, 170, 2);
          await _hop(run, 197, 1);
          await run.advance(209.45);
          await run.advance(219.5, jump: true, settle: .42);
          await _hop(run, 222, 2);
          await _hop(run, 259, 1);
          await _hop(run, 286, 2);

          await _hop(run, 315, 1);
          await _hop(run, 343, 2);
          await run.advance(371.05, settle: .35);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(
            game.bonusPickups.every((pickup) => !pickup.collected),
            isTrue,
          );
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(62), 3);
          expect(save.starsOf(63), game.starRating());
          expect(save.unlockedGlobalIndex, 64);
          expect(save.walletCoins, 318 + game.collected);
        });
      }
    }
  }
}
