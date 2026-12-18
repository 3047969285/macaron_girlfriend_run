@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/main.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web/web.dart' as web;

import 'support/memory_run.dart';

@JS('HTMLMediaElement.prototype')
external _Media get _media;

extension type _Media._(JSObject _) implements JSObject {
  external JSFunction play;
  external JSFunction pause;
}

@JS('Promise.resolve')
external JSPromise<JSAny?> _allowed();

@JS('Promise.reject')
external JSPromise<JSAny?> _denied(JSString error);

late web.HTMLMediaElement _lastElement;
bool _playing = false;
bool _blocked = false;
int _refusals = 0;
int _starts = 0;
int _pauses = 0;
final _audio = AudioService.instance;

// 只替换浏览器测试宿主的播放结果，保留网页播放器、存档和页面生命周期。
void _installPlayer() {
  final play = _media.play;
  final pause = _media.pause;
  addTearDown(() {
    _media.play = play;
    _media.pause = pause;
  });
  _media.play = ((web.HTMLMediaElement element) {
    _lastElement = element;
    if (_blocked) {
      _refusals++;
      return _denied('NotAllowedError'.toJS);
    }
    _starts++;
    _playing = true;
    return _allowed();
  }).toJSCaptureThis;
  _media.pause = (() {
    _pauses++;
    _playing = false;
  }).toJS;
}

void main() {
  setUpAll(_installPlayer);
  setUp(() async {
    _blocked = false;
    _refusals = 0;
    SharedPreferences.setMockInitialValues({
      'music_on': true,
      'sound_on': false,
      'haptic_on': false,
      'synced_lyrics_38053871': '[00:00.00]雨中老街',
    });
    await SaveService.instance.init();
  });

  test('初始静音可手动开启，原曲接管本地配乐，暂停时开启不会偷播', _musicToggle);
  test('人声期间音乐渐弱，浏览器意外暂停后接着播，主动暂停不抢播', _voiceMix);
  const phone = Size(844, 390);
  const desktop = Size(1624, 998);
  _playbackTest('首页直接开跑，关内读信不打断音乐，切回前台续播原曲', (t) => _runStory(t, phone));
  _scenario('退出确认框继续玩，纸鸟切后台后恢复原曲', phone, _afterExit);
  _scenario('自动恢复被拒后，电脑按方向键可重新起播', desktop, _keyboard);
  _scenario('手机用触控按键恢复受阻曲目，手动暂停时不自动续播', phone, _touch);
}

void _scenario(
  String name,
  Size size,
  Future<void> Function(WidgetTester, MacaronGame) exercise,
) {
  _playbackTest(name, (t) async {
    final game = await _open(t, size);
    await exercise(t, game);
  });
}

void _playbackTest(String name, WidgetTesterCallback exercise) {
  testWidgets(name, (t) async {
    // 浏览器批量运行时，测试页可能在隐藏的标签中加载。明确从前台开始这次切换。
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    try {
      await exercise(t);
      expect(_audio.currentSong, 0);
      expect(_audio.currentSongPosition, isNotNull);
      expect(_playing, isTrue);
    } finally {
      // 单例的播放与存档队列跨页面共享。离开时让队列在真实时钟中收尾，
      // 避免下一例的恢复请求被排到已经销毁的测试时钟上。
      await t.runAsync(() async {
        unawaited(_audio.stopBgm());
      });
      await _frame(t);
      await t.pumpWidget(const SizedBox.shrink());
      // 音效已关闭，两个道具主题依次解码，分别有四秒超时。
      await t.pump(const Duration(seconds: 8));
    }
  });
}

// 依次推进暂停存档、恢复、浏览器拒播、手势重试及 Promise 完成后的状态同步。
Future<void> _frame(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pump();
  }
  await t.pump(const Duration(milliseconds: 350));
}

