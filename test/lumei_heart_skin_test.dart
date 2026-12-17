import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';

import 'support/detail_assets.dart';

const _width = 180;
const _height = 125;
const _ground = 105.0;

Future<ByteData> _pixels(void Function(ui.Canvas) paint) async {
  final recorder = ui.PictureRecorder();
  paint(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(_width, _height);
  final pixels = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return pixels;
}

Future<ByteData> _posePixels(LumeiPose pose) => _pixels((canvas) {
  canvas.translate(_width / 2, _ground);
  LumeiArt.draw(canvas, pose: pose, blink: false);
});

int _index(int x, int y) => (y * _width + x) * 4;

double _noseCenter(ByteData rgba) {
  var totalX = 0, hits = 0;
  for (var y = 35; y < 60; y++) {
    for (var x = 48; x < 132; x++) {
      final i = _index(x, y);
      final r = rgba.getUint8(i),
          g = rgba.getUint8(i + 1),
          b = rgba.getUint8(i + 2);
      if (rgba.getUint8(i + 3) > 220 && r < 105 && g < 55 && b < 86 && b > g) {
        totalX += x;
        hits++;
      }
    }
  }
  expect(hits, greaterThan(20), reason: '绒帽下的眼睛和深色鼻尖要清晰');
  return totalX / hits;
}

int _visible(ByteData data) {
  var hits = 0;
  for (var i = 3; i < data.lengthInBytes; i += 4) {
    if (data.getUint8(i) > 160) hits++;
  }
  return hits;
}

int _differentPixels(ByteData a, ByteData b, int first, int last) {
  var changed = 0;
  for (var y = first; y < last; y++) {
    for (var x = 0; x < _width; x++) {
      final i = _index(x, y);
      if (List.generate(
        4,
        (channel) => (a.getUint8(i + channel) - b.getUint8(i + channel)).abs(),
      ).any((v) => v > 36)) {
        changed++;
      }
    }
  }
  return changed;
}

int _top(ByteData data) {
  for (var y = 0; y < _height; y++) {
    for (var x = 0; x < _width; x++) {
      if (data.getUint8(_index(x, y) + 3) >= 160) return y;
    }
  }
  return _height;
}

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(LumeiArt.preload);

  test('loopy 换向时眼鼻随角色镜像，锚点稳定', () async {
    Future<ByteData> face(bool right) {
      final player = GirlfriendPlayer(role: PlayerRole.lumei)
        ..onGround = true
        ..facingRight = right
        ..velocity = Vector2(right ? 170 : -170, 0);
      player.update(0);
      return _pixels((canvas) {
        canvas.translate(
          _width / 2 - player.size.x / 2,
          _ground - player.size.y,
        );
        player.render(canvas);
      });
    }

    final right = await face(true);
    final left = await face(false);
    expect(_noseCenter(right), greaterThan(_width / 2 + 3));
    expect(_noseCenter(left), lessThan(_width / 2 - 3));
    expect(_top(right), _top(left), reason: '换向不改变脚底和取景框');
    expect(right.getUint8(_index(0, 0) + 3), 0);
  });

  test('原贴图实际渲染：脚交替、起跳收腿、下落伸腿和落地压低', () async {
    final idle = await _posePixels(const LumeiPose(LumeiAction.idle));
    final runA = await _posePixels(const LumeiPose(LumeiAction.stride, .08));
    final runB = await _posePixels(const LumeiPose(LumeiAction.stride, .58));
    final takeoff = await _posePixels(const LumeiPose(LumeiAction.jump, .15));
    final tuck = await _posePixels(const LumeiPose(LumeiAction.jump, .5));
    final drop = await _posePixels(const LumeiPose(LumeiAction.jump, .97));
    final land = await _posePixels(const LumeiPose(LumeiAction.land));
    for (final data in [idle, runA, runB, takeoff, tuck, drop, land]) {
      expect(_visible(data), greaterThan(1950));
      expect(data.getUint8(_index(0, 0) + 3), 0);
    }
    expect(_differentPixels(runA, runB, 86, 106), greaterThan(165));
    expect(_differentPixels(takeoff, tuck, 86, 106), greaterThan(60));
    expect(_differentPixels(tuck, drop, 86, 106), greaterThan(140));
    expect(_top(land), greaterThan(_top(idle) + 7));
    expect(land.getUint8(_index(90, 108) + 3), 0);
  });

  test('位移触发步态，真实离地后落地，换向和止步会收势', _motion);
  test('睡衣图集所有动作都能完整绘制，低顶滑行脚底贴地', _atlas);
  test('六步跑姿各自成帧，三拍舞包含回身、挥手和捧脸', _frames);
}

void _motion() {
  final animator = LumeiAnimator();
  LumeiPose step({
    double dt = .03,
    double dx = 0,
    bool ground = true,
    bool right = true,
    double dy = 0,
  }) {
    animator.advance(
      dt: dt,
      distance: dx,
      grounded: ground,
      running: dx != 0,
      facingRight: right,
    );
    return animator.pose(grounded: ground, velocityY: dy, stride: dx != 0);
  }

  expect(step().action, LumeiAction.idle);
  final run = step(dx: 6);
  expect(run.action, LumeiAction.stride);
  expect(step(dx: 6).progress, greaterThan(run.progress));
  expect(step(dx: -6, right: false).action, LumeiAction.turn);
  final brake = step(dt: .19, right: false);
  expect(brake.action, LumeiAction.brake);
  expect(step(dt: .2, right: false).action, LumeiAction.idle);
  expect(step(ground: false, right: false, dy: -600).progress, lessThan(.2));
  expect(
    step(dt: .15, ground: false, right: false, dy: 510).progress,
    greaterThan(.8),
  );
  expect(step(right: false).action, LumeiAction.land);
  expect(step(dt: .22, right: false).action, LumeiAction.idle);
}

Future<void> _frames() async {
  final steps = [
    for (var i = 0; i < 6; i++)
      await _posePixels(LumeiPose(LumeiAction.stride, i / 6)),
  ];
  for (final (i, frame) in steps.indexed) {
    expect(
      _differentPixels(frame, steps[(i + 1) % 6], 65, 106),
      greaterThan(180),
    );
  }
  final dance = {
    for (var beat = 1; beat <= 3; beat++)
      for (var i = 0; i <= 12; i++) LumeiFrame.dance(beat, i / 12),
  };
  expect(
    dance,
    containsAll([LumeiFrame.back, LumeiFrame.wave, LumeiFrame.blush]),
  );
}

Future<void> _atlas() async {
  expect(LumeiArt.ready, isTrue);
  for (final step in LumeiFrame.values) {
    final slide = step == LumeiFrame.slide;
    final data = await _pixels((canvas) {
      canvas.translate(_width / 2, _ground);
      LumeiArt.draw(
        canvas,
        pose: const LumeiPose(LumeiAction.idle),
        blink: false,
        frame: step,
        clearance: slide ? 41 : double.infinity,
      );
    });
    expect(_visible(data), greaterThan(slide ? 650 : 1550), reason: step.name);
    if (slide) expect(_top(data), inInclusiveRange(64, 66));
    var bottom = 0;
    for (var y = 0; y < _height; y++) {
      for (var x = 0; x < _width; x++) {
        if (data.getUint8(_index(x, y) + 3) > 165) bottom = y;
      }
    }
    expect(bottom, closeTo(_ground - 1 - step.lift, 2), reason: step.name);
  }
}
