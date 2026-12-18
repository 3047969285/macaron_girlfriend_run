import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';

typedef _Effect = void Function(Canvas, Offset, double);
const _size = Size(380, 280);
const _at = Offset(190, 140);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('六个世界均可在透明画布绘制起跳、落地、回忆、重逢', _themes);
  test('起落留出平台底部，回忆中的光迹不遮住中心', _clearance);
  test('双蝶从两边飞到中间，重绘相同进度不依赖上帧', _meeting);
  test('首尾、无效时间与无效位置不留残影', _invisible);
}

Future<void> _themes() async {
  final themes = <int>{};
  for (var world = 0; world < 6; world++) {
    final fx = LoveEffects(world);
    for (final effect in [fx.takeoff, fx.landing, fx.letter, fx.reunion]) {
      final image = await _pixels(effect, .48);
      expect(_area(image), greaterThan(460), reason: 'world $world');
      expect(
        _area(image, region: const Rect.fromLTRB(-190, -140, -180, 140)),
        0,
      );
      expect(_area(image, region: const Rect.fromLTRB(180, -140, 190, 140)), 0);
    }
    themes.add(Object.hashAll(await _pixels(fx.letter, .6)));
  }
  expect(themes, hasLength(6));
}

Future<void> _clearance() async {
  final fx = LoveEffects(0);
  for (final t in [.16, .46, .72, .85]) {
    for (final effect in [fx.landing, fx.takeoff]) {
      final pixels = await _pixels(effect, t);
      expect(_area(pixels, region: const Rect.fromLTRB(-190, 21, 190, 140)), 0);
    }
    final heart = await _pixels(fx.letter, t);
    expect(_area(heart, region: const Rect.fromLTRB(-22, -22, 22, 22)), 0);
  }
}

Future<void> _meeting() async {
  final fx = LoveEffects(5);
  const meeting = Rect.fromLTRB(-43, -49, 43, 13);
  final initial = await _pixels(fx.reunion, .13);
  final joined = await _pixels(fx.reunion, .57);
  expect(_area(initial, region: meeting), 0);
  expect(_area(joined, region: meeting), greaterThan(500));
  await _pixels(fx.letter, .4);
  expect(await _pixels(fx.reunion, .13), orderedEquals(initial));
}

Future<void> _invisible() async {
  final fx = LoveEffects(0);
  final image = await _pixels((c, at, _) {
    for (final effect in [fx.takeoff, fx.landing, fx.letter, fx.reunion]) {
      for (final t in [-1.0, 0.0, 1.0, 2.0, double.nan, double.infinity]) {
        effect(c, at, t);
      }
      effect(c, const Offset(double.nan, 0), .5);
    }
  }, .5);
  expect(image.any((v) => v != 0), isFalse);
}

Future<Uint8List> _pixels(_Effect effect, double t) async {
  final recorder = PictureRecorder();
  final c = Canvas(recorder);
  final depth = c.getSaveCount();
  final transform = c.getTransform();
  effect(c, _at, t);
  expect(c.getSaveCount(), depth);
  expect(c.getTransform(), orderedEquals(transform));
  final pic = recorder.endRecording();
  final image = await pic.toImage(_size.width.toInt(), _size.height.toInt());
  final data = await image.toByteData();
  image.dispose();
  pic.dispose();
  return Uint8List.sublistView(data!);
}

int _area(Uint8List image, {Rect? region}) {
  final bounds = region?.shift(_at) ?? Offset.zero & _size;
  var count = 0;
  for (var y = bounds.top.toInt(); y < bounds.bottom; y++) {
    for (var x = bounds.left.toInt(); x < bounds.right; x++) {
      if (image[(y * _size.width.toInt() + x) * 4 + 3] > 96) count++;
    }
  }
  return count;
}
