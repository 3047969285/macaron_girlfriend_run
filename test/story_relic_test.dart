import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/render/story_relic.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('66 关均有清晰实物、透明四角，绘制不改变相机', () async {
    for (var world = 0; world < 6; world++) {
      for (var level = 0; level < 11; level++) {
        final relic = StoryRelic(world, level);
        final pixels = await _render(relic);
        expect(_opaque(pixels), greaterThan(550), reason: '$world / $level');
        for (final i in [0, 99, 8900, 8999]) {
          expect(pixels[i * 4 + 3], 0);
        }
      }
    }
  });

  test('黄伞随接近撑开，画幅可缩放，重新等候后回到起始状态', () async {
    final relic = StoryRelic(0, 1);
    final waiting = await _render(relic, reveal: 0);
    final opening = await _render(relic, reveal: .45);
    final open = await _render(relic);
    final small = await _render(relic, width: 50);
    expect(_opaque(waiting), lessThan(_opaque(open)));
    expect(_opaque(small), closeTo(_opaque(open) / 4, 100));
    expect(opening, isNot(equals(open)));
    expect(await _render(relic, reveal: 0), orderedEquals(waiting));
  });

  test('首关合照有空缺，终章点亮后右侧出现蓝衣人', () async {
    final start = await _render(StoryRelic(0, 0));
    final end = await _render(StoryRelic(5, 10));
    final i = (42 * 100 + 57) * 4;
    expect(start[i], greaterThan(start[i + 2]));
    expect(end[i + 2], greaterThan(end[i]));
  });

  test('额外挑战、无效关卡和无效画幅不绘制线索', () async {
    for (final (w, l) in [(6, 0), (0, 11), (-1, 0), (2, -1)]) {
      expect(_opaque(await _render(StoryRelic(w, l))), 0);
    }
    for (final width in [0.0, -1.0, double.nan, double.infinity]) {
      expect(_opaque(await _render(StoryRelic(0, 0), width: width)), 0);
    }
  });
}

int _opaque(Uint8List pixels) {
  var count = 0;
  for (var i = 3; i < pixels.length; i += 4) {
    if (pixels[i] > 180) count++;
  }
  return count;
}

Future<Uint8List> _render(
  StoryRelic relic, {
  double width = 100,
  double reveal = 1,
}) async {
  final rec = PictureRecorder();
  final c = Canvas(rec)..translate(50, 45);
  final transform = c.getTransform();
  final depth = c.getSaveCount();
  relic.paint(c, width: width, seconds: 1, reveal: reveal);
  expect(c.getSaveCount(), depth);
  expect(c.getTransform(), orderedEquals(transform));
  final picture = rec.endRecording();
  final image = await picture.toImage(100, 90);
  final pixels = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(pixels!);
}
