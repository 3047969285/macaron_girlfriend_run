import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_roof_return.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, int left, int width) async {
  await run.advance(left - .46);
  await run.advance(left + .29, jump: true);
  await run.advance(left + width + 1.45, settle: .49);
}

Future<void> _climb(PhoneRun run, double floor) async {
  final game = run.game;
  final roof = LostRoofReturn.roof;
  await run.advance(78.7, jump: true, settle: .62);
  expect(game.player.y, closeTo(floor - 2 * _tile, 6));
  await run.advance(80.05);
  await run.advance(83.95, jump: true, settle: .55);
  await run.advance(85.2);
  await run.advance(91.2, jump: true, settle: .60);
  expect(game.player.y, closeTo(floor - 5 * _tile, 6));
  await run.advance(92.35);
  await run.advance(99.25, jump: true, settle: .56);
  expect(game.player.y, closeTo(floor - 6 * _tile, 6));
  await run.advance(103.65);
  await run.advance(112.15, jump: true, settle: .58);
  expect(game.player.y, closeTo(floor - roof.rise * _tile, 6));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 344,
      'unlocked_level': 64,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(63, 3);
  });

  test('屋脊、矮背廊和左墙是真砖，右边有一处真实开口', () {
    final map = LevelCatalog.load(5, 9);
    final g = map.height - 3;
    final roof = LostRoofReturn.roof;
    final room = LostRoofReturn.gallery;
    expect(LyricWorld.chapterFor(5, 9).name, '远去的灯光');
    expect(map.tileAt(map.width - 3, g), 'F');
    expect(map.tileAt(roof.right - 1, g + 1 - roof.rise), '=');
    expect(map.tileAt(roof.right, g + 1 - roof.rise), ' ');
    expect(map.tileAt(room.left - 1, g + 1 - room.rise - 1), '=');
    expect(map.tileAt(room.right - 1, g + 1 - room.rise), '=');
    expect(map.tileAt(LostRoofReturn.secret.col, g - room.rise), 'H');
    expect(map.tileAt(LostRoofReturn.secret.col, g + 1), '#');
  });

  for (final hz in [30, 120]) {
    testWidgets('登塔后冲过阳台，正常落回低路而不领心 $hz Hz', (tester) async {
      final run = await PhoneRun.start(
        tester,
        5,
        9,
        hz,
        viewport: const Size(390, 844),
      );
      final game = run.game;
      final floor = (game.level.height - 2) * _tile;
      final hearts = List<LifeHeart>.of(game.hearts);
      final lives = game.lives;
      await _hop(run, 21, 2);
      await _hop(run, 50, 1);
      await _hop(run, 72, 2);
      await _climb(run, floor);
      await run.advance(133.1, settle: .63);
      expect(game.player.y, closeTo(floor, 6));
      expect(game.lives, lives);
      expect(hearts.every((heart) => !heart.collected), isTrue);
      await _hop(run, 135, 2);
      expect(game.player.x / _tile, greaterThan(137));
      await run.release();
    });
  }

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final attic in [false, true]) {
        testWidgets('归途尖塔 ${attic ? "落檐后向左找背廊" : "沿街跳过水沟"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            5,
            9,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final room = LostRoofReturn.gallery;
          final heart = game.hearts.singleWhere(
            (pickup) =>
                (pickup.x / _tile - LostRoofReturn.secret.col - .5).abs() <
                    .2 &&
                pickup.y < floor - 5 * _tile,
          );
          final cameraAngle = game.camera.viewfinder.angle;
          expect(game.role, PlayerRole.lumei);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 21, 2);
          await _hop(run, 50, 1);
          await _hop(run, 72, 2);
          if (attic) {
            await _climb(run, floor);
            expect(game.routeCue, '走出右边，落向阳台');
            expect(heart.collected, isFalse);
            await run.advance(125.45, settle: .58);
            expect(game.player.y, closeTo(floor - room.rise * _tile, 6));
            expect(heart.collected, isFalse);
            expect(game.routeCue, '落稳后，蹲下向左进屋');
            await run.advance(114.55, left: true, duck: true, settle: .20);
            expect(heart.collected, isTrue);
            expect(game.camera.viewfinder.angle, cameraAngle);
            await run.advance(124.2, duck: true);
            await run.advance(133.1, settle: .56);
            expect(game.player.y, closeTo(floor, 6));
          } else {
            await run.advance(133.0, settle: .55);
            expect(game.player.y, closeTo(floor, 6));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 135, 2);
          await _hop(run, 163, 1);
          await run.advance(173.7);
          await run.advance(181.4, duck: true);
          await _hop(run, 198, 2);
          await _hop(run, 229, 1);
          await run.advance(241.35);
          await run.advance(253.0, jump: true, settle: .40);
          await _hop(run, 264, 2);
          await _hop(run, 299, 1);
          await _hop(run, 329, 2);
          await _hop(run, 360, 2);
          await run.advance(388.95, settle: .38);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(
            game.bonusPickups.every((pickup) => !pickup.collected),
            isTrue,
          );
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(63), 3);
          expect(save.starsOf(64), game.starRating());
          expect(save.unlockedGlobalIndex, 65);
          expect(save.walletCoins, 344 + game.collected);
        });
      }
    }
  }
}
