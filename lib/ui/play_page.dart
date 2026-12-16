import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:flame/game.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/data/synced_lyrics.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/hero_sprites.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/input_mode.dart';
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

class _PlayPageState extends State<PlayPage> with WidgetsBindingObserver {
  late final MacaronGame game;
  late final ValueNotifier<int> _hudTick;
  late final _controls = ValueNotifier((false, 0.0));
  final _keyboardControls = ValueNotifier((false, 0.0));
  Record? _lastHeader;
  final _lyric = ValueNotifier<String?>(null);
  List<LyricLine> _lyrics = const [];
  bool _hasLyricFont = false;

  Future<void> _prepareLyrics() async {
    final lines = await SyncedLyrics.instance.load(
      SongProfile.songIndexOf(widget.worldIndex),
    );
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

  // 常规跑动时只有秒数会变。冷却进度只更新触控区。
  void _refreshHud() {
    if (!mounted) return;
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
    final audio = AudioService.instance;
    final stamp = audio.currentSongPosition;
    _lyric.value =
        stamp == null ||
            audio.currentSong != SongProfile.songIndexOf(widget.worldIndex)
        ? null
        : SyncedLyrics.lineAt(_lyrics, stamp);
    final boss = game.boss;
    final next = (
      game.levelReady,
      game.lives,
      game.totalCoins,
      game.collected,
      game.score,
      game.timeLeft.ceil(),
      game.timeLeft < 30,
      game.comboCount,
      game.poweredUpVisible,
      game.routeCue,
      audio.musicNeedsTap,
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
      boss?.enraged,
      boss?.canReceiveProjectile,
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
      // ignore: unawaited_futures
      HeroSprites.preload();
      // ignore: unawaited_futures
      WorldArt.preload();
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
    // ignore: unawaited_futures
    _prepareLyrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // ignore: unawaited_futures
    AudioService.instance.stopBgm(owner: this);
    _focus.dispose();
    _hudTick.dispose();
    _lyric.dispose();
    _controls.dispose();
    _keyboardControls.dispose();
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
      // 一律停 BGM，避免教程/结算时切后台还响
      // ignore: unawaited_futures
      AudioService.instance.pauseBgm();
      if (_showTutorial || _busy || game.userPaused) {
        return;
      }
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
      } else if (!game.userPaused) {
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

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final down = event is KeyDownEvent;
    final up = event is KeyUpEvent;
    if (!down && !up) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (down &&
        const [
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
          LogicalKeyboardKey.keyF,
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.shiftRight,
        ].contains(key)) {
      _setInputMode(InputMode.keyboard);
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
    if (key == LogicalKeyboardKey.keyF) {
      game.setShootPressed(down);
      return KeyEventResult.handled;
    }
    if (down && key == LogicalKeyboardKey.keyJ) {
      game.activateSkill(game.songTheme.signatureSkill);
      return KeyEventResult.handled;
    }
    final pressed = down;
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
      game.setJumpHeld(pressed);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _showFreshAchievements() async {
    final fresh = await SaveService.instance.takeNewlyUnlockedAchievements();
    if (!mounted || fresh.isEmpty) {
      return;
    }
    for (final a in fresh) {
      if (!mounted) {
        return;
      }
      showAchievementToast(context, a.title, icon: a.icon, landscape: true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }

  Future<void> _handleWin(LevelResult result) async {
    if (_busy || !mounted) {
      return;
    }
    _busy = true;
    if (widget.levelIndex == GameConstants.depthLevelIndex) {
      await _finishDepth(result);
      return;
    }
    final global = SaveService.toGlobal(widget.worldIndex, widget.levelIndex);
    final snapshot = await _saveLevelResult(result, global);
    if (!mounted) return;
    await _showFreshAchievements();
    if (!mounted) return;

    final ending =
        LyricWorld.memories[SongProfile.songIndexOf(widget.worldIndex)].ending;
    final storyFinished = global + 1 == SongProfile.storyLevels;
    if (storyFinished && !SaveService.instance.allClearCelebrated) {
      await _celebrateAlbum(result, snapshot + ending);
    } else if (widget.levelIndex == GameConstants.levelsPerWorld - 1) {
      await _celebrateWorld(result, global, snapshot + ending);
    } else {
      await _showLevelResult(result, global, snapshot);
    }
  }

  Future<String> _saveLevelResult(LevelResult result, int global) async {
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
          '分数 ${result.score} · 糖果 ${result.coins}/${game.totalCoins}',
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
          '去商店换一套纪念外观吧\n'
          '全通成就已点亮，随时可以三星重刷～',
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
      title: '🌍 世界通关！',
      body:
          '《${SongProfile.of(widget.worldIndex).title}》 · 合照 ${widget.worldIndex + 1}/${SongProfile.songs.length}\n'
          '$ending\n'
          '${List.filled(result.stars, '★').join()} · 分数 ${result.score}\n'
          '世界通关糖果已进钱包\n'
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
    await showMacaronDialog<void>(
      context: context,
      landscape: true,
      celebration: true,
      title: '${List.filled(result.stars, '★').join()} 过关',
      body:
          '${LevelNames.of(widget.worldIndex, widget.levelIndex)}\n'
          '$snapshot'
          '${game.phrase.pattern == null
              ? ""
              : game.phrase.reply == null
              ? "纸鸟带走了你的三个音。\n"
              : "路灯唱出了你在《素颜》留下的三个音。\n"}'
          '分数 ${result.score}\n'
          '糖果 ${result.coins}/${game.totalCoins} · 踩怪 ${result.kills}\n'
          '剩余 ${result.timeLeft} 秒\n'
          '${game.starTips()}',
      actions: [_levelSelectAction(), _nextAction(global, '下一关')],
    );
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
      title: '再试一次嘛',
      body: '本关分数 ${game.score}\n检查点会记住你跑过的旗子哦',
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
    if (_showTutorial || _busy) {
      return;
    }
    AudioService.instance.click();
    final pausing = !game.userPaused;
    setState(() {
      game.setPaused(pausing);
      if (!pausing) {
        _lifecyclePaused = false;
      }
    });
    if (pausing) {
      // ignore: unawaited_futures
      AudioService.instance.pauseBgm();
    } else {
      // ignore: unawaited_futures
      AudioService.instance.resumeBgm();
    }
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
            setState(() {
              game.setPaused(false);
            });
            // ignore: unawaited_futures
            AudioService.instance.resumeBgm();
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
    await SaveService.instance.setTutorialDone();
    await AudioService.instance.unlockAudio();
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
    onGeometryChanged: game.clearInput,
    child: Builder(builder: _buildPlayView),
  );

  Widget _buildPlayView(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final levelTitle = LevelNames.of(widget.worldIndex, widget.levelIndex);
    final sky = WorldCatalog.paletteOf(widget.worldIndex).skyBottom;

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
            RepaintBoundary(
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
            ),
            Positioned(
              top: pad.top + 8,
              left: 12 + pad.left,
              right: 12 + pad.right,
              child: ValueListenableBuilder<int>(
                valueListenable: _hudTick,
                builder: (_, _, _) => _GameHudHeader(
                  game: game,
                  lyrics: game.userPaused || _showTutorial ? null : _lyric,
                  lyricFont: _hasLyricFont,
                  title: game.playerRoleLabel == null
                      ? levelTitle
                      : '${game.playerRoleLabel} · $levelTitle',
                  onMusic:
                      AudioService.instance.musicNeedsTap &&
                          !game.userPaused &&
                          !_showTutorial
                      ? _onControlInteract
                      : null,
                  onPause: (_showTutorial || _busy) ? null : _togglePause,
                ),
              ),
            ),
            if (!game.userPaused && !_showTutorial)
              Positioned(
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
                        scale: SaveService.instance.controlScale,
                        compact: true,
                        onInteract: _onControlInteract,
                        onLeft: (v) => game.leftPressed = v,
                        onRight: (v) => game.rightPressed = v,
                        onRun: (v) => game.runPressed = v,
                        onDuck: game.setDuckPressed,
                        onJumpHeld: game.setJumpHeld,
                        onVertical: (v) {
                          game.upPressed = v < 0;
                          game.downPressed = v > 0;
                        },
                        onSkill: () =>
                            game.activateSkill(game.songTheme.signatureSkill),
                        onShoot: state.$1 ? game.setShootPressed : null,
                        skillCooldown: state.$2,
                        skillTint: game.songTheme.light,
                        skillLabel: game.songTheme.signatureSkill.shortLabel,
                      ),
                    ),
                  ),
                ),
              ),
            if (!game.userPaused &&
                !_showTutorial &&
                _inputMode == InputMode.keyboard)
              Positioned(
                left: pad.left + 14,
                bottom: pad.bottom + 12,
                child: RepaintBoundary(
                  child: ValueListenableBuilder<(bool, double)>(
                    valueListenable: _keyboardControls,
                    builder: (_, state, _) => _KeyboardSkill(
                      theme: game.songTheme,
                      cooldown: state.$2,
                      extra: state.$1,
                      onTap: () => _setInputMode(InputMode.touch),
                    ),
                  ),
                ),
              ),
            if (game.userPaused && !_showTutorial)
              _PauseOverlay(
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
                    '糖果 ${game.collected}/${game.totalCoins}  ·  '
                    '${game.score} 分  ·  剩 ${game.timeLeft.ceil()} 秒',
                onResume: _togglePause,
                onQuit: _confirmExit,
                onRetry: () {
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
            if (_showTutorial)
              TutorialOverlay(onDone: _dismissTutorial, inputMode: _inputMode),
          ],
        ),
      ),
    );
  }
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
              SizedBox.square(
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
              ),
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
                  '   F  射击',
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
  });

  final String line;
  final bool lyricFont;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xa6302334),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          line,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: lyricFont ? MacaronColors.lyricFallbackFamily : null,
            color: const Color(0xfffff5ee),
            height: 1.2,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

