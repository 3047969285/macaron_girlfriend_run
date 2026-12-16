import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/story_vignette.dart';

void main() {
  testWidgets('六章三幕的插画都可见且各有变化，四角保留透明底', (t) async {
    final signatures = <int>{};
    for (var world = 0; world < 6; world++) {
      for (var page = 0; page < 3; page++) {
        final painter = await _show(t, world, page, 180, 1);
        final bytes = await t.runAsync(() => _pixels(painter));
        expect(bytes, isNotNull);
        signatures.add(Object.hashAll(bytes!));
        var filled = 0;
        for (var i = 3; i < bytes.length; i += 4) {
          if (bytes[i] > 175) filled++;
        }
        expect(filled, greaterThan(1700), reason: '$world / $page');
        for (final pixel in [0, 179, 180 * 155, 180 * 156 - 1]) {
          expect(bytes[pixel * 4 + 3], 0);
        }
      }
    }
    expect(signatures, hasLength(18));
  });

  testWidgets('入场动画不改变画幅，窄屏到大窗口保持比例', (t) async {
    for (final width in [140.0, 440.0]) {
      final initial = await _show(t, 0, 0, width, 0);
      final finished = await _show(t, 0, 0, width, 1);
      expect(finished.shouldRepaint(initial), isFalse);
      expect(
        t.getSize(find.byType(CustomPaint)).height,
        closeTo(width * 312 / 360, .1),
      );
      expect(t.takeException(), isNull);
    }
  });
}

Future<CustomPainter> _show(
  WidgetTester t,
  int world,
  int page,
  double width,
  double progress,
) async {
  await t.pumpWidget(
    Center(
      child: SizedBox(
        width: width,
        height: width,
        child: StoryVignette(world: world, page: page, progress: progress),
      ),
    ),
  );
  return t.widget<CustomPaint>(find.byType(CustomPaint)).painter!;
}

Future<Uint8List> _pixels(CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final depth = canvas.getSaveCount();
  painter.paint(canvas, const Size(180, 156));
  expect(canvas.getSaveCount(), depth);
  final picture = recorder.endRecording();
  final image = await picture.toImage(180, 156);
  final raw = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(raw!);
}
