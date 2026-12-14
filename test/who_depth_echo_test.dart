import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/who_depth_echo.dart';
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
  final layers = LevelCatalog.depthLayers(2);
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
  var actedOnGap = false;
  for (var frame = 0; frame < touch.hz * 12; frame++) {
    final column = touch.column;
    final currentRow = touch.row;
    if (stopAt == null && (touch.on(nextRow) || touch.on(nextRow - 1))) return;
    if (stopAt != null &&
        (touch.on(row) || touch.on(row - 1)) &&
        (column - target).abs() < .4) {
      return;
    }
    final distance = target - column;
    if (from != 7 &&
        (touch.on(row) || touch.on(row - 1)) &&
        frame >= jumpUntil &&
        !game.jumpHeld) {
      final ahead = (column + direction * 1.55).floor();
      if (from == 5 &&
          stopAt == null &&
          !actedOnGap &&
          column < 39.8 &&
          column > 36.5) {
        jumpUntil = frame + (touch.hz * .25).ceil();
        actedOnGap = true;
      } else if (game.level.tileAt(ahead, row - 1) == '#' ||
          (stopAt == null || distance.abs() > 1.6) &&
              ahead >= start &&
              ahead < start + length &&
              game.level.tileAt(ahead, row) != '=') {
        final pillar = game.level.tileAt(ahead, row - 1) == '#';
        jumpUntil =
            frame +
            (touch.hz *
                    (from == 7 && touch.on(row - 1)
                        ? .05
                        : pillar
                        ? .125
                        : .28))
                .ceil();
      }
    }
    final duckPlane =
        from == 3 && stopAt == null && column < 36.8 && column > 32.9;
    await touch.step(
      distance.abs() < .14
          ? 0
          : distance.sign * (distance.abs() < .75 ? 16 : 60),
      jump: frame < jumpUntil,
      duck: duckPlane,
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
  for (var i = 0; i < touch.hz * 27 && !touch.game.player.reachedGoal; i++) {
    await touch.step(60, duck: true);
  }
  expect(
    touch.game.player.reachedGoal,
    isTrue,
    reason: 'flag at ${touch.game.goal?.x}; feet ${touch.column},${touch.row}',
  );
}

void main() {
  testWidgets('the depth tile requires the existing W2 Boss unlock', (
    tester,
  ) async {
    final save = SaveService.instance;
    SharedPreferences.setMockInitialValues({'unlocked_level': 32});
    await save.init();
    await tester.pumpWidget(
      const MaterialApp(home: WorldMapPage(initialWorld: 2)),
    );
    final depth = find.ancestor(
      of: find.text('歌曲深处'),
      matching: find.byType(LevelTileFeedback),
    );
    expect(tester.widget<LevelTileFeedback>(depth).onTap, isNull);
    expect(find.byType(PlayPage), findsNothing);
    await save.unlockThrough(33);
    await tester.pumpWidget(
      const MaterialApp(
        home: WorldMapPage(initialWorld: 2, key: ValueKey('boss-out')),
      ),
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
      testWidgets('Who depth $hz $view echo=$detour bonus=$chosenBonus', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          'unlocked_level': 33,
          'wallet_coins': 79,
          'sound_on': false,
          'music_on': false,
          'haptic_on': false,
        });
        final save = SaveService.instance;
        await save.init();
        await save.setStars(32, 3);
        await save.setBestScore(32, 9999);
        tester.view.physicalSize = view;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(home: PlayPage(worldIndex: 2, levelIndex: _depth)),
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
              heart.x ~/ _tile == WhoDepthEcho.heart &&
              heart.y ~/ _tile == WhoDepthEcho.row - 1,
        );
        expect(game.bonusPickups.length, 3);
        final bonus = chosenBonus == null
            ? null
            : game.bonusPickups.singleWhere((p) => p.kind == chosenBonus);
        await _descend(touch, 0);
        expect(heart.collected, isFalse);
        var next = 1;
        if (detour || chosenBonus == BonusKind.gum) {
          if (chosenBonus == BonusKind.gum) {
            await touch.at(43.62, done: () => touch.on(11));
            await touch.at(46.4, jumpFor: .13, done: () => bonus!.collected);
            await touch.at(45.1, done: () => touch.on(WhoDepthEcho.row));
          } else {
            // Left was the original direction; turn and walk to the old
            // four-cell hole instead, then release horizontally with no jump.
            for (var i = 0; i < hz * 3 && touch.column < 44.55; i++) {
              await touch.step(16);
            }
            expect(game.jumpHeld, isFalse);
            expect(touch.column, inInclusiveRange(44.53, 44.87));
            for (var i = 0; i < hz && !touch.on(WhoDepthEcho.row); i++) {
              await touch.step(0);
            }
            expect(touch.row, closeTo(WhoDepthEcho.row, .08));
            expect(touch.column, inInclusiveRange(44.53, 44.87));
            expect(bonus?.collected, isNot(true));
          }
          await touch.at(43.4, done: () => heart.collected);
          await touch.at(37.5, done: () => touch.on(16));
          next = 2;
        }

        for (var from = next; from < 8; from++) {
          if (chosenBonus == BonusKind.superman && from == 3) {
            final plane = game.bonusPickups.singleWhere(
              (p) => p.kind == BonusKind.plane,
            );
            await _descend(touch, from, stopAt: 36.2);
            if (!plane.collected) {
              await touch.at(
                plane.x / _tile,
                jumpFor: .14,
                done: () => plane.collected,
              );
            }
            // Use the original plane to descend outside the ledges, then come
            // back under the fifth layer to the Superman floating over a gap.
            await touch.at(44.7, done: () => game.planeTimer > 0);
            await touch.at(44.7, duck: true, done: () => touch.row > 29.28);
            await touch.at(35.5, done: () => bonus!.collected);
            await touch.at(31.15, done: () => game.planeTimer > 0);
            await touch.at(
              31.15,
              duck: true,
              seconds: 16,
              done: () => game.planeTimer <= 0 && touch.on(31),
            );
            from = 5;
          }
          if (chosenBonus == BonusKind.plane && from == 3) {
            await _descend(touch, from, stopAt: bonus!.x / _tile);
            if (!bonus.collected) {
              await touch.at(
                bonus.x / _tile,
                jumpFor: .14,
                done: () => bonus.collected,
              );
            }
            await touch.at(
              bonus.x / _tile,
              duck: true,
              seconds: 16,
              done: () => game.planeTimer <= 0 && touch.on(21),
            );
          }
          await _descend(touch, from);
        }
        await _finish(touch);
        await tester.pump();

        expect(heart.collected, detour || chosenBonus == BonusKind.gum);
        expect(
          game.bonusPickups
              .where((p) => p.collected)
              .map((p) => p.kind)
              .toSet(),
          chosenBonus == null ? isEmpty : contains(chosenBonus),
        );
        expect(save.unlockedGlobalIndex, 33);
        expect(save.starsOf(32), 3);
        expect(save.bestScoreOf(32), 9999);
        expect(save.starsOf(33), 0);
        expect(save.clearCount, 0);
        expect(save.bossClears, 0);
        expect(save.walletCoins, 79 + game.collected);
        await touch.release();
      });
    }
  }
}
