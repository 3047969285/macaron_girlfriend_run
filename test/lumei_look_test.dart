import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';

import 'support/detail_assets.dart';

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();

  test('睡衣图集缺失时仍是粉红色，资源恢复后可用原动画', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    try {
      messenger.setMockMessageHandler('flutter/assets', (_) async => null);
      await LumeiArt.preload();
      expect(LumeiArt.ready, isFalse);
      await _checkColor();
    } finally {
      messenger.setMockMessageHandler('flutter/assets', null);
    }
    await LumeiArt.preload();
    expect(LumeiArt.ready, isTrue);
  });
}

Future<void> _checkColor() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..translate(55, 100);
  LumeiArt.draw(canvas, pose: const LumeiPose(LumeiAction.idle), blink: false);
  final pic = recorder.endRecording();
  final img = await pic.toImage(110, 110);
  final data = await img.toByteData();
  pic.dispose();
  img.dispose();
  final rgba = Uint8List.sublistView(data!);
  int pink = 0, brown = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    if (rgba[i + 3] < 198) continue;
    if (rgba[i] > 192 && rgba[i + 2] > rgba[i + 1]) pink++;
    if (rgba[i + 1] > rgba[i + 2] + 24) brown++;
  }
  expect(pink, greaterThan(1500));
  expect(brown, lessThan(15));
}
