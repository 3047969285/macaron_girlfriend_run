import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_cues_native.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/data/audio_cues_web.dart';
import 'package:macaron_girlfriend_run/data/browser_song.dart';
import 'package:macaron_girlfriend_run/data/browser_song_stub.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/data/browser_song_web.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_music_controller.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';

/// 歌曲与预热的道具声道独立，短音不等待音乐或网络。
class AudioService {
  AudioService._(this._effects);
  static final AudioService instance = AudioService._(createCueBank());

  @visibleForTesting
  AudioService.forTesting(CueBank effects) : this._(effects);

  /// 用户提供的歌曲，每个世界配一首（世界 0–8 → 下标）。
  static const List<({String title, String asset})> songs = [
    (title: '素颜', asset: 'audio/bgm_suyan.mp3'),
    (title: '身骑白马', asset: 'audio/bgm_shenqibaima.mp3'),
    (title: '谁', asset: 'audio/bgm_shui.mp3'),
    (title: '静悄悄', asset: 'audio/bgm_jingqiaoqiao.mp3'),
    (title: '5点20AM', asset: 'audio/bgm_5am20.mp3'),
    (title: 'Lost', asset: 'audio/bgm_lost.mp3'),
  ];

  /// 某个世界普通关配的歌名。
  static String songTitleFor(int worldIndex) =>
      songs[SongProfile.worldSongs[worldIndex.clamp(0, 8).toInt()]].title;

  late final AudioPlayer _bgm = AudioPlayer();
  final Object _defaultOwner = Object();
  late final BrowserSongPlayer? _browserSong = createBrowserSongPlayer(
    songs.map((song) => song.asset).toList(growable: false),
    (position) => _music.onPosition(position),
    () => unawaited(_music.onComplete()),
    () => _music.interrupted(),
    () => unawaited(_music.retry()),
    onBuffering: (waiting) => _syncInterlude(fade: !waiting),
    mixer: _effects,
    onMediaPause: () {
      _music.mediaPaused();
      _resumeAfterVoice = _speakers > 0 || _storyFade?.isActive == true;
    },
  );
  late final SongMusicController _music = SongMusicController(
    player: _browserSong ?? _AudioSongPlayer(_bgm, init),
    readPosition: SaveService.instance.songPosition,
    writePosition: SaveService.instance.setSongPosition,
    enabled: () => !musicMuted,
  );
  final CueBank _effects;
  bool _effectsStarted = false;
  bool _ready = false;
  Future<void>? _initTask;
  double? _nativeBgmVolume;

  bool get soundOn => SaveService.instance.soundEnabled;
  bool get musicOn => SaveService.instance.musicEnabled;
  bool get musicMuted => !musicOn || SaveService.instance.musicVolume <= 0;
  bool get _wantsSong => !musicMuted && !marchPlaying && _music.wantsPlayback;
  bool get musicBuffering => _browserSong?.buffering == true && _wantsSong;
  bool get localMusicPlaying => _interlude?.interludePlaying == true;
  bool get musicNeedsTap {
    final player = _browserSong;
    if (player == null || !_wantsSong) return false;
    return (!player.starting && _music.needsRetry) ||
        (player.buffering && _interlude?.contextReady == false);
  }

  InterludeCueBank? get _interlude => switch (_effects) {
    final InterludeCueBank bank => bank,
    _ => null,
  };

  void _syncInterlude({bool fade = false}) {
    final bank = _interlude;
    if (bank == null) return;
    if (!musicBuffering) {
      bank.stopInterlude(fade: fade);
      return;
    }
    _warmEffects();
    bank.startInterlude();
  }

  bool get hapticOn => SaveService.instance.hapticEnabled;

