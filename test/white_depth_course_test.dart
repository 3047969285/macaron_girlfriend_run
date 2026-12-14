import 'dart:ui' show Size;

import 'package:flutter/material.dart' show MaterialApp, Semantics, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_depth_course.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  const world = WhiteDepthCourse.world;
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

  test('雪后厩原第4层边缘与第6层下方呈真实错台', () {
    final map = LevelCatalog.load(world, depth);
    expect((map.width, map.height), (72, 48));
    const bend = WhiteDepthCourse.returnPath;
    expect(map.tileAt(48, 20), 'K');
    expect(map.tileAt(31, 30), 'K');
    expect(map.tileAt(bend.entryRight, bend.entryRow), '=');
    expect(map.tileAt(bend.entryRight + 1, bend.entryRow), ' ');
    expect(map.tileAt(bend.candyColumn, 26), ' ');
    expect(map.tileAt(bend.candyColumn, bend.catchRow), '=');
    expect(map.tileAt(bend.candyColumn, bend.catchRow - 1), 'C');
    expect(map.tileAt(69, 45), 'F');
    expect(GameConstants.totalLevels, 99);
  });

  testWidgets('原白马 Boss 胜利后才启用深处入口', (tester) async {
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
    (BonusKind.gum, 1, 47.5),
    (BonusKind.plane, 3, 60.5),
    (BonusKind.superman, 5, 57.5),
  ]) {
    testWidgets('雪后厩 $kind 可主动取且落回原地面', (tester) async {
      final run = await PhoneRun.start(tester, world, depth, 60);
      final game = run.game;
      final hero = game.player;
      final oldLives = game.lives;
      final item = game.bonusPickups.singleWhere((p) => p.kind == kind);
      await _descend(run, stopAtLayer: tier);
      final shelfY =
          (LevelCatalog.depthFirstRow + tier * LevelCatalog.depthRowGap) * tile;
      expect(hero.y, closeTo(shelfY, 4));
      expect(item.collected, isFalse);
      if (kind == BonusKind.gum && hero.x < 38 * tile) {
        await run.advance(41.2, jump: true, settle: .39, tolerance: .8);
        expect(hero.y, closeTo(shelfY, 4));
      }
      await run.advance(column, walk: true, settle: .16, tolerance: .78);
      if (!item.collected) {
        await run.coast(.34, jump: true);
      }
      expect(
        item.collected,
        isTrue,
        reason: '英雄 ${hero.position}, 道具 ${item.position}',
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
      testWidgets('雪后厩 ${alternate ? '半空回拨' : '逐层走'} $hz Hz $width '
          '${withBonus ? '开道具' : '关道具'}', (tester) async {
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
        expect((hero.x / tile).floor(), 9);
        const bend = WhiteDepthCourse.returnPath;
        final returnCandy = game.coins.singleWhere(
          (coin) =>
              (coin.x / tile).floor() == bend.candyColumn &&
              (coin.y / tile).floor() == bend.catchRow - 1,
        );
        final travelled = <int>{0};
        if (alternate) {
          travelled.addAll(await _descend(run, stopAtLayer: 3));
          expect(hero.y, closeTo(bend.entryRow * tile, 5));
          travelled.add(3);
          await run.advance(60.8, walk: true, tolerance: .8);
          expect(hero.y, closeTo(bend.entryRow * tile, 5));
          expect(game.routeCue, '右边落下，过台底再向左');
          await run.advance(63.45, walk: true, tolerance: .79);
          await run.steerUntil(
            input: () => (0, false),
            done: () =>
                hero.y >= (bend.entryRow + 1) * tile + hero.hitHeight + 3,
            limit: 1.2,
          );
          expect(hero.x / tile, greaterThan(63));
          expect(hero.y / tile, greaterThan(23));
          await run.steerUntil(
            input: () => (hero.x > 60.3 * tile ? -60 : 0, false),
            done: () => hero.onGround && hero.y >= (bend.catchRow - .2) * tile,
            limit: 2.5,
          );
          expect(hero.y, closeTo(bend.catchRow * tile, 5));
          expect(hero.x / tile, lessThan(62.9));
          await run.advance(58.8, left: true, walk: true, tolerance: .9);
          expect(returnCandy.collected, isTrue);
          travelled.add(5);
          travelled.addAll(await _descend(run, startLayer: 5));
        } else {
          travelled.addAll(await _descend(run));
        }
        expect(
          hero.reachedGoal,
          isTrue,
          reason: '落脚 x/y ${hero.position}, 经过 ${travelled.join(',')}',
        );
        expect(game.lives, greaterThanOrEqualTo(lives));
        expect(travelled, containsAll([0, 1, 2, 3, 5, 6, 7]));
        expect(travelled.contains(4), !alternate);
        expect(
          game.bonusPickups.where((p) => p.collected).map((p) => p.kind),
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
      });
    }
  }
}

Future<Set<int>> _descend(
  PhoneRun run, {
  int startLayer = 0,
  int? stopAtLayer,
}) async {
  const tile = GameConstants.tileSize;
  final game = run.game;
  final hero = game.player;
  final hz = run.hz;
  final layers = LevelCatalog.depthLayers(WhiteDepthCourse.world);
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
