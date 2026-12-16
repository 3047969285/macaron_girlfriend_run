@TestOn('browser')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:ui_web' as web;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/render/song_backdrop.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

void main() {
  final original = web.TestEnvironment.instance;
  tearDownAll(() => web.TestEnvironment.setUp(original));
  web.TestEnvironment.setUp(
    const web.TestEnvironment(
      disableFontFallbacks: true,
      keepSemanticsDisabledOnUpdate: true,
      defaultToTestUrlStrategy: true,
    ),
  );
  TestWidgetsFlutterBinding.ensureInitialized();
  test('CanvasKit 画出可平移的底图，显影后仍保留色彩和细节', () async {
    await _useTestLandscape();
    final sky = WorldBackdrop(worldIndex: 0, mapWidth: 9312, mapHeight: 1344);
    final ready = Completer<void>();
    final stream = songLandscape(0).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((image, _) {
      image.dispose();
      if (!ready.isCompleted) ready.complete();
    }, onError: (Object error, stack) => ready.completeError(error, stack));
    stream.addListener(listener);
    addTearDown(() => stream.removeListener(listener));
    await ready.future.timeout(const Duration(seconds: 5));
    sky.onMount();
    addTearDown(sky.onRemove);
    for (final size in const [
      Size(1614, 1006),
      Size(844, 390),
      Size(568, 260),
    ]) {
      final before = await _redLevel(sky, size);
      sky.develop(1);
      sky.update(1);
      expect(await _redLevel(sky, size), greaterThan(before + 6));
      sky.develop(0);
      sky.update(2);
    }
  });
}

// Web 测试宿主不提供应用资源，使用有渐变的已知色卡验证实际读回的像素。
Future<void> _useTestLandscape() async {
  final recorder = ui.PictureRecorder();
  const rect = Rect.fromLTWH(0, 0, 960, 450);
  final shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [
    Color(0xff802040),
    Color(0xffffd595),
  ]);
  Canvas(recorder).drawRect(rect, Paint()..shader = shader);
  shader.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(960, 450);
  picture.dispose();
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final data = const StandardMessageCodec().encodeMessage(<String, Object>{})!;
  final manifest = const StringCodec().encodeMessage(
    jsonEncode(base64Encode(Uint8List.sublistView(data))),
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (key) async {
    final name = utf8.decode(Uint8List.sublistView(key!));
    if (name == 'AssetManifest.bin.json') return manifest;
    if (name == songLandscape(0).assetName) return png;
    throw StateError('Unexpected asset: $name');
  });
  addTearDown(() async {
    await songLandscape(0).evict();
    rootBundle.evict('AssetManifest.bin.json');
    messenger.setMockMessageHandler('flutter/assets', null);
  });
}

Future<double> _redLevel(WorldBackdrop sky, Size size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..clipRect(Offset.zero & size)
    ..scale(size.height <= 520 ? .74 : .82)
    ..translate(-530, -85);
  sky.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final bytes = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  var red = 0;
  var transparent = 0;
  var count = 0;
  final tones = <int>{};
  // 从内部均匀取样，排除边缘的抗锯齿像素；雨线和光点不能替代大片街景。
  for (var y = 12; y < size.height - 12; y += 11) {
    for (var x = 12; x < size.width - 12; x += 11) {
      final i = (y * size.width.toInt() + x) * 4;
      if (bytes.getUint8(i + 3) < 245) transparent++;
      final r = bytes.getUint8(i);
      red += r;
      tones.add(r);
      count++;
    }
  }
  expect(transparent, 0);
  expect(tones.length, greaterThan(50));
  expect(red / count, greaterThan(125));
  return red / count;
}
