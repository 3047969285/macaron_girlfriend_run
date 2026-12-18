import 'dart:async';
import 'dart:math' as math;

import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:flame/game.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/data/suyan_bay.dart';
import 'package:macaron_girlfriend_run/data/suyan_canyon.dart';
import 'package:macaron_girlfriend_run/data/synced_lyrics.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/hero_sprites.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/letter_motion.dart';
import 'package:macaron_girlfriend_run/game/render/level_viewfinder.dart';
import 'package:macaron_girlfriend_run/game/render/love_motion.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/role_route.dart';
import 'package:macaron_girlfriend_run/game/render/run_lights.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/road_speech.dart';
import 'package:macaron_girlfriend_run/ui/road_talk.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/download_settings.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/ui/download_settings_web.dart';
import 'package:macaron_girlfriend_run/ui/dance_button.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/input_mode.dart';
import 'package:macaron_girlfriend_run/ui/loopy_finish.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/level_postcard.dart';
import 'package:macaron_girlfriend_run/ui/paper_flight.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';

/// 进关来源：决定「选关」回首页还是回选关地图。
enum PlayOrigin { home, map }

/// 「选关」动作：pop 回上一页，或用选关地图替换游戏页。
enum LevelSelectAction { pop, replaceWithMap }

class PlayNavigation {
  PlayNavigation._();

  /// map → pop；home → replaceWithMap。
  static LevelSelectAction levelSelectActionFor(PlayOrigin origin) =>
      switch (origin) {
        PlayOrigin.map => LevelSelectAction.pop,
        PlayOrigin.home => LevelSelectAction.replaceWithMap,
      };
}

/// 关卡游玩页
class PlayPage extends StatefulWidget {
  const PlayPage({
    super.key,
    required this.worldIndex,
    required this.levelIndex,
    this.origin = PlayOrigin.map,
  });

  final int worldIndex;
  final int levelIndex;
  final PlayOrigin origin;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final MacaronGame game;
  late final _dance = HeartDance(game);
  late final _lights = RunLights(game, _dance.power);
  late final _motion = LetterMotion(game, onImpact: _lights.impact);
  late final _route = RoleRoute(game);
  late final _letter = LetterStory.forStage(
    widget.worldIndex,
    widget.levelIndex,
  );
  late final _love = LoveMotion(
    game,
    onLaunch: _lights.launch,
    onLand: _lights.land,
  );
  late final _deck = _makeStory();
  int get _frameMs => WidgetsBinding.instance.currentSystemFrameTimeStamp.inMilliseconds;
  late final _road = RoadSpeech(
    AudioService.instance.createStoryVoice(),
    game.role,
    RoadTalk.forStage(widget.worldIndex, widget.levelIndex, game.role),
  );
  double get _voiceLevel => AudioService.instance.soundOn
      ? SaveService.instance.soundVolume
      : 0;
  MemorySequence? _scene;
  LevelResult? _pendingWin;
  AnimationController? _embrace;
  Timer? _achievementTimer;
  VoidCallback? _dismissAchievement;
  bool _scheduled = false;
  bool? _picked;

  FlightResult? _flight;
  bool _flying = false;
  String? get _reply => _flight?.answer(widget.worldIndex);

  late final ValueNotifier<int> _hudTick;
  late final _controls = ValueNotifier((false, 0.0));
  final _bloomCooldown = ValueNotifier(0.0);
  final _keyboardControls = ValueNotifier((false, 0.0));
  Record? _lastHeader;
  final _lyric = ValueNotifier<String?>(null);
  List<LyricLine> _lyrics = const [];
  bool _hasLyricFont = false;

  bool _requestedLyrics = false;

  void _syncLyrics(AudioService audio) {
    final stamp = audio.currentSongPosition;
    final song = SongProfile.songIndexOf(widget.worldIndex);
    if (audio.musicMuted || stamp == null || audio.currentSong != song) {
      _lyric.value = null;
      return;
    }
    // 等当前曲目真正开始播放。静音或只听本地过渡配乐时，不请求在线歌词。
    if (!_requestedLyrics) {
      _requestedLyrics = true;
      // ignore: unawaited_futures
      _prepareLyrics(song);
    }
    _lyric.value = SyncedLyrics.lineAt(_lyrics, stamp);
  }

  Future<void> _prepareLyrics(int song) async {
    final lines = await SyncedLyrics.instance.load(song);
    if (!mounted || lines.isEmpty) return;
    final loader = FontLoader(MacaronColors.lyricFallbackFamily)
      ..addFont(rootBundle.load('assets/fonts/NotoSansSC-Lyrics.ttf'));
    try {
      await loader.load();
      _hasLyricFont = true;
    } catch (_) {
      // Default system fonts can still render lyrics when the subset is absent.
    }
    if (mounted) _lyrics = lines;
  }

  void _mountWorldEffects() {
    if (!game.levelReady || _dance.parent != null) return;
    if (game.role == PlayerRole.lumei) unawaited(LoopyFinish.preload());
    game.world.add(_lights);
    game.world.add(_lights.finale);
    game.world.add(_love);
    game.world.add(_route);
    game.world.add(_motion);
    game.world.add(_dance);
    if (_deck?.replaying == true) _rememberWalk();
  }

  void _rememberWalk() {
    final line = StoryEcho.onFoot(widget.worldIndex, widget.levelIndex);
    if (line != null) game.letterBird.remember(line, AudioService.instance.companionNote);
  }

  String? get _streetLine {
    if (!game.levelReady || _letter == null) return null;
    return _road.caption ?? _lights.photoLine ?? game.letterBird.line;
  }

  void _updateSpeech() {
    if (!game.levelReady || _letter == null || _busy ||
        game.userPaused || _showTutorial || _scene != null || _flying) {
      return;
    }
    final p = game.player;
    final now = _frameMs;
    final danger = _lights.finale.active || p.dead || p.reachedGoal ||
        game.timeLeft < 30 || game.bossCue != null || game.bossShortcut != null;
    final occupied = danger || _routeCue != null || game.weaponVisible || game.poweredUpVisible;
    // 照片和纸鸟都用同一行字幕。让未出场的题字保留完整的展示时间。
    _lights.holdPhoto = occupied || _road.talking;
    game.letterBird.obscured = _lights.holdPhoto || _lights.photoLine != null;
    if (danger) {
      _road.interrupt(now);
      return;
    }
    final progress = p.x / (game.level.width * GameConstants.tileSize);
    final mark = _deck?.nextMark ?? 1.0;
    // 初读先走完相遇。留出下一张卡前的空隙，重跑也不在起点抢唱。
    final ready = _deck?.canConverse == true && !occupied &&
        p.visuallyGrounded && p.velocity.x > 40 && !p.ducking &&
        !p.flying && !p.bridgeHanging && progress >= .15 && progress < mark - .085;
    _road.update(
      now,
      _voiceLevel,
      photo: _lights.photoLine,
      reply: game.letterBird.line,
      ready: ready && (progress > .55 ||
          SongProfile.levelEnergyAt(widget.worldIndex, widget.levelIndex, progress) < .8),
    );
  }

