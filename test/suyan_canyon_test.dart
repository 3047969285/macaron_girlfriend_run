import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_canyon.dart';
import 'package:macaron_girlfriend_run/game/entities/canyon_climb.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_canyon_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .33, jump: true);
  await run.advance(shore, settle: .42);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 291,
      'unlocked_level': 5,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(4, 3);
  });

  test('只能在峡壁内侧借力，且左右方向相反', () {
    final map = LevelCatalog.load(0, 5);
    final g = map.height - 3;
    expect(map.width, 230);
    expect(map.height, 28);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(227, g), 'F');
    final floor = (map.height - 2) * _tile;
    final climb = CanyonClimb(floor);
    const half = 18.0;
    final right = SuyanCanyon.rightWall.col * _tile - half;
    final left = (SuyanCanyon.leftWall.col + 1) * _tile + half;
    expect(climb.take(.01, right, floor - 7 * _tile, half, request: false), 0);
    expect(
      climb.take(.01, right - 15, floor - 7 * _tile, half, request: true),
      0,
    );
    expect(climb.take(.01, right, floor, half, request: true), 0);
    expect(climb.take(.01, right, floor - 7 * _tile, half, request: true), -1);
    expect(climb.lateralBoost, lessThan(0));
    expect(climb.take(.03, left, floor - 9 * _tile, half, request: true), 0);
    expect(climb.take(.19, left, floor - 9 * _tile, half, request: true), 1);
    expect(climb.lateralBoost, greaterThan(0));
  });

  test('绒耳兔、青苔球、蘑菇伞表情有区分且像素不越框', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.roller, EnemyKind.popper]) {
      expect(SuyanCanyonArt.isCanyonVisitor(0, 5, kind), isTrue);
      expect(SuyanCanyonArt.isCanyonVisitor(0, 4, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (6.0, false),
        (6.0, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        SuyanCanyonArt.drawVisitor(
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

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final climb in [true, false]) {
        testWidgets('淡妆峡谷 ${climb ? '双壁反跳取心' : '走谷底'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            5,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (SuyanCanyon.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 30.53, 35.35);
          await run.advance(36.4, settle: .15);
          await run.advance(45.8, jump: true, settle: .34);
          await _hop(run, 52.48, 55.35);
          await run.advance(63.2);
          await run.advance(72.3, duck: true);
          await _hop(run, 76.53, 81.45);
          await run.approach(enemies[EnemyKind.trapper]!, 174);
          await run.advance(95.25, jump: true, settle: .45);
          await run.advance(103.45, settle: .30);
          if (climb) {
            await run.advance(104.82, jump: true, settle: .85);
            expect(game.player.position.y, closeTo(floor - 3 * _tile, 5));
            expect(game.routeCue, '贴墙再跳，左右换边');
            final half = game.player.size.x / (2 * _tile);
            final right = SuyanCanyon.rightWall.col - half - .07;
            final left = SuyanCanyon.leftWall.col + 1 + half + .07;
            await run.advance(right, jump: true);
            expect(game.player.position.y, lessThan(floor - 5 * _tile));
            // Let go of the original jump button, then tap the same control
            // while leaning into each inner rock face from the game UI.
            await run.advance(left, left: true, jump: true);
            expect(game.player.position.y, lessThan(floor - 8 * _tile));
            await run.advance(114.45, jump: true, settle: .75);
            expect(game.player.position.y, closeTo(floor - 12 * _tile, 5));
            await run.advance(121.28);
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(128.5, settle: 1.12);
          } else {
            await run.advance(123.6, settle: .26);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 128.53, 131.7);
          await run.advance(141.25, settle: .15);
          await run.advance(149.25, jump: true, settle: .31);
          await _hop(run, 150.54, 155.2);
          await run.approach(enemies[EnemyKind.bruiser]!, 180);
          await run.advance(176.3, jump: true, settle: .26);
          await _hop(run, 178.54, 182.6);
          await run.approach(enemies[EnemyKind.roller]!, 177);
          await run.advance(199.65, jump: true, settle: .34);
          await _hop(run, 201.53, 206.2);
          await run.approach(enemies[EnemyKind.popper]!, 182);
          await run.advance(216.85, jump: true, settle: .29);
          await _hop(run, 217.55, 221.5);
          await run.advance(226.91, settle: .42);

          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(4), 3);
          expect(save.starsOf(5), game.starRating());
          expect(save.unlockedGlobalIndex, 6);
          expect(save.walletCoins, 291 + game.collected);
        });
      }
    }
  }
}
