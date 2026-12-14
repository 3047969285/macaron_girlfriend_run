import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_slope.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_slope_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _shortHop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .32, jump: true);
  await run.advance(shore, settle: .34);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 287,
      'unlocked_level': 2,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(1, 3);
  });

  test('素净坡有实轨与高岭，坡下一直有路，旧技能不会被小车替换', () {
    final map = LevelCatalog.load(0, 2);
    final g = map.height - 3;
    expect(map.width, 176);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(173, g), 'F');
    expect(map.rows[g + 1 - SuyanSlope.cartRise].substring(65, 68), '>>>');
    expect(map.tileAt(73, g + 1 - SuyanSlope.cartRise), '<');
    expect(map.rows[g - 1].substring(57, 77), 'U' * 20);
    expect(map.rows[g + 1].substring(57, 88), '#' * 31);
    expect(map.rows[g + 1 - SuyanSlope.ridgeRise].substring(79, 87), 'U' * 8);
  });

  test('素净坡三种角色图案与预警各不同，画幅没有跑出敌人命中框', () async {
    final kinds = <EnemyKind>{
      EnemyKind.walker,
      EnemyKind.roller,
      EnemyKind.popper,
    };
    final shapes = <int>{};
    for (final kind in kinds) {
      expect(SuyanSlopeArt.isPeddler(0, 2, kind), isTrue);
      expect(SuyanSlopeArt.isPeddler(0, 1, kind), isFalse);
      final poseHashes = <int>{};
      for (final (distance, warn) in const [
        (0.0, false),
        (6.5, false),
        (6.5, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 54);
        SuyanSlopeArt.drawPeddler(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warn,
        );
        final pic = recorder.endRecording();
        final image = await pic.toImage(64, 64);
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final fill = <int>[];
        const bounds = ui.Rect.fromLTWH(11, 18, 42, 36);
        for (var i = 0; i < 64 * 64; i++) {
          if (rgba.getUint8(i * 4 + 3) == 0) continue;
          expect(
            bounds.contains(
              ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble()),
            ),
            isTrue,
          );
          fill.addAll([i, rgba.getUint32(i * 4)]);
        }
        expect(fill, hasLength(greaterThan(300)));
        final fingerprint = Object.hashAll(fill);
        expect(poseHashes.add(fingerprint), isTrue);
        if (distance == 0) expect(shapes.add(fingerprint), isTrue);
        image.dispose();
        pic.dispose();
      }
    }
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (final cartRoute in [true, false]) {
        testWidgets('素净坡 ${cartRoute ? '推车跳岭' : '沿街直走'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            2,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final cart = game.stagePlatforms.singleWhere(
            (p) => p.coastTravel > 0,
          );
          final heart = game.hearts.singleWhere(
            (h) => h.position.x == 82.5 * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(game.role, PlayerRole.lumei);
          expect(cart.paintSurface, isNotNull);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          for (final p in game.bonusPickups) {
            expect(
              game.level.tileAt(
                (p.position.x / _tile).floor(),
                (p.position.y / _tile).floor(),
              ),
              ' ',
            );
          }

          await _shortHop(run, 24.55, 28.65);
          await run.advance(41.65, duck: true);
          await _shortHop(run, 43.53, 48.35);
          await run.advance(55.3, jump: true, settle: .24);
          if (cartRoute) {
            await run.advance(61.3, jump: true, settle: .44);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 4));
            expect(game.routeCue, '走到车后向右推');
            await run.advance(63.6, settle: .35);
            expect(cart.position.x, cart.origin.x, reason: '未推到车，不能自走');
            await run.advance(64.45);
            expect(cart.position.x, greaterThan(cart.origin.x));
            await run.advance(68.65, jump: true, settle: .29);
            final boardedAt = game.player.position.x;
            for (
              var frame = 0;
              frame < 3 * hz &&
                  cart.position.x < cart.origin.x + cart.coastTravel;
              frame++
            ) {
              game.update(1 / hz);
            }
            expect(cart.position.x, cart.origin.x + cart.coastTravel);
            expect(
              game.player.position.x - boardedAt,
              greaterThan(2.8 * _tile),
            );
            expect(game.player.position.y, closeTo(cart.rect.top, 4));
            await run.advance(75.35);
            await run.advance(80.45, jump: true, settle: .45);
            expect(
              game.player.position.y,
              closeTo(floor - SuyanSlope.ridgeRise * _tile, 4),
            );
            await run.advance(85.42);
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(92.10, settle: .65);
          } else {
            await run.advance(65.8, settle: .35);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(cart.position.x, cart.origin.x, reason: '从车底路过不会推走上面的车');
            await run.approach(enemies[EnemyKind.shell]!, 175);
            await run.advance(91.3, jump: true, settle: .18);
            expect(heart.collected, isFalse);
          }

          await _shortHop(run, 92.55, 97.35);
          await run.advance(102.65);
          await run.advance(108.55, duck: true);
          await _shortHop(run, 118.53, 121.6);
          await run.approach(enemies[EnemyKind.bruiser]!, 170);
          await run.advance(131.35, jump: true, settle: .30);
          await _shortHop(run, 132.54, 138.8);
          await run.approach(enemies[EnemyKind.popper]!, 171);
          await run.advance(149.4, jump: true, settle: .29);
          await run.approach(enemies[EnemyKind.roller]!, 165);
          await run.advance(158.8, jump: true, settle: .40);
          await _shortHop(run, 160.54, 165.25);
          await run.advance(173.1);

          expect(game.player.reachedGoal, isTrue);
          expect(heart.collected, cartRoute);
          expect(cart.position.x == cart.origin.x, !cartRoute);
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          expect(game.lives, greaterThanOrEqualTo(2));
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(1), 3);
          expect(save.starsOf(2), game.starRating());
          expect(save.unlockedGlobalIndex, 3);
          expect(save.walletCoins, 287 + game.collected);
          if (cartRoute && hz == 60 && viewport.width == 844) {
            final replay = await PhoneRun.start(tester, 0, 2, hz);
            final parked = replay.game.stagePlatforms.singleWhere(
              (p) => p.coastTravel > 0,
            );
            expect(parked.position.x, parked.origin.x);
            await replay.release();
          }
        });
      }
    }
  }
}
