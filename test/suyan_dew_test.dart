import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_dew.dart';
import 'package:macaron_girlfriend_run/game/entities/dew_membrane.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_dew_art.dart';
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
      'unlocked_level': 4,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(3, 3);
  });

  test('露珠干边可蹲，入口只接确实在膜上的蹲键', () {
    final map = LevelCatalog.load(0, 4);
    final g = map.height - 3;
    expect(map.width, 212);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(209, g), 'F');
    expect(map.rows[g - 6].substring(93, 105), SuyanDew.marker * 12);
    expect(map.rows[g + 1].substring(70, 125), '#' * 55);
    final membrane = DewMembrane(position: Vector2(100, 200), tiles: 12);
    expect(membrane.letsThrough(200, 250, false), isFalse);
    expect(membrane.letsThrough(188, 250, true), isFalse);
    expect(membrane.letsThrough(200, 125, true), isFalse);
    expect(membrane.letsThrough(200, 250, true), isTrue);
    expect(membrane.letsThrough(204, 250, false), isTrue);
    expect(membrane.solid, isTrue, reason: '正常站脚的膜既不永久掉落也不变成机关');
  });

  test('胭脂瓢虫、糖珠团、露水蛾表情有区分且像素不越框', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.roller, EnemyKind.popper]) {
      expect(SuyanDewArt.isDewVisitor(0, 4, kind), isTrue);
      expect(SuyanDewArt.isDewVisitor(0, 3, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (6.0, false),
        (6.0, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        SuyanDewArt.drawVisitor(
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
      for (final chamber in [true, false]) {
        testWidgets('露珠高台 ${chamber ? '蹲入露珠' : '池岸跑跳'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            4,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final membrane = game.stagePlatforms.whereType<DewMembrane>().single;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (SuyanDew.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 26.55, 30.5);
          await run.advance(32.8, settle: .25);
          await run.advance(41.5, jump: true, settle: .27);
          await _hop(run, 51.48, 55.1);
          await run.advance(56.95, settle: .14);
          await run.advance(63.25, jump: true, settle: .32);
          await _hop(run, 67.53, 70.5);

          if (chamber) {
            await run.advance(76.4, jump: true, settle: .44);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            await run.advance(79.45);
            await run.advance(85.7, jump: true, settle: .48);
            expect(game.player.position.y, closeTo(floor - 5 * _tile, 5));
            await run.advance(88.45);
            await run.advance(97.4, jump: true, settle: .49);
            expect(game.player.position.y, closeTo(membrane.rect.top, 5));
            expect(game.routeCue, '蹲一下，落进露珠');
            expect(heart.collected, isFalse);
            await run.advance(97.80, duck: true);
            await run.advance(98.06, settle: .64);
            expect(game.player.position.y, closeTo(floor - 3 * _tile, 5));
            await run.advance(97.2, left: true, settle: .12);
            expect(heart.collected, isTrue);
            await run.advance(103.25, settle: .15);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(101.45, left: true, jump: true, settle: .65);
            expect(game.player.position.y, closeTo(membrane.rect.top, 5));
            await run.advance(104.35);
            await run.advance(114.65, jump: true, settle: .48);
            await run.advance(123.7, settle: .46);
          } else {
            await run.advance(97.5, settle: .36);
            expect(game.player.position.y, closeTo(floor, 5));
            await run.advance(110.3, duck: true, settle: .20);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 124.53, 129.7);
          await run.advance(131.8);
          await run.advance(139.3, duck: true);
          await run.advance(140.65, settle: .13);
          await run.advance(150.5, jump: true, settle: .20);
          await _hop(run, 151.55, 154.8);
          await run.approach(enemies[EnemyKind.roller]!, 181);
          await run.advance(165.7, jump: true, settle: .31);
          await _hop(run, 176.5, 181.5);
          await run.approach(enemies[EnemyKind.popper]!, 175);
          await run.advance(196.55, jump: true, settle: .25);
          await _hop(run, 197.58, 200.7);
          await run.advance(208.91, settle: .35);

          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(3), 3);
          expect(save.starsOf(4), game.starRating());
          expect(save.unlockedGlobalIndex, 5);
          expect(save.walletCoins, 291 + game.collected);
        });
      }
    }
  }
}