BoxDecoration _plumPanel(Color accent) => BoxDecoration(
  color: const Color(0xec302334),
  border: Border.all(color: accent.withValues(alpha: .57)),
  borderRadius: BorderRadius.circular(13),
);

class _GameHudHeader extends StatelessWidget {
  const _GameHudHeader({
    required this.game,
    required this.title,
    required this.lyrics,
    required this.lyricFont,
    this.onMusic,
    this.onPause,
  });

  final MacaronGame game;
  final String title;
  final ValueListenable<String?>? lyrics;
  final bool lyricFont;
  final VoidCallback? onMusic;
  final VoidCallback? onPause;

  @override
  Widget build(BuildContext context) {
    final boss = game.boss;
    final inFight = boss != null && !boss.dead;
    final accent = game.role == PlayerRole.lumei
        ? Color.lerp(game.songTheme.light, const Color(0xfff5a6b9), .30)!
        : game.songTheme.light;
    final cue = inFight
        ? (boss.canReceiveProjectile
              ? '现在，打糖弹！'
              : boss.enraged
              ? '先闪开，等机会'
              : '从上面踩，别正面撞')
        : game.weaponVisible
        ? '糖弹可用'
        : game.poweredUpVisible
        ? '现在能跳得更高'
        : game.timeLeft < 30 && game.levelReady
        ? '时间不多啦，先找出口'
        : game.routeCue ??
              (game.levelReady &&
                      GameConstants.timeLimitFor(
                                game.level.difficulty,
                                mapWidth: game.level.width,
                              ) -
                              game.timeLeft <
                          4
                  ? '走吧，一起跑'
                  : null);
    // 深处关卡从高台起跳时，角色会进入顶栏中偏左的位置。
    // 为长歌词预留右侧空间；不随跳跃挪动字幕，也不裁剪地图。
    final depthCaption =
        game.levelIndex == GameConstants.depthLevelIndex &&
        cue == null &&
        lyrics != null;
    const ink = Color(0xfffff6ef);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: depthCaption ? 16 : 10,
          fit: FlexFit.tight,
          child: Align(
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
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          flex: depthCaption ? 11 : 17,
          fit: FlexFit.tight,
          child: cue == null
              ? lyrics == null
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: Alignment.topCenter,
                        child: ValueListenableBuilder<String?>(
                          valueListenable: lyrics!,
                          builder: (_, line, _) =>
                              line == null || line.trim().isEmpty
                              ? const SizedBox.shrink()
                              : GameLyricCaption(
                                  line: line,
                                  lyricFont: lyricFont,
                                ),
                        ),
                      )
              : Align(
                  alignment: Alignment.topCenter,
                  child: DecoratedBox(
                    decoration: _plumPanel(accent),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(9, 5, 9, 5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                size: 11,
                                color: accent,
                              ),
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
                          if (inFight) ...[
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 78,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: boss.maxHp > 0
                                      ? (boss.hp / boss.maxHp).clamp(0.0, 1.0)
                                      : 0,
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
                  ),
                ),
        ),
        const SizedBox(width: 6),
        DecoratedBox(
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
              if (onMusic != null)
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: '播放音乐',
                    onPressed: onMusic,
                    iconSize: 17,
                    icon: Icon(Icons.music_note_rounded, color: accent),
                  ),
                ),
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
        ),
      ],
    );
  }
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
        ? 'Boss 狂暴 · 糖弹可反击'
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

  @override
  Widget build(BuildContext context) {
    final safeSize = MediaQuery.paddingOf(
      context,
    ).deflateSize(MediaQuery.sizeOf(context));
    final split = safeSize.height < 500 && safeSize.width >= 460;
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          fromLifecycle ? '切到后台啦' : '暂停',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: MacaronColors.cocoa,
          ),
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
      color: Colors.black45,
      child: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Center(
          child: Container(
            width: split ? 568 : 300,
            padding: EdgeInsets.all(split ? 18 : 22),
            decoration: BoxDecoration(
              color: MacaronColors.cream,
              borderRadius: BorderRadius.circular(22),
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
        color: filled ? MacaronColors.rose : Colors.white,
        borderRadius: BorderRadius.circular(16),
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
