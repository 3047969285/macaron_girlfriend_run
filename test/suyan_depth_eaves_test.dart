import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/suyan_depth_eaves.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tile = GameConstants.tileSize;
const _depth = GameConstants.depthLevelIndex;

class _Touch {
  _Touch(this.tester, this.game, this.hz, this.wheel, this.origin, this.axis);
  final WidgetTester tester;
  final MacaronGame game;
  final int hz;
  final TestGesture wheel;
  final Offset origin;
  final Offset axis;
  TestGesture? action;
  String? held;
  double? speed;

  double get column => game.player.x / _tile;
  double get row => game.player.y / _tile;
  bool on(int r) => game.player.onGround && (r - row).abs() < .073;

  Future<void> step(double move, {bool jump = false, bool duck = false}) async {
    final label = jump ? '跳' : (duck ? '蹲' : null);
    if (speed != move) {
      await wheel.moveTo(origin + axis * move);
      speed = move;
    }
    if (label != held) {
      await action?.up();
      action = label == null
          ? null
          : await tester.startGesture(
              tester.getCenter(find.text(label).hitTestable()),
            );
      held = label;
    }
    game.update(1 / hz);
    if (game.player.dead) fail('failed at $column / $row speed $move');
  }

  Future<void> airHop() async {
    expect(game.leftPressed || game.rightPressed, isTrue);
    final hop = await tester.startGesture(
      tester.getCenter(
        find.text(game.songTheme.signatureSkill.shortLabel).hitTestable(),
      ),
    );
    await hop.up();
    expect(game.cooldownRatioOf(HeroSkill.airHop), greaterThan(0));
    expect(game.player.velocity.y, lessThan(-500));
  }

  Future<void> at(
    double target, {
    required bool Function() done,
    double jumpFor = 0,
    bool duck = false,
    bool walk = false,
    int seconds = 4,
    double tolerance = .40,
  }) async {
    for (var frame = 0; frame < hz * seconds; frame++) {
      final dx = target - column;
      await step(
        dx.abs() < math.min(.15, tolerance)
            ? 0
            : dx.sign * (walk || dx.abs() < 1.1 ? 16 : 60),
        jump: frame < hz * jumpFor,
        duck: duck,
      );
      if ((target - column).abs() < tolerance && done()) return;
    }
    fail('could not reach $target at $column / $row');
  }

  Future<void> release() async {
    await action?.up();
    await wheel.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }
}

Future<void> _descend(_Touch touch, int from, {double? stopAt}) async {
  final game = touch.game;
  final layers = LevelCatalog.depthLayers(0);
  final (start, length, _, direction) = layers[from];
  final row = LevelCatalog.depthFirstRow + from * LevelCatalog.depthRowGap;
  final nextRow = from == 7 ? LevelCatalog.depthHeight - 2 : row + 5;
  var target = stopAt ?? (direction > 0 ? start + length + 1.65 : start - 1.75);
  if (stopAt == null) {
    for (
      var ix = 0;
      ix < 5 && game.level.tileAt(target.floor(), nextRow) == ' ';
      ix++
    ) {
      target += direction;
    }
  }

  var jumpUntil = 0;
  var didBridgeGap = false;
  var didBonusColumn = false;
  for (var frame = 0; frame < touch.hz * 12; frame++) {
    final column = touch.column;
    final currentRow = touch.row;
    if (stopAt == null && touch.on(nextRow)) return;
    if (stopAt != null &&
        (touch.on(row) || touch.on(row - 1)) &&
        (column - target).abs() < .4) {
      return;
    }
    final distance = target - column;
    if (touch.on(row) && frame >= jumpUntil && !game.jumpHeld) {
      final avoidGum =
          from == 1 &&
          stopAt == null &&
          !didBonusColumn &&
          column > 34.1 &&
          column < 36;
      final avoidPlane =
          from == 3 &&
          stopAt == null &&
          !didBonusColumn &&
          column < 52.18 &&
          column > 50;
      final ahead = (column + direction * 1.55).floor();
      final aimGum =
          from == 1 &&
          stopAt != null &&
          !didBonusColumn &&
          column > 34.4 &&
          column < 36;
      final aimPlane =
          from == 3 &&
          stopAt != null &&
          !didBonusColumn &&
          column < 51.8 &&
          column > 50;
      if (avoidGum || avoidPlane || aimGum || aimPlane) {
        jumpUntil =
            frame +
            (touch.hz *
                    (avoidPlane
                        ? .38
                        : avoidGum
                        ? .065
                        : .13))
                .ceil();
        didBonusColumn = true;
      } else if (from == 1 &&
          stopAt == null &&
          column > 42.1 &&
          !didBridgeGap) {
        jumpUntil = frame + (touch.hz * .35).ceil();
        didBridgeGap = true;
      } else if (game.level.tileAt(ahead, row - 1) == '#' ||
          ahead >= start &&
              ahead < start + length &&
              game.level.tileAt(ahead, row) != '=') {
        jumpUntil = frame + (touch.hz * .36).ceil();
      }
    }
    await touch.step(
      distance.abs() < .14
          ? 0
          : distance.sign * (distance.abs() < .6 ? 16 : 60),
      jump: frame < jumpUntil,
    );
    if (currentRow > nextRow + .9) {
      fail(
        'missed row $nextRow approaching $target from $row, actual $column / $currentRow',
      );
    }
  }
  fail(
    'did not descend from $row to $nextRow at ${touch.column} / ${touch.row}, aim $target',
  );
}

Future<void> _finish(_Touch touch) async {
  for (var i = 0; i < touch.hz * 20 && !touch.game.player.reachedGoal; i++) {
    await touch.step(60, duck: true);
  }
  expect(touch.game.player.reachedGoal, isTrue);
}

