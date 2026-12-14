import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_light_bridge.dart';
import 'package:macaron_girlfriend_run/game/entities/bridge_grip.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_light_bridge_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .33, jump: true);
  await run.advance(shore, settle: .42);
}

Future<void> _reachFork(PhoneRun run) async {
  final trapper = run.game.enemies.firstWhere(
    (e) => e.kind == EnemyKind.trapper,
  );
  await _hop(run, 28.55, 32.8);
  await run.advance(33.85, settle: .16);
  await run.advance(44.25, jump: true, settle: .34);
  await _hop(run, 52.53, 55.95);
  await run.approach(trapper, 174);
  await run.advance(71.65, jump: true, settle: .30);
  await _hop(run, 74.55, 79.4);
}

Future<void> _reachPorch(PhoneRun run) async {
  await run.advance(82.2, jump: true, settle: .68);
  await run.advance(87.55, jump: true, settle: .68);
  expect(run.game.routeCue, '跳向灯绳，按住不松');
  await run.advance(91.27);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 291,
      'unlocked_level': 6,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(5, 3);
  });

  test('灯绳只在手可碰到的窄高处抓牢，松开或走出边界会放手', () {
    final map = LevelCatalog.load(0, 6);
    final g = map.height - 3;
    expect(map.width, 248);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(245, g), 'F');
    expect(map.rows[g - 8].substring(93, 117), '[' * 24);
    expect(map.rows[g + 1].substring(83, 129), '#' * 46);
    final grip = BridgeGrip(1248);
    expect(
      grip.follow(95 * _tile, grip.feetY + 30, held: true, eligible: true),
      isFalse,
    );
    expect(
      grip.follow(92 * _tile, grip.feetY, held: true, eligible: true),
      isFalse,
    );
    expect(
      grip.follow(95 * _tile, grip.feetY, held: true, eligible: true),
      isTrue,
    );
    expect(
      grip.follow(113 * _tile, grip.feetY, held: true, eligible: true),
      isTrue,
    );
    expect(
      grip.follow(113 * _tile, grip.feetY, held: false, eligible: true),
      isFalse,
    );
    expect(
      grip.follow(113 * _tile, grip.feetY, held: true, eligible: true),
      isTrue,
    );
    expect(
      grip.follow(117 * _tile, grip.feetY, held: true, eligible: true),
      isFalse,
    );
    expect(
      grip.follow(116 * _tile, grip.feetY, held: true, eligible: true),
      isFalse,
    );
  });

  test('桥鹊、线轴团和灯尾幼猫表情有区分且像素不越框', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.roller, EnemyKind.popper]) {
      expect(SuyanLightBridgeArt.isBridgeVisitor(0, 6, kind), isTrue);
      expect(SuyanLightBridgeArt.isBridgeVisitor(0, 5, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (6.0, false),
        (6.0, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        SuyanLightBridgeArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warn,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final colors = <int>[];
        for (var i = 0; i < 64 * 64; i++) {
          if (rgba.getUint8(i * 4 + 3) == 0) continue;
          expect(
            const ui.Rect.fromLTWH(
              11,
              14,
              42,
              36,
            ).contains(ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble())),
            isTrue,
          );
          colors.addAll([i, rgba.getUint32(i * 4)]);
        }
        expect(colors.length, greaterThan(450));
        expect(seen.add(Object.hashAll(colors)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  testWidgets('灯绳下提前松键，会真实下落回低路，不会传送到露台', (tester) async {
    final run = await PhoneRun.start(tester, 0, 6, 60);
    final game = run.game;
    await _reachFork(run);
    await _reachPorch(run);
    final grip = game.world.children.whereType<BridgeGrip>().single;
    final jump = await tester.startGesture(
      tester.getCenter(find.text('跳').hitTestable()),
    );
    await run.advance(96.95);
    expect(game.player.bridgeHanging, isTrue);
    await run.advance(103.55);
    expect(game.player.position.y, closeTo(grip.feetY, .05));
    expect(game.player.velocity.y, 0);
    await jump.up();
    await run.advance(106.82, settle: .82);
    expect(game.player.bridgeHanging, isFalse);
    expect(game.player.position.y, closeTo((game.level.height - 2) * _tile, 5));
    expect(game.hearts.single.collected, isFalse);
    await run.release();
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [true, false]) {
        testWidgets('微光桥 ${upper ? '握灯绳进露台' : '浅溪正常跑跳'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            6,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (SuyanLightBridge.heart + .5) * _tile,
          );
          final grip = game.world.children.whereType<BridgeGrip>().single;
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _reachFork(run);
          if (upper) {
            await _reachPorch(run);
            final jump = await tester.startGesture(
              tester.getCenter(find.text('跳').hitTestable()),
            );
            await run.advance(97.4);
            final start = game.player.position.x;
            expect(game.player.bridgeHanging, isTrue);
            expect(game.player.position.y, closeTo(grip.feetY, .05));
            expect(grip.position.x, closeTo(start, .05));
            expect(grip.position.y, closeTo(grip.railY, .05));
            await run.advance(109.7);
            expect(game.player.position.x, greaterThan(start + 10 * _tile));
            expect(game.player.position.y, closeTo(grip.feetY, .05));
            expect(game.player.velocity.y, 0);
            expect(game.player.onGround, isFalse);
            await run.advance(113.6);
            expect(game.routeCue, '松开跳，落到小台');
            await jump.up();
            await run.advance(116.2, settle: .52);
            expect(game.player.bridgeHanging, isFalse);
            expect(game.player.position.y, closeTo(floor - 6 * _tile, 5));
            expect(heart.collected, isTrue);
            await run.advance(124.3);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(131.1, settle: .72);
          } else {
            await run.advance(124.55, settle: .21);
            expect(game.player.bridgeHanging, isFalse);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 131.54, 135.9);
          await run.advance(137.8);
          await run.advance(145.75, duck: true);
          await _hop(run, 156.53, 159.65);
          await run.advance(160.2, settle: .16);
          await run.advance(169.75, jump: true, settle: .28);
          await run.approach(enemies[EnemyKind.bruiser]!, 176);
          await run.advance(183.5, jump: true, settle: .36);
          await _hop(run, 184.54, 188.85);
          await run.approach(enemies[EnemyKind.roller]!, 174);
          await run.advance(209.1, jump: true, settle: .30);
          await _hop(run, 215.55, 219.4);
          await run.approach(enemies[EnemyKind.popper]!, 179);
          await run.advance(232.25, jump: true, settle: .30);
          await _hop(run, 233.55, 238.6);
          await run.advance(244.92, settle: .38);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(5), 3);
          expect(save.starsOf(6), game.starRating());
          expect(save.unlockedGlobalIndex, 7);
          expect(save.walletCoins, 291 + game.collected);
        });
      }
    }
  }
}
