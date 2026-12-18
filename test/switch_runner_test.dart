import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/role_route.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
    });
    await SaveService.instance.init();
  });
  testWidgets('小屏可循环切换三位跑者，选角会保存', _select);
  testWidgets('设置里显示 loopy，切换后仍使用已有的角色存档', (t) async {
    await t.pumpWidget(const MaterialApp(home: SettingsPage()));
    // 网页设置还包括资源和刷新率。列表会预构建屏外选项，滚到按钮真正可点。
    await t.scrollUntilVisible(find.text('女友').hitTestable(), 200);
    await t.pumpAndSettle();
    expect(find.text('loopy').hitTestable(), findsOneWidget);
    await t.tap(find.text('女友').hitTestable());
    await t.pump();
    expect(SaveService.instance.playerRole, PlayerRole.girlfriend);
    await t.tap(find.text('loopy').hitTestable());
    await t.pump();
    await SaveService.instance.init();
    expect(SaveService.instance.playerRole, PlayerRole.lumei);
  });
  for (final role in PlayerRole.values) {
    testWidgets(
      '${role.runnerName} 从主页进入自己的路线，借力不消耗二段跳',
      (t) => _play(t, role),
    );
    testWidgets(
      '${role.runnerName} 手机摇杆起舞、触屏借力与取消',
      (t) => _play(t, role, touch: true),
    );
  }
}

Future<void> _open(WidgetTester t, Size size) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(builder: macaronAppShell, home: const HomePage()),
  );
  await t.pump(const Duration(milliseconds: 2300));
}

Future<void> _select(WidgetTester t) async {
  await _open(t, const Size(568, 260));
  const order = [
    PlayerRole.lumei,
    PlayerRole.girlfriend,
    PlayerRole.boyfriend,
    PlayerRole.lumei,
  ];
  for (final role in order) {
    expect(SaveService.instance.playerRole, role);
    if (role == PlayerRole.lumei) {
      expect(find.text('loopy · 星光三连跳'), findsOneWidget);
    }
    final button = find.textContaining(role.moveName).hitTestable();
    expect(button, findsOneWidget);
    if (role == PlayerRole.boyfriend) {
      expect(
        find.image(const AssetImage(BoyfriendArt.portrait)),
        findsOneWidget,
      );
    }
    await t.tap(button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 240));
  }
  expect(SaveService.instance.playerRole, PlayerRole.girlfriend);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<TestGesture> _moveWheel(WidgetTester t) async {
  if (find.byKey(moveWheelKey).evaluate().isEmpty) {
    await t.tapAt(const Offset(420, 180));
    await t.pump();
    await t.pump(const Duration(milliseconds: 180));
  }
  final wheel = await t.startGesture(t.getCenter(find.byKey(moveWheelKey)));
  await wheel.moveBy(const Offset(18, 0));
  return wheel;
}

Future<void> _play(
  WidgetTester t,
  PlayerRole role, {
  bool touch = false,
}) async {
  await SaveService.instance.setPlayerRole(role);
  await _open(t, touch ? const Size(844, 390) : const Size(1366, 768));
  await t.tap(find.text('经典跑酷'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 720));
  await t.pump();
  final g = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(g.player.role, role);
  expect(
    find.textContaining('loopy · '),
    role == PlayerRole.lumei ? findsOneWidget : findsNothing,
  );
  g.pauseEngine();
  for (var i = 0; i < 23; i++) {
    g.update(1 / 60);
  }
  expect(g.world.children.whereType<RoleRoute>().length, 1);
  final power = g.world.children.whereType<HeartDance>().single.power;
  await _takeOff(t, g, power, touch);
  for (var i = 0; i < 22; i++) {
    g.update(1 / 60);
  }
  final jump = touch ? await t.startGesture(t.getCenter(find.text('跳'))) : null;
  if (!touch) await t.sendKeyDownEvent(LogicalKeyboardKey.space);
  expect(power.liftHeld, isTrue);
  for (var i = 0; i < 15; i++) {
    g.update(1 / 60);
  }
  if (touch) {
    await jump!.cancel();
  } else {
    await t.sendKeyUpEvent(LogicalKeyboardKey.space);
  }
  expect(g.cooldownRatioOf(HeroSkill.airHop), 0);
  expect(g.player.dead, isFalse);
  expect(power.liftHeld, isFalse);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _takeOff(
  WidgetTester t,
  MacaronGame g,
  LovePower power,
  bool touch,
) async {
  final wheel = touch ? await _moveWheel(t) : null;
  if (!touch) await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
  for (var i = 0; i < 20; i++) {
    g.update(1 / 60);
  }
  if (touch) {
    await t.tap(find.text('跳舞').hitTestable());
  } else {
    await t.sendKeyEvent(LogicalKeyboardKey.keyH);
  }
  for (var i = 0; i < 240 && power.stage != LoveStage.airborne; i++) {
    g.update(1 / 60);
  }
  expect(power.stage, LoveStage.airborne);
  if (touch) {
    await wheel!.up();
  } else {
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
  }
}