  RunStory? _makeStory() {
    if (_letter == null) return null;
    final save = SaveService.instance;
    final fork = MemoryChoice.priorFork(widget.levelIndex);
    return RunStory(
      widget.worldIndex,
      widget.levelIndex,
      role: game.role,
      recognized: save.hasSeenFace(game.role),
      lastRead: save.lastReadPath(
        SaveService.toGlobal(widget.worldIndex, widget.levelIndex),
        game.role,
      ),
      previous: fork == null
          ? null
          : save.storyChoice(
              SaveService.toGlobal(widget.worldIndex, fork),
              role: game.role,
            ),
      firstChoice: save.storyChoice(0, role: game.role),
    );
  }

  bool get _canRead {
    if (!game.levelReady || game.userPaused || _busy || _scene != null) {
      return false;
    }
    if (_lights.finale.active || _road.talking) return false;
    final mark = _deck?.nextMark;
    if (mark == null) return false;
    final p = game.player;
    if (p.dead ||
        p.reachedGoal ||
        p.ducking ||
        p.flying ||
        p.bridgeHanging ||
        !p.visuallyGrounded) {
      return false;
    }
    return p.x >= mark * game.level.width * GameConstants.tileSize;
  }

  // 等到本帧的碰撞和落点结算完成，避免在手势、HUD 通知、跳跃中途清空输入。
  void _checkScene() {
    if (_scheduled || !_canRead) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted && _canRead) _openScene();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _openScene() {
    final win = _pendingWin;
    final next = _deck?.take(won: win != null);
    if (next == null) {
      if (win != null) {
        _pendingWin = null;
        _commitWin(win);
      }
      return;
    }
    _road.interrupt(_frameMs);
    game.setPaused(true);
    setState(() {
      _touchGeneration++;
      _scene = next;
    });
  }

  void _finishScene(bool? answer) {
    if (_scene == null) return;
    _picked ??= answer;
    setState(() => _scene = null);
    if (_pendingWin != null) {
      _openScene();
      return;
    }
    game.setPaused(false);
    _road.interrupt(_frameMs);
    _love.answer();
    _rememberWalk();
    _focus.requestFocus();
    _refreshHud();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    prioritizeWorld(widget.worldIndex, View.of(context).physicalSize);
  }

  void _syncControls() {
    _bloomCooldown.value = _dance.power.cooldown;
    final controls = (
      game.weaponVisible,
      (game.cooldownRatioOf(game.songTheme.signatureSkill) * 100).ceil() / 100,
    );
    if (_inputMode == InputMode.keyboard) {
      _keyboardControls.value = controls;
    }
    // 隐藏中的触控区只同步技能可用状态，避免每帧重建摇杆。
    if (_inputMode == InputMode.touch ||
        (controls.$2 == 0) != (_controls.value.$2 == 0)) {
      _controls.value = controls;
    }
  }

  // 常规跑动时只有秒数会变。冷却进度只更新触控区。
  void _refreshHud() {
    if (!mounted) return;
    _mountWorldEffects();
    _updateSpeech();
    _checkScene();
    _syncControls();
    final audio = AudioService.instance;
    _syncLyrics(audio);
    final boss = game.boss;
    final next = (
      game.levelReady,
      _streetLine,
      game.lives,
      game.totalCoins,
      game.collected,
      game.score,
      game.timeLeft.ceil(),
      game.timeLeft < 30,
      game.comboCount,
      game.poweredUpVisible,
      _routeCue,
      (
        audio.musicNeedsTap,
        audio.musicMuted,
        audio.musicBuffering,
        audio.localMusicPlaying,
      ),
      game.gunTimer.ceil(),
      game.superTimer.ceil(),
      game.planeTimer.ceil(),
      game.gumTimer.ceil(),
      game.plantBuddyTimer.ceil(),
      game.vehicleTimer.ceil(),
      game.vehicleBoosting,
      (game.vehicleChargeRatio * 100).round(),
      game.userPaused,
      boss?.hp,
      boss?.maxHp,
      boss?.dead,
      game.bossCue,
      game.bossShortcut,
    );
    if (next == _lastHeader) return;
    _lastHeader = next;
    _hudTick.value++;
  }

  final FocusNode _focus = FocusNode();
  bool _busy = false;
  bool _showTutorial = false;
  bool _lifecyclePaused = false;
  InputMode _inputMode = InputModeRules.initialFor(defaultTargetPlatform);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hudTick = ValueNotifier(0);
    // 进关直接开玩，不再弹教程；想看玩法可以从主菜单的“玩法”进入。
    _showTutorial = false;
    SaveService.instance.setLastPlayed(widget.worldIndex, widget.levelIndex);
    if (kIsWeb) {
      final role = SaveService.instance.playerRole;
      final ridesHorse =
          role == PlayerRole.lumei &&
          widget.worldIndex == 1 &&
          widget.levelIndex <= 1;
      if (role == PlayerRole.girlfriend || ridesHorse) {
        // ignore: unawaited_futures
        HeroSprites.preload();
      }
      // ignore: unawaited_futures
      WorldArt.preload();
    }
    if (SaveService.instance.playerRole == PlayerRole.boyfriend) {
      BoyfriendArt.preload();
    }
    game = MacaronGame(
      focusCameraOnMobile: SaveService.instance.closeCamera,
      enableWiderMapCamera: true,
      renderFrameLimit: kIsWeb ? SaveService.instance.webFrameLimit : 0,
      worldIndex: widget.worldIndex,
      levelIndex: widget.levelIndex,
      role: SaveService.instance.playerRole,
      onHudChanged: _refreshHud,
      onWin: _handleWin,
      onLoseLife: _refreshHud,
      onGameOver: _handleGameOver,
    );
    game.camera.viewfinder = LevelViewfinder(game);
    if (_showTutorial) {
      game.setPaused(true);
    }
    // ignore: unawaited_futures
    AudioService.instance.startBgm(
      worldIndex: widget.worldIndex,
      levelIndex: widget.levelIndex,
      boss: widget.levelIndex == GameConstants.levelsPerWorld - 1,
      owner: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _road.voice.dispose();
    // ignore: unawaited_futures
    AudioService.instance.stopBgm(owner: this);
    _achievementTimer?.cancel();
    _dismissAchievement?.call();
    _embrace?.dispose();
    _focus.dispose();
    _hudTick.dispose();
    _dance.prompt.dispose();
    _lyric.dispose();
    _controls.dispose();
    _keyboardControls.dispose();
    _bloomCooldown.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // inactive 只是瞬时失焦（下拉通知栏、系统弹层、沉浸模式的边缘手势、
    // 网页失焦），不能当成切后台：否则点技能、跳跃时音乐和移动会被一起暂停。
    // 真正切到后台一定会继续进入 hidden / paused。
    final background =
        state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
    if (background) {
      _road.interrupt(_frameMs);
      // 一律停 BGM，避免教程/结算时切后台还响
      // ignore: unawaited_futures
      AudioService.instance.pauseBgm();
      if (_showTutorial || _busy || game.userPaused) {
        return;
      }
      _releaseInput();
      _lifecyclePaused = true;
      _backgroundSince = Stopwatch()..start();
      setState(() {
        game.setPaused(true);
      });
    } else if (state == AppLifecycleState.resumed) {
      // ignore: unawaited_futures
      AudioService.instance.unlockAudio(force: true);
      final away = _backgroundSince?.elapsedMilliseconds;
      _backgroundSince = null;
      if (_lifecyclePaused) {
        // 只是瞬间离开（浏览器抖动、系统弹层一闪而过）：回来自动继续，
        // 不让玩家卡在暂停画面里；离开较久则保留暂停画面等玩家准备好。
        if (away != null && away < _quickReturnMs && mounted && !_busy) {
          _lifecyclePaused = false;
          setState(() {
            game.setPaused(false);
          });
          // ignore: unawaited_futures
          AudioService.instance.resumeBgm();
        }
      } else if (!game.userPaused || _flying || _scene != null) {
        // 不是由切后台造成的暂停（教程、结算期间）：回来时只需恢复音乐。
        // ignore: unawaited_futures
        AudioService.instance.resumeBgm();
      }
    }
  }