void _viewport(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Future<void> _runStory(WidgetTester t, Size size) async {
  _viewport(t, size);
  await t.pumpWidget(
    const MaterialApp(builder: macaronAppShell, home: HomePage()),
  );
  await _frame(t);
  await t.tap(find.text('经典跑酷'));
  await _frame(t);
  expect(find.byType(PlayPage), findsOneWidget);
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(game.levelReady, isTrue);
  expect(_audio.currentSong, 0);
  expect(_playing, isTrue);
  final before = (_starts, _pauses);
  await _frame(t);
  expect(find.byType(MemoryScene), findsNothing);
  final start = game.player.x;
  game.pauseEngine();
  await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
  try {
    for (var i = 0; i < 540 && !game.userPaused; i++) {
      game.update(1 / 60);
      if (i % 12 == 0) await t.pump();
    }
  } finally {
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  }
  await _frame(t);
  expect(game.player.x, greaterThan(start));
  expect(find.byType(MemoryScene), findsOneWidget);
  expect((_starts, _pauses), before);
  expect(_playing, isTrue);
  await _background(t);
  expect(game.userPaused, isTrue);
  expect(_playing, isTrue);
  expect(find.byType(MemoryScene), findsOneWidget);
  await readMemories(t);
  expect(game.userPaused, isFalse);
  expect((_starts, _pauses), (before.$1 + 1, before.$2 + 1));
}

Future<MacaronGame> _open(WidgetTester t, Size size) async {
  _viewport(t, size);
  await t.pumpWidget(
    const MaterialApp(
      builder: macaronAppShell,
      home: PlayPage(worldIndex: 0, levelIndex: 0),
    ),
  );
  await _frame(t);
  final game = t
      .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
      .game!;
  expect(game.levelReady, isTrue);
  expect(_audio.currentSongPosition, isNotNull);
  expect(_playing, isTrue);
  return game;
}

Future<void> _background(WidgetTester t, {bool long = false}) async {
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  expect(_playing, isFalse, reason: '后台页可能冻结，不能等下一帧才停歌');
  await t.pump();
  expect(_playing, isFalse);
  if (long) {
    // 与暂停页一样，Stopwatch 记录真实离开时间。
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2100)),
    );
  }
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _frame(t);
}

Future<void> _afterExit(WidgetTester t, MacaronGame game) async {
  await _background(t, long: true);
  expect(game.userPaused, isTrue);
  await t.tap(find.text('退出选关'));
  await _frame(t);
  await t.tap(find.text('继续玩'));
  await _frame(t);
  expect(game.userPaused, isFalse);
  expect(_playing, isTrue);
  await t.tap(find.textContaining('纸鸟').first);
  await _frame(t);
  expect(find.byKey(const ValueKey('flight-paper')), findsOneWidget);
  expect(game.userPaused, isTrue);
  expect(_playing, isTrue);
  await _background(t);
  expect(_playing, isTrue, reason: '仍在纸鸟时应恢复音乐');
  expect(game.userPaused, isTrue);
  await t.tap(find.byTooltip('返回跑酷'));
  await _frame(t);
  expect(game.userPaused, isFalse);
}

Future<void> _denyResume(WidgetTester t, MacaronGame game) async {
  _blocked = true;
  await _background(t);
  expect(game.userPaused, isFalse);
  expect(_refusals, isPositive);
  expect(_audio.musicNeedsTap, isTrue);
  expect(_playing, isFalse);
  _blocked = false;
}

Future<void> _keyboard(WidgetTester t, MacaronGame game) async {
  await _denyResume(t, game);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await _frame(t);
  expect(_playing, isTrue, reason: '方向键应重新发起播放');
  expect(_audio.musicNeedsTap, isFalse);
}

Future<void> _touch(WidgetTester t, MacaronGame game) async {
  await t.tapAt(const Offset(326, 170));
  await _frame(t);
  await _denyResume(t, game);
  await t.tap(find.text('跳').hitTestable());
  await _frame(t);
  expect(_playing, isTrue);
  expect(_audio.musicNeedsTap, isFalse);
  await t.tap(find.byTooltip('暂停'));
  await _frame(t);
  expect(game.userPaused, isTrue);
  expect(_playing, isFalse);
  await _background(t);
  expect(_playing, isFalse);
  expect(game.userPaused, isTrue);
  await t.tap(find.text('继续'));
  await _frame(t);
  expect(game.userPaused, isFalse);
}

