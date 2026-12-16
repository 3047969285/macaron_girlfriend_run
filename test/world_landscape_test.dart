import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('六章的八处实景均以原始长宽比提供 4096 像素宽的本地资源', () async {
    final photos = {
      for (var world = 0; world < 6; world++)
        for (var level = 0; level < 11; level++)
          songLandscape(world, level: level).assetName,
    };
    expect(photos, hasLength(8));
    for (final path in photos) {
      final bytes = await ui.ImmutableBuffer.fromAsset(path);
      try {
        final picture = await ui.ImageDescriptor.encoded(bytes);
        try {
          expect(picture.width, 4096, reason: path);
          expect(picture.height, greaterThanOrEqualTo(2160), reason: path);
        } finally {
          picture.dispose();
        }
      } finally {
        bytes.dispose();
      }
    }
  });

  test('街景、河岸和归途随关卡变化，横竖屏按物理像素解码', () {
    final street = songLandscape(0);
    final bay = songLandscape(0, level: 1);
    final reunion = songLandscape(0, level: 10);
    expect({street, bay, reunion}, hasLength(3));
    expect(songLandscape(0, level: 0), street);
    expect(songLandscape(0, level: 3), bay);
    expect(songLandscape(2, level: 1), songLandscape(2));
    for (final size in const [Size(844, 390), Size(390, 844)]) {
      expect(playLandscape(0, 1, size), ResizeImage(bay, width: 1600));
      expect(playLandscape(0, 1, size * 2), ResizeImage(bay, width: 2400));
      expect(playLandscape(0, 1, size * 3), bay);
    }
    expect(playLandscape(0, 1, const Size(1624, 998)), bay);
    expect(playLandscape(0, 10, const Size(3840, 2160)), reunion);
  });
}