  /// 离开不超过这个时长就算“瞬间离开”，回来自动继续。
  static const int _quickReturnMs = 2000;
  Stopwatch? _backgroundSince;

  void _setInputMode(InputMode mode) {
    if (_inputMode != mode) {
      setState(() => _inputMode = mode);
      _refreshHud();
    }
  }

  int _touchGeneration = 0;

  @override
  void didChangeMetrics() {
    // 手机旋转后，外层横屏布局的逻辑尺寸可能完全相同。
    // 销毁旧手势的指针归属，保留游戏实例和本关进度。
    if (!mounted) return;
    _releaseInput();
    setState(() => _touchGeneration++);
  }

  void _releaseInput() {
    _dance.power.liftHeld = false;
    game.setJumpHeld(false);
    game.clearInput();
  }

  void _jump(bool held) {
    // 翼展期间同一个跳键用来借力，不消耗普通二段跳，也不留下落地连跳。
    if (_dance.power.steeringFlight) {
      _dance.power.liftHeld = held;
      return;
    }
    if (held &&
        !game.jumpHeld &&
        game.levelReady &&
        game.songTheme.signatureSkill == HeroSkill.airHop) {
      final hero = game.player;
      final col = hero.x / GameConstants.tileSize;
      final betweenWalls =
          widget.worldIndex == 0 &&
          widget.levelIndex == 5 &&
          col > SuyanCanyon.leftWall.col &&
          col < SuyanCanyon.rightWall.col;
      // 到达最高点后留约 90 毫秒的反应时间，之后回到原有的落地跳跃缓冲。
      const apexWindow = GameConstants.gravity * .09;
      if (hero.canChainJump && !betweenWalls && hero.velocity.y <= apexWindow) {
        game.activateSkill(HeroSkill.airHop);
      }
    }
    game.setJumpHeld(held);
  }

  String? get _routeCue {
    final cue = game.blossomStepHint ?? game.routeCue;
    if (cue == null && _dance.power.steeringFlight) {
      return game.role.flightHint;
    }
    if (cue != null ||
        !game.levelReady ||
        widget.worldIndex != 0 ||
        widget.levelIndex != 1 ||
        game.player.dead) {
      return cue;
    }
    final col = game.player.position.x / GameConstants.tileSize;
    if (col < SuyanBay.jumpDock - 4 || col > SuyanBay.landingDock) return null;
    if (game.cooldownRatioOf(HeroSkill.airHop) > 0) return null;
    if (game.player.onGround &&
        game.player.y > (game.level.height - 3) * GameConstants.tileSize) {
      return '下方可走，上方有咖啡';
    }
    return _inputMode == InputMode.touch ? '到最高处，再按住跳' : '到最高处，再按住空格';
  }

  Future<void> _openFlight() async {
    if (_busy ||
        _letter == null ||
        _flying ||
        game.userPaused ||
        !game.levelReady ||
        game.player.dead ||
        _flight?.delivered == true) {
      return;
    }
    _releaseInput();
    _road.interrupt(_frameMs);
    setState(() {
      _flying = true;
      game.setPaused(true);
    });
    final result = await showGeneralDialog<FlightResult>(
      context: context,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => PaperFlight(
        world: widget.worldIndex,
        level: widget.levelIndex,
        onReply: (text) {
          if (mounted) _road.read(text, _voiceLevel, reply: true);
        },
      ),
    );
    if (!mounted) return;
    _road.interrupt(_frameMs);
    setState(() {
      _flying = false;
      if (result != null) _flight = result;
      game.setPaused(false);
    });
    if (result?.delivered == true) _grantShield(result!);
    _refreshHud();
    _focus.requestFocus();
  }

  // 每关至多奖励一次。保留已有的长护盾和技能冷却，不消耗玩家的主动技能。
  void _grantShield(FlightResult result) {
    final hero = game.player;
    final seconds = result == FlightResult.perfect ? 6.0 : 3.0;
    hero.invincibleTimer = math.max(hero.invincibleTimer, seconds);
    final center = hero.position.toOffset().translate(0, -hero.hitHeight / 2);
    game.fx.stars.cast(HeroSkill.shield, center, center, hero.facingRight);
    AudioService.instance.powerUp();
  }

  void _castBloom() {
    if (_busy || _showTutorial || _scene != null || game.userPaused) return;
    unawaited(AudioService.instance.unlockAudio());
    if (_dance.castBloom()) _bloomCooldown.value = _dance.power.cooldown;
  }

  void _danceTap() {
    if (_busy || _showTutorial || game.userPaused) return;
    final audio = AudioService.instance;
    // ignore: unawaited_futures
    audio.unlockAudio();
    final note = _dance.tap();
    if (note != null) {
      // ignore: unawaited_futures
      audio.collectNote(note);
    }
  }

  Future<void> _toggleMusic() async {
    if (_busy || game.userPaused || _showTutorial) return;
    final audio = AudioService.instance;
    if (audio.musicMuted || audio.musicNeedsTap) {
      await audio.enableMusicFromGesture();
    } else {
      await audio.muteMusic();
    }
    if (mounted) _refreshHud();
  }

  void _onControlInteract() {
    // ignore: unawaited_futures
    AudioService.instance.unlockAudio();
    _setInputMode(InputMode.touch);
  }

