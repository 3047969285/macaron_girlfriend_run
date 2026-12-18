@TestOn('vm')
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_cues_native.dart';

import 'support/audio_player_stub.dart';

class _MissingAssets extends AudioCache {
  @override
  Future<String> loadPath(String fileName) async => throw StateError(fileName);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('合成音和素材丢失时的备用声道都把 WAV 格式传给原生播放器', () async {
    final cache = AudioCache.instance;
    final platform = debugDefaultTargetPlatformOverride;
    addTearDown(() {
      AudioCache.instance = cache;
      debugDefaultTargetPlatformOverride = platform;
    });
    // 用字节通道核对实际音频和类型，避免依赖测试机的临时目录插件。
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AudioCache.instance = _MissingAssets();
    final formats = <String?>[];
    final headers = <String>[];
    stubPlatformPlayer(
      onCall: (call) {
        if (call.method != 'setSourceBytes') return;
        formats.add(call.arguments['mimeType'] as String?);
        final bytes = call.arguments['bytes'] as Uint8List;
        headers.add(String.fromCharCodes(bytes, 8, 12));
      },
    );

    final bank = createCueBank();
    await bank.warm();
    const muted = {AudioCue.gum, AudioCue.mamba, AudioCue.march, AudioCue.kill};
    final expected = AudioCue.values
        .where((cue) => !muted.contains(cue) && cue.synthesize != null)
        .fold<int>(0, (count, cue) => count + cue.voices);
    expect(formats, hasLength(expected));
    expect(formats, everyElement('audio/wav'));
    expect(headers, everyElement('WAVE'));
    expect(bank.play(AudioCue.jump), isTrue);
    expect(bank.play(AudioCue.coin), isTrue);
    expect(bank.play(AudioCue.girlfriendVoice), isTrue);
    for (final cue in muted) {
      expect(bank.play(cue), isFalse, reason: cue.name);
    }
  });
}
