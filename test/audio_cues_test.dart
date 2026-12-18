import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingBank implements CueBank {
  final events = <String>[];
  final slowAsset = Completer<void>();
  final blocked = <AudioCue>{};
  double soundVolume = 0, musicVolume = 0;

  @override
  Future<void> warm() {
    events.add('warm');
    return slowAsset.future;
  }

  @override
  void setVolumes(double sound, double music) {
    soundVolume = sound;
    musicVolume = music;
  }

  @override
  void unlock() => events.add('unlock');

  @override
  bool play(AudioCue cue) {
    if (blocked.contains(cue)) return false;
    events.add(cue.name);
    return true;
  }

  @override
  void stopTheme() => events.add('stop');
}

late AudioService audio;
late _RecordingBank _bank;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_volume': 0.65,
      'music_volume': 0.35,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    _bank = _RecordingBank();
    audio = AudioService.forTesting(_bank);
  });

  group('实时触发', _immediateCues);
  group('音乐与音量', _music);
  testWidgets('两路人声交接只恢复一次，使用玩家刚刚调整的音乐音量', (t) async {
    audio.mixStoryVoice(true);
    await t.pump(const Duration(milliseconds: 150));
    audio.mixStoryVoice(true);
    audio.mixStoryVoice(false);
    await t.pump(const Duration(milliseconds: 600));
    expect(_bank.musicVolume, closeTo(.35 * .23, .0001));
    await SaveService.instance.setMusicVolume(.52);
    audio.mixStoryVoice(false);
    await t.pump(const Duration(milliseconds: 500));
    expect(_bank.musicVolume, .52);
    expect(_bank.soundVolume, .65);
  });
  testWidgets('人声淡入时压低歌曲，接话间隙不突响，读完回到玩家音量', (tester) async {
    audio.mixStoryVoice(true);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_bank.musicVolume, inExclusiveRange(.35 * .23, .35));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_bank.musicVolume, closeTo(.35 * .23, .0001));
    expect(_bank.soundVolume, .65);
    audio.mixStoryVoice(false);
    await tester.pump(const Duration(milliseconds: 100));
    audio.mixStoryVoice(true);
    await tester.pump(const Duration(milliseconds: 500));
    expect(_bank.musicVolume, closeTo(.35 * .23, .0001));
    audio.mixStoryVoice(false);
    await tester.pump(const Duration(milliseconds: 270));
    expect(_bank.musicVolume, inExclusiveRange(.35 * .23, .35));
    await tester.pump(const Duration(milliseconds: 150));
    expect(_bank.musicVolume, .35);
  });
  group('明信片', _postcard);
  group('合成音', _attack);
}

void _immediateCues() {
  test('慢素材仍在加载时，连续拾取在当前调用栈派发，不等下一帧', () {
    unawaited(audio.click());
    unawaited(audio.coin());
    unawaited(audio.powerUp());
    unawaited(audio.vehicle());
    unawaited(audio.powerUp());
    unawaited(audio.mambaOut());
    expect(_bank.events, [
      'warm',
      'unlock',
      'click',
      'coin',
      'power',
      'vehicle',
      'power',
      'mamba',
    ]);
    expect(_bank.slowAsset.isCompleted, isFalse);
    expect((_bank.soundVolume, _bank.musicVolume), (0.65, 0.35));
  });

  test('跳板、相机、惊喜盒、连击和音符即时播放，并遵守静音开关', () async {
    await audio.spring();
    await audio.checkpoint();
    audio.surprise();
    audio.combo();
    await audio.collectNote(AudioCue.postcardRe);
    expect(_bank.events.where((e) => e != 'warm' && e != 'unlock'), [
      'spring',
      'shutter',
      'surprise',
      'combo',
      'postcardRe',
    ]);
    await SaveService.instance.setSoundEnabled(false);
    final n = _bank.events.length;
    await audio.spring();
    await audio.checkpoint();
    audio.surprise();
    audio.combo();
    await audio.collectNote(AudioCue.postcardRe);
    expect(_bank.events, hasLength(n));
  });
}

