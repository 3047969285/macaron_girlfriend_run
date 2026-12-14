import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_moon_bridge.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_moon_bridge_art.dart';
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
      'wallet_coins': 238,
      'unlocked_level': 36,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(35, 3);
  });

  test('月影断桥的七块月石是实际地图标记；河岸完整到断口，两路同旗', () {
    final level = LevelCatalog.load(3, 3);
    final g = level.height - 3;
    expect(level.width, 248);
    expect(level.tileAt(2, g), 'P');
    expect(level.tileAt(245, g), 'F');
    for (final (x, w, h) in QuietMoonBridge.echoes) {
      expect(level.rows[g + 1 - h].substring(x, x + w), '*' * w);
    }
    expect(level.rows[g + 1].substring(55, 86), '#' * 31);
    expect(level.rows[g + 1].substring(86, 88), '  ');
  });

  test('蟹将和星鲤反应不同，预警、步态没有超出命中区域', () async {
    final silhouettes = <int>{};
    for (final kind in [EnemyKind.shell, EnemyKind.popper]) {
      expect(QuietMoonBridgeArt.isRiverVisitor(3, 3, kind), isTrue);
      expect(QuietMoonBridgeArt.isRiverVisitor(3, 2, kind), isFalse);
      final poses = <int>{};
      for (final (distance, warning, guarding) in const [
        (0.0, false, false),
        (5.3, false, false),
        (5.3, true, false),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 54);
        QuietMoonBridgeArt.drawRiverVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warning,
          guarding,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final pixels = <int>[];
        const bounds = ui.Rect.fromLTWH(11, 18, 42, 36);
        for (var i = 0; i < 64 * 64; i++) {
          if (data.getUint8(i * 4 + 3) == 0) continue;
          expect(
            bounds.contains(
              ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble()),
            ),
            isTrue,
          );
          pixels.addAll([i, data.getUint32(i * 4)]);
        }
        expect(pixels.length, greaterThan(320));
        final identity = Object.hashAll(pixels);
        expect(poses.add(identity), isTrue);
        if (distance == 0) expect(silhouettes.add(identity), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (final upper in [true, false]) {
        testWidgets('月影断桥 ${upper ? '落脚逐块点亮' : '沿岸无误触'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            3,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final bridge = [
            for (final (x, _, _) in QuietMoonBridge.echoes)
              game.stagePlatforms.singleWhere((p) => p.origin.x == x * _tile),
          ];
          final heart = game.hearts.singleWhere(
            (h) => h.position.x == (QuietMoonBridge.bridgeHeart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(game.role, PlayerRole.lumei);
          expect(bridge.map((p) => p.solid), [
            for (var i = 0; i < bridge.length; i++) i == 0,
          ]);
          expect(bridge.where((p) => p.paintSurface != null), hasLength(7));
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
          await _shortHop(run, 29.50, 34.75);
          await run.advance(45.1, duck: true);
          final trapper = enemies[EnemyKind.trapper]!;
          await run.approach(trapper, 170);
          await run.cast();
          // 等实际花弹飞完，不让不同刷新步长改变“已经击中”的断言时刻。
          await run.advance(52.65, settle: .30);
          expect(trapper.dead, isTrue);
          if (upper) {
            await run.advance(57.6, jump: true, settle: .45);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 4));
            expect(game.routeCue, '在月影上落脚，接亮下一块');
            expect(bridge.map((p) => p.solid), [
              for (var i = 0; i < bridge.length; i++) i < 2,
            ]);
            await run.advance(60.2);
            for (final (i, target, edge, settle) in const [
              (0, 64.0, 64.9, .52),
              (1, 69.7, 71.8, .48),
              (2, 76.4, 78.7, .59),
              (3, 83.6, 85.35, .51),
            ]) {
              await run.advance(target, jump: true, settle: settle);
              expect(
                game.player.position.y,
                closeTo(bridge[i + 1].rect.top, 4),
              );
              expect(bridge.map((p) => p.solid), [
                for (var p = 0; p < bridge.length; p++) p <= i + 2,
              ], reason: '实际落在第 ${i + 1} 块时，恰好接通下一块');
              await run.advance(edge);
            }
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(93.8, settle: .42);
            expect(game.player.position.y, closeTo(bridge[5].position.y, 5));
            expect(bridge.last.solid, isTrue);
          } else {
            await run.advance(76.0, settle: .25);
            expect(bridge.map((p) => p.solid), [
              for (var i = 0; i < bridge.length; i++) i == 0,
            ]);
            expect(game.player.position.y, closeTo(floor, 5));
            await _shortHop(run, 85.55, 93.3);
            await run.advance(94.65, settle: .24);
            expect(heart.collected, isFalse);
          }

          await run.advance(96.55, settle: .52);
          await run.approach(enemies[EnemyKind.shell]!, 170);
          await run.advance(104.1, jump: true, settle: .24);
          await _shortHop(run, 106.54, 112.7);
          await run.advance(117.45);
          await run.advance(123.46, duck: true);
          await _shortHop(run, 138.49, 145.2);
          await run.approach(enemies[EnemyKind.roller]!, 184);
          await run.cast();
          await run.advance(158.6, jump: true, settle: .34);
          await _shortHop(run, 163.52, 168.35);
          await run.approach(enemies[EnemyKind.bruiser]!, 183);
          await run.advance(186.1, jump: true, settle: .28);
          await _shortHop(run, 195.56, 201.05);
          await run.approach(enemies[EnemyKind.popper]!, 178);
          await run.cast();
          await run.advance(216.2);
          await _shortHop(run, 221.51, 226.2);
          await run.advance(245.1);

          expect(game.player.reachedGoal, isTrue);
          expect(heart.collected, upper);
          expect(bridge.map((p) => p.solid), [
            for (var i = 0; i < bridge.length; i++) upper || i == 0,
          ]);
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          expect(game.lives, greaterThanOrEqualTo(2));
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(35), 3);
          expect(save.unlockedGlobalIndex, 37);
          expect(save.starsOf(36), game.starRating());
          expect(save.walletCoins, 238 + game.collected);
          if (upper && viewport.width == 844 && hz == 60) {
            final replay = await PhoneRun.start(
              tester,
              3,
              3,
              hz,
              viewport: viewport,
            );
            final stones = [
              for (final (x, _, _) in QuietMoonBridge.echoes)
                replay.game.stagePlatforms.singleWhere(
                  (p) => p.origin.x == x * _tile,
                ),
            ];
            expect(stones.map((p) => p.solid), [
              for (var i = 0; i < stones.length; i++) i == 0,
            ]);
            await replay.release();
          }
        });
      }
    }
  }
}
