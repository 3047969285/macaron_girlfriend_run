import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'dart:ui' show Size;

import 'package:flutter/material.dart' show MaterialApp, Semantics, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_depth_course.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  const world = DawnDepthCourse.world;
  const depth = GameConstants.depthLevelIndex;
  const unlocked = (world + 1) * GameConstants.levelsPerWorld;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 124,
      'unlocked_level': unlocked,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(unlocked - 1, 2);
    await SaveService.instance.setStars(unlocked, 1);
  });

  test('报机房使用原侧台、旧弹垫和两处存档台', () {
    final level = LevelCatalog.load(world, depth);
    const side = DawnDepthCourse.side;
    expect((level.width, level.height), (72, 48));
    expect(level.tileAt(side.spring, side.row - 1), 'S');
    expect(level.tileAt(side.spring, side.upperRow - 1), 'C');
    expect(level.tileAt(41, 20), 'K');
    expect(level.tileAt(8, 30), 'K');
    expect(level.tileAt(69, 45), 'F');
    expect(LevelCatalog.scenesOf(world, depth), isEmpty);
    expect(GameConstants.totalLevels, 99);
  });

  testWidgets('打完原清晨 Boss 才能从公开选关打开歌曲深处', (tester) async {
    await SaveService.instance.unlockThrough(unlocked);
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (index, locked) in [(unlocked - 1, true), (unlocked, false)]) {
      SharedPreferences.setMockInitialValues({'unlocked_level': index});
      await SaveService.instance.init();
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(index),
          home: const WorldMapPage(initialWorld: world),
        ),
      );
      await tester.pump(const Duration(milliseconds: 180));
      final level = find.text('歌曲深处');
      await tester.ensureVisible(level);
      final tile = find
          .ancestor(of: level, matching: find.byType(Semantics))
          .first;
      expect(tester.widget<Semantics>(tile).properties.enabled, !locked);
    }
  });

  for (final (kind, tier, column) in [
    (BonusKind.gum, 2, 21.5),
    (BonusKind.plane, 3, 56.5),
    (BonusKind.superman, 5, 19.5),
  ]) {
    testWidgets('晓报机房 $kind 可主动去拿并落回原台', (tester) async {
      final run = await PhoneRun.start(tester, world, depth, 60);
      final game = run.game;
      final hero = game.player;
      final oldLives = game.lives;
      final pickup = game.bonusPickups.singleWhere((p) => p.kind == kind);
      await _reachFirstShelf(run);
      await _descend(run, stopAtLayer: tier);
      final shelfY =
          (LevelCatalog.depthFirstRow + tier * LevelCatalog.depthRowGap) * tile;
      expect(hero.y, closeTo(shelfY, 4));
      expect(pickup.collected, isFalse);
      if (kind == BonusKind.gum) {
        await run.advance(30.7, left: true, walk: true, tolerance: .7);
        await run.advance(
          column,
          left: true,
          jump: true,
          settle: .32,
          tolerance: .8,
        );
        await run.coast(.38, jump: !pickup.collected);
      } else {
        await run.advance(
          column,
          left: kind == BonusKind.superman,
          walk: true,
          settle: .13,
          tolerance: .75,
        );
        expect(pickup.collected, isFalse);
        await run.coast(.34, jump: true);
      }
      expect(
        pickup.collected,
        isTrue,
        reason: '英雄 ${hero.position}, 道具 ${pickup.position}',
      );
      await run.coast(
        kind == BonusKind.plane ? MacaronGame.planeDuration + .9 : 1,
      );
      await run.steerUntil(
        input: () => (0, false),
        done: () => hero.onGround && (hero.y - shelfY).abs() < 4,
        limit: 1.7,
      );
      expect(hero.y, closeTo(shelfY, 4));
      expect(hero.onGround, isTrue);
      expect(game.lives, greaterThanOrEqualTo(oldLives));
      expect(game.bonusPickups.where((p) => p.collected).map((p) => p.kind), [
        kind,
      ]);
      await run.release();
    });
  }

  for (final (hz, width, withBonus) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390), true),
    (60, const Size(667, 375), true),
    (60, const Size(390, 844), true),
    (120, const Size(390, 844), true),
    (30, const Size(844, 390), false),
    (60, const Size(667, 375), false),
    (120, const Size(390, 844), false),
  ]) {
    for (final alternate in [false, true]) {
      testWidgets(
        '晓报机房 ${alternate ? '找晨报糖' : '沿原路下楼'} $hz Hz $width ${withBonus ? '开道具' : '关道具'}',
        (tester) async {
          MacaronGame.spawnBonusPickups = withBonus;
          addTearDown(() => MacaronGame.spawnBonusPickups = true);
          final run = await PhoneRun.start(
            tester,
            world,
            depth,
            hz,
            viewport: width,
            expectBonus: withBonus,
          );
          final game = run.game;
          final hero = game.player;
          final lives = game.lives;
          expect(game.role, PlayerRole.lumei);
          expect(game.bonusPickups, hasLength(withBonus ? 3 : 0));
          expect((hero.x / tile).floor(), 11);
          final pressCandy = game.coins.singleWhere(
            (coin) =>
                (coin.x / tile).floor() == DawnDepthCourse.delivery.column &&
                (coin.y / tile).floor() == DawnDepthCourse.delivery.row,
          );
          final originalPad = game.springs.singleWhere(
            (pad) => (pad.x / tile).floor() == DawnDepthCourse.side.spring,
          );
          final travelled = <int>{0, 1};
          await _reachFirstShelf(run);

          if (alternate) {
            await run.advance(49.6);
            await run.advance(56.7, jump: true, settle: .32, tolerance: .8);
            expect(hero.y, closeTo(11 * tile, 5));
            expect(game.routeCue, '踩弹垫，往右拿糖');
            await run.steerUntil(
              input: () => (hero.x < 59.4 * tile ? 60 : 0, true),
              done: () => originalPad.visualHeightFactor < .92,
              limit: 2,
            );
            expect(originalPad.visualHeightFactor, lessThan(.92));
            expect(hero.velocity.y, lessThan(-650));
            expect(pressCandy.collected, isFalse);
            await run.steerUntil(
              input: () => (hero.x < 61.5 * tile ? 60 : 0, false),
              done: () => pressCandy.collected,
              limit: 1.8,
            );
            expect(pressCandy.collected, isTrue);
            expect(hero.y, lessThan(7.6 * tile));
            await run.coast(.73);
            expect(hero.y, closeTo(11 * tile, 5));
            await run.advance(55.9, walk: true, left: true, tolerance: .78);
            await run.advance(
              49.5,
              left: true,
              jump: true,
              settle: .27,
              tolerance: .8,
            );
            expect(hero.y, closeTo(11 * tile, 5));
          }

          travelled.addAll(await _descend(run));

          expect(
            hero.reachedGoal,
            isTrue,
            reason: '落脚 x/y ${hero.position}, 经过 ${travelled.join(',')}',
          );
          expect(game.lives, greaterThanOrEqualTo(lives));
          expect(travelled, containsAll(List<int>.generate(8, (i) => i)));
          expect(pressCandy.collected, alternate);
          expect(
            game.bonusPickups
                .where((pickup) => pickup.collected)
                .map((p) => p.kind),
            isEmpty,
          );
          await run.release();
          final save = SaveService.instance;
          expect(save.unlockedGlobalIndex, unlocked);
          expect(save.starsOf(unlocked - 1), 2);
          expect(save.starsOf(unlocked), 1);
          expect(save.clearCount, 0);
          expect(save.bossClears, 0);
          expect(save.walletCoins, 124 + game.collected);
        },
      );
    }
  }
}

