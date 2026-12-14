import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/quiet_star_vault.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_star_vault_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, int left, int width) async {
  await run.advance(left - .46);
  await run.advance(left + .30, jump: true);
  await run.advance(left + width + 1.5, settle: .52);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 235,
      'unlocked_level': 42,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(41, 3);
  });

  test('合心要同一次腾空的上升与下降，单独触碰或再次起跳无效', () {
    final data = LevelCatalog.load(3, 9);
    expect(LyricWorld.chapterFor(3, 9).name, '温柔相拥');
    final g = data.height - 3;
    expect(data.tileAt(88, g - 3), QuietStarVault.vaultMarker);
    expect(data.tileAt(353, g), 'F');
    final vault = QuietStarVaultChime(1200);
    Rect at(({double col, double lift}) gate) => Rect.fromCenter(
      center: Offset(gate.col * _tile, vault.y - gate.lift),
      width: 40,
      height: 56,
    );
    final a = at(QuietStarVault.first);
    final b = at(QuietStarVault.second);
    expect(vault.pass(b, verticalSpeed: 260, grounded: false), isFalse);
    expect(vault.pass(a, verticalSpeed: 250, grounded: false), isFalse);
    expect(vault.pass(a, verticalSpeed: -330, grounded: false), isFalse);
    expect(vault.firstCaught, isTrue);
    expect(vault.pass(b, verticalSpeed: 0, grounded: true), isFalse);
    expect(vault.firstCaught, isFalse);
    vault.pass(a, verticalSpeed: -330, grounded: false);
    vault.pass(a, verticalSpeed: 100, grounded: false);
    vault.pass(b, verticalSpeed: -100, grounded: false);
    expect(vault.firstCaught, isFalse);
    vault.pass(a, verticalSpeed: -330, grounded: false);
    expect(vault.pass(b, verticalSpeed: 300, grounded: false), isTrue);
    expect(vault.pass(b, verticalSpeed: 230, grounded: false), isFalse);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [false, true]) {
        testWidgets('合心星穹 ${upper ? "一跳上升下降" : "正常跑跳不合心"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            9,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final vault = game.world.children
              .whereType<QuietStarVaultChime>()
              .single;
          final floor = (game.level.height - 2) * _tile;
          final seeded = List<LifeHeart>.of(game.hearts);
          expect(game.role, PlayerRole.lumei);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 19, 2);
          await run.advance(33.2);
          await run.advance(43.6, jump: true, settle: .42);
          await _hop(run, 52, 1);
          await _hop(run, 74, 2);
          if (upper) {
            await run.advance(79.25, jump: true, settle: .72);
            await run.advance(85.65, jump: true, settle: .60);
            expect(game.player.y, closeTo(vault.y, 5));
            expect(game.routeCue, '一跳穿过两半爱心');
            await run.advance(90.18);
            await run.advance(92.12, jump: true);
            expect(vault.firstCaught, isTrue);
            await run.advance(96.45);
            expect(vault.complete, isTrue);
            await run.advance(102.7, settle: .58);
            expect(
              game.hearts
                  .singleWhere((heart) => !seeded.contains(heart))
                  .collected,
              isTrue,
            );
          } else {
            await run.advance(113.4, settle: .5);
            expect(game.player.y, closeTo(floor, 6));
            expect(vault.firstCaught, isFalse);
            expect(vault.complete, isFalse);
            expect(game.hearts, seeded);
          }
          await _hop(run, 124, 2);
          await run.advance(136.45);
          await run.advance(147.05, jump: true, settle: .4);
          await _hop(run, 159, 1);
          await _hop(run, 192, 2);
          await _hop(run, 220, 1);
          await _hop(run, 255, 2);
          await _hop(run, 282, 1);
          await _hop(run, 309, 2);
          await _hop(run, 333, 2);
          await run.advance(352.95, settle: .38);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(
            game.bonusPickups.every((pickup) => !pickup.collected),
            isTrue,
          );
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(41), 3);
          expect(save.starsOf(42), game.starRating());
          expect(save.unlockedGlobalIndex, 43);
          expect(save.walletCoins, 235 + game.collected);
        });
      }
    }
  }
}