void _music() {
  test('每帧同步不重启主题；切换后旧停止指令不误伤新主题', () {
    unawaited(audio.startTheme('march'));
    for (var i = 0; i < 60; i++) {
      unawaited(audio.startTheme('march'));
    }
    unawaited(audio.startTheme('gum'));
    unawaited(audio.stopTheme('march'));
    expect(audio.theme, 'gum');
    unawaited(audio.stopTheme());
    expect(audio.theme, isNull);
    expect(_bank.events, ['warm', 'march', 'stop', 'gum', 'stop']);
  });

  test('素材就绪不补响过期事件，同一段击杀声连击时不切碎', () async {
    _bank.blocked.addAll([AudioCue.mamba, AudioCue.kill, AudioCue.gum]);
    await audio.mambaOut();
    await audio.killSting();
    await audio.startTheme('gum');
    expect(audio.marchPlaying, isFalse);
    await audio.stopTheme();
    _bank.blocked.clear();
    _bank.slowAsset.complete();
    await Future<void>.delayed(Duration.zero);
    expect(_bank.events, ['warm']);
    await audio.killSting();
    await audio.killSting();
    expect(_bank.events, ['warm', 'kill']);
  });

  test('关闭音效后仍可播道具音乐，关闭音乐后仍可播拾取声', () async {
    await SaveService.instance.setSoundEnabled(false);
    await audio.powerUp();
    await audio.startTheme('gum');
    expect(_bank.events, ['warm', 'gum']);
    expect(_bank.soundVolume, 0);
    await SaveService.instance.setSoundEnabled(true);
    await SaveService.instance.setMusicEnabled(false);
    final next = _RecordingBank();
    final mutedMusic = AudioService.forTesting(next);
    await mutedMusic.vehicle();
    await mutedMusic.startTheme('march');
    expect(next.events, ['warm', 'vehicle']);
    expect(next.musicVolume, 0);
  });
}

void _postcard() {
  test('明信片顺序按下立即派发，不等原曲或慢素材，也不补响', () {
    final phrase = [
      AudioCue.postcardDo,
      AudioCue.postcardRe,
      AudioCue.postcardSol,
      AudioCue.postcardLa,
    ];
    for (final note in phrase) {
      expect(audio.auditionNote(note), isTrue);
    }
    expect(audio.auditionNote(AudioCue.power), isFalse);
    expect(_bank.slowAsset.isCompleted, isFalse);
    expect(_bank.events, [
      'warm',
      for (final note in phrase) ...['unlock', note.name],
    ]);
  });

  test('五个明信片音符各自是真实不同音高的短 PCM', () {
    final notes = AudioCue.values.where((cue) => cue.pitchHz != null).toList();
    expect(notes.length, 5);
    for (final note in notes) {
      final wav = note.synthesize!();
      final header = ByteData.sublistView(wav);
      final sampleRate = header.getUint32(24, Endian.little);
      final samples = Int16List.sublistView(wav, 44);
      final attack = samples.take(sampleRate * 3 ~/ 1000);
      expect(attack.any((sample) => sample.abs() >= 1024), isTrue);
      final peaks = {
        for (final candidate in notes)
          candidate: samples
              .take(sampleRate ~/ 4)
              .indexed
              .fold<double>(
                0,
                (sum, sample) =>
                    sum +
                    sample.$2 *
                        math.sin(
                          2 *
                              math.pi *
                              candidate.pitchHz! *
                              sample.$1 /
                              sampleRate,
                        ),
              )
              .abs(),
      };
      final strongest = peaks.entries.reduce(
        (a, b) => a.value > b.value ? a : b,
      );
      expect(strongest.key, note, reason: note.name);
    }
  });
}

void _attack() {
  test('道具短音 PCM 的前 3ms 内已有清晰起音，无静音前缀', () {
    for (final cue in [
      AudioCue.coin,
      AudioCue.power,
      AudioCue.vehicle,
      AudioCue.dash,
      AudioCue.spring,
      AudioCue.shutter,
      AudioCue.surprise,
      AudioCue.combo,
    ]) {
      final wav = cue.synthesize!();
      final header = ByteData.sublistView(wav);
      expect(header.getUint16(22, Endian.little), 1);
      expect(header.getUint16(34, Endian.little), 16);
      final sampleRate = header.getUint32(24, Endian.little);
      final attack = Int16List.sublistView(
        wav,
        44,
      ).take(sampleRate * 3 ~/ 1000);
      expect(
        attack.any((sample) => sample.abs() >= 1024),
        isTrue,
        reason: cue.name,
      );
    }
  });
}
