import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';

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

double _heartCenter(ByteData rgba) {
  var totalX = 0, hits = 0;
  for (var y = 52; y < 85; y++) {
    for (var x = 46; x < 135; x++) {
      final i = _index(x, y);
      final r = rgba.getUint8(i);
      final g = rgba.getUint8(i + 1);
      final b = rgba.getUint8(i + 2);
      if (rgba.getUint8(i + 3) > 210 && r > 176 && b > g + 19 && r > b + 8) {
        totalX += x;
        hits++;
      }
    }
  }
  expect(hits, greaterThan(240), reason: '原本的亮粉色爱心还在');
  return totalX / hits;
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
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(LumeiArt.preload);

  test('噜妹原图归一为朝右，左右移动只在角色本身镜像', () async {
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
    expect(_heartCenter(right), greaterThan(_width / 2 + 9));
    expect(_heartCenter(left), lessThan(_width / 2 - 9));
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
      expect(_heartCenter(data), greaterThan(_width / 2 + 5));
      expect(data.getUint8(_index(0, 0) + 3), 0);
    }
    expect(_differentPixels(runA, runB, 86, 106), greaterThan(165));
    expect(_differentPixels(takeoff, tuck, 86, 106), greaterThan(60));
    expect(_differentPixels(tuck, drop, 86, 106), greaterThan(140));
    expect(_top(land), greaterThan(_top(idle) + 7));
    expect(land.getUint8(_index(90, 108) + 3), 0);
  });

  test('位移触发步态，真实离地后落地，换向和止步会收势', () {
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
  });
}
