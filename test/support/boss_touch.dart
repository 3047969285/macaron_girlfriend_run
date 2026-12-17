import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'memory_run.dart';

/// 用真实触控挑战首领。剧情会释放旧触点，回信读完才校验奖励。
abstract class BossTouch {
  BossTouch(this.tester, this.hz);
  final WidgetTester tester;
  final int hz;
  late final MacaronGame game;
  late final Offset origin, axis;
  late TestGesture wheel;
  TestGesture? action;
  String? held;
  double? speed;

  Future<void> open(Size size, int world) async {
    SharedPreferences.setMockInitialValues({
      'haptic_on': false,
      'wallet_coins': 79,
    });
    final save = SaveService.instance;
    await save.init();
    await save.setStars(1, 3);
    expect(save.walletCoins, 79);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: PlayPage(worldIndex: world, levelIndex: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    game = tester
        .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
        .game!;
    expect(game.levelReady, isTrue);
    game.pauseEngine();
    final wheelFinder = find.byKey(moveWheelKey);
    origin = tester.getCenter(wheelFinder);
    final box = tester.renderObject<RenderBox>(wheelFinder);
    axis =
        box.localToGlobal(const Offset(1, 0)) - box.localToGlobal(Offset.zero);

    wheel = await tester.startGesture(origin);
  }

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
  }

  Future<void> readAtLanding() async {
    await tester.pump();
    if (!game.userPaused) return;
    await action?.up();
    await wheel.up();
    action = null;
    held = null;
    speed = null;
    await readMemories(tester);
    game.pauseEngine();
    wheel = await tester.startGesture(origin);
  }

  Future<void> verifyReward(bool bypass, int bonus) async {
    final save = SaveService.instance;
    await tester.pump();
    if (!bypass) await readMemories(tester);
    expect(save.starsOf(1), 3);
    expect(save.bossClears, bypass ? 0 : 1);
    expect(save.walletCoins, bypass ? 79 : 79 + bonus + game.collected);
    await action?.up();
    await wheel.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }
}
