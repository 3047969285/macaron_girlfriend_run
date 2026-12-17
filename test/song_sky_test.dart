import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/render/song_sky.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('六首歌开场即有不同天幕，动作增强时仍只画在上半屏', _worlds);
  test('后续世界按歌曲复用对应天幕', _laterWorlds);
  test('相同时间重绘结果一致，时间推进后天幕改变', _clock);
  test('镜头平移和窄屏不越界，画布变换和裁切会还原', _cameras);
  test('无效输入及重复释放不残留图像，强度仅接受零到一', _limits);
}

const _screen = Rect.fromLTWH(0, 0, 844, 390);

Future<void> _worlds() async {
  final signatures = <int>{};
  for (var world = 0; world < 6; world++) {
    final sky = SongSky(world);
    addTearDown(sky.dispose);
    final idle = await _draw(sky, time: 0, energy: 0);
    final lit = await _draw(sky, time: 0);
    expect(_area(idle), greaterThan(700), reason: 'world $world');
    expect(_area(lit), greaterThan(_area(idle)), reason: 'world $world');
    _checkBounds(lit, _screen);
    signatures.add(Object.hashAll(lit));
  }
  expect(signatures, hasLength(6));
}

Future<void> _laterWorlds() async {
  for (final (world, source) in const [(6, 5), (7, 1), (8, 0)]) {
    final later = SongSky(world);
    final original = SongSky(source);
    addTearDown(later.dispose);
    addTearDown(original.dispose);
    expect(
      Object.hashAll(await _draw(later)),
      Object.hashAll(await _draw(original)),
    );
  }
}

Future<void> _clock() async {
  final sky = SongSky(0);
  addTearDown(sky.dispose);
  final before = Object.hashAll(await _draw(sky));
  final after = Object.hashAll(await _draw(sky, time: 1.5));
  expect(before, isNot(after));
  expect(Object.hashAll(await _draw(sky)), before);
}

Future<void> _cameras() async {
  final sky = SongSky(3);
  addTearDown(sky.dispose);
  for (final view in const [
    Rect.fromLTWH(60, 20, 568, 260),
    Rect.fromLTWH(235, 0, 320, 390),
    Rect.fromLTWH(0, 0, 820, 260),
  ]) {
    final frame = await _draw(sky, view: view, time: 78.34);
    _checkBounds(frame, view);
    expect(_area(frame), greaterThan(300));
  }
}

Future<void> _limits() async {
  final sky = SongSky(5);
  final full = Object.hashAll(await _draw(sky));
  expect(Object.hashAll(await _draw(sky, energy: 2)), full);
  final idle = Object.hashAll(await _draw(sky, energy: 0));
  expect(Object.hashAll(await _draw(sky, energy: -1)), idle);
  expect(_area(await _draw(sky, time: double.infinity)), 0);
  expect(_area(await _draw(sky, energy: double.nan)), 0);
  expect(_area(await _draw(sky, view: Rect.zero)), 0);
  sky.dispose();
  sky.dispose();
  expect(_area(await _draw(sky)), 0);
}

Future<Uint8List> _draw(
  SongSky sky, {
  Rect view = _screen,
  double time = .35,
  double energy = 1,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final count = canvas.getSaveCount();
  final transform = canvas.getTransform();
  final bounds = canvas.getLocalClipBounds();
  sky.paint(canvas, view, time, energy);
  expect(canvas.getSaveCount(), count);
  expect(canvas.getTransform(), orderedEquals(transform));
  expect(canvas.getLocalClipBounds(), bounds);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    _screen.width.toInt(),
    _screen.height.toInt(),
  );
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(data!);
}

int _area(Uint8List data) {
  var count = 0;
  for (var i = 3; i < data.length; i += 4) {
    if (data[i] > 64) count++;
  }
  return count;
}

void _checkBounds(Uint8List data, Rect view) {
  final width = _screen.width.toInt();
  final top = view.top + view.height * .12;
  final bottom = view.top + view.height * .5;
  for (var i = 3; i < data.length; i += 4) {
    if (data[i] == 0) continue;
    final pixel = i ~/ 4;
    final x = pixel % width;
    final y = pixel ~/ width;
    if (x < view.left || x >= view.right || y < top || y > bottom) {
      fail('特效越过天幕范围，视野 $view，像素 ($x, $y)');
    }
  }
}
