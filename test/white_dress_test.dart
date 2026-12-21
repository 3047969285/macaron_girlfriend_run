import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/player/hero_matte.dart';
import 'package:macaron_girlfriend_run/game/player/hero_sprites.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';
import 'package:macaron_girlfriend_run/ui/runner_portrait.dart';

import 'support/detail_assets.dart';

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  test('首页和合照的发丝、腿间与鞋底透明，保留五官、肩头、裙子和鞋面', _portrait);
  test('各动作保留原始画布、落脚点与鞋跟间的空隙', _poses);
  test('同一段步幅连续摆臂换腿，30、60、120 Hz 同步', _stride);
  test('女主跳到最高处不换站姿，落地不会叠两副轮廓', _apex);
  test('三拍依次舒展、举臂、收势，同一拍重绘不移动碰撞体', _dance);
  test('白裙雨伞保留标志，腰间不画护盾圈，其他角色不变', _umbrella);
}

Future<ui.Image> _asset(String name) async {
  final data = await rootBundle.load(name);
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

Future<Uint8List> _pixels(ui.Image image) async {
  final data = (await image.toByteData())!;
  image.dispose();
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

Future<void> _portrait() async {
  final stream = PlayerRole.girlfriend.portraitImage.resolve(
    ImageConfiguration.empty,
  );
  final ready = Completer<ui.Image>();
  final listener = ImageStreamListener((info, sync) {
    ready.complete(info.image);
  }, onError: ready.completeError);
  stream.addListener(listener);
  final clean = await _pixels(
    await ready.future.whenComplete(() => stream.removeListener(listener)),
  );
  final art = await _pixels(await _asset(HeroMatte.portrait));
  expect(clean.length, art.length);
  for (final (x, y) in [
    (118, 100),
    (270, 180),
    (175, 929),
    (230, 1066),
    (205, 1078),
  ]) {
    final index = (341 * y + x) * 4 + 3;
    expect(clean[index], lessThan(20), reason: '$x, $y');
  }
  for (final (x, y) in [
    (164, 109),
    (262, 211),
    (160, 290),
    (199, 670),
    (156, 1091),
  ]) {
    final index = (341 * y + x) * 4;
    for (var channel = 0; channel < 4; channel++) {
      expect(
        clean[index + channel],
        closeTo(art[index + channel], 2),
        reason: '$x, $y',
      );
    }
  }
}

Future<void> _poses() async {
  const clear = {
    HeroPose.stand: (45, 417),
    HeroPose.run1: (116, 414),
    HeroPose.run4: (91, 411),
    HeroPose.duck: (37, 280),
  };
  for (final entry in HeroSprites.frames.entries) {
    final frame = entry.value;
    final im = HeroMatte.apply(await _asset(frame.asset), frame.asset);
    expect(im.width, frame.width);
    expect(im.height, frame.height);
    final width = im.width;
    final pixels = await _pixels(im);
    if (clear[entry.key] case (final x, final y)) {
      expect(
        pixels[(y * width + x) * 4 + 3],
        lessThan(20),
        reason: frame.asset,
      );
    }
  }
}

Future<Uint8List> _frame(void Function(Canvas c) paint) async {
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder)..translate(135, 227);
  final before = c.getTransform();
  paint(c);
  expect(c.getSaveCount(), 1);
  expect(c.getTransform(), orderedEquals(before));
  final picture = recorder.endRecording();
  final image = await picture.toImage(270, 250);
  picture.dispose();
  return _pixels(image);
}

Future<void> _stride() async {
  await HeroSprites.preload();
  expect(HeroSprites.ready, isTrue);
  final steps = <int>{};
  for (int i = 0; i < 16; i++) {
    final pose = HeroPoseAnimator()..move(i * 6, .1, running: true);
    pose.advance(pose.runPose, 0);
    final pixels = await _frame(
      (c) => HeroSprites.draw(c, 180, animator: pose),
    );
    steps.add(Object.hashAll(pixels));
  }
  expect(steps, hasLength(16));
  final same = <int>{};
  for (final hz in [30, 60, 120]) {
    final pose = HeroPoseAnimator();
    for (int i = 0; i < hz; i++) {
      pose.move(120 / hz, 1 / hz, running: true);
      pose.advance(pose.runPose, 1 / hz);
    }
    same.add(
      Object.hashAll(
        await _frame((c) => HeroSprites.draw(c, 180, animator: pose)),
      ),
    );
  }
  expect(same, hasLength(1));
}

void _apex() {
  final player = GirlfriendPlayer(role: PlayerRole.girlfriend);
  for (final vy in [-350, -70, 0, 55, 270]) {
    player.velocity.y = vy.toDouble();
    player.update(1 / 60);
    expect(
      player.spriteAnimator.current,
      vy <= 0 ? HeroPose.jump : HeroPose.fall,
    );
  }
  player.onGround = true;
  player.update(1 / 60);
  expect(player.spriteAnimator.layers(1), [(HeroPose.stand, 1.0)]);
  expect(player.spriteAnimator.stretch, lessThan(1));
}

Future<void> _dance() async {
  await HeroSprites.preload();
  final p = GirlfriendPlayer(role: PlayerRole.girlfriend)..onGround = true;
  final start = p.position.clone();
  final size = p.size.clone();
  final poses = <int>{};
  for (final beat in [0.0, .5, 1.0, 1.5, 2.0, 2.5, 3.0]) {
    final pixels = await _frame((c) => expect(p.drawDance(c, beat), isTrue));
    final hash = Object.hashAll(pixels);
    if (beat == 3) {
      expect(hash, poses.first);
    } else {
      poses.add(hash);
    }
    expect(p.position, start);
    expect(p.size, size);
  }
  expect(poses, hasLength(6));
}

Future<void> _umbrella() async {
  await TreatArt.preload();
  final plain = await _frame((c) => TreatArt.shelter(c, 126, showRim: false));
  final rim = await _frame((c) => TreatArt.shelter(c, 68));
  int alpha(Uint8List frame, int x, int y) =>
      frame[((227 + y) * 270 + x + 135) * 4 + 3];
  expect(alpha(plain, 0, -36), 0);
  expect(alpha(rim, 0, -36), greaterThan(0));
  expect(plain.any((v) => v != 0), isTrue);
}
