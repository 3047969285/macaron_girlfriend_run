import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/browser_song_interlude.dart';

void main() {
  test('本地八小节配乐超过十六秒，每半秒有旋律，不削波，循环接缝平滑', () {
    final track = SongInterlude.render();
    expect(track.length, greaterThan(16 * SongInterlude.sampleRate));
    expect(track.every((x) => x.isFinite && x.abs() < .98), isTrue);
    expect((track.last - track.first).abs(), lessThan(.05));
    const size = SongInterlude.sampleRate ~/ 2;
    for (var i = 0; i + size <= track.length; i += size) {
      final part = track.sublist(i, i + size);
      final power = part.fold<double>(0, (sum, x) => sum + x * x) / size;
      expect(power, greaterThan(.001), reason: '第 ${i ~/ size} 段');
    }
  });
}