class _DialogueBank extends _MusicBank implements StoryCueBank {
  late VoidCallback finish;

  @override
  Future<StartRecording> prepareRecording(String asset) async {
    return (onEnded) {
      finish = onEnded;
      return () {};
    };
  }
}

Future<void> _voiceMix() async {
  final bank = _DialogueBank();
  final audio = AudioService.forTesting(bank);
  final voice = audio.createStoryVoice();
  addTearDown(() => audio.stopBgm());
  addTearDown(voice.dispose);
  await SaveService.instance.setMusicVolume(.6);
  await SaveService.instance.setSoundEnabled(true);
  await audio.startBgm();
  final song = _lastElement;
  expect(_playing, isTrue);
  await voice.play('dialogue.mp3', .8);
  await Future<void>.delayed(const Duration(milliseconds: 200));
  expect(song.volume, closeTo(.6 * .23, .001));
  _playing = false;
  song.dispatchEvent(web.Event('pause'));
  bank.finish();
  await Future<void>.delayed(const Duration(milliseconds: 620));
  expect(_playing, isTrue, reason: '配音结束后无需再点一次屏幕');
  expect(_lastElement, same(song));
  expect(song.volume, closeTo(.6, .001));
  await voice.play('next.mp3', .8);
  await audio.pauseBgm();
  bank.finish();
  await Future<void>.delayed(const Duration(milliseconds: 620));
  expect(_playing, isFalse);
}

class _MusicBank implements InterludeCueBank {
  @override
  bool contextReady = false;
  @override
  bool interludePlaying = false;
  int handovers = 0;

  @override
  Future<void> warm() async {}
  @override
  void unlock() => contextReady = true;
  @override
  void setVolumes(double sound, double music) {
    if (music == 0) stopInterlude();
  }

  @override
  bool play(AudioCue cue) => false;
  @override
  void stopTheme() {}
  @override
  void startInterlude() => interludePlaying = true;
  @override
  void stopInterlude({bool fade = false}) {
    if (fade && interludePlaying) handovers++;
    interludePlaying = false;
  }
}

Future<void> _musicToggle() async {
  final save = SaveService.instance;
  await save.setMusicEnabled(false);
  await save.setMusicVolume(0);
  final bank = _MusicBank();
  final service = AudioService.forTesting(bank);
  addTearDown(() => service.stopBgm());
  final initial = _starts;
  await service.startBgm();
  await service.unlockAudio();
  expect(service.musicMuted, isTrue);
  expect(_starts, initial);
  _blocked = true;
  await service.enableMusicFromGesture();
  await Future<void>.delayed(Duration.zero);
  expect(service.musicMuted, isFalse);
  expect(save.musicVolume, .42);
  expect(service.musicNeedsTap, isTrue);
  expect(service.localMusicPlaying, isTrue);
  expect(service.musicBuffering, isTrue);
  await service.muteMusic();
  expect(service.localMusicPlaying, isFalse);
  expect(save.musicVolume, .42);

  _blocked = false;
  await service.enableMusicFromGesture();
  await Future<void>.delayed(Duration.zero);
  expect(service.localMusicPlaying, isFalse);
  expect(service.musicBuffering, isFalse);
  expect(bank.handovers, 1);
  expect(_lastElement.muted, isFalse);
  expect(_lastElement.volume, closeTo(.42, .001));
  expect(_playing, isTrue);
  await save.setMusicVolume(.27);
  await service.applyVolumes();
  await service.muteMusic();
  expect(_playing, isFalse);
  expect(_lastElement.muted, isTrue);
  expect(save.musicVolume, .27);
  await service.pauseBgm();
  await service.enableMusicFromGesture();
  expect(save.musicVolume, .27);
  expect(_playing, isFalse);
  await service.resumeBgm();
  expect(_playing, isTrue);
  expect(_lastElement.muted, isFalse);
  expect(_lastElement.volume, closeTo(.27, .001));
}
