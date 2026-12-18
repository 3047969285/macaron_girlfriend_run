@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_cues_web.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:web/web.dart' as web;

import 'support/detail_assets.dart';

const hz = 44100;
web.OfflineAudioContext graph() => web.OfflineAudioContext(1.toJS, 4096, hz);

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  group('低延迟', _startup);
  group('加载与解码', _decoding);
  test('伴奏独立于音效，缓冲超过四分之一秒后发声并跨小节循环，交接后淡出', _interlude);
  test('主动静音会取消尚未发声的伴奏', _silence);
  test('两张车票在浏览器解码并读完，翻页即停，重听沿用玩家音量', _tickets);
}

Future<void> _tickets() async {
  final run = RunStory(1, 4)..take(won: false);
  final scene = run.take(won: false)!;
  expect(scene.cards.first.text, contains('末班车开走了'));
  final asset = scene.recording(scene.runner, 0, null)!;
  expect(asset, 'audio/story/side_10c743af.mp3');
  final requests = <String>[];
  final mix = <bool>[];
  final context = web.OfflineAudioContext(1.toJS, 12 * hz, hz);
  final bank = createOfflineCueBank(
    context,
    cues: const [],
    loadAsset: (path) {
      requests.add(path);
      return rootBundle.load(path);
    },
  )..setVolumes(.5, 1);
  final voice = StoryVoice(mix.add, browser: bank as StoryCueBank);
  addTearDown(voice.dispose);
  await voice.play(asset, .5);
  expect(voice.value, isTrue);
  voice.stop();
  await voice.play(asset, .5);
  expect(requests, ['assets/$asset', 'assets/$asset']);
  final rendered = await context.startRendering().toDart;
  final samples = rendered.getChannelData(0).toDart;
  expect(samples.any((s) => s.abs() > .1), isTrue);
  expect(samples.every((s) => s.abs() < .5), isTrue);
  expect(samples.skip(9 * hz).any((s) => s.abs() > .04), isTrue);
  expect(samples.skip(11 * hz).every((s) => s.abs() < .001), isTrue);
  expect(mix, [true, false, true, false]);
  expect(voice.value, isFalse);
}

void _startup() {
  test('真实音频图：独白缓冲时仍有跑跳和道具声，已停用的片段不下载、不发声', _duringVoiceLoad);

  test('新增的短音和三音回声能在浏览器渲染出非静音采样', () async {
    for (final cue in [
      AudioCue.spring,
      AudioCue.shutter,
      AudioCue.surprise,
      AudioCue.combo,
      AudioCue.postcardDo,
      AudioCue.postcardMi,
      AudioCue.postcardSol,
    ]) {
      final context = graph();
      final bank = createOfflineCueBank(
        context,
        loadAsset: (_) async => throw StateError('unavailable'),
      )..setVolumes(.7, .6);
      await bank.warm();
      expect(bank.play(cue), isTrue, reason: cue.name);
      final rendered = await context.startRendering().toDart;
      expect(
        rendered.getChannelData(0).toDart.take(900).any((s) => s.abs() > .02),
        isTrue,
        reason: cue.name,
      );
    }
  });
}

Future<void> _duringVoiceLoad() async {
  final context = graph();
  final assets = Completer<ByteData>();
  final requests = <String>[];
  final cues = createOfflineCueBank(
    context,
    loadAsset: (name) {
      requests.add(name);
      return assets.future;
    },
    assetDeadline: const Duration(milliseconds: 100),
  )..setVolumes(0.7, 0.6);

  final warming = cues.warm();
  for (final cue in [
    AudioCue.power,
    AudioCue.vehicle,
    AudioCue.coin,
    AudioCue.jump,
  ]) {
    expect(cues.play(cue), isTrue, reason: cue.name);
  }
  for (final cue in [
    AudioCue.gum,
    AudioCue.mamba,
    AudioCue.march,
    AudioCue.kill,
  ]) {
    expect(cues.play(cue), isFalse, reason: cue.name);
  }
  expect(requests, isNotEmpty);
  expect(requests.where((path) => path.contains('meme_')), isEmpty);
  expect(assets.isCompleted, isFalse);
  final rendered = await context.startRendering().toDart;
  final samples = rendered.getChannelData(0).toDart;
  expect(samples.take(133).any((x) => x.abs() > 0.025), isTrue);
  // 网络永远不完成也不把 warm 留在 pending。
  await warming.timeout(const Duration(seconds: 2));
}

void _decoding() {
  test('真实解码：载入原片后保留指定起播时刻', () async {
    final context = graph();
    final clip = SynthWav.build([
      ...SynthWav.silence(2.75),
      ...List<double>.filled(hz ~/ 4, 0.3),
    ]);
    final cues = createOfflineCueBank(
      context,
      // 单独载入已归档的剪辑，验证有起播偏移的文件仍能正确解码。
      cues: const [AudioCue.kill],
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

Future<InterludeCueBank> _makeMusic(web.OfflineAudioContext context) async {
  final bank =
      createOfflineCueBank(
            context,
            loadAsset: (_) async => throw StateError('offline'),
          )
          as InterludeCueBank;
  bank.setVolumes(0, .65);
  await bank.warm();
  bank.startInterlude();
  return bank;
}

Future<void> _interlude() async {
  final context = web.OfflineAudioContext(1.toJS, 18 * hz, hz);
  final bank = await _makeMusic(context);
  final point = context.suspend(17).toDart;
  final result = context.startRendering().toDart;
  await point;
  expect(bank.interludePlaying, isTrue);
  bank.stopInterlude(fade: true);
  await context.resume().toDart;
  final samples = (await result).getChannelData(0).toDart;
  expect(samples.take(hz ~/ 5).every((x) => x == 0), isTrue);
  expect(samples.skip(hz ~/ 2).take(hz).any((x) => x.abs() > .02), isTrue);
  expect(
    samples.skip(hz * 16 + hz ~/ 2).take(hz ~/ 3).any((x) => x.abs() > .02),
    isTrue,
  );
  expect(samples.skip(hz * 17 + hz ~/ 2).every((x) => x == 0), isTrue);
  expect(bank.interludePlaying, isFalse);
}

Future<void> _silence() async {
  final context = web.OfflineAudioContext(1.toJS, hz, hz);
  final bank = await _makeMusic(context);
  bank.setVolumes(.6, 0);
  final samples = (await context.startRendering().toDart)
      .getChannelData(0)
      .toDart;
  expect(samples.every((x) => x == 0), isTrue);
  expect(bank.interludePlaying, isFalse);
}
