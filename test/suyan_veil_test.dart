import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_veil.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_veil_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .32, jump: true);
  await run.advance(shore, settle: .36);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 371,
      'unlocked_level': 3,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(2, 3);
  });

  test('白纱风区在河滩上空，曲序和终点不变', () {
    final map = LevelCatalog.load(0, 3);
    final g = map.height - 3;
    expect(map.width, 194);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(191, g), 'F');
    expect(map.tileAt(SuyanVeil.windStart, g - 5), '%');
    expect(map.rows[g + 1].substring(51, 98), '#' * 47);
    expect(map.rows[g - 4].substring(80, 92), 'U' * 12);
  });

  test('三种河岸怪有不同轮廓、行走表情和预警，像素保持在命中框内', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.hopper, EnemyKind.roller]) {
      expect(SuyanVeilArt.isBankVisitor(0, 3, kind), isTrue);
      expect(SuyanVeilArt.isBankVisitor(0, 2, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (11.5, false),
        (11.5, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        SuyanVeilArt.drawVisitor(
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
        expect(colors.length, greaterThan(500));
        expect(seen.add(Object.hashAll(colors)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  testWidgets('白纱中松跳立刻下落，不需新增按键或道具', (tester) async {
    final run = await PhoneRun.start(tester, 0, 3, 60);
    final game = run.game;
    final floor = (game.level.height - 2) * _tile;
    await _hop(run, 26.55, 30.6);
    await run.approach(
      game.enemies.firstWhere((e) => e.kind == EnemyKind.walker),
      175,
    );
    await run.advance(42.7, jump: true, settle: .24);
    await _hop(run, 44.45, 48.75);
    await run.advance(53.5, jump: true, settle: .45);
    await run.advance(60.4, jump: true, settle: .30);
    await run.advance(63.1);
    await run.advance(72.4, jump: true);
    expect(game.player.velocity.y, closeTo(46, .01));
    expect(game.player.position.y, lessThan(floor - 5 * _tile));
    await run.advance(78.5);
    expect(game.player.position.y, greaterThan(floor - 3 * _tile));
    await run.advance(91.3, settle: .34);
    expect(game.player.position.y, closeTo(floor, 5));
    expect(game.hearts.single.collected, isFalse);
    await run.release();
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [false, true]) {
        testWidgets('白纱河堤 ${upper ? '借风登堤' : '河滩跑跳'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            3,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == 85.5 * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 26.55, 30.6);
          await run.approach(enemies[EnemyKind.walker]!, 175);
          await run.advance(42.7, jump: true, settle: .24);
          await _hop(run, 44.45, 48.75);
          if (upper) {
            await run.advance(53.5, jump: true, settle: .45);
            await run.advance(60.4, jump: true, settle: .30);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            expect(game.routeCue, '跑向白纱，按住跳');
            await run.advance(63.1);
            await run.advance(81.8, jump: true, settle: .40);
            expect(game.player.position.y, closeTo(floor - 5 * _tile, 5));
            await run.advance(90.4);
            expect(heart.collected, isTrue);
            await run.advance(96.9, settle: .5);
          } else {
            await run.advance(91.3, settle: .34);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 97.5, 102.25);
          await run.advance(105.35, settle: .18);
          await run.advance(114.15, jump: true, settle: .30);
          await run.advance(121.2);
          await run.advance(139.75);
          await _hop(run, 140.55, 144.3);
          await run.approach(enemies[EnemyKind.bruiser]!, 173);
          await run.advance(154.6, jump: true, settle: .30);
          await run.approach(enemies[EnemyKind.roller]!, 178);
          await run.advance(169.75, jump: true, settle: .30);
          await _hop(run, 171.55, 176.35);
          await run.approach(enemies[EnemyKind.popper]!, 170);
          await run.advance(187.35, jump: true, settle: .30);
          await run.advance(190.92, settle: .35);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(2), 3);
          expect(save.starsOf(3), game.starRating());
          expect(save.unlockedGlobalIndex, 4);
          expect(save.walletCoins, 371 + game.collected);
        });
      }
    }
  }
}
