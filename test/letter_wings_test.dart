import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/letter_wings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('每首歌有自己的羽色，展开时双翼分居主角两侧', () async {
    final tones = <int>{};
    for (final theme in SongWorldTheme.values) {
      final wings = LetterWings(theme);
      final image = await _draw(wings.unfold, .38);
      tones.add(Object.hashAll(image));
      expect(_area(image, 34, 145), greaterThan(1100));
      expect(_area(image, 215, 326), greaterThan(1100));
      expect(_area(image, 168, 192), 0);
    }
    expect(tones, hasLength(SongWorldTheme.values.length));
  });

  test('落地花向外展开，羽翼与落花在动作结束时收净', () async {
    final wings = LetterWings(SongWorldTheme.firstLove);
    final early = await _draw(wings.impact, .06);
    final bloom = await _draw(wings.impact, .4);
    expect(_area(early, 0, 110), 0);
    expect(_area(bloom, 0, 110), greaterThan(60));
    expect(_area(bloom, 250, 360), greaterThan(60));
    for (final draw in [wings.unfold, wings.impact]) {
      for (final t in [0.0, 1.0, 1.1]) {
        expect(_area(await _draw(draw, t), 0, 360), 0);
      }
    }
  });
}

Future<Uint8List> _draw(
  void Function(Canvas, Offset, double) draw,
  double t,
) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final before = canvas.getSaveCount();
  draw(canvas, const Offset(180, 160), t);
  expect(canvas.getSaveCount(), before);
  final picture = recorder.endRecording();
  final image = await picture.toImage(360, 264);
  final bytes = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(bytes!);
}

int _area(Uint8List image, int start, int end) {
  var count = 0;
  for (var y = 0; y < 264; y++) {
    for (var x = start; x < end; x++) {
      if (image[(y * 360 + x) * 4 + 3] > 128) count++;
    }
  }
  return count;
}