Future<void> _reachFirstShelf(PhoneRun run) async {
  await run.advance(19.9);
  expect(run.game.routeCue, '跳过中间空口，再往下走');
  await run.advance(28.7, jump: true, settle: .23, tolerance: .78);
  await run.advance(40.0, settle: .28, tolerance: .78);
  expect(run.game.player.y, closeTo(11 * GameConstants.tileSize, 5));
}

Future<Set<int>> _descend(
  PhoneRun run, {
  int startLayer = 1,
  int? stopAtLayer,
}) async {
  const tile = GameConstants.tileSize;
  final game = run.game;
  final hero = game.player;
  final hz = run.hz;
  final layers = LevelCatalog.depthLayers(DawnDepthCourse.world);
  final travelled = <int>{};
  var direction = layers[startLayer].$4;
  var currentLayer = startLayer;
  var holdFrames = 0;
  var lastHeld = false;
  var priorLives = game.lives;
  var tookDamage = false;
  await run.steerUntil(
    input: () {
      tookDamage = tookDamage || game.lives < priorLives;
      priorLives = game.lives;
      final row = hero.y / tile;
      final column = hero.x / tile;
      var wantsJump = false;
      if (hero.onGround) {
        if (row >= LevelCatalog.depthHeight - 3.5) {
          direction = 1;
          wantsJump = game.enemies.any(
            (enemy) =>
                !enemy.dead &&
                enemy.x - hero.x > 25 &&
                enemy.x - hero.x < 143 &&
                (enemy.y - hero.y).abs() < 43,
          );
        } else {
          final index =
              ((row - LevelCatalog.depthFirstRow) / LevelCatalog.depthRowGap)
                  .round()
                  .clamp(0, layers.length - 1);
          travelled.add(index);
          currentLayer = index;
          final (x, length, _, goal) = layers[index];
          direction = goal;
          final ahead = (column + direction * 1.45).floor();
          final y =
              (LevelCatalog.depthFirstRow + index * LevelCatalog.depthRowGap);
          wantsJump =
              game.level.tileAt(ahead, y - 1) == '#' ||
              (ahead >= x &&
                  ahead < x + length &&
                  game.level.tileAt(ahead, y) != '=');
        }
      }
      if (!lastHeld && holdFrames == 0 && wantsJump) {
        holdFrames = (hz * .44).round();
      }
      final jumping = holdFrames > 0;
      if (jumping) holdFrames--;
      lastHeld = jumping;
      if (!hero.onGround &&
          currentLayer < layers.length - 1 &&
          row >
              LevelCatalog.depthFirstRow +
                  currentLayer * LevelCatalog.depthRowGap +
                  .2) {
        final (x, span, _, heading) = layers[currentLayer];
        final (next, width, _, _) = layers[currentLayer + 1];
        final target = (heading > 0 ? x + span + 1.45 : x - 1.45).clamp(
          next + .72,
          next + width - .72,
        );
        final error = (target - column) * tile - hero.velocity.x * .092;
        return (error.abs() < 12 ? 0 : error.sign * 17, false);
      }
      return (direction * (jumping ? 60.0 : 18.0), jumping);
    },
    done: () =>
        hero.reachedGoal ||
        tookDamage ||
        (stopAtLayer != null &&
            hero.onGround &&
            (hero.y / tile -
                        LevelCatalog.depthFirstRow -
                        stopAtLayer * LevelCatalog.depthRowGap)
                    .abs() <
                .14),
    limit: 95,
  );
  expect(tookDamage, isFalse);
  return travelled;
}
