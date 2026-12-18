import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/letter_motion.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/dance_button.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/level_postcard.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
      'synced_lyrics_16519941': '[00:00.00]风沙三关',
    });
    await SaveService.instance.init();
  });
  _photoTests();
  for (final level in [0, 1]) {
    testWidgets(
      '电脑大窗口第${level + 1}关地面贴底，切回手机后镜头仍跟随',
      (t) => _framing(t, level),
    );
  }
  for (final role in PlayerRole.values) {
    testWidgets('${role.name} 跟随亮心完成三拍，舞步和伴飞不改变实际跳跃', (t) => _dance(t, role));
  }
  testWidgets('手机二段跳越过触发点，落地后才开启回忆', _clearJump);
  testWidgets('雨停后跑动中听两人说话，字幕随之切换，照常起跳', _rainTalk);
  testWidgets('起舞中暂停、重按、移动和超时', _interruptDance);
  testWidgets('手机点花开有信和键盘 K 共用冷却，暂停冻结，连按只结算一次', _manualBloom);
  testWidgets('双蝶伴飞从第三拍开始计时，实际跑过三颗糖开花，超时可重新起舞', _flowerChase);
  testWidgets('小屏、副键、底栏和刘海不挤占触控范围', _buttonSizes);
  testWidgets('长跳期间第二根手指抬起或取消不会提前结束跳跃', _hold);
  testWidgets('转屏保留同一局，旧触点释放不影响新触点', _rotate);
  testWidgets('按住跳暂停后，继续的第一次按下仍能起跳', _resume);
  testWidgets('其他歌曲空中再按跳不会自动触发闪冲', _otherSkill);
  for (final keyboard in [false, true]) {
    for (final role in PlayerRole.values) {
      testWidgets(
        '首关${keyboard ? "键盘" : "触屏"}二段跳时${role.name}显出双翼，落地收起',
        (t) => _jumpWings(t, keyboard, role),
      );
    }
    testWidgets(
      '清水湾${keyboard ? "键盘" : "触屏"}在最高点再按跳可到达爱心平台',
      (tester) => _crossBay(tester, keyboard),
    );
  }
  testWidgets('竖屏、短横屏及放大字体下可查看成绩并直接点下一关', _postcard);
}

void _screen(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetPadding);
}

Future<MacaronGame> _play(
  WidgetTester t, {
  int world = 0,
  int level = 0,
  Size size = const Size(844, 390),
}) async {
  _screen(t, size);
  await t.pumpWidget(
    MaterialApp(
      builder: macaronAppShell,
      home: PlayPage(worldIndex: world, levelIndex: level),
    ),
  );
  await t.pump(const Duration(milliseconds: 100));
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(game.levelReady, isTrue);
  if (find.text('跳').hitTestable().evaluate().isEmpty) {
    await t.tapAt(const Offset(420, 180));
    await t.pump();
    await t.pump(const Duration(milliseconds: 180));
  }
  game.pauseEngine();
  game.update(1 / 60);
  return game;
}

void _ticks(MacaronGame game, int frames, {int hz = 60}) {
  for (var i = 0; i < frames; i++) {
    game.update(1 / hz);
  }
}

