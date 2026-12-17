import 'dart:math' as math;
import 'dart:typed_data';

/// 原创八小节三拍子。用一组琴音叠出旋律、低音和分解和弦，不请求网络文件。
abstract final class SongInterlude {
  static const sampleRate = 16000;
  static const _eighth = 5400;
  static const _score = [
    ([41, 48, 57, 60, 64, 60], [76, 0, 72, 74, 76, 0]),
    ([43, 50, 59, 62, 64, 62], [74, 0, 0, 71, 67, 0]),
    ([40, 47, 55, 59, 62, 59], [71, 0, 74, 0, 79, 0]),
    ([45, 52, 60, 64, 67, 64], [76, 0, 0, 0, 72, 71]),
    ([38, 45, 53, 57, 60, 57], [69, 0, 72, 74, 76, 0]),
    ([43, 50, 55, 60, 59, 62], [79, 0, 0, 74, 71, 0]),
    ([36, 43, 52, 55, 59, 55], [72, 0, 76, 0, 74, 0]),
    ([40, 48, 55, 57, 60, 55], [72, 0, 0, 0, 67, 69]),
  ];

  static Float32List render() {
    final track = Float32List(_score.length * 6 * _eighth);
    final keys = <int, Float32List>{};
    void note(int pitch, int start, double gain) {
      final key = keys.putIfAbsent(pitch, () => _strike(pitch));
      var slot = start % track.length;
      // 最后一小节的余音越过循环边界，下一轮第一拍也有自然延音。
      for (var i = 0; i < key.length; i++) {
        track[slot] += gain * key[i];
        if (++slot == track.length) slot = 0;
      }
    }

    for (var bar = 0; bar < _score.length; bar++) {
      final (chord, tune) = _score[bar];
      for (var step = 0; step < 6; step++) {
        final start = (bar * 6 + step) * _eighth;
        note(chord[step], start, step == 0 ? .18 : .095);
        if (tune[step] == 0) continue;
        note(tune[step], start + 144, .245);
        note(tune[step], start + _eighth * 3 ~/ 2, .043);
      }
    }
    return track;
  }

  static Float32List _strike(int pitch) {
    final note = Float32List(sampleRate * 2);
    final frequency = 440 * math.pow(2, (pitch - 69) / 12);
    final step = 2 * math.pi * frequency / sampleRate;
    final decay = math.exp(-(pitch < 50 ? 1.85 : 2.65) / sampleRate);
    final cosine = math.cos(step);
    final sine = math.sin(step);
    var last = 0.0, wave = sine, envelope = 1.0;
    for (var i = 0; i < note.length; i++) {
      final next = 2 * cosine * wave - last;
      final attack = math.min(1.0, i / 128);
      final tail = math.min(1.0, (note.length - i) / 1400);
      final overtone = (next - last) * wave / sine;
      note[i] = attack * tail * envelope * (wave + .19 * envelope * overtone);
      envelope *= decay;
      last = wave;
      wave = next;
    }
    return note;
  }
}