  /// 「选关」：来自地图则返回，来自首页则用选关地图替换本页（停在当前世界）。
  void _goToLevelSelect() {
    switch (PlayNavigation.levelSelectActionFor(widget.origin)) {
      case LevelSelectAction.pop:
        Navigator.pop(context, true);
      case LevelSelectAction.replaceWithMap:
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute<void>(
            builder: (_) => WorldMapPage(initialWorld: widget.worldIndex),
          ),
        );
    }
  }

  void _takeShortcut(BossShortcut destination) {
    if (_busy || _showTutorial || !game.takeBossShortcut(destination)) return;
    _dance.power.liftHeld = false;
    // 丢弃回程前还压着的摇杆和跳键，避免在新落点直接撞上首领。
    setState(() => _touchGeneration++);
    _focus.requestFocus();
  }

  static const _playKeys = <LogicalKeyboardKey>[
    LogicalKeyboardKey.keyA,
    LogicalKeyboardKey.keyD,
    LogicalKeyboardKey.keyS,
    LogicalKeyboardKey.keyW,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.keyJ,
    LogicalKeyboardKey.keyH,
    LogicalKeyboardKey.keyK,
    LogicalKeyboardKey.keyE,
    LogicalKeyboardKey.keyF,
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
  ];

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (_scene != null) return KeyEventResult.handled;
    final down = event is KeyDownEvent;
    final up = event is KeyUpEvent;
    if (!down && !up) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (down && _playKeys.contains(key)) {
      _setInputMode(InputMode.keyboard);
      _retrySong();
    }
    if (down &&
        (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.keyP)) {
      if (!_showTutorial && !_busy) {
        _togglePause();
      }
      return KeyEventResult.handled;
    }
    // 暂停/教程/结算时不接收移动键，避免粘键
    if (_showTutorial || _busy || game.userPaused) {
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyE) {
      if (down) _openFlight();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyK) {
      if (down) _castBloom();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyH) {
      if (down) _danceTap();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyF) {
      game.setShootPressed(down);
      return KeyEventResult.handled;
    }
    if (down && key == LogicalKeyboardKey.keyJ) {
      game.activateSkill(game.songTheme.signatureSkill);
      return KeyEventResult.handled;
    }
    return _movementKey(key, down);
  }

  // 播放被浏览器拦下时，在原始键盘手势中重试，不改变触控布局。
  void _retrySong() {
    final audio = AudioService.instance;
    if (!game.userPaused && !_busy && audio.musicNeedsTap) {
      audio.unlockAudio();
    }
  }

  KeyEventResult _movementKey(LogicalKeyboardKey key, bool pressed) {
    if (key == LogicalKeyboardKey.keyR) {
      final target = game.bossShortcut;
      final keyboard = HardwareKeyboard.instance;
      if (target == null ||
          keyboard.isMetaPressed ||
          keyboard.isControlPressed) {
        return KeyEventResult.ignored;
      }
      if (pressed) {
        _setInputMode(InputMode.keyboard);
        _retrySong();
        _takeShortcut(target);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      game.leftPressed = pressed;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      game.rightPressed = pressed;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight) {
      game.runPressed = pressed;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      game.setDuckPressed(pressed);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      _jump(pressed);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _showFreshAchievements() async {
    final fresh = await SaveService.instance.takeNewlyUnlockedAchievements();
    if (!mounted || fresh.isEmpty) return;
    final items = fresh.iterator;
    void showNext() {
      _dismissAchievement?.call();
      _dismissAchievement = null;
      if (!mounted || !items.moveNext()) return;
      _dismissAchievement = showAchievementToast(
        context,
        items.current.title,
        icon: items.current.icon,
        landscape: true,
      );
      _achievementTimer = Timer(const Duration(milliseconds: 2400), showNext);
    }

    showNext();
  }

  void _handleWin(LevelResult result) {
    if (_busy || !mounted) return;
    _road.interrupt(_frameMs);
    _busy = true;
    if (_deck == null) {
      _commitWin(result);
      return;
    }
    _pendingWin = result;
    // 最后一帧也可能跨过调查区。先完成所有缺失的镜头，再写入分数和解锁。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scene == null) _openScene();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _commitWin(LevelResult result) async {
    if (widget.levelIndex == GameConstants.depthLevelIndex) {
      await _finishDepth(result);
      return;
    }
    final global = SaveService.toGlobal(widget.worldIndex, widget.levelIndex);
    final snapshot = await _saveLevelResult(result, global);
    if (mounted && game.role == PlayerRole.lumei) await _runToBlue();
    if (!mounted) return;
    await _showFreshAchievements();
    if (!mounted) return;

    final memory =
        LyricWorld.memories[SongProfile.songIndexOf(widget.worldIndex)];
    final ending = [
      _letter?.ending ?? memory.ending,
      if (_reply case final line?) line,
    ].join('\n');
    final storyFinished = global + 1 == SongProfile.storyLevels;
    if (storyFinished && !SaveService.instance.allClearCelebrated) {
      await _celebrateAlbum(result, snapshot + ending);
    } else if (widget.levelIndex == GameConstants.levelsPerWorld - 1) {
      await _celebrateWorld(result, global, snapshot + ending);
    } else {
      await _showLevelResult(result, global, snapshot);
    }
  }

  Future<void> _runToBlue() async {
    final motion = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
      duration: const Duration(milliseconds: 2320),
    );
    var caught = false;
    motion.addListener(() {
      if (caught || motion.value < LoopyFinish.contact) return;
      caught = true;
      unawaited(AudioService.instance.collectNote(AudioCue.postcardMi));
    });
    setState(() => _embrace = motion);
    try {
      await motion.forward().orCancel;
    } on TickerCanceled {
      // 切走页面时 dispose 会取消镜头，调用方不再打开结算。
    }
  }

  Future<String> _saveLevelResult(LevelResult result, int global) async {
    if (_picked case final picked?) {
      await SaveService.instance.keepStoryChoice(
        global,
        picked,
        role: game.role,
      );
    }
    if (_deck?.shouldUnveil == true) {
      await SaveService.instance.rememberFace(game.role);
    }
    if (_deck case final deck?) {
      await SaveService.instance.rememberReadPath(global, game.role, deck.path);
    }
    await SaveService.instance.setStars(global, result.stars);
    await SaveService.instance.setBestScore(global, result.score);
    await SaveService.instance.unlockThrough(global + 1);
    final photo = LyricWorld.snapshotIndex(
      widget.worldIndex,
      widget.levelIndex,
    );
    final newPhoto =
        game.photoDeveloped && await SaveService.instance.keepSnapshot(photo);
    final snapshot = newPhoto
        ? '新照片 · ${LyricWorld.snapshots[photo]}\n'
        : SaveService.instance.hasSnapshot(photo)
        ? ''
        : '单关收集 ${game.photoTarget} 个，能找回这一章的照片。\n';
    if (widget.worldIndex == 0) {
      await SaveService.instance.rememberPhrase(game.phrase.pattern);
    }
    if (widget.levelIndex == GameConstants.levelsPerWorld - 1) {
      await SaveService.instance.grantWorldClearBonus(widget.worldIndex);
    }
    await SaveService.instance.addRunStats(
      coins: result.coins,
      score: result.score,
      kills: result.kills,
      cleared: true,
      bossCleared: result.bossCleared,
    );
    return snapshot;
  }

  Future<void> _finishDepth(LevelResult result) async {
    // 歌曲深处不占主线进度：只记糖果和成绩统计。
    await SaveService.instance.addRunStats(
      coins: result.coins,
      score: result.score,
      kills: result.kills,
      cleared: false,
      bossCleared: false,
    );
    if (mounted && game.role == PlayerRole.lumei) await _runToBlue();
    if (!mounted) {
      return;
    }
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      celebration: true,
      title: '${List.filled(result.stars, '★').join()} 到底了',
      body:
          '${WorldCatalog.paletteOf(widget.worldIndex).displayName} · 歌曲深处\n'
          '分数 ${result.score} · 收集 ${result.coins}/${game.totalCoins}',
      actions: [_levelSelectAction()],
    );
  }

  Future<void> _celebrateAlbum(LevelResult result, String ending) async {
    await SaveService.instance.setAllClearCelebrated();
    if (!mounted) {
      return;
    }
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      celebration: true,
      title: '六首歌，终于重逢',
      body:
          '$ending\n'
          '六首歌 · ${SongProfile.storyLevels} 关全部完成\n'
          '分数 ${result.score} · ${List.filled(result.stars, '★').join()}\n'
          '这张合照，收进相册了。',
      actions: [
        MacaronDialogAction(
          label: '回首页庆祝',
          primary: true,
          onPressed: (ctx) {
            Navigator.pop(ctx);
            Navigator.pop(context, true);
          },
        ),
      ],
    );
  }

  Future<void> _celebrateWorld(
    LevelResult result,
    int global,
    String ending,
  ) async {
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      celebration: true,
      title: '这一张，留给我们',
      body:
          '《${SongProfile.of(widget.worldIndex).title}》 · 合照 ${widget.worldIndex + 1}/${SongProfile.songs.length}\n'
          '$ending\n'
          '${List.filled(result.stars, '★').join()} · 分数 ${result.score}\n'
          '${game.starTips()}',
      actions: [
        _levelSelectAction(),
        if (global + 1 < SongProfile.storyLevels) _nextAction(global, '下一世界'),
      ],
    );
  }

  Future<void> _showLevelResult(
    LevelResult result,
    int global,
    String snapshot,
  ) async {
    final phrase = game.phrase.pattern == null
        ? ''
        : game.phrase.reply == null
        ? '纸鸟带走了你的三个音。'
        : '路灯唱出了你在《素颜》留下的三个音。';
    if (_letter case final letter?) _road.read(letter.ending, _voiceLevel);
    await showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      barrierColor: const Color(0x99190f21),
      builder: (_) => LevelPostcard(
        world: widget.worldIndex,
        level: widget.levelIndex,
        result: result,
        totalCoins: game.totalCoins,
        message: '$snapshot$phrase'.trim(),
        reply: _reply,
        starTips: game.starTips(),
        select: _levelSelectAction(),
        next: _nextAction(global, '下一关'),
      ),
    );
    if (mounted) _road.interrupt(_frameMs);
  }

  MacaronDialogAction _levelSelectAction() {
    return MacaronDialogAction(
      label: '选关',
      onPressed: (ctx) {
        Navigator.pop(ctx);
        _goToLevelSelect();
      },
    );
  }

  MacaronDialogAction _nextAction(int global, String label) {
    return MacaronDialogAction(
      label: label,
      primary: true,
      onPressed: (ctx) {
        Navigator.pop(ctx);
        final next = SaveService.fromGlobal(global + 1);
        AudioService.instance.prepareBgmFromGesture(next.$1);
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute<void>(
            builder: (_) => PlayPage(
              worldIndex: next.$1,
              levelIndex: next.$2,
              origin: widget.origin,
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleGameOver() async {
    if (_busy || !mounted) {
      return;
    }
    _road.interrupt(_frameMs);
    _busy = true;
    await SaveService.instance.addRunStats(
      coins: game.collected,
      score: game.score,
      kills: game.kills,
      cleared: false,
    );
    await _showFreshAchievements();
    if (!mounted) {
      return;
    }
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      title: '再跑一次',
      body: '本关分数  ${game.score}\n沿途的小旗是这次跑酷的检查点。',
      actions: [
        MacaronDialogAction(
          label: '返回',
          onPressed: (ctx) {
            Navigator.pop(ctx);
            Navigator.pop(context);
          },
        ),
        MacaronDialogAction(
          label: '再来一局',
          primary: true,
          onPressed: (ctx) {
            AudioService.instance.prepareBgmFromGesture(widget.worldIndex);
            Navigator.pop(ctx);
            Navigator.pushReplacement(
              context,
              CupertinoPageRoute<void>(
                builder: (_) => PlayPage(
                  worldIndex: widget.worldIndex,
                  levelIndex: widget.levelIndex,
                  origin: widget.origin,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _togglePause() {
    if (_showTutorial || _busy || _scene != null) {
      return;
    }
    AudioService.instance.click();
    if (game.userPaused) return _resumePlay();
    _road.interrupt(_frameMs);
    _releaseInput();
    setState(() => game.setPaused(true));
    AudioService.instance.pauseBgm();
  }

  void _resumePlay() {
    _backgroundSince = null;
    _lifecyclePaused = false;
    setState(() => game.setPaused(false));
    AudioService.instance.resumeBgm();
  }

  Future<void> _confirmExit() async {
    game.setPaused(true);
    // ignore: unawaited_futures
    AudioService.instance.pauseBgm();
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      title: '先休息一下？',
      body: '退出后本关进度不会保存\n（检查点只在本局有效）',
      actions: [
        MacaronDialogAction(
          label: '继续玩',
          primary: true,
          onPressed: (ctx) {
            Navigator.pop(ctx);
            _resumePlay();
          },
        ),
        MacaronDialogAction(
          label: '确认退出',
          onPressed: (ctx) {
            Navigator.pop(ctx);
            _goToLevelSelect();
          },
        ),
      ],
    );
  }

  Future<void> _dismissTutorial() async {
    // 手势内立刻解锁，歌曲缓冲时也能正常进关。
    // ignore: unawaited_futures
    AudioService.instance.unlockAudio();
    await SaveService.instance.setTutorialDone();
    if (!mounted) {
      return;
    }
    setState(() {
      _showTutorial = false;
      game.setPaused(false);
    });
    // ignore: unawaited_futures
    AudioService.instance.resumeBgm();
  }

  @override
  Widget build(BuildContext context) => GameViewport(
    onGeometryChanged: _releaseInput,
    child: Builder(builder: _buildPlayView),
  );

  Widget _buildPlayView(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final sky = WorldCatalog.paletteOf(widget.worldIndex).skyBottom;
    final playing = !game.userPaused && !_showTutorial && !_busy;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: sky,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: sky),
            _playfield,
            _header(pad),
            if (playing && _letter != null) _flightButton(pad),
            if (playing) _touchControls(),
            if (playing)
              Positioned(
                left: pad.left + 12,
                top: pad.top + 38,
                child: DanceButton(
                  prompt: _dance.prompt,
                  keyboard: _inputMode == InputMode.keyboard,
                  onTap: _danceTap,
                ),
              ),
            if (playing && _inputMode == InputMode.keyboard) _keyboardHint(pad),
            if (game.userPaused &&
                !_showTutorial &&
                !_flying &&
                _scene == null &&
                !_busy)
              _pauseMenu(),
            if (_scene case final scene?)
              MemoryScene(
                key: ObjectKey(scene),
                sequence: scene,
                runner: game.role,
                onDone: _finishScene,
                onExit: _goToLevelSelect,
                finishing: _pendingWin != null,
              ),
            if (_showTutorial)
              TutorialOverlay(onDone: _dismissTutorial, inputMode: _inputMode),
            if (_embrace case final motion?)
              LoopyFinish(
                world: widget.worldIndex,
                level: widget.levelIndex,
                progress: motion,
                masked: !SaveService.instance.hasSeenFace(game.role),
              ),
          ],
        ),
      ),
    );
  }

  Widget _flightButton(EdgeInsets pad) => Positioned(
    right: pad.right + 12,
    top: pad.top + 55,
    child: ValueListenableBuilder<int>(
      valueListenable: _hudTick,
      builder: (_, _, _) {
        if (!game.levelReady ||
            game.player.dead ||
            _flight?.delivered == true) {
          return const SizedBox.shrink();
        }
        final keyboard = _inputMode == InputMode.keyboard;
        return TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(74, 33),
            backgroundColor: Keepsake.paper,
            foregroundColor: Keepsake.ink,
            textStyle: const TextStyle(
              fontFamily: MacaronColors.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          onPressed: _openFlight,
          icon: const Icon(Icons.send_rounded, size: 16),
          label: Text(keyboard ? 'E  纸鸟送信' : '纸鸟'),
        );
      },
    ),
  );

  // 同一局复用画布。输入方式和回忆切换时重建 GameWidget 会触发尺寸回调，清掉刚按下的键。
  late final _playfield = RepaintBoundary(
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _setInputMode(InputMode.touch),
      onPointerUp: (_) => _onControlInteract(),
      child: GameWidget(
        game: game,
        loadingBuilder: (_) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CupertinoActivityIndicator(),
              const SizedBox(height: 12),
              Text(
                '加载关卡…',
                style: TextStyle(
                  color: MacaronColors.cocoa.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        errorBuilder: (_, error) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              '关卡加载失败\n请返回重试',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: MacaronColors.cocoa,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _header(EdgeInsets pad) {
    final levelTitle = LevelNames.of(widget.worldIndex, widget.levelIndex);
    return Positioned(
      top: pad.top + 8,
      left: 12 + pad.left,
      right: 12 + pad.right,
      child: ValueListenableBuilder<int>(
        valueListenable: _hudTick,
        builder: (_, _, _) => _GameHudHeader(
          game: game,
          keyboard: _inputMode == InputMode.keyboard,
          onShortcut: _takeShortcut,
          routeCue: _routeCue,
          lyrics: game.userPaused || _showTutorial ? null : _lyric,
          lyricFont: _hasLyricFont,
          photoLine: _streetLine,
          title: game.role == PlayerRole.lumei
              ? '${game.role.runnerName} · $levelTitle'
              : levelTitle,
          onMusic: kIsWeb && !game.userPaused && !_showTutorial && !_busy
              ? _toggleMusic
              : null,
          onPause: (_showTutorial || _busy) ? null : _togglePause,
        ),
      ),
    );
  }

  Widget _touchControls() => Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    child: IgnorePointer(
      ignoring: _inputMode == InputMode.keyboard,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 140),
        opacity: _inputMode == InputMode.keyboard ? 0 : 1,
        child: ValueListenableBuilder<(bool, double)>(
          valueListenable: _controls,
          builder: (_, state, _) => TouchControls(
            key: ValueKey(_touchGeneration),
            scale: SaveService.instance.controlScale,
            compact: true,
            bloomButton: _inputMode == InputMode.touch
                ? BloomButton(cooldown: _bloomCooldown, onTap: _castBloom)
                : null,
            onInteract: _onControlInteract,
            onLeft: (v) => game.leftPressed = v,
            onRight: (v) => game.rightPressed = v,
            onRun: (v) => game.runPressed = v,
            onDuck: game.setDuckPressed,
            onJumpHeld: _jump,
            onVertical: (v) {
              game.upPressed = v < 0;
              game.downPressed = v > 0;
            },
            onSkill: () => game.activateSkill(game.songTheme.signatureSkill),
            onShoot: state.$1 ? game.setShootPressed : null,
            skillCooldown: state.$2,
            skillTint: game.songTheme.light,
            skillLabel: game.songTheme.signatureSkill.shortLabel,
          ),
        ),
      ),
    ),
  );

  Widget _keyboardHint(EdgeInsets pad) => Positioned(
    left: pad.left + 14,
    bottom: pad.bottom + 12,
    child: RepaintBoundary(
      child: ValueListenableBuilder<(bool, double)>(
        valueListenable: _keyboardControls,
        builder: (_, state, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _KeyboardSkill(
              theme: game.songTheme,
              cooldown: state.$2,
              extra: state.$1,
              onTap: () => _setInputMode(InputMode.touch),
            ),
            BloomButton(
              cooldown: _bloomCooldown,
              onTap: _castBloom,
              keyboard: true,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _pauseMenu() => _PauseOverlay(
    inputMode: _inputMode,
    closeCamera: game.focusCameraOnMobile,
    onCameraChanged: (close) {
      game.setCloseCamera(close);
      setState(() {});
      // ignore: unawaited_futures
      SaveService.instance.setCloseCamera(close);
    },
    fromLifecycle: _lifecyclePaused,
    starTips: game.starTips(),
    runSummary:
        '收集 ${game.collected}/${game.totalCoins}  ·  '
        '${game.score} 分  ·  剩 ${game.timeLeft.ceil()} 秒',
    onResume: _togglePause,
    onQuit: _confirmExit,
    onRetry: () {
      AudioService.instance.prepareBgmFromGesture(widget.worldIndex);
      Navigator.pushReplacement(
        context,
        CupertinoPageRoute<void>(
          builder: (_) => PlayPage(
            worldIndex: widget.worldIndex,
            levelIndex: widget.levelIndex,
            origin: widget.origin,
          ),
        ),
      );
    },
  );
}

class _KeyboardSkill extends StatelessWidget {
  const _KeyboardSkill({
    required this.theme,
    required this.cooldown,
    required this.extra,
    required this.onTap,
  });
  final SongWorldTheme theme;
  final double cooldown;
  final bool extra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '显示触控按键',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xd92e2433),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _skillKey(),
              const SizedBox(width: 8),
              Text(
                theme.signatureSkill.shortLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (extra)
                const Text(
                  '   F  快门',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              const SizedBox(width: 10),
              const Icon(
                Icons.touch_app_outlined,
                color: Colors.white70,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skillKey() => SizedBox.square(
    dimension: 19,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CircularProgressIndicator(
            value: 1 - cooldown,
            strokeWidth: 2,
            color: theme.light,
            backgroundColor: Colors.white24,
          ),
        ),
        const Text(
          'J',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class GameHudTitle extends StatelessWidget {
  const GameHudTitle({
    super.key,
    required this.worldName,
    required this.levelTitle,
    required this.difficulty,
    this.tint,
  });

  final String worldName;
  final String levelTitle;
  final String difficulty;
  final Color? tint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .9),
      border: tint == null
          ? null
          : Border(left: BorderSide(color: tint!, width: 4)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            worldName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _worldStyle,
          ),
          Text(
            levelTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _levelStyle,
          ),
          Text(difficulty, style: _difficultyStyle),
        ],
      ),
    ),
  );

  static const _worldStyle = TextStyle(
    fontSize: 11,
    color: MacaronColors.cocoa,
  );
  static const _levelStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: MacaronColors.cocoa,
  );
  static const _difficultyStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: MacaronColors.cocoa,
  );
}

/// One optional line in the top HUD; gameplay prompts take priority.
class GameLyricCaption extends StatelessWidget {
  const GameLyricCaption({
    super.key,
    required this.line,
    this.lyricFont = false,
    this.memory = false,
  });

  final String line;
  final bool lyricFont;
  final bool memory;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(memory ? 0xd02d2630 : 0xa6302334),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          line,
          maxLines: memory ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: lyricFont ? MacaronColors.lyricFallbackFamily : null,
            color: const Color(0xfffff5ee),
            height: memory ? 1.36 : 1.2,
            fontSize: memory ? 16 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

BoxDecoration _plumPanel(Color accent) => BoxDecoration(
  color: const Color(0xca1a262f),
  border: Border.all(color: accent.withValues(alpha: .25), width: .8),
  borderRadius: BorderRadius.circular(10),
);

class _GameHudHeader extends StatelessWidget {
  const _GameHudHeader({
    required this.game,
    required this.keyboard,
    required this.onShortcut,
    required this.routeCue,
    required this.title,
    required this.lyrics,
    required this.lyricFont,
    required this.photoLine,
    this.onMusic,
    this.onPause,
  });

  final MacaronGame game;
  final bool keyboard;
  final ValueChanged<BossShortcut> onShortcut;
  final String title;
  final ValueListenable<String?>? lyrics;
  final bool lyricFont;
  final VoidCallback? onMusic;
  final VoidCallback? onPause;
  final String? routeCue;
  final String? photoLine;

  static const ink = Color(0xfffff6ef);

  @override
  Widget build(BuildContext context) {
    final boss = game.boss;
    final bossCue = game.bossCue;
    final target = game.bossShortcut;
    final accent = game.role == PlayerRole.lumei
        ? Color.lerp(game.songTheme.light, const Color(0xfff5a6b9), .30)!
        : game.songTheme.light;
    final cue = bossCue ?? _runningHint();
    // 深处关卡从高台起跳时，角色会进入顶栏中偏左的位置。
    // 为长歌词预留右侧空间；不随跳跃挪动字幕，也不裁剪地图。
    final depthCaption =
        game.levelIndex == GameConstants.depthLevelIndex &&
        cue == null &&
        lyrics != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: depthCaption ? 16 : 10, child: _title(accent)),
        const SizedBox(width: 6),
        Expanded(
          flex: depthCaption ? 11 : 17,
          child: Align(
            alignment: Alignment.topCenter,
            child: target != null
                ? _shortcut(target, accent)
                : cue == null
                ? _caption()
                : _hint(
                    cue,
                    accent,
                    bossCue != null && boss != null && boss.maxHp > 0
                        ? (boss.hp / boss.maxHp).clamp(0.0, 1.0)
                        : null,
                  ),
          ),
        ),
        const SizedBox(width: 6),
        _lifeAndPause(accent),
      ],
    );
  }

  String? _runningHint() {
    if (game.weaponVisible) return '按住快门连拍';
    if (game.poweredUpVisible) return '现在能跳得更高';
    if (game.timeLeft < 30 && game.levelReady) return '时间不多啦，先找出口';
    return routeCue;
  }

  Widget _shortcut(BossShortcut target, Color accent) {
    final returning = target == BossShortcut.arena;
    final label = returning ? '终点未开 · 返回首领' : '返回终点';
    return TextButton.icon(
      key: ValueKey(target),
      onPressed: () => onShortcut(target),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: const Color(0xff302334),
        backgroundColor: Color.lerp(accent, ink, .65),
        textStyle: const TextStyle(
          fontFamily: MacaronColors.fontFamily,
          fontFamilyFallback: MacaronColors.fontFallback,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      icon: Icon(
        returning ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
        size: 17,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(keyboard ? 'R  $label' : label),
      ),
    );
  }

  Widget _caption() {
    if (lyrics == null) return const SizedBox.shrink();
    if (photoLine case final note?) {
      return GameLyricCaption(line: note, memory: true);
    }
    return ValueListenableBuilder<String?>(
      valueListenable: lyrics!,
      builder: (_, line, _) => line == null || line.trim().isEmpty
          ? const SizedBox.shrink()
          : GameLyricCaption(line: line, lyricFont: lyricFont),
    );
  }

  Widget _title(Color accent) => Align(
    alignment: Alignment.topLeft,
    child: DecoratedBox(
      decoration: _plumPanel(accent),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ink,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );

  Widget _hint(String cue, Color accent, double? bossHealth) => DecoratedBox(
    decoration: _plumPanel(accent),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_rounded, size: 11, color: accent),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  cue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (bossHealth != null) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: 78,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: bossHealth,
                  minHeight: 3,
                  color: accent,
                  backgroundColor: Colors.white24,
                  semanticsLabel: '首领状态',
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _musicButton(Color accent) {
    final audio = AudioService.instance;
    final (tooltip, icon) = switch (audio) {
      _ when audio.musicMuted => ('开启音乐', Icons.volume_off_rounded),
      _ when audio.musicNeedsTap => ('恢复音乐', Icons.play_circle_fill_rounded),
      _ when audio.localMusicPlaying => ('伴奏中，点按静音', Icons.piano_rounded),
      _ when audio.musicBuffering => (
        '歌曲加载中，点按静音',
        Icons.cloud_download_outlined,
      ),
      _ => ('音乐静音', Icons.volume_up_rounded),
    };
    return SizedBox.square(
      dimension: 44,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onMusic,
        iconSize: 20,
        icon: Icon(icon, color: audio.musicMuted ? Colors.white70 : accent),
      ),
    );
  }

  Widget _lifeAndPause(Color accent) => DecoratedBox(
    decoration: _plumPanel(accent),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 9),
        Icon(Icons.favorite_rounded, size: 13, color: accent),
        const SizedBox(width: 4),
        Text(
          '${game.lives}',
          semanticsLabel: '生命 ${game.lives}',
          style: const TextStyle(
            color: ink,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (game.timeLeft < 30 && game.levelReady) ...[
          const SizedBox(width: 6),
          Text(
            '${game.timeLeft.ceil()}s',
            style: TextStyle(color: accent, fontSize: 11),
          ),
        ],
        if (onMusic != null) _musicButton(accent),
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            tooltip: '暂停',
            visualDensity: VisualDensity.compact,
            onPressed: onPause,
            iconSize: 14,
            icon: Icon(
              game.userPaused
                  ? CupertinoIcons.play_fill
                  : CupertinoIcons.pause_fill,
              color: ink,
            ),
          ),
        ),
      ],
    ),
  );
}

class BossHpBar extends StatelessWidget {
  const BossHpBar({
    super.key,
    required this.hp,
    required this.maxHp,
    required this.enraged,
    required this.counterWindow,
  });

  final int hp;
  final int maxHp;
  final bool enraged;
  final bool counterWindow;

  @override
  Widget build(BuildContext context) {
    final ratio = maxHp <= 0 ? 0.0 : (hp / maxHp).clamp(0.0, 1.0);
    final status = counterWindow
        ? 'Boss 狂暴 · 快门可反击'
        : enraged
        ? 'Boss 狂暴中'
        : 'Boss · 踩踏破防';
    return Container(
      constraints: const BoxConstraints(maxWidth: 260, maxHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: enraged ? MacaronColors.rose : MacaronColors.cocoa,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: Colors.black12,
                color: enraged ? MacaronColors.rose : MacaronColors.lilac,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$hp / $maxHp',
            style: TextStyle(
              fontSize: 10,
              color: MacaronColors.cocoa.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.onResume,
    required this.onQuit,
    required this.onRetry,
    required this.starTips,
    required this.runSummary,
    required this.inputMode,
    required this.onCameraChanged,
    this.closeCamera,
    this.fromLifecycle = false,
  });

  final VoidCallback onResume;
  final VoidCallback onQuit;
  final VoidCallback onRetry;
  final String starTips;
  final String runSummary;
  final InputMode inputMode;
  final bool? closeCamera;
  final ValueChanged<bool> onCameraChanged;
  final bool fromLifecycle;

  Widget _details() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        fromLifecycle ? '切到后台啦' : '暂停',
        style: Keepsake.serif.copyWith(fontSize: 23, letterSpacing: 1.6),
      ),
      const SizedBox(height: 8),
      Text(
        fromLifecycle
            ? '回来点「继续」就能接着跑～限时已帮你停住'
            : '${InputModeRules.linesFor(inputMode).join(' · ')}\n蓝台可从下穿过 · 黄台会塌 · 紫台会带着走',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: MacaronColors.cocoa.withValues(alpha: 0.72),
        ),
      ),
      const SizedBox(height: 9),
      Text(
        runSummary,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: MacaronColors.cocoa),
      ),
      const SizedBox(height: 8),
      Text(
        starTips,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: MacaronColors.rose,
        ),
      ),
      if (closeCamera != null) ...[
        const SizedBox(height: 10),
        CupertinoSlidingSegmentedControl<bool>(
          groupValue: closeCamera,
          onValueChanged: (value) {
            if (value != null) onCameraChanged(value);
          },
          children: const {
            false: Padding(padding: EdgeInsets.all(5), child: Text('看前方')),
            true: Padding(padding: EdgeInsets.all(5), child: Text('人物放大')),
          },
        ),
      ],
    ],
  );
  @override
  Widget build(BuildContext context) {
    final safeSize = MediaQuery.paddingOf(
      context,
    ).deflateSize(MediaQuery.sizeOf(context));
    final split = safeSize.height < 500 && safeSize.width >= 460;
    final details = _details();
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _menuBtn('继续', onResume, filled: true),
        const SizedBox(height: 10),
        _menuBtn('重试本关', onRetry),
        const SizedBox(height: 10),
        _menuBtn('退出选关', onQuit),
      ],
    );
    // 横屏手机上只滚动过长的说明，不把操作推到屏幕下方。
    return ColoredBox(
      color: const Color(0x92112029),
      child: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Center(
          child: Container(
            width: split ? 610 : 368,
            padding: EdgeInsets.all(split ? 18 : 22),
            decoration: BoxDecoration(
              color: Keepsake.page,
              borderRadius: BorderRadius.circular(14),
            ),
            child: split
                ? Row(
                    children: [
                      Expanded(child: SingleChildScrollView(child: details)),
                      const SizedBox(width: 20),
                      SizedBox(
                        width: 156,
                        child: SingleChildScrollView(child: actions),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [details, const SizedBox(height: 16), actions],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _menuBtn(String label, VoidCallback onTap, {bool filled = false}) {
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: filled ? Keepsake.ink : const Color(0xffebe9e1),
        borderRadius: BorderRadius.circular(9),
        onPressed: onTap,
        child: Text(
          label,
          style: TextStyle(
            color: filled ? Colors.white : MacaronColors.cocoa,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// 首次进关的操作说明；公开是为了让矮屏布局可以单独测试。
class TutorialOverlay extends StatelessWidget {
  const TutorialOverlay({
    super.key,
    required this.onDone,
    this.inputMode = InputMode.touch,
  });

  final VoidCallback onDone;
  final InputMode inputMode;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        // 矮屏（横屏手机约 375 高）上标题和“开始冒险”固定可见，只滚动中间的说明。
        child: LayoutBuilder(
          builder: (context, constraints) {
            final margin = constraints.maxHeight < 480 ? 8.0 : 20.0;
            return Container(
              width: 340,
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight - margin * 2,
              ),
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: margin),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: MacaronColors.cream,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '怎么玩',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: MacaronColors.cocoa,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final line in InputModeRules.linesFor(inputMode))
                            Text('• $line'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      color: MacaronColors.rose,
                      borderRadius: BorderRadius.circular(16),
                      onPressed: onDone,
                      child: const Text(
                        '开始冒险',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
