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
  test('引路纸鸟锚定落点，后鸟随路线错开，地面保持清晰', _routeBirds);
  test('纸鸟跟随游戏时钟拍翅，无效输入和释放后不再绘制', _birdClock);
  test('晨钟和星灯下有纸鸟经过，窄屏也保留天幕空档', _passingBirds);
  test('白马线的平安夜和雪峰各飞过一次雪橇，离开后恢复灯笼', _winterVisit);
  test('雪橇在窄屏和横屏都留在天幕，重绘时不会推进位置', _sleighBounds);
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

Future<void> _winterVisit() async {
  final ordinary = SongSky(1);
  addTearDown(ordinary.dispose);
  final lanterns = Object.hashAll(await _draw(ordinary, time: 3));
  final later = Object.hashAll(await _draw(ordinary, time: 9));
  for (final level in [0, 3, 4, 5, 8, 9, 10]) {
    final sky = SongSky(1, levelIndex: level);
    addTearDown(sky.dispose);
    final image = await _draw(sky, time: 3);
    final visit = level == 4 || level == 9;
    expect(Object.hashAll(image), visit ? isNot(lanterns) : equals(lanterns));
    if (visit) {
      expect(
        _inkIn(image, const Rect.fromLTWH(324, 71, 260, 102)),
        greaterThan(4500),
      );
    }
    expect(Object.hashAll(await _draw(sky, time: 9)), later);
  }
  final other = SongSky(7, levelIndex: 4);
  addTearDown(other.dispose);
  expect(Object.hashAll(await _draw(other, time: 3)), lanterns);
}

Future<void> _sleighBounds() async {
  final sky = SongSky(1, levelIndex: 9);
  addTearDown(sky.dispose);
  for (final view in const [_screen, Rect.fromLTWH(50, 0, 320, 390)]) {
    final first = await _draw(sky, time: 2, view: view);
    final second = await _draw(sky, time: 3.3, view: view);
    _checkBounds(first, view);
    _checkBounds(second, view);
    expect(_area(second), greaterThan(3000));
    expect(Object.hashAll(first), isNot(Object.hashAll(second)));
    expect(
      Object.hashAll(await _draw(sky, time: 2, view: view)),
      Object.hashAll(first),
    );
  }
  sky.dispose();
  expect(_area(await _draw(sky, time: 3)), 0);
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
}) => _frame((canvas) => sky.paint(canvas, view, time, energy));

Future<Uint8List> _frame(void Function(Canvas) paint) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final count = canvas.getSaveCount();
  final transform = canvas.getTransform();
  final bounds = canvas.getLocalClipBounds();
  paint(canvas);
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

Future<void> _routeBirds() async {
  final birds = PaperDuet();
  addTearDown(birds.dispose);
  const at = Offset(412, 200);
  final single = await _frame((c) => birds.paint(c, at, .2, paired: false));
  final pair = await _frame((c) => birds.paint(c, at, .2));
  final uphill = await _frame((c) => birds.paint(c, at, .2, rising: true));
  for (final image in [single, pair, uphill]) {
    expect(
      _inkIn(image, const Rect.fromLTWH(404, 190, 16, 16)),
      greaterThan(100),
    );
    expect(_inkIn(image, const Rect.fromLTWH(0, 290, 844, 100)), 0);
  }
  const back = Rect.fromLTWH(310, 150, 50, 35);
  expect(_inkIn(single, back), 0);
  expect(_inkIn(pair, back), greaterThan(100));
  expect(_inkIn(uphill, back), 0);
  expect(
    _inkIn(uphill, const Rect.fromLTWH(320, 220, 50, 45)),
    greaterThan(100),
  );
}

Future<void> _birdClock() async {
  final birds = PaperDuet();
  const at = Offset(412, 200);
  Future<Uint8List> wing(double time) =>
      _frame((c) => birds.paint(c, at, time, paired: false));
  final initial = Object.hashAll(await wing(0));
  expect(Object.hashAll(await wing(.78)), isNot(initial));
  expect(Object.hashAll(await wing(0)), initial);
  final invalid = await _frame((c) {
    birds.paint(c, at, double.nan);
    birds.paint(c, Offset.infinite, 1);
    birds.paint(c, at, 1, scale: 0);
    birds.paint(c, at, 1, scale: double.infinity);
  });
  expect(_area(invalid), 0);
  birds.dispose();
  birds.dispose();
  expect(_area(await wing(0)), 0);
}

Future<void> _passingBirds() async {
  const view = Rect.fromLTWH(30, 0, 380, 390);
  // 只取静态钟面与星灯都触不到的区域，避免把光晕的脉动算成纸鸟。
  const lowerSky = Rect.fromLTWH(30, 147, 380, 45);
  for (final world in [4, 5]) {
    final sky = SongSky(world);
    addTearDown(sky.dispose);
    final crossing = await _draw(sky, view: view, time: 4.2, energy: 0);
    final quiet = await _draw(sky, view: view, time: 12, energy: 0);
    _checkBounds(crossing, view);
    expect(_inkIn(crossing, lowerSky), greaterThan(50));
    expect(_inkIn(quiet, lowerSky), 0);
  }
}

int _inkIn(Uint8List data, Rect rect) {
  var ink = 0;
  final width = _screen.width.toInt();
  for (var y = rect.top.toInt(); y < rect.bottom; y++) {
    for (var x = rect.left.toInt(); x < rect.right; x++) {
      if (data[(y * width + x) * 4 + 3] > 64) ink++;
    }
  }
  return ink;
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
