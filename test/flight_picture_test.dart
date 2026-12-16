import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/ui/flight_picture.dart';
import 'package:macaron_girlfriend_run/ui/paper_route.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('画布变化后纸鸟、倒影和主目标仍然对齐，已收集的半心消失', () async {
    final route = PaperRoute(0, 0);
    addTearDown(route.dispose);
    final painter = FlightPicture(route, SongWorldTheme.firstLove);
    for (final size in [const Size(568, 230), const Size(1624, 998)]) {
      final mark = route.marks.first;
      mark.taken = false;
      final pixels = await _render(painter, size);
      final mirror = Offset(route.bird.dx, 1 - route.bird.dy);
      final bird = _coverage(pixels, size, route.bird);
      final reflected = _coverage(pixels, size, mirror);
      expect(reflected, greaterThan(18));
      expect(bird, greaterThan(reflected));
      expect(_coverage(pixels, size, mark.at), greaterThan(60));
      mark.taken = true;
      final cleared = await _render(painter, size);
      expect(_coverage(cleared, size, mark.at), 0);
    }
  });

  test('绘制起飞轨迹、闪光和墨渍反馈不改变纸鸟位置与收集数', () async {
    final route = PaperRoute(0, 0);
    addTearDown(route.dispose);
    route.draw(const Offset(.5, .4));
    route.launch();
    for (var i = 0; i < 33; i++) {
      route.advance(.05);
    }
    final painter = FlightPicture(route, SongWorldTheme.firstLove);
    final before = (route.bird, route.hearts, route.stars, route.trail.length);
    const size = Size(844, 390);
    route.flash = .72;
    route.hurt = false;
    final lit = await _render(painter, size);
    route.hurt = true;
    final dark = await _render(painter, size);
    expect(Object.hashAll(lit), isNot(Object.hashAll(dark)));
    expect((route.bird, route.hearts, route.stars, route.trail.length), before);
  });
}

Future<Uint8List> _render(FlightPicture painter, Size size) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final before = canvas.getSaveCount();
  painter.paint(canvas, size);
  expect(canvas.getSaveCount(), before);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final bytes = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(bytes!);
}

int _coverage(Uint8List pixels, Size size, Offset center) {
  final x = (center.dx * size.width).round();
  final y = (center.dy * size.height).round();
  var count = 0;
  for (var i = y - 13; i <= y + 13; i++) {
    for (var j = x - 13; j <= x + 13; j++) {
      if (pixels[(i * size.width.toInt() + j) * 4 + 3] > 130) count++;
    }
  }
  return count;
}
