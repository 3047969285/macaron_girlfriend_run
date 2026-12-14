import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/quiet_whisper.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_whisper_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, int left, int width) async {
  await run.advance(left - .44);
  await run.advance(left + .33, jump: true);
  await run.advance(left + width + 1.4, settle: .5);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 277,
      'unlocked_level': 41,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(40, 3);
  });

  test('两只铃同一桥，远端不能隔空触发，原台和地面路线不联动', () {
    final stage = LevelCatalog.load(3, 8);
    expect(LyricWorld.chapterFor(3, 8).name, '温柔相拥');
    final g = stage.height - 3;
    expect(stage.tileAt(5, g), 'U');
    expect(stage.tileAt(335, g), 'F');
    expect(stage.tileAt(11, g - 1), 'U');
    expect(stage.tileAt(QuietWhisper.sender, g - 4), QuietWhisper.bellMarker);
    expect(stage.tileAt(QuietWhisper.receiver, g - 4), QuietWhisper.bellMarker);
    expect(stage.tileAt(QuietWhisper.sentry, g - 4), 'E');
    final bells = QuietWhisperBells(600);
    Rect shot(double x, double y) =>
        Rect.fromCenter(center: Offset(x, y), width: 12, height: 12);
    final near = shot(bells.x, bells.y - 29);
    expect(bells.strike(shot(bells.x, bells.y + 64)), isFalse);
    expect(
      bells.strike(shot((QuietWhisper.receiver + .5) * _tile, bells.y - 29)),
      isFalse,
    );
    expect(bells.strike(near), isTrue);
    expect(bells.received, isFalse);
    bells.update(QuietWhisperBells.transit - .03);
    expect(bells.diversionX, isNull);
    expect(bells.strike(near), isFalse);
    bells.update(.04);
    expect(
      bells.diversionX,
      closeTo((QuietWhisper.receiver + .5) * _tile + 16, .01),
    );
    bells.reset();
    expect(bells.diversionX, isNull);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [false, true]) {
        testWidgets('耳语之桥 ${upper ? "花弹传声取心" : "低桥原样跑跳"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            8,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final bells = game.world.children
              .whereType<QuietWhisperBells>()
              .single;
          final guard = game.enemies.singleWhere(
            (e) =>
                (e.y - bells.y).abs() < 1 &&
                (e.x / _tile - QuietWhisper.sentry).abs() < 1,
          );
          final floor = (game.level.height - 2) * _tile;
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 17, 2);
          await run.advance(22.85);
          await run.advance(30.85, jump: true, settle: .39);
          await _hop(run, 49, 1);
          await run.advance(79.4, settle: .35);
          if (upper) {
            await run.advance(86.9, jump: true, settle: .42);
            expect(game.player.y, closeTo(floor - 3 * _tile, 6));
            await run.advance(88.85);
            await run.advance(96.5, jump: true, settle: .41);
            expect(game.player.y, closeTo(floor - 4 * _tile, 6));
            expect(game.routeCue, '向铃发射，等怪物转身');
            expect(guard.x, lessThan((QuietWhisper.sentry + 1) * _tile));
            await run.advance(97.0);

            await run.cast();
            await run.coast(1.30);
            expect(bells.received, isTrue);
            expect(guard.distractionX, isNotNull);
            expect(guard.dead, isFalse);
            await run.advance(100.25);
            await run.advance(109.45, jump: true, settle: .53);
            expect(game.player.y, closeTo(floor - 4 * _tile, 6));
            expect(guard.x, greaterThan((QuietWhisper.sentry + 4) * _tile));
            await run.advance(119.5, settle: .20);
            expect(game.hearts.single.collected, isTrue);
            await run.advance(124.2);
            await run.advance(134.2, jump: true, settle: .60);
            await run.advance(139.15, settle: .5);
          } else {
            await run.advance(137.9, settle: .41);
            expect(game.player.y, closeTo(floor, 6));
            expect(bells.ringing, isFalse);
            expect(guard.x, lessThan((QuietWhisper.sentry + 1) * _tile));
            expect(game.hearts.single.collected, isFalse);
          }
          await _hop(run, 141, 1);
          await run.advance(150.65, settle: .28);
          await run.advance(162.2, jump: true, settle: .38);
          await _hop(run, 177, 2);
          await _hop(run, 208, 1);
          await run.advance(226.45);
          await run.advance(236.1, jump: true, settle: .36);
          await _hop(run, 238, 2);
          await _hop(run, 260, 1);
          await _hop(run, 281, 2);
          await run.advance(293.45, settle: .17);
          await run.advance(303.85, jump: true, settle: .40);
          await _hop(run, 307, 1);
          await _hop(run, 321, 2);
          await run.advance(334.90, settle: .36);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(
            game.bonusPickups.every((pickup) => !pickup.collected),
            isTrue,
          );
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(40), 3);
          expect(save.starsOf(41), game.starRating());
          expect(save.unlockedGlobalIndex, 42);
          expect(save.walletCoins, 277 + game.collected);
        });
      }
    }
  }
}
