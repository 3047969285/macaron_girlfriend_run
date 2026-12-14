import 'dart:ui' as ui;

import 'package:flame/components.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_nap.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_nap_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .34, jump: true);
  await run.advance(shore, settle: .44);
}

Future<void> _reachFork(PhoneRun run) async {
  final trapper = run.game.enemies.firstWhere(
    (e) => e.kind == EnemyKind.trapper,
  );
  await _hop(run, 26.54, 30.45);
  await run.advance(31.6, settle: .16);
  await run.advance(41.8, jump: true, settle: .31);
  await _hop(run, 54.53, 59.45);
  await run.approach(trapper, 173);
  await run.cast();
  await run.advance(74.8, jump: true, settle: .38);
  await _hop(run, 77.53, 81.55);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 293,
      'unlocked_level': 40,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(39, 3);
  });

  test('先遇见小云，实际等它到枕边才有一次奖励', () {
    final map = LevelCatalog.load(3, 7);
    final g = map.height - 3;
    expect(map.width, 320);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(317, g), 'F');
    expect(map.tileAt(QuietNap.den.col, g - QuietNap.den.rise), 'g');
    expect(map.tileAt(QuietNap.pillow.col, g - QuietNap.pillow.rise), QuietNap.pillowMarker);
    final bed = Vector2(100, 200);
    final pillow = Vector2(480, 156);
    final cloud = NapCloud(bed, pillow);
    expect(cloud.guide(.1, Vector2(480, 190), true, beckon: true), isFalse);
    expect(cloud.state, NapCloudState.sleeping);
    expect(cloud.guide(.1, Vector2(100, 228), true, beckon: false), isFalse);
    expect(cloud.state, NapCloudState.sleeping);
    expect(cloud.guide(.1, Vector2(100, 228), true, beckon: true), isFalse);
    expect(cloud.state, NapCloudState.following);
    expect(cloud.guide(.1, Vector2(480, 190), true, beckon: true), isFalse);
    expect(cloud.position.x, lessThan(pillow.x - 200));
    var reward = false;
    for (var i = 0; i < 20 && !reward; i++) {
      reward = cloud.guide(.1, Vector2(480, 190), true, beckon: true);
    }
    expect(reward, isTrue);
    expect(cloud.state, NapCloudState.home);
    expect(cloud.position, pillow);
    cloud.cancelEscort();
    expect(cloud.state, NapCloudState.home);
    expect(cloud.guide(.1, Vector2(480, 190), true, beckon: true), isFalse);
  });

  test('绒角团、月饼球与叶耳灵的预警剪影都在原命中框内', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.popper, EnemyKind.roller]) {
      expect(QuietNapArt.isNapVisitor(3, 7, kind), isTrue);
      expect(QuietNapArt.isNapVisitor(3, 6, kind), isFalse);
      for (final (phase, warn) in [(0.0, false), (7.0, false), (7.0, true)]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        QuietNapArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          phase,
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
        expect(colors.length, greaterThan(420));
        expect(seen.add(Object.hashAll(colors)), isTrue);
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
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [true, false]) {
        testWidgets('安眠高台 ${upper ? '带云回星枕' : '沿岸保持安静'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            7,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final cloud = game.world.children.whereType<NapCloud>().single;
          final floor = (game.level.height - 2) * _tile;
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          expect(cloud.state, NapCloudState.sleeping);
          expect(game.hearts, isEmpty);
          await _reachFork(run);
          if (upper) {
            await run.advance(88.5, jump: true, settle: .55);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            await run.advance(93.65);
            await run.advance(102.5, jump: true, settle: .53);
            expect(game.player.position.y, closeTo(floor - 4 * _tile, 5));
            await run.advance(103.7, settle: .24);
            expect(cloud.state, NapCloudState.sleeping);
            expect(game.routeCue, '蹲下，带小云同行');
            await run.advance(104.15, duck: true, settle: .18);
            expect(cloud.state, NapCloudState.following);
            expect(game.hearts, isEmpty);
            await run.advance(109.45);
            await run.advance(117.8, jump: true, settle: .42);
            expect(game.player.position.y, closeTo(floor - 5 * _tile, 5));
            expect(cloud.state, NapCloudState.following);
            expect(cloud.position.x, greaterThan(cloud.bed.x + 8 * _tile));
            expect(game.hearts, isEmpty);
            await run.advance(123.48);
            await run.advance(132.25, jump: true, settle: .45);
            expect(game.player.position.y, closeTo(floor - 6 * _tile, 5));
            expect(game.hearts, isEmpty);
            await run.advance(136.05, settle: .48);
            expect(cloud.state, NapCloudState.home);
            expect(cloud.position.x, closeTo(cloud.nest.x, .05));
            expect(game.hearts.single.collected, isTrue);
            await run.advance(140.35);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(148.2, settle: .75);
          } else {
            await run.advance(135.5, settle: .44);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(cloud.state, NapCloudState.sleeping);
            expect(game.hearts, isEmpty);
          }

          await _hop(run, 148.56, 152.9);
          await run.advance(160.85, settle: .18);
          await run.advance(171.65, jump: true, settle: .31);
          await run.advance(174.4);
          await run.advance(183.15, duck: true);
          await _hop(run, 189.54, 193.85);
          await run.approach(enemies[EnemyKind.bruiser]!, 182);
          await run.advance(204.9, jump: true, settle: .32);
          await _hop(run, 224.55, 229.8);
          await run.approach(enemies[EnemyKind.roller]!, 175);
          await run.advance(240.95, jump: true, settle: .29);
          await _hop(run, 254.55, 259.6);
          await run.approach(enemies[EnemyKind.popper]!, 172);
          await run.advance(274.8, jump: true, settle: .40);
          await _hop(run, 288.53, 293.9);
          await run.advance(316.91, settle: .36);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          expect(
            cloud.state,
            upper ? NapCloudState.home : NapCloudState.sleeping,
          );
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(39), 3);
          expect(save.starsOf(40), game.starRating());
          expect(save.unlockedGlobalIndex, 41);
          expect(save.walletCoins, 293 + game.collected);
        });
      }
    }
  }
}