void main() {
  testWidgets('the depth tile requires the existing W0 Boss unlock', (
    tester,
  ) async {
    final save = SaveService.instance;
    SharedPreferences.setMockInitialValues({'unlocked_level': 10});
    await save.init();
    await tester.pumpWidget(const MaterialApp(home: WorldMapPage()));
    final depth = find.ancestor(
      of: find.text('歌曲深处'),
      matching: find.byType(LevelTileFeedback),
    );
    expect(tester.widget<LevelTileFeedback>(depth).onTap, isNull);
    expect(find.byType(PlayPage), findsNothing);
    await save.unlockThrough(11);
    await tester.pumpWidget(
      const MaterialApp(home: WorldMapPage(key: ValueKey('boss-out'))),
    );
    expect(tester.widget<LevelTileFeedback>(depth).onTap, isNotNull);
    await tester.ensureVisible(depth);
    await tester.tap(depth);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<PlayPage>(find.byType(PlayPage)).levelIndex, _depth);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (hz, view) in [
    (30, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(667, 320)),
  ]) {
    for (final (detour, chosenBonus) in [
      (false, null),
      (true, null),
      if (hz == 60) ...BonusKind.values.map((kind) => (false, kind)),
    ]) {
      testWidgets('Suyan depth $hz $view eaves=$detour bonus=$chosenBonus', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          'unlocked_level': 11,
          'wallet_coins': 79,
          'sound_on': false,
          'music_on': false,
          'haptic_on': false,
        });
        final save = SaveService.instance;
        await save.init();
        await save.setStars(10, 3);
        await save.setBestScore(10, 9999);
        tester.view.physicalSize = view;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: _depth)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final game = tester
            .widget<GameWidget<MacaronGame>>(
              find.byType(GameWidget<MacaronGame>),
            )
            .game!;
        game.pauseEngine();
        final wheel = find.byKey(moveWheelKey);
        final origin = tester.getCenter(wheel);
        final box = tester.renderObject<RenderBox>(wheel);
        final axis =
            box.localToGlobal(const Offset(1, 0)) -
            box.localToGlobal(Offset.zero);
        final touch = _Touch(
          tester,
          game,
          hz,
          await tester.startGesture(origin),
          origin,
          axis,
        );
        final heart = game.hearts.singleWhere(
          (heart) =>
              heart.x ~/ _tile == SuyanDepthEaves.heart &&
              heart.y ~/ _tile == SuyanDepthEaves.heartRow,
        );
        expect(game.bonusPickups.length, 3);
        final bonus = chosenBonus == null
            ? null
            : game.bonusPickups.singleWhere((p) => p.kind == chosenBonus);
        if (detour) {
          await _descend(touch, 0, stopAt: 28.2);
          while (touch.column < 33.25) {
            await touch.step(60);
          }
          expect(game.player.onGround, isFalse);
          expect(game.player.coyoteTimer, lessThanOrEqualTo(0));
          expect(touch.row, greaterThan(6));
          await touch.airHop();
          await touch.at(
            39.2,
            jumpFor: .19,
            done: () => touch.on(SuyanDepthEaves.row),
          );
          expect(heart.collected, isFalse);
          await touch.at(39.2, jumpFor: .12, done: () => heart.collected);
          await touch.at(39.2, done: () => touch.on(SuyanDepthEaves.row));
          await touch.at(42.4, done: () => touch.on(11));
        } else {
          await _descend(touch, 0);
          expect(heart.collected, isFalse);
        }

        for (var from = 1; from < 8; from++) {
          if (bonus != null && bonus.y ~/ _tile + 2 == 6 + 5 * from) {
            await _descend(touch, from, stopAt: bonus.x / _tile);
            if (!bonus.collected) {
              await touch.at(
                bonus.x / _tile,
                jumpFor: .14,
                done: () => bonus.collected,
              );
            }
            expect(bonus.collected, isTrue);
            if (bonus.kind == BonusKind.plane) {
              // 与真实玩法一致：按住蹲钮降下，余下的飞行时间耗尽后再沿原层走。
              final row = 6 + 5 * from;
              await touch.at(
                bonus.x / _tile,
                duck: true,
                seconds: 16,
                done: () =>
                    game.planeTimer <= 0 &&
                    (touch.on(row) || touch.on(row - 1)),
              );
            } else if (bonus.kind != BonusKind.gum) {
              await touch.at(
                bonus.x / _tile,
                done: () => touch.on(6 + 5 * from) || touch.on(5 + 5 * from),
              );
            }
          }
          if (from == 3 && chosenBonus != BonusKind.plane) {
            // The old prop hangs above a stone post. Approach about two tiles
            // away and clear its entire width at the top of an original jump.
            await _descend(touch, from, stopAt: 52.26);
            await touch.at(52.18, tolerance: .12, done: () => touch.on(21));
            for (
              var frame = 0;
              frame < hz * 2 && touch.column > 48.7;
              frame++
            ) {
              await touch.step(-60, jump: frame < hz * .40);
            }
          }
          await _descend(touch, from);
        }
        await _finish(touch);
        await tester.pump();

        expect(heart.collected, detour);
        expect(
          game.bonusPickups
              .where((p) => p.collected)
              .map((p) => p.kind)
              .toSet(),
          chosenBonus == null ? isEmpty : contains(chosenBonus),
        );
        expect(save.unlockedGlobalIndex, 11);
        expect(save.starsOf(10), 3);
        expect(save.bestScoreOf(10), 9999);
        expect(save.starsOf(11), 0);
        expect(save.clearCount, 0);
        expect(save.bossClears, 0);
        expect(save.walletCoins, 79 + game.collected);
        await touch.release();
      });
    }
  }
}
