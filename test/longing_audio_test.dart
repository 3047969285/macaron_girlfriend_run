import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/detail_assets.dart';

class _VoiceBank implements VoiceCueBank {
  final played = <AudioCue>[];
  int stops = 0;

  @override
  Future<void> warm() async {}

  @override
  void unlock() {}

  @override
  void setVolumes(double sound, double music) {}

  @override
  bool play(AudioCue cue) {
    played.add(cue);
    return true;
  }

  @override
  void stopVoice() => stops++;

  @override
  void stopTheme() => played.clear();
}

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  late _VoiceBank bank;
  late AudioService audio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveService.instance.init();
    bank = _VoiceBank();
    audio = AudioService.forTesting(bank);
  });

  test('三位跑者说自己的台词，正在播放的主题保持不变', () async {
    await audio.startTheme('march');
    audio.longing(PlayerRole.girlfriend);
    audio.longing(PlayerRole.boyfriend);
    audio.longing(PlayerRole.lumei);
    expect(bank.played, [
      AudioCue.march,
      AudioCue.girlfriendVoice,
      AudioCue.boyfriendVoice,
      AudioCue.lumeiVoice,
    ]);
    expect(audio.theme, 'march');
  });

  test('台词服从音效开关，暂停和退出时切断，不依赖背景音乐', () async {
    await SaveService.instance.setSoundEnabled(false);
    audio.longing(PlayerRole.boyfriend);
    expect(bank.played, isEmpty);
    await SaveService.instance.setSoundEnabled(true);
    await SaveService.instance.setMusicEnabled(false);
    audio.longing(PlayerRole.lumei);
    expect(bank.played, [AudioCue.lumeiVoice]);
    _stubPlatformPlayer();
    await audio.pauseBgm();
    expect(bank.stops, 1);
    await audio.stopBgm();
    expect(bank.stops, 2);
  });

  test('角色独白都随包分发，PCM 有效、内容不同且保留余量', _checkClips);
}

// 暂停会惰性初始化原生歌曲播放器，VM 测试没有对应的系统插件。
void _stubPlatformPlayer() {
  final host =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = 'xyz.luan/audioplayers';
  for (final route in [channel, '$channel.global', '$channel.global/events']) {
    host.setMockMethodCallHandler(MethodChannel(route), (call) async {
      if (call.method == 'create') {
        final id = call.arguments['playerId'];
        host.setMockMethodCallHandler(
          MethodChannel('$channel/events/$id'),
          (_) async => null,
        );
      }
      return null;
    });
  }
}

Future<void> _checkClips() async {
  final clips = AudioCue.values.where((cue) => cue.spoken);
  expect(clips.length, PlayerRole.values.length);
  final distinct = <int>{};
  for (final clip in clips) {
    expect(clip.loop, isFalse);
    expect(clip.synthesize!().length, greaterThan(44));
    final wave = await rootBundle.load('assets/${clip.asset}');
    expect(wave.getUint32(0), 0x52494646);
    expect(wave.getUint32(8), 0x57415645);
    expect(wave.getUint16(20, Endian.little), 1);
    expect(wave.getUint16(22, Endian.little), 1);
    expect(wave.getUint16(34, Endian.little), 16);
    final hz = wave.getUint32(24, Endian.little);
    final pcm = Int16List.sublistView(wave, 44);
    expect(pcm.length / hz, inInclusiveRange(2.0, 3.0));
    var sum = 0;
    var peak = 0;
    for (final s in pcm) {
      sum += s.abs();
      if (peak < s.abs()) peak = s.abs();
    }
    expect(peak, inInclusiveRange(12000, 31000));
    expect(sum / pcm.length, greaterThan(600));
    distinct.add(Object.hashAll(pcm));
  }
  expect(distinct, hasLength(clips.length));
}