  /// 初始化合成音频缓存与音效池
  Future<void> init() async {
    if (_ready) {
      return;
    }
    final activeTask = _initTask;
    if (activeTask != null) {
      await activeTask;
      return;
    }
    final task = _initialize();
    _initTask = task;
    try {
      await task;
    } catch (_) {
      _initTask = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    if (_browserSong == null) {
      try {
        await AudioPlayer.global.setAudioContext(
          AudioContextConfig(
            focus: AudioContextConfigFocus.mixWithOthers,
          ).build(),
        );
      } catch (_) {}
    }
    _warmEffects();
    if (_browserSong == null) {
      await _bgm.setReleaseMode(ReleaseMode.stop);
      _bgm.onPositionChanged.listen(_music.onPosition);
      _bgm.onPlayerComplete.listen((_) => unawaited(_music.onComplete()));
    }
    await applyVolumes();
    _ready = true;
  }

  void _warmEffects() {
    if (_effectsStarted) return;
    _effectsStarted = true;
    _syncEffectVolumes();
    // 逐个声道就绪即可使用，不让慢速素材拦住短音或游戏入口。
    unawaited(_effects.warm().catchError((Object _) {}));
  }

  final _heard = <String>{};

  void prepareLines(Iterable<String?> assets) {
    if (!soundOn || SaveService.instance.soundVolume <= 0) return;
    if (_effects case final RecordingWarmup bank) {
      for (final asset in assets.whereType<String>()) {
        bank.prefetch(asset);
      }
    }
  }

  StoryVoice createStoryVoice() => StoryVoice(
    mixStoryVoice,
    heard: _heard,
    browser: _effects is StoryCueBank ? _effects : null,
  );

  Timer? _storyFade;
  double _storyGain = 1;
  int _speakers = 0;
  bool _resumeAfterVoice = false;

  double get _songLevel {
    if (!musicOn) return 0;
    final volume = SaveService.instance.musicVolume;
    return volume * _storyGain;
  }

  void mixStoryVoice(bool speaking) {
    if (speaking) {
      if (++_speakers > 1) return;
    } else if (_speakers == 0 || --_speakers > 0) {
      return;
    }
    _storyFade?.cancel();
    final start = _storyGain;
    final target = speaking ? .23 : 1.0;
    if (start == target && !_resumeAfterVoice) return;
    // 第一声前轻轻淡下。翻页间留出短暂停顿，避免每换一句歌声就猛地抬头。
    final delay = speaking ? 0 : 4;
    final steps = speaking ? 4 : 10;
    _storyFade = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      final step = timer.tick - delay;
      if (step <= 0) return;
      if (step >= steps) timer.cancel();
      _storyGain = step >= steps
          ? target
          : start + (target - start) * step / steps;
      unawaited(applyVolumes().catchError((Object _) {}));
      if (!speaking && step >= steps && _resumeAfterVoice) {
        _resumeAfterVoice = false;
        if (_wantsSong &&
            _music.needsRetry &&
            _browserSong?.starting == false) {
          unawaited(_music.retry());
        }
      }
    });
  }

  void _syncEffectVolumes() {
    _effects.setVolumes(
      soundOn ? SaveService.instance.soundVolume : 0,
      _songLevel,
    );
  }

  /// 按存档音量刷新播放器
  Future<void> applyVolumes() async {
    _syncEffectVolumes();
    final bgmVolume = _songLevel;
    final browser = _browserSong;
    if (browser != null) {
      // 浏览器可因媒体中断自行改变状态，每次显式恢复都重新同步 muted 和音量。
      browser.setVolume(bgmVolume);
    } else if (_nativeBgmVolume != bgmVolume) {
      _nativeBgmVolume = bgmVolume;
      try {
        await _bgm.setVolume(bgmVolume);
      } catch (_) {
        _nativeBgmVolume = null;
        rethrow;
      }
    }
    _syncInterlude();
  }

  Object? _owner;

  /// 只在已确定进入关卡的原始手势里调用，随后由游戏页接管同一次播放。
  void prepareBgmFromGesture(int worldIndex) {
    if (musicMuted || _browserSong == null) return;
    _warmEffects();
    _effects.unlock();
    unawaited(_startSong(worldIndex, _defaultOwner, fromGesture: true));
  }

  /// 保留音量、关卡归属与进度，静音不清空正在玩的歌曲。
  Future<void> muteMusic() async {
    final save = SaveService.instance.setMusicEnabled(false);
    _interruptSongStart();
    await Future.wait([save, applyVolumes(), stopTheme(), _music.silence()]);
  }

  /// 仅供用户主动点击「开启音乐」调用，普通游戏操作不能更改静音偏好。
  Future<void> enableMusicFromGesture() async {
    final save = SaveService.instance;
    final updates = [
      if (!save.musicEnabled) save.setMusicEnabled(true),
      if (save.musicVolume <= 0) save.setMusicVolume(.42),
    ];
    _warmEffects();
    _effects.unlock();
    // 首次 await 前恢复音量并派发播放，慢存储、弱网都不占用这次点击。
    updates.add(applyVolumes());
    if (_browserSong?.starting != true) {
      unawaited(_music.retry(fromGesture: _browserSong != null));
    }
    await Future.wait(updates);
  }

  Future<void> startBgm({
    int worldIndex = 0,
    int levelIndex = 0,
    bool boss = false,
    Object? owner,
    bool rememberPosition = true,
  }) => _startSong(
    worldIndex,
    owner ?? _defaultOwner,
    rememberPosition: rememberPosition,
  );

  Future<void> _startSong(
    int worldIndex,
    Object nextOwner, {
    bool rememberPosition = true,
    bool fromGesture = false,
  }) {
    _unlockPending = true;
    if (_music.currentSong != SongProfile.songIndexOf(worldIndex)) {
      _interruptSongStart();
    }
    if (!identical(nextOwner, _owner)) {
      stopFinale();
      unawaited(stopTheme());
    }
    _owner = nextOwner;
    _syncEffectVolumes();
    _browserSong?.setVolume(_songLevel);
    return _music.start(
      worldIndex,
      nextOwner,
      rememberPosition: rememberPosition,
      fromGesture: fromGesture && _browserSong != null,
    );
  }

  Future<void> stopBgm({Object? owner}) {
    if (owner == null || identical(owner, _owner)) {
      _storyFade?.cancel();
      _storyGain = 1;
      _interruptSongStart();
      _owner = null;
      stopFinale();
      unawaited(stopTheme());
    }
    return _music.leave(owner);
  }

  String? _theme;
  bool get marchPlaying => _theme != null;
  int? get currentSong => marchPlaying ? null : _music.currentSong;
  Duration? get currentSongPosition =>
      marchPlaying ? null : _music.currentPosition;
  String? get theme => _theme;

  /// 同一主题在每帧同步时不重播。切换时先撤掉旧主题，不排队等资源。
  Future<void> startTheme(String kind) async {
    if (_theme == kind) return;
    if (_theme != null) unawaited(stopTheme());
    if (!musicOn) return;
    _warmEffects();
    if (_effects.play(kind == 'gum' ? AudioCue.gum : AudioCue.march)) {
      _theme = kind;
      _syncInterlude();
    }
  }

  Future<void> stopTheme([String? kind]) async {
    if (_theme == null || (kind != null && kind != _theme)) return;
    _theme = null;
    _effects.stopTheme();
    _syncInterlude();
  }

  /// 一局只在首次施放时轻声念出暗号，后续用相同节奏的琴声回应。
  bool longing(PlayerRole role, {bool reprise = false}) {
    final speak = !reprise && SaveService.instance.loveVoiceEnabled;
    return _playFx(speak ? AudioCue.voiceOf(role) : AudioCue.blossom) && speak;
  }

  void previewFinale(PlayerRole role) {
    if (!soundOn) return;
    _warmEffects();
    _effects.unlock();
    longing(role);
  }

  void stopFinale() {
    if (_effects case final VoiceCueBank bank) bank.stopVoice();
  }

  Future<void> mambaOut() async {
    _playFx(AudioCue.mamba);
  }

  DateTime _killStingAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// 怪物连击只播一次台词，播放结束后再留 600ms 空隙。
  Future<void> killSting() async {
    if (!soundOn) return;
    final now = DateTime.now();
    final gap = AudioCue.kill.length! + const Duration(milliseconds: 600);
    if (now.difference(_killStingAt) < gap) return;
    if (_playFx(AudioCue.kill)) _killStingAt = now;
  }

  // 暂停不能排在仍等网络的 play() 后面。只中断未完成的网页播放，
  // 已起播的歌曲仍由控制器按顺序暂停和保存进度。
  void _interruptSongStart() {
    final browser = _browserSong;
    if (browser == null) return;
    _interlude?.stopInterlude();
    if (browser.starting || browser.buffering) unawaited(browser.pause());
  }

  Future<void> pauseBgm() {
    stopFinale();
    _interruptSongStart();
    unawaited(stopTheme());
    return _music.pause();
  }

  Future<void> resumeBgm() => _music.resume(fromGesture: _browserSong != null);

  /// 每首曲子开始后，等待第一次手势去解锁网页端的自动播放限制。
  bool _unlockPending = true;

  /// 网页端首次手势解锁音频会话。
  ///
  /// 触控按钮每次按下都会调用它；如果每次都 `resume()` 背景音乐，会多一次平台调用，
  /// 网页上还可能让音频元素重新开始，点跳跃、冲刺时就会“卡一下”。所以每首曲子
  /// 只在第一次手势时解锁一次，之后的按键直接返回。[force] 用于从后台回来时重新解锁。
  Future<void> unlockAudio({bool force = false}) async {
    _warmEffects();
    _effects.unlock();
    _syncInterlude();
    final retryMusic = musicNeedsTap && _browserSong?.starting != true;
    if (!force && !_unlockPending && !retryMusic) return;
    if (retryMusic) unawaited(_music.retry(fromGesture: true));
    _unlockPending = false;
    await init();
    if (!retryMusic &&
        musicOn &&
        _music.needsRetry &&
        _browserSong?.starting != true) {
      await _music.retry();
      _unlockPending = _music.needsRetry;
    }
  }

  bool _playFx(AudioCue cue) {
    if (!soundOn) return false;
    _warmEffects();
    return _effects.play(cue);
  }

  Future<void> click() async {
    _warmEffects();
    _effects.unlock();
    _playFx(AudioCue.click);
  }

  /// 手势直接触发预热的琴音；未解锁时不排队补响。
  bool auditionNote(AudioCue cue) {
    if (cue.pitchHz == null || !soundOn) return false;
    _warmEffects();
    _effects.unlock();
    return _effects.play(cue);
  }

  Future<void> jump() async {
    _playFx(AudioCue.jump);
    if (hapticOn) await HapticFeedback.selectionClick();
  }

  // 与主动拾取分开，纸鸟回应时只落下一个琴音，不震动，也不抢音频焦点。
  void companionNote() => _playFx(AudioCue.postcardMi);

  Future<void> coin() => collectNote(AudioCue.coin);

  Future<void> collectNote(AudioCue note) async {
    _playFx(note);
    if (hapticOn) await HapticFeedback.lightImpact();
  }

  Future<void> spring() async {
    _playFx(AudioCue.spring);
    if (hapticOn) await HapticFeedback.selectionClick();
  }

  Future<void> checkpoint() async {
    _playFx(AudioCue.shutter);
    if (hapticOn) await HapticFeedback.mediumImpact();
  }

  void surprise() => _playFx(AudioCue.surprise);
  void combo() => _playFx(AudioCue.combo);

  Future<void> stomp() async {
    _playFx(AudioCue.stomp);
    if (hapticOn) await HapticFeedback.heavyImpact();
  }

  Future<void> hurt() async {
    _playFx(AudioCue.hurt);
    if (hapticOn) await HapticFeedback.heavyImpact();
  }

  Future<void> win() async {
    _playFx(AudioCue.win);
    if (hapticOn) await HapticFeedback.mediumImpact();
  }

  Future<void> powerUp() async {
    _playFx(AudioCue.power);
    if (hapticOn) await HapticFeedback.mediumImpact();
  }

  Future<void> skillDash() async {
    _playFx(AudioCue.dash);
    if (hapticOn) await HapticFeedback.selectionClick();
  }

  Future<void> shoot() async {
    _playFx(AudioCue.shoot);
  }

  Future<void> vehicle() async {
    _playFx(AudioCue.vehicle);
    if (hapticOn) await HapticFeedback.selectionClick();
  }

  Future<void> enemySkill() async {
    _playFx(AudioCue.enemy);
  }
}

class _AudioSongPlayer implements SongPlayer {
  _AudioSongPlayer(this.player, this.ready);
  final AudioPlayer player;
  final Future<void> Function() ready;

  @override
  Future<void> play(int song, Duration position) async {
    await ready();
    await player.play(
      AssetSource(AudioService.songs[song].asset),
      position: position,
    );
  }

  @override
  Future<void> pause() => player.pause();
  @override
  Future<void> resume() => player.resume();
  @override
  Future<void> stop() async {
    await ready();
    await player.stop();
  }

  @override
  Future<Duration?> position() => player.getCurrentPosition();
}