Future<void> _rainTalk(WidgetTester t) async {
  await SaveService.instance.setPlayerRole(PlayerRole.girlfriend);
  final game = await _play(t, level: 5);
  final width = game.level.width * GameConstants.tileSize;
  game.player.x = width * .51;
  game.player.onGround = true;
  game.onHudChanged!();
  await t.pump();
  await readMemories(t);
  await t.pump(const Duration(seconds: 2));
  game.player.x = width * .57;
  game.player.velocity.x = 140;
  game.onHudChanged!();
  await t.pump();
  expect(find.text('雨好像停了。'), findsOneWidget);
  expect(game.userPaused, isFalse);
  game.setJumpHeld(true);
  _ticks(game, 2);
  expect(game.player.velocity.y, isNegative);
  await t.pump(const Duration(milliseconds: 1700));
  game.onHudChanged!();
  await t.pump();
  expect(find.text('嗯。'), findsOneWidget);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _clearJump(WidgetTester t) async {
  final game = await _play(t);
  _ticks(game, 18);
  await t.pump();
  expect(find.byType(MemoryScene), findsNothing);
  game.setJumpHeld(true);
  _ticks(game, 15);
  game.activateSkill(HeroSkill.airHop);
  _ticks(game, 18);
  game.player.x = game.level.width * GameConstants.tileSize * .25;
  game.onHudChanged!();
  await t.pump();
  expect(game.userPaused, isFalse);
  expect(find.byType(MemoryScene), findsNothing);
  game.setJumpHeld(false);
  _ticks(game, 86);
  game.onHudChanged!();
  await t.pump();
  await t.pump();
  expect(find.byType(MemoryScene), findsOneWidget);
  expect(game.userPaused, isTrue);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _framing(WidgetTester t, int level) async {
  const desktop = Size(1624, 998);
  final game = await _play(t, level: level, size: desktop);
  final floor = (game.level.height - 2) * GameConstants.tileSize;
  for (final size in [
    desktop,
    const Size(844, 390),
    const Size(900, 520),
    const Size(900, 521),
    const Size(1280, 720),
    const Size(2560, 1440),
    const Size(1621, 1005),
  ]) {
    t.view.physicalSize = size;
    await t.pump();
    await t.pump();
    _ticks(game, 12);
    final view = game.camera.visibleWorldRect;
    final zoom = game.camera.viewfinder.zoom;
    expect(
      view.bottom,
      closeTo(floor + 2 * GameConstants.tileSize, .1),
      reason: '$size',
    );
    expect((floor - view.top) * zoom, closeTo(size.height - 96 * zoom, .1));
    if (size.height >= 720) expect(zoom, closeTo(.82, .001));
  }
  final start = game.camera.visibleWorldRect;
  if (level == 0) {
    // 第一关「回头一看」路牌前的四格高台。
    game.player.position.setValues(
      102.8 * GameConstants.tileSize,
      floor - 4 * GameConstants.tileSize,
    );
    _ticks(game, 15);
    expect(game.player.y, closeTo(floor - 4 * GameConstants.tileSize, 4.5));
    expect(game.camera.visibleWorldRect.bottom, closeTo(start.bottom, .1));
  }
  game.setJumpHeld(true);
  _ticks(game, 15);
  expect(game.player.velocity.y, isNegative);
  expect(game.camera.visibleWorldRect.top, closeTo(start.top, .1));
  game.setJumpHeld(false);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _dance(WidgetTester t, PlayerRole role) async {
  await SaveService.instance.setPlayerRole(role);
  final game = await _play(t);
  final keyboard = role == PlayerRole.boyfriend;
  final hz = [30, 60, 120][role.index];
  final button = find.byType(DanceButton);
  final dance = game.world.children.whereType<HeartDance>().single;
  _ticks(game, hz, hz: hz);
  expect(game.role, role);
  expect(t.getSize(button).shortestSide, greaterThanOrEqualTo(44));
  final p = game.player;
  final start = p.position.clone();
  final before = (game.collected, game.score, game.lives);
  for (final expected in [DanceCue.step, DanceCue.turn, DanceCue.bow]) {
    if (keyboard) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyH);
    } else {
      await t.tap(button);
    }
    expect(dance.cue, expected);
    _ticks(game, hz ~/ 3, hz: hz);
    game.renderBox.markNeedsPaint();
    await t.pump();
    expect(p.x, start.x);
    expect(p.y, closeTo(start.y, 4.5));
    expect((game.collected, game.score, game.lives), before);
    if (expected == DanceCue.bow) break;
    _ticks(game, hz ~/ 3, hz: hz);
    await t.pump();
    expect(find.textContaining('再按'), findsOneWidget);
  }
  expect(find.textContaining('双蝶伴飞'), findsOneWidget);
  await t.sendKeyDownEvent(LogicalKeyboardKey.space);
  _ticks(game, 3);
  expect(dance.cue, DanceCue.collect);
  expect(p.velocity.y, isNegative);
  await t.sendKeyUpEvent(LogicalKeyboardKey.space);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _flowerChase(WidgetTester t) async {
  final game = await _play(t);
  final dance = game.world.children.whereType<HeartDance>().single;
  _ticks(game, 60);
  for (final run in [false, true]) {
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byType(DanceButton));
      _ticks(game, 36);
      await t.pump();
    }
    expect(dance.cue, DanceCue.bow);
    game.rightPressed = run;
    _ticks(game, 42);
    await t.pump();
    expect(dance.cue, DanceCue.collect);
    expect(dance.prompt.value.seconds, 5);
    expect(find.textContaining('收集'), findsOneWidget);
    if (run) {
      for (var i = 0; i < 210 && game.collected < 3; i++) {
        game.update(1 / 60);
      }
      expect(game.collected, 3);
      game.rightPressed = false;
      _ticks(game, 20);
      expect(dance.cue, DanceCue.rain);
      game.renderBox.markNeedsPaint();
      await t.pump();
      expect(find.textContaining('花雨'), findsOneWidget);
    }
    _ticks(game, 360);
    expect(dance.cue, DanceCue.idle);
    await t.pump();
  }
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _manualBloom(WidgetTester t) async {
  final game = await _play(t, size: const Size(667, 320));
  final button = find.byKey(bloomButtonKey).hitTestable();
  final power = game.world.children.whereType<HeartDance>().single.power;
  _ticks(game, 18);
  expect(game.collected, 0);
  expect(power.cooldown, 0);
  expect(t.getSize(button).shortestSide, greaterThanOrEqualTo(44));
  final jump = await t.startGesture(t.getCenter(find.text('跳').hitTestable()));
  _ticks(game, 6);
  final speed = game.player.velocity.clone();
  await t.tap(button);
  expect(power.stage, LoveStage.longing);
  expect(game.player.velocity, speed);
  expect(game.jumpHeld, isTrue);
  await jump.up();
  await t.pump();
  expect(find.text('12s'), findsOneWidget);
  _ticks(game, 30);
  final left = power.cooldown;
  await t.tap(button);
  await t.sendKeyEvent(LogicalKeyboardKey.keyK);
  await t.pump();
  expect(power.cooldown, left);
  game.setPaused(true);
  _ticks(game, 80);
  expect(power.cooldown, left);
  game.setPaused(false);
  game.pauseEngine();
  _ticks(game, 52);
  expect(game.kills, 1);
  _ticks(game, 643);
  expect(power.cooldown, 0);
  expect(game.kills, 1);
  await t.sendKeyEvent(LogicalKeyboardKey.keyK);
  await t.pump();
  expect(power.cooldown, 12);
  expect(find.textContaining('K   12s'), findsOneWidget);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _interruptDance(WidgetTester t) async {
  final game = await _play(t);
  final dance = game.world.children.whereType<HeartDance>().single;
  final button = find.byType(DanceButton);
  _ticks(game, 60);
  await t.tap(button);
  await t.tap(button);
  expect(dance.cue, DanceCue.step);
  await t.tap(find.byTooltip('暂停'));
  await t.pump();
  _ticks(game, 100);
  expect(dance.cue, DanceCue.step);
  expect(button, findsNothing);
  await t.tap(find.text('继续'));
  await t.pump();
  game.pauseEngine();
  _ticks(game, 32);
  expect(dance.cue, DanceCue.again);
  _ticks(game, 60);
  expect(dance.cue, DanceCue.idle);
  await t.tap(button);
  expect(dance.cue, DanceCue.step);
  game.rightPressed = true;
  _ticks(game, 2);
  expect(dance.cue, DanceCue.idle);
  await t.tap(button);
  expect(dance.power.stage, LoveStage.dance);
  game.rightPressed = false;
  _ticks(game, 70);
  expect(dance.power.stage, LoveStage.running);
  expect(dance.cue, DanceCue.idle);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _buttonSizes(WidgetTester t) async {
  _screen(t, const Size(568, 260));
  t.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
  for (final scale in [.85, 1.0, 1.25]) {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: TouchControls(
              compact: true,
              scale: scale,
              onLeft: (_) {},
              onRight: (_) {},
              onRun: (_) {},
              onJumpHeld: (_) {},
              onDuck: (_) {},
              onSkill: () {},
              onShoot: (_) {},
            ),
          ),
        ),
      ),
    );
    final rects = <Rect>[];
    for (final label in ['跳', '蹲', '快门', '冲刺']) {
      final listener = find
          .ancestor(of: find.text(label), matching: find.byType(Listener))
          .first;
      final bounds = t.getRect(listener);
      expect(bounds.shortestSide, greaterThanOrEqualTo(label == '跳' ? 64 : 44));
      expect(bounds.right, lessThanOrEqualTo(521));
      expect(bounds.bottom, lessThanOrEqualTo(239));
      expect(bounds.left, greaterThan(284));
      for (final rect in rects) {
        expect(rect.overlaps(bounds), isFalse, reason: '$label $rect $bounds');
      }
      rects.add(bounds);
    }
    expect(t.takeException(), isNull);
  }
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(Duration.zero);
}

