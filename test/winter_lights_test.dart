import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';
import 'package:macaron_girlfriend_run/ui/holiday_cover.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/audio_player_stub.dart';
import 'support/phone_run.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('雪晶随风和视差移动，暂停后重复绘制一致，空视野不落雪', _snow);
  test('未点亮、亮灯、光圈消散和终点旗有各自的画面，重复绘制不推进时间', _posts);
  testWidgets('封面风雪收束，减少动态效果时保留松树且不拦截触控', _cover);
  testWidgets('从第一关出生点跑过街灯，在原来的旗杆位置记录进度', _visit);
}

Future<Uint8List> _frame(void Function(Canvas c) draw) async {
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder);
  final transform = c.getTransform();
  draw(c);
  expect(c.getSaveCount(), 1);
  expect(c.getTransform(), orderedEquals(transform));
  final picture = recorder.endRecording();
  final image = await picture.toImage(320, 180);
  final bytes = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  picture.dispose();
  return bytes;
}

Future<void> _snow() async {
  const size = Size(320, 180);
  Future<int> sample(double time, double pan) async {
    final bytes = await _frame(
      (c) => WinterLights.snow(c, size, time, scroll: pan),
    );
    expect(bytes.any((x) => x != 0), isTrue);
    return Object.hashAll(bytes);
  }

  final first = await sample(4, 56);
  expect(await sample(5, 56), isNot(first));
  expect(await sample(4, 200), isNot(first));
  expect(await sample(4, 56), first);
  final empty = await _frame((c) {
    WinterLights.snow(c, Size.zero, 5);
    WinterLights.snow(c, size, double.nan);
    WinterLights.snow(c, size, 2, scroll: double.infinity);
  });
  expect(empty.any((x) => x != 0), isFalse);
}

Future<void> _posts() async {
  final flag = CheckpointPad(position: Vector2.zero());
  final finish = GoalFlag(position: Vector2.zero());
  Future<int> draw(void Function(Canvas) render) async {
    final data = await _frame((c) {
      c.save();
      c.translate(116, 72);
      render(c);
      c.restore();
    });
    expect(data.where((n) => n > 128).length, greaterThan(1000));
    return Object.hashAll(data);
  }

  final cold = await draw(flag.render);
  final goal = await draw(finish.render);
  flag.activate();
  final lit = await draw(flag.render);
  flag.update(.55);
  final burst = await draw(flag.render);
  expect(await draw(flag.render), burst);
  // 脉冲结束后保持相同的旗面相位，单独验证光圈消失。
  flag.update(2 * math.pi / 3);
  expect(await draw(flag.render), isNot(burst));
  expect({cold, lit, burst, goal}, hasLength(4));
}

Future<void> _cover(WidgetTester t) async {
  var taps = 0;
  Future<void> open(PlayerRole role, bool still) async {
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
              ),
              HolidayCover(runner: role),
            ],
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
  }

  await open(PlayerRole.boyfriend, false);
  expect(t.binding.hasScheduledFrame, isTrue);
  await t.pump(const Duration(seconds: 15));
  expect(t.binding.hasScheduledFrame, isFalse);
  await open(PlayerRole.girlfriend, false);
  expect(t.binding.hasScheduledFrame, isTrue);
  await open(PlayerRole.lumei, true);
  expect(t.binding.hasScheduledFrame, isFalse);
  await t.tapAt(const Offset(392, 224));
  expect(taps, 1);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _visit(WidgetTester t) async {
  stubPlatformPlayer();
  SharedPreferences.setMockInitialValues({
    'sound_on': false,
    'music_on': false,
    'haptic_on': false,
  });
  await SaveService.instance.init();
  final run = await PhoneRun.start(t, 0, 0, 60);
  final flag = run.game.checkpoints.first;
  final target = flag.x / GameConstants.tileSize;
  await run.advance(target - 2);
  expect(flag.activated, isFalse);
  await run.advance(target + .5);
  expect(flag.activated, isTrue);
  expect(run.game.spawnPoint, flag.position);
  expect(run.game.player.dead, isFalse);
  await run.release();
}
