@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_cues_web.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';
import 'package:web/web.dart' as web;

void main() {
  const hz = 44100;
  web.OfflineAudioContext graph() => web.OfflineAudioContext(1.toJS, 4096, hz);

  test('真实音频图：原片卡住时，道具和主题仍在首批采样点发声', () async {
    final context = graph();
    final assets = Completer<ByteData>();
    final cues = createOfflineCueBank(
      context,
      loadAsset: (_) => assets.future,
      assetDeadline: const Duration(milliseconds: 100),
    )..setVolumes(0.7, 0.6);

    final warming = cues.warm();
    for (final cue in [
      AudioCue.power,
      AudioCue.vehicle,
      AudioCue.gum,
      AudioCue.mamba,
    ]) {
      expect(cues.play(cue), isTrue, reason: cue.name);
    }
    expect(assets.isCompleted, isFalse);
    final rendered = await context.startRendering().toDart;
    final samples = rendered.getChannelData(0).toDart;
    expect(samples.take(133).any((x) => x.abs() > 0.025), isTrue);
    // 网络永远不完成也不把 warm 留在 pending。
    await warming.timeout(const Duration(seconds: 2));
  });

  test('真实解码：载入原片后保留指定起播时刻', () async {
    final context = graph();
    final clip = SynthWav.build([
      ...SynthWav.silence(2.75),
      ...List<double>.filled(hz ~/ 4, 0.3),
    ]);
    final cues = createOfflineCueBank(
      context,
      loadAsset: (name) async {
        if (name.endsWith('/meme_gum.mp4')) return ByteData.sublistView(clip);
        throw StateError('asset unavailable');
      },
    );
    await cues.warm();
    expect(cues.play(AudioCue.kill), isTrue);
    final rendered = await context.startRendering().toDart;
    final samples = rendered.getChannelData(0).toDart;
    // 如果解码失败、未按 offset 起播或用了替代的踩怪声，不会得到这一段信号。
    expect(
      samples.sublist(32, 128).every((x) => (x - 0.3).abs() < 0.001),
      isTrue,
    );
  });
}