Future<void> _hold(WidgetTester t) async {
  final game = await _play(t);
  final p = t.getCenter(find.text('跳'));
  final first = await t.startGesture(p);
  final second = await t.startGesture(p);
  await second.up();
  expect(game.jumpHeld, isTrue);
  final third = await t.startGesture(p);
  await third.cancel();
  expect(game.jumpHeld, isTrue);
  await first.cancel();
  expect(game.jumpHeld, isFalse);
  await t.pumpWidget(const SizedBox.shrink());
  // 网页首次触屏会启动带超时保护的音效预热，推进测试时钟至预热结束。
  await t.pump(const Duration(seconds: 4));
}

Future<void> _rotate(WidgetTester t) async {
  final game = await _play(t);
  final wheel = await t.startGesture(t.getCenter(find.byKey(moveWheelKey)));
  await wheel.moveBy(const Offset(60, 0));
  final jump = await t.startGesture(t.getCenter(find.text('跳')));
  expect(game.rightPressed && game.runPressed && game.jumpHeld, isTrue);
  t.view.physicalSize = const Size(390, 844);
  await t.pump();
  await t.pump();
  expect(game.jumpHeld || game.rightPressed || game.runPressed, isFalse);
  expect(
    t
        .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
        .game,
    same(game),
  );
  final next = await t.startGesture(t.getCenter(find.text('跳')));
  await jump.up();
  await wheel.cancel();
  expect(game.jumpHeld && game.jumpPressedEdge, isTrue);
  await next.up();
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _resume(WidgetTester t) async {
  final game = await _play(t);
  final first = await t.startGesture(t.getCenter(find.text('跳')));
  await t.tap(find.byTooltip('暂停'));
  await t.pump();
  await first.up();
  await t.tap(find.text('继续'));
  await t.pump();
  final next = await t.startGesture(t.getCenter(find.text('跳')));
  expect(game.jumpPressedEdge, isTrue);
  await next.up();
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _otherSkill(WidgetTester t) async {
  final game = await _play(t, world: 1);
  await t.sendKeyDownEvent(LogicalKeyboardKey.space);
  for (var i = 0; i < 28; i++) {
    game.update(1 / 60);
  }
  await t.sendKeyUpEvent(LogicalKeyboardKey.space);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  expect(game.cooldownRatioOf(HeroSkill.dash), 0);
  expect(game.cooldownRatioOf(HeroSkill.airHop), 0);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _jumpWings(WidgetTester t, bool keyboard, PlayerRole role) async {
  await SaveService.instance.setPlayerRole(role);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('run_effects', 'gentle');
  t.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: !keyboard);
  addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final game = await _play(t);
  final motion = game.world.children.whereType<LetterMotion>().single;
  final controls = _BayControls(t, keyboard);
  await controls.jump(true);
  _ticks(game, 15);
  await controls.jump(false);
  expect(motion.airborne, isFalse);
  await controls.jump(true);
  game.update(1 / 60);
  expect(game.cooldownRatioOf(HeroSkill.airHop), greaterThan(0));
  expect(motion.airborne, isTrue);
  final first = await t.runAsync(() => _wingArea(motion, 60));
  expect(first, greaterThan(100), reason: '第二跳首帧左右都能看到羽翼');
  _ticks(game, 12);
  final open = await t.runAsync(() => _wingArea(motion, 158));
  expect(open, greaterThan(320), reason: '展翼后两侧羽尖越过窄幅光环');
  await controls.jump(false);
  _ticks(game, 70);
  expect(game.player.visuallyGrounded, isTrue);
  expect(motion.airborne, isFalse);
  expect(await t.runAsync(() => _wingArea(motion, 60)), 0);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<int> _wingArea(LetterMotion motion, int inner) async {
  final feet = motion.game.player.position.toOffset();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(240 - feet.dx, 240 - feet.dy);
  motion.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(480, 280);
  final bytes = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  var left = 0;
  var right = 0;
  for (var y = 0; y < 280; y++) {
    for (var x = 0; x < 240 - inner; x++) {
      if (bytes.getUint8((y * 480 + x) * 4 + 3) > 128) left++;
      if (bytes.getUint8((y * 480 + 479 - x) * 4 + 3) > 128) right++;
    }
  }
  return left < right ? left : right;
}

Future<void> _crossBay(WidgetTester t, bool keyboard) async {
  final game = await _play(t, level: 1);
  final controls = _BayControls(t, keyboard);
  await controls.run(true);
  _advance(game, 22.4);
  await controls.jump(true);
  _advance(game, 27.1);
  await controls.run(false);
  for (var i = 0; i < 17; i++) {
    game.update(1 / 60);
  }
  await controls.jump(false);
  expect(game.player.onGround, isTrue);
  await t.pump();
  expect(find.textContaining('到最高处'), findsOneWidget);
  await controls.run(true);
  _advance(game, 28.85);
  await controls.jump(true);
  _advance(game, 33.55);
  expect(game.cooldownRatioOf(HeroSkill.airHop), 0);
  await controls.jump(false);
  await controls.jump(true);
  expect(game.cooldownRatioOf(HeroSkill.airHop), greaterThan(0));
  _advance(game, 41.35);
  expect(game.hearts.single.collected, isTrue);
  expect(game.player.onGround, isTrue);
  await controls.jump(false);
  await controls.run(false);
  await t.pumpWidget(const SizedBox.shrink());
}

void _advance(MacaronGame game, double target) {
  for (
    var n = 0;
    n < 400 && game.player.x < target * GameConstants.tileSize;
    n++
  ) {
    game.update(1 / 60);
  }
  expect(game.player.x / GameConstants.tileSize, closeTo(target, .2));
}

class _BayControls {
  _BayControls(this.t, this.keyboard);
  final WidgetTester t;
  final bool keyboard;
  TestGesture? wheel;
  TestGesture? jumpPointer;

  Future<void> run(bool pressed) async {
    if (keyboard) {
      for (final key in [
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.arrowRight,
      ]) {
        if (pressed) {
          await t.sendKeyDownEvent(key);
        } else {
          await t.sendKeyUpEvent(key);
        }
      }
    } else if (pressed) {
      wheel = await t.startGesture(t.getCenter(find.byKey(moveWheelKey)));
      await wheel!.moveBy(const Offset(60, 0));
    } else {
      await wheel!.up();
    }
  }

  Future<void> jump(bool pressed) async {
    if (keyboard) {
      if (pressed) {
        await t.sendKeyDownEvent(LogicalKeyboardKey.space);
      } else {
        await t.sendKeyUpEvent(LogicalKeyboardKey.space);
      }
    } else if (pressed) {
      jumpPointer = await t.startGesture(t.getCenter(find.text('跳')));
    } else {
      await jumpPointer!.up();
    }
  }
}

Future<void> _postcard(WidgetTester t) async {
  _screen(t, const Size(568, 240));
  t.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  int taps = 0;
  await t.pumpWidget(
    MaterialApp(
      builder: macaronAppShell,
      home: LevelPostcard(
        world: 0,
        level: 2,
        result: const LevelResult(
          cleared: true,
          score: 13240,
          coins: 63,
          stars: 3,
          kills: 4,
          timeLeft: 189,
        ),
        totalCoins: 64,
        message: '新照片 · 那天的雨好大。\n纸鸟带走了你的三个音。',
        starTips: '三星',
        select: MacaronDialogAction(label: '选关', onPressed: (_) {}),
        next: MacaronDialogAction(
          label: '下一关',
          primary: true,
          onPressed: (_) => taps++,
        ),
      ),
    ),
  );
  for (final (size, pad) in const [
    (Size(568, 240), FakeViewPadding(left: 47, right: 47, bottom: 21)),
    (Size(390, 844), FakeViewPadding(top: 59, bottom: 34)),
    (Size(844, 390), FakeViewPadding(left: 59, right: 59, bottom: 21)),
    (Size(1614, 1006), FakeViewPadding()),
  ]) {
    t.view.physicalSize = size;
    t.view.padding = pad;
    await t.pump();
    expect(find.text('13240'), findsOneWidget);
    expect(find.text('63/64'), findsOneWidget);
    expect(find.text('选关').hitTestable(), findsOneWidget);
    await t.tap(find.text('下一关'));
    expect(t.takeException(), isNull);
  }
  expect(taps, 4);
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(Duration.zero);
}

void _photoTests() {
  for (final level in [4, 5, 6, 7]) {
    testWidgets('素颜第${level + 1}关集齐照片不会触发重复的桥头独白', (t) async {
      final game = await _play(t, level: level);
      game.collected = game.photoTarget;
      _ticks(game, 50);
      game.onHudChanged!();
      await t.pump();
      expect(game.photoDeveloped, isTrue);
      expect(find.text('灯又亮了，你还站在桥头。'), findsNothing);
      expect(find.text(LyricWorld.snapshots[1]), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
