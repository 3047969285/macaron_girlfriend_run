import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_flower_field.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_flower_field_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .33, jump: true);
  await run.advance(shore, settle: .42);
}

Future<void> _reachFork(PhoneRun run) async {
  await _hop(run, 27.55, 30.8);
  await run.advance(33.4, settle: .16);
  await run.advance(44.9, jump: true, settle: .39);
  await _hop(run, 55.53, 59.85);
  await run.advance(63.1, settle: .14);
  await run.advance(73.55, jump: true, settle: .38);
  await _hop(run, 78.55, 82.8);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 291,
      'unlocked_level': 7,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(6, 3);
  });

  test('两片花影与固定守卫均有真实空间，花架和溪岸可各自通行', () {
    final map = LevelCatalog.load(0, 7);
    final g = map.height - 3;
    expect(map.width, 266);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(263, g), 'F');
    expect(map.tileAt(SuyanFlowerField.watcher, g), 'E');
    expect(map.rows[g + 1].substring(85, 132), '#' * 47);
    for (final (a, b) in SuyanFlowerField.shadows) {
      expect(map.rows[g].substring(a, b), 'c' * (b - a));
      expect(map.tileAt(b, g), isNot('c'));
    }
  });

  test('巡花雀、花团虫和茶花猫表情有区分且像素不越框', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.roller, EnemyKind.popper]) {
      expect(SuyanFlowerFieldArt.isFieldVisitor(0, 7, kind), isTrue);
      expect(SuyanFlowerFieldArt.isFieldVisitor(0, 6, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (6.0, false),
        (6.0, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        SuyanFlowerFieldArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warn,
          sentry: kind == EnemyKind.walker,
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

  testWidgets('已有的守卫弹不会在躲进花影时消失', (tester) async {
    final run = await PhoneRun.start(tester, 0, 7, 60);
    final game = run.game;
    final watcher = game.enemies.singleWhere(
      (e) => (e.leftBound / _tile).floor() == SuyanFlowerField.watcher,
    );
    await _reachFork(run);
    await run.advance(110.92, settle: .03);
    EnemyCandyShot? launched;
    for (var i = 0; i < 240 && launched == null; i++) {
      game.update(1 / 60);
      for (final shot in game.world.children.whereType<EnemyCandyShot>()) {
        if (shot.position.x > 112 * _tile && !shot.spent) launched = shot;
      }
    }
    expect(launched, isNotNull);
    final projectile = launched!;
    final before = projectile.position.x;
    final duck = await tester.startGesture(
      tester.getCenter(find.text('蹲').hitTestable()),
    );
    await run.advance(111.32, settle: .11);
    expect(watcher.targetX, isNull);
    expect(projectile.spent, isFalse);
    expect(projectile.position.x, lessThan(before - 8));
    await duck.up();
    await run.release();
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [true, false]) {
        testWidgets('花影田 ${upper ? '沿花架去露台' : '蹲进花影断瞄准'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            0,
            7,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final watcher = game.enemies.singleWhere(
            (e) =>
                e.kind == EnemyKind.walker &&
                (e.leftBound / _tile).floor() == SuyanFlowerField.watcher,
          );
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (SuyanFlowerField.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.airHop);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _reachFork(run);
          if (upper) {
            await run.advance(90.1, jump: true, settle: .57);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            await run.advance(95.2);
            await run.advance(103.1, jump: true, settle: .59);
            expect(game.player.position.y, closeTo(floor - 5 * _tile, 5));
            await run.advance(108.3);
            await run.advance(114.85, jump: true, settle: .43);
            await run.advance(116.82);
            await run.advance(124.8, jump: true, settle: .55);
            expect(game.player.position.y, closeTo(floor - 6 * _tile, 5));
            await run.advance(131.5);
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(135.5, settle: .74);
          } else {
            await run.advance(91.3);
            final firstCover = await tester.startGesture(
              tester.getCenter(find.text('蹲').hitTestable()),
            );
            await run.advance(97.6);
            expect(game.routeCue, '花影里，先别起身');
            expect(watcher.targetX, isNull);
            await firstCover.up();
            await run.advance(110.92, settle: .03);
            expect(watcher.targetX, isNotNull);
            for (var i = 0; i < 4 * hz && !watcher.isTelegraphing; i++) {
              game.update(1 / hz);
            }
            expect(watcher.isTelegraphing, isTrue, reason: '原守卫真实进入瞄准');
            final secondCover = await tester.startGesture(
              tester.getCenter(find.text('蹲').hitTestable()),
            );
            await run.advance(112.3, settle: .22);
            expect(watcher.targetX, isNull);
            expect(watcher.isTelegraphing, isFalse);
            await secondCover.up();
            await run.advance(113.55);
            expect(watcher.targetX, isNotNull, reason: '离开花影重新成为目标');
            await run.advance(121.25, jump: true, settle: .42);
            await run.advance(132.8, settle: .33);
            expect(heart.collected, isFalse);
          }
          await _hop(run, 135.55, 140.3);
          await run.approach(enemies[EnemyKind.hopper]!, 176);
          await run.advance(153.95, jump: true, settle: .36);
          await run.advance(155.25);
          await run.advance(161.95, duck: true);
          await _hop(run, 163.53, 167.2);
          await run.approach(enemies[EnemyKind.bruiser]!, 175);
          await run.advance(184.4, jump: true, settle: .31);
          await _hop(run, 196.53, 200.75);
          await run.approach(enemies[EnemyKind.roller]!, 180);
          await run.advance(218.35, jump: true, settle: .31);
          await _hop(run, 226.54, 230.6);
          await run.approach(enemies[EnemyKind.popper]!, 180);
          await run.advance(244.55, jump: true, settle: .38);
          await _hop(run, 245.55, 250.25);
          await run.advance(262.92, settle: .38);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(6), 3);
          expect(save.starsOf(7), game.starRating());
          expect(save.unlockedGlobalIndex, 8);
          expect(save.walletCoins, 291 + game.collected);
        });
      }
    }
  }
}
