import 'package:macaron_girlfriend_run/data/suyan_depth_eaves.dart';
import 'package:macaron_girlfriend_run/data/dawn_depth_course.dart';
import 'package:macaron_girlfriend_run/data/who_depth_echo.dart';
import 'package:macaron_girlfriend_run/data/white_depth_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_finale_course.dart';
import 'package:macaron_girlfriend_run/data/answer_court.dart';
import 'package:macaron_girlfriend_run/game/render/answer_court_art.dart';
import 'package:macaron_girlfriend_run/data/white_finale_course.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_crown_art.dart';
import 'package:macaron_girlfriend_run/data/dawn_crown_course.dart';
import 'package:macaron_girlfriend_run/data/white_snow_course.dart';
import 'package:macaron_girlfriend_run/game/render/white_snow_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sand_art.dart';
import 'package:macaron_girlfriend_run/data/white_meadow_course.dart';
import 'package:macaron_girlfriend_run/game/render/white_hoop_art.dart';
import 'package:macaron_girlfriend_run/game/entities/white_hoop_ride.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_slip_art.dart';
import 'package:macaron_girlfriend_run/data/dawn_slip_course.dart';
import 'package:macaron_girlfriend_run/game/render/white_silver_art.dart';
import 'package:macaron_girlfriend_run/data/white_silver_course.dart';
import 'package:macaron_girlfriend_run/game/entities/silver_lift_pair.dart';
import 'package:macaron_girlfriend_run/game/entities/canyon_mirror_gate.dart';
import 'package:macaron_girlfriend_run/data/white_spiral_course.dart';
import 'package:macaron_girlfriend_run/game/render/white_spiral_art.dart';
import 'package:macaron_girlfriend_run/game/entities/petal_bridge_bud.dart';
import 'package:macaron_girlfriend_run/game/entities/petal_step.dart';
import 'package:macaron_girlfriend_run/data/silent_tunnel.dart';
import 'package:macaron_girlfriend_run/data/question_storm.dart';
import 'package:macaron_girlfriend_run/data/paired_mirror_bridge.dart';
import 'package:macaron_girlfriend_run/data/nameless_tower.dart';
import 'package:macaron_girlfriend_run/game/entities/silent_tunnel_membrane.dart';
import 'package:macaron_girlfriend_run/game/entities/storm_question_crate.dart';
import 'package:macaron_girlfriend_run/game/entities/mirror_balance_deck.dart';
import 'package:macaron_girlfriend_run/data/echo_hall.dart';
import 'package:macaron_girlfriend_run/data/lost_maze_stairs.dart';
import 'package:macaron_girlfriend_run/data/lost_wayfinder.dart';
import 'package:macaron_girlfriend_run/data/lost_depth_service.dart';
import 'package:macaron_girlfriend_run/data/lost_roof_return.dart';
import 'package:macaron_girlfriend_run/game/render/lost_wayfinder_art.dart';
import 'package:macaron_girlfriend_run/game/entities/echo_hall_shell.dart';
import 'package:macaron_girlfriend_run/data/pale_photo_rail.dart';
import 'package:macaron_girlfriend_run/data/suyan_bell_gallery.dart';
import 'package:macaron_girlfriend_run/game/entities/photo_impact_pad.dart';
import 'package:macaron_girlfriend_run/game/entities/suyan_window_bell.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_bell_art.dart';
import 'package:macaron_girlfriend_run/game/entities/lost_maze_gate.dart';
import 'package:macaron_girlfriend_run/game/render/echo_hall_art.dart';
import 'package:macaron_girlfriend_run/data/lamp_steps.dart';
import 'package:macaron_girlfriend_run/game/render/lamp_steps_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_river_art.dart';
import 'package:macaron_girlfriend_run/data/white_river_course.dart';
import 'package:macaron_girlfriend_run/game/entities/fog_tower_wind.dart';
import 'package:macaron_girlfriend_run/data/shadow_bubble_course.dart';
import 'package:macaron_girlfriend_run/game/entities/shadow_bubble_relay.dart';
import 'package:macaron_girlfriend_run/game/render/shadow_bubble_art.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

import 'dart:async';
import 'dart:math' as math;
import 'package:macaron_girlfriend_run/game/render/guardian_art.dart';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/game/effects/star_effects.dart';
import 'package:macaron_girlfriend_run/game/render/letter_bird.dart';
import 'package:macaron_girlfriend_run/data/dawn_alarm_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_tide_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/suyan_slope.dart';
import 'package:macaron_girlfriend_run/data/suyan_veil.dart';
import 'package:macaron_girlfriend_run/data/suyan_dew.dart';
import 'package:macaron_girlfriend_run/data/suyan_canyon.dart';
import 'package:macaron_girlfriend_run/data/suyan_light_bridge.dart';
import 'package:macaron_girlfriend_run/data/suyan_flower_field.dart';
import 'package:macaron_girlfriend_run/data/white_mane_cave.dart';
import 'package:macaron_girlfriend_run/data/white_rein_pasture.dart';
import 'package:macaron_girlfriend_run/data/white_saddle_course.dart';
import 'package:macaron_girlfriend_run/data/lost_turn.dart';
import 'package:macaron_girlfriend_run/data/mist_rail_course.dart';
import 'package:macaron_girlfriend_run/data/lost_seam.dart';
import 'package:macaron_girlfriend_run/data/briar_corridor.dart';
import 'package:macaron_girlfriend_run/data/quiet_steps.dart';
import 'package:macaron_girlfriend_run/data/quiet_cloud.dart';
import 'package:macaron_girlfriend_run/data/quiet_moon_bridge.dart';
import 'package:macaron_girlfriend_run/data/quiet_firefly.dart';
import 'package:macaron_girlfriend_run/data/quiet_hall.dart';
import 'package:macaron_girlfriend_run/data/quiet_comet.dart';
import 'package:macaron_girlfriend_run/data/quiet_nap.dart';
import 'package:macaron_girlfriend_run/data/quiet_whisper.dart';
import 'package:macaron_girlfriend_run/data/quiet_depth_garden.dart';
import 'package:macaron_girlfriend_run/data/quiet_star_vault.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_star_vault_art.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/effects/fx_layer.dart';
import 'package:macaron_girlfriend_run/game/effects/score_candy_burst.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_tide_surge.dart';
import 'package:macaron_girlfriend_run/game/entities/dawn_sun_mirrors.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/entities/comet_stride.dart';
import 'package:macaron_girlfriend_run/game/entities/firefly_deck.dart';
import 'package:macaron_girlfriend_run/game/entities/dew_membrane.dart';
import 'package:macaron_girlfriend_run/game/entities/canyon_climb.dart';
import 'package:macaron_girlfriend_run/game/entities/bridge_grip.dart';
import 'package:macaron_girlfriend_run/game/entities/briar_latch.dart';
import 'package:macaron_girlfriend_run/game/entities/mist_rail_signal.dart';
import 'package:macaron_girlfriend_run/game/enemy_patrol.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_alarm_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_tide_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_rein_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_saddle_art.dart';
import 'package:macaron_girlfriend_run/game/render/terrain_renderer.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_slope_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_turn_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_seam_art.dart';
import 'package:macaron_girlfriend_run/game/render/briar_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_steps_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_cloud_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_moon_bridge_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_hall_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_comet_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_nap_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_whisper_art.dart';
import 'package:macaron_girlfriend_run/game/render/song_backdrop.dart';
import 'package:macaron_girlfriend_run/game/visual_frame_pacing.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 关卡结果
class LevelResult {
  const LevelResult({
    required this.cleared,
    required this.score,
    required this.coins,
    required this.stars,
    required this.kills,
    required this.timeLeft,
    this.bossCleared = false,
  });

  final bool cleared;
  final int score;
  final int coins;
  final int stars;
  final int kills;
  final int timeLeft;
  final bool bossCleared;
}

enum BossShortcut { arena, flag }

enum _BossHit { stomp, projectile, blossom }

/// 马卡龙平台跳跃主游戏
class MacaronGame extends FlameGame with VisualFramePacing {
  MacaronGame({
    required this.worldIndex,
    required this.levelIndex,
    required this.role,
    this.enableSyncedLyrics = false,
    this.focusCameraOnMobile = false,
    this.enableWiderMapCamera = false,
    this.renderFrameLimit = 0,
    this.onHudChanged,
    this.onWin,
    this.onLoseLife,
    this.onGameOver,
  }) : palette = WorldCatalog.paletteOf(worldIndex);

  final int worldIndex;
  final int levelIndex;
  final PlayerRole role;
  String? get playerRoleLabel => role == PlayerRole.lumei ? '噜妹' : null;
  final bool enableSyncedLyrics;
  bool focusCameraOnMobile;
  final bool enableWiderMapCamera;
  @override
  final int renderFrameLimit;

  void setCloseCamera(bool value) {
    if (focusCameraOnMobile == value) return;
    focusCameraOnMobile = value;
    _snapCamera();
    if (userPaused && isAttached) renderBox.markNeedsPaint();
  }

  final VoidCallback? onHudChanged;
  final void Function(LevelResult result)? onWin;
  final VoidCallback? onLoseLife;
  final VoidCallback? onGameOver;

  late LevelData level;
  final WorldPalette palette;
  late GirlfriendPlayer player;
  late Vector2 spawnPoint;

  final List<TerrainTile> terrain = [];
  final List<MacaronCoin> coins = [];
  final List<SoftEnemy> enemies = [];
  final List<PetalStep> _petalSteps = [];
  bool _bloomRelay = false;
  SoftEnemy? _firstFlightGuest;
  bool _welcomedFirstFlight = false;
  final List<EnemyCandyShot> _enemyShots = [];
  final List<StickyCandyPatch> _enemyTraps = [];
  final List<CandyShockwave> _enemyShockwaves = [];
  final List<PlayerCandyShot> _playerShots = [];
  final List<QuestionBlock> blocks = [];
  final List<PowerMacaron> powers = [];
  final List<GunPickup> gunPickups = [];
  final List<PeaSeed> peaSeeds = [];
  final List<VehiclePickup> vehiclePickups = [];
  final List<BonusPickup> bonusPickups = [];

  /// 关掉后不放超人/飞机/口香糖道具（路线机器人测试需要固定的基础物理）。
  @visibleForTesting
  static bool spawnBonusPickups = true;
  final List<LifeHeart> hearts = [];
  final List<SpringPad> springs = [];
  final List<CheckpointPad> checkpoints = [];
  final List<StagePlatform> stagePlatforms = [];
  final _moonLinks = <StagePlatform, StagePlatform>{};
  final List<MistRailSignal> _mistSignals = [];
  ShadowBubbleRelay? _shadowRelay;
  CanyonMirrorGate? _canyonMirror;
  FogTowerWind? _towerWind;
  PetalBridgeBud? _petalBridge;
  SilentTunnelMembrane? _silentTunnel;
  MirrorBalancePair? _mirrorBalance;
  final _stormCrates = <StormQuestionCrate>[];
  EchoHallShell? _echoShell;
  final _windowBells = <SuyanWindowBell>[];
  final _photoPads = <PhotoImpactPad>[];
  LostMazeGate? _lostMaze;
  LostWayfinderLamp? _wayfinder;
  final List<BriarLatch> _briars = [];
  DawnAlarm? _dawnAlarm;
  QuietCloudBud? _quietBud;
  QuietHallRoost? _hallRoost;
  CometStride? _cometStride;
  NapCloud? _napCloud;
  QuietWhisperBells? _whisperBells;
  QuietStarVaultChime? _quietVault;
  SoftEnemy? _whisperGuard;
  Vector2? _quietSpringPoint;
  DawnTideSurge? _dawnTide;
  DawnSunMirrors? _sunMirrors;
  StagePlatform? _seaSlide;
  StagePlatform? _sandRoof;
  StagePlatform? _crownLedge;
  bool _onCrownLedge = false;
  StagePlatform? _snowBellBridge;
  SoftEnemy? _snowFalcon;
  SilverLiftPair? _silverLifts;
  WhiteHoopRide? _hoopRide;
  GoalFlag? goal;
  MacaronBoss? boss;
  bool _touchedLockedFlag = false;
  Vector2? _arenaRetry;
  late FxLayer fx;
  AmbientSparkles? ambient;

  bool leftPressed = false;
  bool rightPressed = false;
  bool runPressed = false;
  bool duckPressed = false;

  /// 摇杆上推 / 下拉（飞机飞行时控制升降）。
  bool upPressed = false;
  bool downPressed = false;
  bool jumpHeld = false;
  bool shootPressed = false;
  bool _jumpArmed = true;
  bool jumpPressedEdge = false;

  bool userPaused = false;
  bool levelReady = false;
  Rect? _veilWind;
  CanyonClimb? _canyonClimb;
  BridgeGrip? _bridgeGrip;
  SoftEnemy? _flowerWatcher;
  bool _caughtVeilWind = false;
  bool _finished = false;
  int collected = 0;
  late final int photoTarget = LyricWorld.snapshotTarget(levelIndex);
  bool get photoDeveloped =>
      levelIndex < GameConstants.depthLevelIndex && collected >= photoTarget;
  late final _backdrop = world.children.whereType<WorldBackdrop>().first;
  late final phrase = MemoryPhrase(
    reply: songTheme == SongWorldTheme.lost
        ? SaveService.instance.firstPhrase
        : null,
  );
  late final songTheme = SongWorldTheme.forWorld(worldIndex);
  double _songMagnetTimer = 0;
  int get songRewardProgress => collected % SongWorldTheme.rewardInterval;
  int totalCoins = 0;
  int score = 0;
  int lives = GameConstants.startingLives;
  int kills = 0;
  int comboCount = 0;
  double timeLeft = GameConstants.levelTimeLimit.toDouble();
  double powerTimer = 0;
  double gunTimer = 0;
  double _peaBuddyTimer = 0;
  double vehicleTimer = 0;
  double superTimer = 0;
  double planeTimer = 0;
  double gumTimer = 0;
  double _beamCooldown = 0;
  static const double superDuration = 10;
  static const double planeDuration = 9;
  static const double gumDuration = 10;
  double _vehicleCharge = 0;
  double _vehicleBoostTimer = 0;
  double _gunCooldown = 0;
  double _plantShotCooldown = 0;
  double _skillDashTimer = 0;
  final Map<HeroSkill, double> _skillCooldowns = {
    for (final skill in HeroSkill.values) skill: 0,
  };
  double _stickySlowTimer = 0;
  double _comboTimer = 0;
  bool _pounding = false;
  bool _airHopUsed = false;
  int _airHopSerial = 0;
  int get airHopSerial => _airHopSerial;
  int _skillDirection = 1;
  double _hudAcc = 0;
  double _shakeTimer = 0;
  double _shakeMag = 0;
  double _springLock = 0;

  /// 弹簧把人弹起来之后，这一跳不能被“松开跳跃键”的短跳截断。
  bool _springBoost = false;
  double _trailAcc = 0;
  bool _deathFromTimeout = false;
  List<Rect> _cachedSolids = const [];
  List<List<Rect>> _solidsByCol = const [];

  bool get poweredUpVisible => levelReady && player.poweredUp;
  bool get weaponVisible => levelReady && gunTimer > 0;
  double get plantBuddyTimer => _peaBuddyTimer;
  double get vehicleChargeRatio => vehicleTimer > 0 ? _vehicleCharge : 0;
  bool get vehicleBoosting =>
      levelReady && vehicleTimer > 0 && !player.dead && _vehicleBoostTimer > 0;
  HeroSkill get activeSkill =>
      GameConstants.heroSkillForLevel(worldIndex, levelIndex);
  HeroSkill? _selectedSkill;

  /// 触屏技能键当前会放的技能；开局等于当关技能。
  HeroSkill get selectedSkill => _selectedSkill ?? activeSkill;

  /// 按 HeroSkill.values 顺序切到下一个，末尾回到开头；之后通知 HUD 刷新。
  void cycleSelectedSkill() {
    final values = HeroSkill.values;
    _selectedSkill = values[(selectedSkill.index + 1) % values.length];
    _notifyHud();
  }

  String get skillButtonLabel => selectedSkill.shortLabel;

  double cooldownRatioOf(HeroSkill skill) {
    final maxCd = GameConstants.skillCooldownFor(
      skill,
      levelReady ? level.difficulty : 1,
    );
    if (maxCd <= 0) {
      return 0;
    }
    return ((_skillCooldowns[skill] ?? 0) / maxCd).clamp(0.0, 1.0);
  }

  double get skillCooldownRatio => cooldownRatioOf(selectedSkill);

  double mathMax(double a, double b) => a > b ? a : b;

  @override
  Color backgroundColor() => palette.skyBottom;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    unawaited(GuardianArt.preloadForWorld(worldIndex));
    level = LevelCatalog.load(worldIndex, levelIndex);
    lives = GameConstants.startingLivesFor(
      level.difficulty,
      mapWidth: level.width,
      enemyCount: level.rows.join().split(RegExp('[AEGRTLYJ]')).length - 1,
    );
    _buildLevel();
    fx.playerCenter = () => _playerHitbox().center;
    if (levelIndex < GameConstants.depthLevelIndex) {
      world.add(LetterBird(player, phrase, songTheme));
    }
    timeLeft = GameConstants.timeLimitFor(
      level.difficulty,
      mapWidth: level.width,
    );
    camera.viewfinder.anchor = Anchor.center;
    levelReady = true;
    _notifyHud();
    // 尺寸就绪后再对准镜头
    if (size.x > 0 && size.y > 0) {
      _snapCamera();
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      clearInput();
      _snapCamera();
    }
  }

  void _notifyHud() => onHudChanged?.call();

  void _buildLevel() {
    _clearEnemyShots();
    _clearEnemyTraps();
    _clearEnemyShockwaves();
    _stickySlowTimer = 0;
    for (final shot in _playerShots) {
      shot.consume();
    }
    _playerShots.clear();
    terrain.clear();
    coins.clear();
    enemies.clear();
    blocks.clear();
    powers.clear();
    gunPickups.clear();
    peaSeeds.clear();
    vehiclePickups.clear();
    bonusPickups.clear();
    superTimer = 0;
    planeTimer = 0;
    gumTimer = 0;
    _beamCooldown = 0;
    hearts.clear();
    springs.clear();
    checkpoints.clear();
    stagePlatforms.clear();
    _photoPads.clear();
    _windowBells.clear();
    _stormCrates.clear();
    _moonLinks.clear();
    _mistSignals.clear();
    _briars.clear();
    _dawnAlarm = null;
    _quietBud = null;
    _hallRoost = null;
    _flowerWatcher = null;
    _whisperGuard = null;
    _whisperBells = null;
    _quietVault = null;
    _quietSpringPoint = null;
    _veilWind = null;
    _caughtVeilWind = false;
    goal = null;
    boss = null;
    gunTimer = 0;
    comboCount = 0;
    _comboTimer = 0;
    _peaBuddyTimer = 0;
    vehicleTimer = 0;
    _clearVehicleDrive();
    _gunCooldown = 0;
    _plantShotCooldown = 0.7;
    world.removeAll(world.children.toList());

    final tile = GameConstants.tileSize;
    final mapWidth = level.width * tile;
    final sceneSeed = GameConstants.sceneSeedFor(worldIndex, levelIndex);
    spawnPoint = Vector2(tile * 2, tile * 8);
    final groundY = (level.height - 1) * tile;
    _napCloud = worldIndex == 3 && levelIndex == 7
        ? NapCloud(
            Vector2(
              (QuietNap.den.col + .5) * tile,
              groundY - (1 + QuietNap.den.rise) * tile - 28,
            ),
            Vector2(
              (QuietNap.pillow.col + .5) * tile,
              groundY - (1 + QuietNap.pillow.rise) * tile - 34,
            ),
          )
        : null;
    if (_napCloud case final cloud?) world.add(cloud);
    _cometStride = worldIndex == 3 && levelIndex == 6
        ? CometStride(groundY - tile)
        : null;
    _bridgeGrip = worldIndex == 0 && levelIndex == 6
        ? BridgeGrip(groundY - tile)
        : null;
    if (_bridgeGrip case final grip?) world.add(grip);
    _canyonClimb = worldIndex == 0 && levelIndex == 5
        ? CanyonClimb(groundY - tile)
        : null;

    world.add(
      WorldBackdrop(
        worldIndex: worldIndex,
        mapWidth: mapWidth,
        mapHeight: level.height * tile,
      ),
    );
    ambient = AmbientSparkles(
      mapWidth: mapWidth,
      tint: songTheme.light,
      groundY: groundY,
      kind: switch (songTheme) {
        SongWorldTheme.firstLove => AmbientKind.petal,
        SongWorldTheme.reflection => AmbientKind.bubble,
        SongWorldTheme.quietLove || SongWorldTheme.lost => AmbientKind.firefly,
        _ => AmbientKind.sparkle,
      },
    );
    world.add(ambient!);
    fx = FxLayer();
    world.add(fx);

    for (var y = 0; y < level.height; y++) {
      for (var x = 0; x < level.width; x++) {
        final t = level.tileAt(x, y);
        final px = x * tile;
        final py = y * tile;
        switch (t) {
          case '#':
            terrain.add(
              TerrainTile(
                rect: Rect.fromLTWH(px, py, tile, tile),
                isGround: true,
              ),
            );
            break;
          case '=':
            terrain.add(
              TerrainTile(
                rect: Rect.fromLTWH(px, py, tile, tile),
                isGround: false,
              ),
            );
            break;
          case 'D':
            terrain.add(
              TerrainTile(
                rect: Rect.fromLTWH(px, py, tile, tile),
                isGround: false,
                isDuckCeiling: true,
              ),
            );
            break;
          case 'P':
            spawnPoint = Vector2(px + tile / 2, py + tile);
            break;
          case 'F':
            goal = GoalFlag(position: Vector2(px + tile / 2, py + tile));
            break;
          case 'C':
            if (coins.length < 96) {
              coins.add(
                MacaronCoin(
                  theme: songTheme,
                  position: Vector2(px + tile / 2, py + tile / 2),
                ),
              );
            }
            break;
          case 'E':
            final count = enemies.length;
            _addEnemy(px, py, tile, EnemyKind.walker);
            if (worldIndex == 0 &&
                levelIndex == 7 &&
                x == SuyanFlowerField.watcher &&
                enemies.length > count) {
              _flowerWatcher = enemies.last;
            } else if (worldIndex == 3 && levelIndex == 8 &&
                x == QuietWhisper.sentry && enemies.length > count) {
              _whisperGuard = enemies.last;
            }
            break;
          case 'G':
            _addEnemy(px, py, tile, EnemyKind.hopper);
            break;
          case 'R':
            _addEnemy(px, py, tile, EnemyKind.bruiser);
            break;
          case 'T':
            _addEnemy(px, py, tile, EnemyKind.trapper);
            break;
          case 'A':
            _addEnemy(px, py, tile, EnemyKind.swooper);
            if (worldIndex == 1 && levelIndex == 9 &&
                x == WhiteSnowCourse.falconColumn) {
              _snowFalcon = enemies.last;
            }
            break;
          case 'L':
            _addEnemy(px, py, tile, EnemyKind.shell);
            break;
          case 'Y':
            _addEnemy(px, py, tile, EnemyKind.roller);
            break;
          case 'J':
            _addEnemy(px, py, tile, EnemyKind.popper);
            break;
          case 'B':
            boss = MacaronBoss(
              position: Vector2(px + tile / 2, py + tile),
              leftBound: px - tile * 2.5,
              rightBound: px + tile * 3.5,
              worldIndex: worldIndex,
              onShoot: _spawnEnemyShot,
              onLayTrap: _spawnEnemyTrap,
              maxHp: 3 + (worldIndex ~/ 3),
            );
            break;
          case 'K':
            checkpoints.add(
              CheckpointPad(position: Vector2(px + tile / 2, py + tile)),
            );
            break;
          case '?':
            blocks.add(QuestionBlock(position: Vector2(px, py)));
            terrain.add(
              TerrainTile(
                rect: Rect.fromLTWH(px, py, tile, tile),
                isGround: false,
              ),
            );
            break;
          case 'M':
            powers.add(
              PowerMacaron(position: Vector2(px + tile / 2, py + tile / 2)),
            );
            break;
          case 'W':
            gunPickups.add(
              GunPickup(position: Vector2(px + tile / 2, py + tile / 2)),
            );
            break;
          case 'N':
            peaSeeds.add(
              PeaSeed(position: Vector2(px + tile / 2, py + tile / 2)),
            );
            break;
          case 'V':
            vehiclePickups.add(
              VehiclePickup(position: Vector2(px + tile / 2, py + tile / 2)),
            );
            break;
          case 'H':
            hearts.add(
              LifeHeart(position: Vector2(px + tile / 2, py + tile / 2)),
            );
            break;
          case '!':
            if (worldIndex == 4 && levelIndex == 1) {
              _dawnAlarm = DawnAlarm(Vector2(px + tile / 2, py + tile));
            }
            break;
          case '@':
            if (worldIndex == 3 && levelIndex == 2) {
              _quietBud = QuietCloudBud(Vector2(px + tile / 2, py + tile / 2));
            }
            break;
          case '%':
            if (worldIndex == 0 && levelIndex == 3) {
              final floor = (level.height - 2) * tile;
              _veilWind = Rect.fromLTRB(
                px,
                floor - SuyanVeil.windTop * tile,
                SuyanVeil.windEnd * tile,
                floor - SuyanVeil.windBottom * tile,
              );
            }
            break;
          case '&':
            if (worldIndex == 3 && levelIndex == 2) {
              _quietSpringPoint = Vector2(px, py + tile - 20);
            }
            break;
          case 'b':
            if (worldIndex == 5 && levelIndex == 3) {
              _briars.add(BriarLatch(Vector2(px + tile / 2, py + tile)));
            }
            break;
          case 'S':
            springs.add(SpringPad(position: Vector2(px, py + tile - 20)));
            break;
        }
      }
    }
    _shadowRelay = worldIndex == 2 && levelIndex == 3
        ? ShadowBubbleRelay(
            Vector2(ShadowBubbleCourse.relay * tile, groundY - tile),
          )
        : null;
    if (_shadowRelay case final relay?) world.add(relay);
    _towerWind = worldIndex == 5 && levelIndex == 4
        ? FogTowerWind(groundY - tile)
        : null;
    if (_towerWind case final shaft?) world.add(shaft);
    _canyonMirror = null;
    _petalBridge = worldIndex == 5 && levelIndex == 5
        ? PetalBridgeBud(groundY - tile)
        : null;
    if (_petalBridge case final bloom?) world.add(bloom);
    _silentTunnel = worldIndex == 2 && levelIndex == 6
        ? SilentTunnelMembrane(groundY - tile)
        : null;
    if (_silentTunnel case final membrane?) world.add(membrane);
    _echoShell = worldIndex == 5 && levelIndex == 6
        ? EchoHallShell(groundY - tile)
        : null;
    if (_echoShell case final shell?) world.add(shell);
    if (worldIndex == 2 && levelIndex == 7) {
      for (final (col, rise) in QuestionStorm.crates) {
        final crate = StormQuestionCrate(col: col, floor: groundY - tile, rise: rise);
        _stormCrates.add(crate);
        stagePlatforms.add(crate.tread);
        world.add(crate);
      }
    }
    _lostMaze = null;
    _wayfinder = worldIndex == 5 && levelIndex == 8
        ? LostWayfinderLamp(groundY - (LostWayfinder.booth.rise + 1) * tile)
        : null;
    if (_wayfinder case final lamp?) world.add(lamp);
    if (worldIndex == 5 && levelIndex == 7) {
      final sentryX = (LostMazeStairs.sentry + .5) * tile;
      final sentryY = groundY - (LostMazeStairs.shoe.rise + 1) * tile;
      final guard = enemies.singleWhere(
        (enemy) => enemy.x == sentryX && enemy.y == sentryY,
      );
      final maze = LostMazeGate(guard, groundY - tile);
      _lostMaze = maze;
      stagePlatforms.addAll(maze.steps);
      world.add(maze);
    }
    _mirrorBalance = null;
    if (worldIndex == 2 && levelIndex == 8) {
      final elevation = groundY - tile * (1 + PairedMirrorBridge.rise);
      final west = MirrorBalanceDeck(
        position: Vector2(PairedMirrorBridge.first.left * tile, elevation),
        tiles: PairedMirrorBridge.first.right - PairedMirrorBridge.first.left,
        east: false,
      );
      final east = MirrorBalanceDeck(
        position: Vector2(PairedMirrorBridge.second.left * tile, elevation),
        tiles: PairedMirrorBridge.second.right - PairedMirrorBridge.second.left,
        east: true,
      );
      _mirrorBalance = MirrorBalancePair(west, east);
      stagePlatforms.addAll([west, east]);
    }
    if (worldIndex == 3 && levelIndex == 9) {
      final vault = QuietStarVaultChime(groundY - (QuietStarVault.lip.rise + 1) * tile);
      _quietVault = vault;
      world.add(vault);
    }
    if (_whisperGuard case final guard?) {
      final bells = QuietWhisperBells(guard.y);
      _whisperBells = bells;
      world.add(bells);
    }
    if (worldIndex == 0 && levelIndex == 8) {
      for (final (col: col, rise: rise) in PalePhotoRail.pads) {
        final pad = PhotoImpactPad(col: col, atY: groundY - (rise + 1) * tile);
        _photoPads.add(pad);
        world.add(pad);
      }
    }
    if (worldIndex == 0 && levelIndex == 9) {
      for (final bell in SuyanBellGallery.pendulums) {
        final unit = SuyanWindowBell(
          position: Vector2((bell.col + .5) * tile, groundY - (1 + bell.pivotRise) * tile),
          length: bell.length,
          period: bell.period,
          phase: bell.phase,
        );
        _windowBells.add(unit);
        world.add(unit);
      }
    }
    _collectStagePlatforms(tile);
    if (worldIndex == 3 && levelIndex == 5) {
      final roost = QuietHallRoost(
        Vector2((QuietHall.roost + .5) * tile, (level.height - 2) * tile),
      );
      _hallRoost = roost;
      world.add(roost);
    }
    _placeBonusPickups(tile);
    world.addAll(_briars);
    if (_dawnAlarm case final alarm?) world.add(alarm);
    if (_quietBud case final bud?) world.add(bud);
    if (worldIndex == 2 && levelIndex == 2) {
      _mistSignals.addAll([
        for (final (column, width, low) in MistRailCourse.signals)
          MistRailSignal(
            left: column * tile,
            width: width * tile,
            floor: groundY - tile,
            fixedLow: low,
          ),
      ]);
      world.addAll(_mistSignals);
    }
    _dawnTide = worldIndex == 4 && levelIndex == 2
        ? DawnTideSurge((level.height - 2) * tile)
        : null;
    if (_dawnTide case final wave?) {
      world.add(wave);
      world.add(DawnTideShelter(wave.y));
    }

    _sunMirrors = worldIndex == 4 && levelIndex == 3
        ? DawnSunMirrors((level.height - 2) * tile)
        : null;
    if (_sunMirrors case final mirrors?) world.add(mirrors);

    totalCoins = coins.length;
    _cachedSolids = terrain.map((e) => e.rect).toList(growable: false);
    _rebuildSolidBuckets();
    world.add(
      TerrainRenderer(
        solids: terrain,
        isSongDepth: levelIndex == GameConstants.depthLevelIndex,
        extendCameraEdges: enableWiderMapCamera,
        enableSyncedLyrics: enableSyncedLyrics,
        worldIndex: worldIndex,
        lyricChapter: levelIndex < GameConstants.depthLevelIndex
            ? LyricWorld.chapterFor(worldIndex, levelIndex)
            : null,
        songTheme: songTheme,
        scenes: LevelCatalog.scenesOf(worldIndex, levelIndex),
        palette: palette,
        mapWidth: mapWidth,
        groundY: groundY,
        sceneSeed: sceneSeed,
      ),
    );
    for (final component in <Component>[
      ...blocks,
      ...coins,
      ...enemies,
      ...powers,
      ...gunPickups,
      ...peaSeeds,
      ...vehiclePickups,
      ...bonusPickups,
      ...hearts,
      ...springs,
      ...checkpoints,
      ...stagePlatforms,
      if (boss != null) boss!,
      if (goal != null) goal!,
    ]) {
      world.add(component);
    }
    final cosmetic = SaveService.instance.equippedCosmeticId;
    player = GirlfriendPlayer(role: role, cosmeticId: cosmetic)
      ..position = spawnPoint.clone()
      ..isDriving = false
      ..holdingCandyGun = false;
    world.add(player);
    _notifyHud();
  }

  /// 超人 / 飞机 / 口香糖三种道具不在关卡字符里：按关卡长度的固定比例，
  /// 在附近第一块有地面且上方留空的列上方两格放置，避开敌人出生点。
  void _placeBonusPickups(double tile) {
    if (spawnBonusPickups &&
        level.levelIndex == GameConstants.depthLevelIndex) {
      // 歌曲深处：口香糖护盾放在第 2 层，超人放在第 5 层（下面的怪交给眼睛射线），
      // 中间第 4 层放一架飞机，可以飞着换层。
      final layers = LevelCatalog.depthLayers(worldIndex);
      final plan = <(BonusKind, int)>[
        (BonusKind.gum, 1),
        (BonusKind.plane, 3),
        (BonusKind.superman, 5),
      ];
      for (final (kind, k) in plan) {
        final (x0, len, _, _) = layers[k];
        final (column, row) = switch ((worldIndex, kind)) {
          (DawnDepthCourse.world, BonusKind.gum) => DawnDepthCourse.bonus.gum,
          (DawnDepthCourse.world, BonusKind.plane) => DawnDepthCourse.bonus.plane,
          (DawnDepthCourse.world, BonusKind.superman) =>
            DawnDepthCourse.bonus.superman,
          (WhiteDepthCourse.world, BonusKind.plane) => WhiteDepthCourse.bonus.plane,
          (WhiteDepthCourse.world, BonusKind.superman) => WhiteDepthCourse.bonus.superman,
          _ => (x0 + len ~/ 2,
                LevelCatalog.depthFirstRow + k * LevelCatalog.depthRowGap - 2),
        };
        bonusPickups.add(
          BonusPickup(
            kind: kind,
            position: Vector2((column + .5) * tile, (row + .5) * tile),
          ),
        );
      }
      return;
    }
    if (!spawnBonusPickups ||
        level.levelIndex >= GameConstants.levelsPerWorld - 1) {
      return; // Boss 关保持原有节奏。
    }
    // 手作关卡将额外道具放在自选支路。地面自动投放会强行换曲、清怪，
    // 甚至在低廊出口起飞撞上平台。这里只换坐标，不改道具或移动规则。
    const openingDetours = <int, List<(BonusKind, int, int)>>{
      0: [
        (BonusKind.gum, 21, 5),
        (BonusKind.superman, 74, 5),
        (BonusKind.plane, 127, 4),
      ],
      1: [
        (BonusKind.gum, 16, 3),
        (BonusKind.superman, 88, 6),
        (BonusKind.plane, 142, 5),
      ],
      2: [
        (BonusKind.gum, 56, 4),
        (BonusKind.superman, 126, 8),
        (BonusKind.plane, 151, 5),
      ],
      3: [
        (BonusKind.gum, 10, 4),
        (BonusKind.superman, 109, 10),
        (BonusKind.plane, 166, 7),
      ],
      4: [
        (BonusKind.gum, 14, 3),
        (BonusKind.superman, 130, 3),
        (BonusKind.plane, 195, 3),
      ],
      5: [
        (BonusKind.gum, 62, 7),
        (BonusKind.superman, 143, 6),
        (BonusKind.plane, 215, 6),
      ],
    };
    final detour = switch ((worldIndex, levelIndex)) {
      (3, 9) => const [
        (BonusKind.gum, 34, 6),
        (BonusKind.superman, 232, 7),
        (BonusKind.plane, 327, 6),
      ],
      (3, 8) => const [
        (BonusKind.gum, 39, 4),
        (BonusKind.superman, 193, 6),
        (BonusKind.plane, 301, 6),
      ],
      (5, 10) => const [
        (BonusKind.gum, 59, 6),
        (BonusKind.superman, 265, 5),
        (BonusKind.plane, 366, 6),
      ],
      (5, 9) => const [
        (BonusKind.gum, 36, 7),
        (BonusKind.superman, 244, 7),
        (BonusKind.plane, 345, 6),
      ],
      (5, 8) => const [
        (BonusKind.gum, 44, 5),
        (BonusKind.superman, 244, 7),
        (BonusKind.plane, 359, 6),
      ],
      (3, 7) => const [
        (BonusKind.gum, 17, 4),
        (BonusKind.superman, 211, 7),
        (BonusKind.plane, 300, 6),
      ],
      (0, 9) => const [
        (BonusKind.gum, 10, 4),
        (BonusKind.superman, 141, 4),
        (BonusKind.plane, 242, 4),
      ],
      (0, 8) => const [
        (BonusKind.gum, 10, 4),
        (BonusKind.superman, 144, 4),
        (BonusKind.plane, 241, 4),
      ],
      (0, 7) => const [
        (BonusKind.gum, 16, 4),
        (BonusKind.superman, 43, 6),
        (BonusKind.plane, 255, 6),
      ],
      (3, 6) => const [
        (BonusKind.gum, 18, 4),
        (BonusKind.superman, 175, 6),
        (BonusKind.plane, 257, 7),
      ],
      (0, 6) => const [
        (BonusKind.gum, 15, 4),
        (BonusKind.superman, 153, 6),
        (BonusKind.plane, 241, 5),
      ],
      (3, 5) => const [
        (BonusKind.gum, 17, 4),
        (BonusKind.superman, 155, 6),
        (BonusKind.plane, 248, 5),
      ],
      (0, 5) => const [
        (BonusKind.gum, 20, 4),
        (BonusKind.superman, 85, 6),
        (BonusKind.plane, 241, 5),
      ],
      (3, 4) => const [
        (BonusKind.gum, 17, 4),
        (BonusKind.superman, 76, 6),
        (BonusKind.plane, 221, 5),
      ],
      (0, 4) => const [
        (BonusKind.gum, 11, 4),
        (BonusKind.superman, 42, 5),
        (BonusKind.plane, 167, 5),
      ],
      (3, 3) => const [
        (BonusKind.gum, 12, 4),
        (BonusKind.superman, 129, 6),
        (BonusKind.plane, 237, 5),
      ],
      (0, 3) => const [
        (BonusKind.gum, 9, 4),
        (BonusKind.superman, 127, 6),
        (BonusKind.plane, 155, 6),
      ],
      (0, 2) => const [
        (BonusKind.gum, 12, 4),
        (BonusKind.superman, 101, 6),
        (BonusKind.plane, 168, 5),
      ],
      (final world, 0) => openingDetours[world],
      (0, 1) => const [
        (BonusKind.gum, 12, 5),
        (BonusKind.superman, 77, 5),
        (BonusKind.plane, 132, 7),
      ],
      (1, 2) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 15, 5),
        (BonusKind.plane, 155, 3),
      ],
      (1, 1) => const [
        (BonusKind.gum, 7, 3),
        (BonusKind.superman, 131, 4),
        (BonusKind.plane, 145, 3),
      ],
      (1, 10) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 110, 6),
        (BonusKind.plane, 275, 6),
      ],
      (1, 9) => const [
        (BonusKind.gum, 10, 2),
        (BonusKind.superman, 154, 6),
        (BonusKind.plane, 234, 6),
      ],
      (1, 8) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 130, 6),
        (BonusKind.plane, 227, 6),
      ],
      (1, 7) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 228, 7),
        (BonusKind.plane, 218, 6),
      ],
      (1, 6) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 184, 7),
        (BonusKind.plane, 207, 5),
      ],
      (1, 5) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 131, 7),
        (BonusKind.plane, 199, 5),
      ],
      (1, 4) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 207, 7),
        (BonusKind.plane, 193, 5),
      ],
      (1, 3) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 127, 7),
        (BonusKind.plane, 195, 5),
      ],
      (2, 1) => const [
        (BonusKind.gum, 11, 4),
        (BonusKind.superman, 111, 7),
        (BonusKind.plane, 153, 6),
      ],
      (2, 9) => const [
        (BonusKind.gum, 10, 4),
        (BonusKind.superman, 133, 4),
        (BonusKind.plane, 240, 4),
      ],
      (2, 8) => const [
        (BonusKind.gum, 11, 4),
        (BonusKind.superman, 86, 4),
        (BonusKind.plane, 257, 4),
      ],
      (2, 7) => const [
        (BonusKind.gum, 18, 4),
        (BonusKind.superman, 166, 4),
        (BonusKind.plane, 247, 4),
      ],
      (2, 6) => const [
        (BonusKind.gum, 18, 4),
        (BonusKind.superman, 160, 4),
        (BonusKind.plane, 221, 4),
      ],
      (2, 5) => const [
        (BonusKind.gum, 19, 5),
        (BonusKind.superman, 172, 4),
        (BonusKind.plane, 259, 5),
      ],
      (2, 4) => const [
        (BonusKind.gum, 19, 5),
        (BonusKind.superman, 201, 5),
        (BonusKind.plane, 232, 6),
      ],
      (2, 3) => const [
        (BonusKind.gum, 18, 4),
        (BonusKind.superman, 124, 7),
        (BonusKind.plane, 211, 7),
      ],
      (2, 2) => const [
        (BonusKind.gum, 17, 6),
        (BonusKind.superman, 97, 8),
        (BonusKind.plane, 186, 5),
      ],
      (5, 1) => const [
        (BonusKind.gum, 13, 4),
        (BonusKind.superman, 115, 5),
        (BonusKind.plane, 236, 5),
      ],
      (3, 2) => const [
        (BonusKind.gum, 12, 4),
        (BonusKind.superman, 145, 7),
        (BonusKind.plane, 223, 5),
      ],
      (5, 7) => const [
        (BonusKind.gum, 14, 4),
        (BonusKind.superman, 173, 4),
        (BonusKind.plane, 248, 4),
      ],
      (5, 6) => const [
        (BonusKind.gum, 14, 4),
        (BonusKind.superman, 167, 4),
        (BonusKind.plane, 251, 4),
      ],
      (5, 5) => const [
        (BonusKind.gum, 19, 5),
        (BonusKind.superman, 181, 4),
        (BonusKind.plane, 312, 5),
      ],
      (5, 4) => const [
        (BonusKind.gum, 18, 5),
        (BonusKind.superman, 172, 4),
        (BonusKind.plane, 294, 5),
      ],
      (5, 3) => const [
        (BonusKind.gum, 15, 5),
        (BonusKind.superman, 206, 6),
        (BonusKind.plane, 272, 5),
      ],
      (5, 2) => const [
        (BonusKind.gum, 17, 5),
        (BonusKind.superman, 126, 5),
        (BonusKind.plane, 217, 8),
      ],
      (3, 1) => const [
        (BonusKind.gum, 13, 4),
        (BonusKind.superman, 89, 8),
        (BonusKind.plane, 195, 5),
      ],
      (4, 10) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 157, 6),
        (BonusKind.plane, 257, 6),
      ],
      (4, 9) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 150, 6),
        (BonusKind.plane, 242, 6),
      ],
      (4, 8) => const [
        (BonusKind.gum, 11, 2),
        (BonusKind.superman, 150, 7),
        (BonusKind.plane, 227, 6),
      ],
      (4, 7) => const [
        (BonusKind.gum, 10, 2),
        (BonusKind.superman, 141, 7),
        (BonusKind.plane, 226, 6),
      ],
      (4, 6) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 151, 7),
        (BonusKind.plane, 227, 5),
      ],
      (4, 5) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 75, 7),
        (BonusKind.plane, 222, 5),
      ],
      (4, 4) => const [
        (BonusKind.gum, 8, 3),
        (BonusKind.superman, 132, 7),
        (BonusKind.plane, 220, 5),
      ],
      (4, 3) => const [
        (BonusKind.gum, 9, 3),
        (BonusKind.superman, 170, 6),
        (BonusKind.plane, 216, 7),
      ],
      (4, 2) => const [
        (BonusKind.gum, 11, 3),
        (BonusKind.superman, 184, 5),
        (BonusKind.plane, 227, 3),
      ],
      (4, 1) => const [
        (BonusKind.gum, 12, 3),
        (BonusKind.superman, 167, 4),
        (BonusKind.plane, 218, 3),
      ],
      _ => null,
    };
    if (detour != null) {
      for (final (kind, x, rise) in detour) {
        bonusPickups.add(
          BonusPickup(
            kind: kind,
            position: Vector2(
              (x + .5) * tile,
              (level.height - 2.5 - rise) * tile,
            ),
          ),
        );
      }
      return;
    }
    final plan = <(BonusKind, double)>[
      (BonusKind.gum, 0.28),
      (BonusKind.superman, 0.50),
      (BonusKind.plane, 0.72),
    ];
    final groundRow = level.height - 2; // 第一行 '#'，角色站在它上一行
    for (final (kind, fraction) in plan) {
      final base = (level.width * fraction).round();
      for (var d = 0; d < 14; d++) {
        final x = base + (d.isEven ? d ~/ 2 : -(d + 1) ~/ 2);
        if (x < 6 || x >= level.width - 6) {
          continue;
        }
        if (level.tileAt(x, groundRow) != '#') {
          continue;
        }
        var clear = true;
        for (var dx = -1; dx <= 1 && clear; dx++) {
          for (var dy = 1; dy <= 2; dy++) {
            final t = level.tileAt(x + dx, groundRow - dy);
            if (t != ' ' && t != 'C') {
              clear = false;
              break;
            }
          }
        }
        if (!clear) {
          continue;
        }
        bonusPickups.add(
          BonusPickup(
            kind: kind,
            position: Vector2(
              x * tile + tile / 2,
              (groundRow - 2) * tile + tile / 2,
            ),
          ),
        );
        break;
      }
    }
  }

  void _addEnemy(double px, double py, double tile, EnemyKind kind) {
    if (enemies.length >= GameConstants.maxActiveEnemies) {
      return;
    }
    // 高层手工敌人同样需要避开终点跑道，保留数量与种类并寻找独立巡逻空间。
    if (px > (level.width - 7) * tile) {
      int? destination;
      for (var x = level.width - 8; x >= 10 && destination == null; x--) {
        var safe = true;
        for (var near = x - 6; near <= x + 6 && safe; near++) {
          if (near < 0 || near >= level.width) {
            safe = false;
            break;
          }
          for (var row = 0; row < level.height - 2; row++) {
            if ('AEGRTLYJBSKD'.contains(level.tileAt(near, row))) {
              safe = false;
              break;
            }
          }
          if ((near - x).abs() <= 4 &&
              level.tileAt(near, level.height - 2) != '#') {
            safe = false;
          }
        }
        if (safe) destination = x;
      }
      if (destination == null) throw StateError('终点敌人缺少安全巡逻位置');
      px = destination * tile;
    }
    // 巡逻边界统一由 EnemyPatrol 计算（纯逻辑，可单测），
    // 其中包含相邻敌人之间的反应间距收紧。
    final suspended =
        worldIndex == 1 &&
        levelIndex == 3 &&
        kind == EnemyKind.walker &&
        px == WhiteSaddleCourse.hangingFoal * tile;
    final mazeWeight = worldIndex == 5 &&
        levelIndex == 7 &&
        kind == EnemyKind.walker &&
        px == LostMazeStairs.sentry * tile;
    final flowerWatch =
        worldIndex == 0 &&
        levelIndex == 7 &&
        px == SuyanFlowerField.watcher * tile;
    final whispers = worldIndex == 3 && levelIndex == 8 &&
        kind == EnemyKind.walker && px == QuietWhisper.sentry * tile;
    final towerBouncer = worldIndex == 2 &&
        levelIndex == 9 &&
        kind == EnemyKind.walker &&
        NamelessTower.steps.any((step) => px == step.col * tile);
    final snowFalcon = worldIndex == 1 && levelIndex == 9 &&
        kind == EnemyKind.swooper && px == WhiteSnowCourse.falconColumn * tile;
    final (patrolLeftX, patrolRightX) = towerBouncer
        ? (px + tile / 2, px + tile / 2)
        : snowFalcon
        ? (69.3 * tile, 71.0 * tile)
        : whispers
        ? (px + .1 * tile, px + .87 * tile)
        : suspended || mazeWeight || flowerWatch
        ? (px + .36 * tile, px + .64 * tile)
        : EnemyPatrol.boundsFor(level: level, spawnX: px, kind: kind);
    enemies.add(
      SoftEnemy(
        position: Vector2(px + tile / 2, py + tile),
        worldIndex: worldIndex,
        levelIndex: levelIndex,
        leftBound: patrolLeftX,
        rightBound: patrolRightX,
        difficulty: level.difficulty,
        speed:
            GameConstants.enemySpeedFor(level.difficulty) *
            (kind == EnemyKind.hopper ? 1.15 : 1.0),
        kind: kind,
        onSkillCue: (at, skillKind) {
          fx.enemySkill(at, skillKind);
          AudioService.instance.enemySkill();
        },
        onSwoopLand: snowFalcon ? _ringSnowBell : null,
        canSwoopAt: snowFalcon ? (x) => WhiteSnowCourse.onBell(x / tile) : null,
        onShoot: towerBouncer ? null : _spawnEnemyShot,
        onLayTrap: _spawnEnemyTrap,
        onShockwave: _spawnEnemyShockwaves,
      ),
    );
  }

  void _ringSnowBell(Vector2 landing, double target) {
    const tile = GameConstants.tileSize;
    if (_snowBellBridge case final bridge?
        when !bridge.solid && WhiteSnowCourse.hitsBell(landing.x / tile, target / tile)) {
      bridge.solid = true;
      AudioService.instance.coin();
      fx.powerUp(landing);
    }
  }

  void _spawnEnemyShot(Vector2 at, double direction) {
    if (_enemyShots.where((shot) => !shot.spent).length >= 12) {
      return;
    }
    final shot = EnemyCandyShot(
      position: at,
      direction: direction,
      speed: GameConstants.enemyProjectileSpeedFor(level.difficulty),
    );
    _enemyShots.add(shot);
    world.add(shot);
  }

  void _clearEnemyShots() {
    for (final shot in _enemyShots) {
      shot.consume();
    }
    _enemyShots.clear();
  }

  void _spawnEnemyTrap(Vector2 at) {
    _enemyTraps.removeWhere((trap) => trap.spent);
    if (_enemyTraps.length >= GameConstants.maxEnemyTraps) {
      return;
    }
    final trap = StickyCandyPatch(position: at.clone());
    _enemyTraps.add(trap);
    world.add(trap);
  }

  void _clearEnemyTraps() {
    for (final trap in _enemyTraps) {
      trap.consume();
    }
    _enemyTraps.clear();
  }

  void _spawnEnemyShockwaves(Vector2 at) {
    _enemyShockwaves.removeWhere((wave) => wave.spent);
    for (final direction in [-1.0, 1.0]) {
      if (_enemyShockwaves.length >= GameConstants.maxEnemyShockwaves) {
        return;
      }
      final wave = CandyShockwave(
        position: at.clone(),
        direction: direction,
        speed: GameConstants.enemyShockwaveSpeedFor(level.difficulty),
        range: GameConstants.enemyShockwaveRangeFor(level.difficulty),
        canTravel: _shockwaveHasGround,
      );
      _enemyShockwaves.add(wave);
      world.add(wave);
    }
  }

  bool _shockwaveHasGround(Rect body, Rect support) {
    final solids = _nearbySolids(body.expandToInclude(support));
    return !solids.any((solid) => solid.overlaps(body)) &&
        solids.any((solid) => solid.overlaps(support));
  }

  void _clearEnemyShockwaves() {
    for (final wave in _enemyShockwaves) {
      wave.consume();
    }
    _enemyShockwaves.clear();
  }

  void _rebuildSolidBuckets() {
    final cols = level.width;
    _solidsByCol = List.generate(cols, (_) => <Rect>[]);
    final tile = GameConstants.tileSize;
    for (final r in _cachedSolids) {
      final x0 = (r.left / tile).floor().clamp(0, cols - 1);
      final x1 = ((r.right - 0.01) / tile).floor().clamp(0, cols - 1);
      for (var x = x0; x <= x1; x++) {
        _solidsByCol[x].add(r);
      }
    }
  }

  /// 仅取玩家附近列的固体，降低长关扫描成本
  List<Rect> _nearbySolids(Rect hitbox) {
    if (_solidsByCol.isEmpty) {
      return _cachedSolids;
    }
    final tile = GameConstants.tileSize;
    final cols = _solidsByCol.length;
    final x0 = ((hitbox.left - tile) / tile).floor().clamp(0, cols - 1);
    final x1 = ((hitbox.right + tile) / tile).floor().clamp(0, cols - 1);
    final seen = <Rect>{};
    final out = <Rect>[];
    for (var x = x0; x <= x1; x++) {
      for (final r in _solidsByCol[x]) {
        if (seen.add(r)) {
          out.add(r);
        }
      }
    }
    if (_silentTunnel case final membrane?
        when !membrane.opened && membrane.wall.overlaps(hitbox)) {
      out.add(membrane.wall);
    }
    return out;
  }

  /// 跳跃按键按下松开必须成对，松开后才能再跳，防止连跳多动症
  void setJumpHeld(bool held) {
    if (userPaused || _finished) {
      jumpHeld = false;
      return;
    }
    if (held) {
      if (_jumpArmed && !jumpHeld) {
        jumpPressedEdge = true;
        _jumpArmed = false;
      }
      jumpHeld = true;
    } else {
      jumpHeld = false;
      _jumpArmed = true;
    }
  }

  void setDuckPressed(bool value) {
    duckPressed = value;
    if (value) {
      // 蹲下时清掉跳跃缓冲，避免刚蹲就被缓冲顶飞
      if (levelReady) {
        player.jumpBufferTimer = 0;
      }
    }
  }

  void setShootPressed(bool value) {
    shootPressed = value && gunTimer > 0;
    if (shootPressed) {
      _firePlayerShot();
    }
  }

  void _firePlayerShot() {
    if (!levelReady ||
        player.dead ||
        userPaused ||
        _finished ||
        gunTimer <= 0 ||
        _gunCooldown > 0 ||
        _playerShots.where((shot) => !shot.spent).length >=
            GameConstants.maxPlayerShots) {
      return;
    }
    _gunCooldown = 0.16; // AK-47 连发
    _spawnPlayerShot(Vector2(player.facingRight ? 1 : -1, 0), isPea: false);
    AudioService.instance.shoot();
  }

  void _tryPlantShot() {
    if (!player.hasPlantBuddy ||
        _plantShotCooldown > 0 ||
        player.dead ||
        _finished ||
        _playerShots.where((shot) => !shot.spent).length >=
            GameConstants.maxPlayerShots) {
      return;
    }
    const peaSpeed = 430.0;
    final origin = player.position + Vector2(0, -player.hitHeight * 0.98);
    Vector2? target;
    var nearest = double.infinity;
    void consider(Rect body) {
      final aim = Vector2(body.center.dx, body.center.dy);
      final delta = aim - origin;
      final distance = delta.length2;
      if (delta.x.abs() > 300 ||
          delta.y.abs() > 140 ||
          distance >= nearest ||
          !_hasClearPlantShot(origin, aim)) {
        return;
      }
      nearest = distance;
      target = aim;
    }

    for (final enemy in enemies) {
      if (!enemy.dead && !enemy.isGuarding && !_plantPeaGlances(enemy)) {
        consider(_enemyHitbox(enemy));
      }
    }
    final currentBoss = boss;
    if (currentBoss != null && !currentBoss.dead) {
      final body = _bossHitbox(currentBoss);
      final flightTime =
          (Vector2(body.center.dx, body.center.dy) - origin).length / peaSpeed;
      if (currentBoss.projectileWindowRemaining >= flightTime + 1 / 30) {
        consider(body);
      }
    }
    if (target == null) {
      _plantShotCooldown = 0.25;
      return;
    }
    final direction = target! - origin;
    _spawnPlayerShot(
      direction,
      isPea: true,
      fromPlant: true,
      speed: peaSpeed,
      origin: origin,
    );
    player.plantFired(toRight: direction.x >= 0);
    _plantShotCooldown = GameConstants.plantShotCooldownFor(level.difficulty);
    AudioService.instance.shoot();
  }

  bool _hasClearPlantShot(Vector2 from, Vector2 to) {
    final corridor = Rect.fromPoints(
      Offset(from.x, from.y),
      Offset(to.x, to.y),
    ).inflate(PlayerCandyShot.peaSize * PlayerCandyShot.hitboxScale / 2);
    final blockers = [
      ..._nearbySolids(corridor),
      for (final enemy in enemies)
        if (!enemy.dead && enemy.isGuarding) _enemyHitbox(enemy),
    ];
    for (final blocker in blockers) {
      final bounds = blocker.inflate(
        PlayerCandyShot.peaSize * PlayerCandyShot.hitboxScale / 2,
      );
      var enter = 0.0;
      var exit = 1.0;
      for (final (start, delta, min, max) in [
        (from.x, to.x - from.x, bounds.left, bounds.right),
        (from.y, to.y - from.y, bounds.top, bounds.bottom),
      ]) {
        if (delta.abs() < 0.0001) {
          if (start < min || start > max) {
            enter = 2;
            break;
          }
        } else {
          final a = (min - start) / delta;
          final b = (max - start) / delta;
          enter = math.max(enter, math.min(a, b));
          exit = math.min(exit, math.max(a, b));
        }
      }
      if (enter <= exit) {
        return false;
      }
    }
    return true;
  }

  bool _plantPeaGlances(SoftEnemy enemy) =>
      (enemy.kind == EnemyKind.bruiser || enemy.kind == EnemyKind.shell) &&
      enemy.hitPoints <= 1;

  void _spawnPlayerShot(
    Vector2 direction, {
    required bool isPea,
    bool fromPlant = false,
    bool fromPetalVolley = false,
    double speed = 520,
    Vector2? origin,
  }) {
    final shot = PlayerCandyShot(
      position:
          origin ??
          player.position +
              Vector2(player.facingRight ? 22 : -22, -player.hitHeight * 0.58),
      direction: direction,
      isPea: isPea,
      fromPlant: fromPlant,
      fromPetalVolley: fromPetalVolley,
      speed: speed,
    );
    _playerShots.add(shot);
    world.add(shot);
  }

  /// 无参时释放选中技能（触屏「换」切换的那个）；有参时只放指定技能，不改选中技能。
  void activateSkill([HeroSkill? skill]) {
    final skillToCast = skill ?? selectedSkill;
    if (!levelReady || userPaused || _finished || player.dead) {
      return;
    }
    if ((_skillCooldowns[skillToCast] ?? 0) > 0) {
      return;
    }
    if (skillToCast == HeroSkill.petalVolley &&
        _playerShots.where((shot) => !shot.spent).length >=
            GameConstants.maxPlayerShots) {
      return;
    }
    if (skillToCast == HeroSkill.airHop && !player.onGround && _airHopUsed) {
      return;
    }
    final origin = _playerHitbox().center;
    final started = _castSkill(skillToCast);
    if (!started) {
      return;
    }
    // 只记录真正施放的二段跳。渲染层不必从冷却条推断起跳时刻。
    if (skillToCast == HeroSkill.airHop) _airHopSerial++;
    fx.stars.cast(
      skillToCast,
      origin,
      _playerHitbox().center,
      player.facingRight,
    );
    _skillCooldowns[skillToCast] = GameConstants.skillCooldownFor(
      skillToCast,
      level.difficulty,
    );
    fx.heroCallout(switch (skillToCast) {
      HeroSkill.dash => '闪开，现在！',
      HeroSkill.shield => '糖盾，护住！',
      HeroSkill.petalVolley => '花瓣齐发！',
      HeroSkill.pound => '砸下去！',
      HeroSkill.airHop => '再跳一下！',
      HeroSkill.grapple => '糖线，过去！',
    }, player.position + Vector2(0, -player.hitHeight * 0.55));
    _notifyHud();
  }

  bool _castSkill(HeroSkill skill) {
    switch (skill) {
      case HeroSkill.dash:
        _skillDirection = leftPressed != rightPressed
            ? (leftPressed ? -1 : 1)
            : (player.facingRight ? 1 : -1);
        _skillDashTimer = GameConstants.playerDashDurationFor(level.difficulty);
        player.skillDashing = true;
        player.facingRight = _skillDirection > 0;
        AudioService.instance.skillDash();
        fx.skillDash(
          player.position + Vector2(0, -player.hitHeight * 0.52),
          facingRight: player.facingRight,
        );
        return true;
      case HeroSkill.shield:
        player.invincibleTimer = math.max(
          player.invincibleTimer,
          GameConstants.playerShieldDurationFor(level.difficulty),
        );
        AudioService.instance.powerUp();
        fx.powerUp(player.position.clone());
        return true;
      case HeroSkill.petalVolley:
        _firePetalVolley();
        AudioService.instance.shoot();
        return true;
      case HeroSkill.pound:
        _pounding = true;
        player.pounding = true;
        if (player.onGround) {
          _landPound();
        } else {
          player.velocity.y = 1680;
        }
        AudioService.instance.stomp();
        return true;
      case HeroSkill.airHop:
        final grounded = player.onGround || player.coyoteTimer > 0;
        final hop = player.poweredUp
            ? GameConstants.playerPoweredJumpVelocityFor(level.difficulty)
            : GameConstants.playerJumpVelocityFor(level.difficulty);
        player.velocity.y = grounded ? hop * 1.08 : hop * 0.86;
        player.onGround = false;
        player.coyoteTimer = 0;
        if (!grounded) {
          _airHopUsed = true;
        }
        player.applyDuck(false);
        AudioService.instance.jump();
        fx.jumpDust(player.position.clone(), tint: MacaronColors.lemon);
        return true;
      case HeroSkill.grapple:
        final ledge = _findGrappleLedge();
        if (ledge != null) {
          player.position = Vector2(ledge.center.dx, ledge.top);
          player.velocity.setZero();
          player.onGround = true;
          player.coyoteTimer = GameConstants.coyoteTime;
          _airHopUsed = false;
          _pounding = false;
          player.pounding = false;
        } else {
          final facing = player.facingRight ? 1.0 : -1.0;
          player.velocity
            ..x = facing * 280
            ..y = GameConstants.playerJumpVelocityFor(level.difficulty) * 0.72;
          player.onGround = false;
        }
        AudioService.instance.skillDash();
        fx.skillDash(
          player.position + Vector2(0, -player.hitHeight * 0.4),
          facingRight: player.facingRight,
        );
        return true;
    }
  }

  Rect? _findGrappleLedge() {
    final facing = player.facingRight ? 1.0 : -1.0;
    Rect? best;
    var bestScore = double.infinity;
    for (final tile in terrain) {
      final rect = tile.rect;
      final dx = (rect.center.dx - player.position.x) * facing;
      final dy = player.position.y - rect.top;
      if (dx < 20 || dx > 210 || dy < 28 || dy > 190) {
        continue;
      }
      final score = dx + dy * 0.35;
      if (score < bestScore) {
        bestScore = score;
        best = rect;
      }
    }
    return best;
  }

  void _landPound() {
    if (!_pounding && !player.pounding) {
      return;
    }
    fx.stars.burst(
      SparkEvent.impact,
      player.position.toOffset(),
      const Color(0xffffaf34),
    );
    _pounding = false;
    player.pounding = false;
    player.velocity.y =
        GameConstants.playerJumpVelocityFor(level.difficulty) * 0.42;
    _wakeDawnBridge();
    var hit = false;
    for (final enemy in List<SoftEnemy>.from(enemies)) {
      if (enemy.dead) {
        continue;
      }
      if ((enemy.position.x - player.position.x).abs() > 84) {
        continue;
      }
      if ((enemy.position.y - player.position.y).abs() > 72) {
        continue;
      }
      hit = true;
      var killed = enemy.takeStomp();
      if (!killed &&
          (enemy.kind == EnemyKind.bruiser || enemy.kind == EnemyKind.shell)) {
        killed = enemy.takeStomp();
      }
      AudioService.instance.stomp();
      if (killed) {
        fx.stompKill(enemy.position.clone());
        _defeatEnemy(enemy);
      } else {
        score += 50;
        fx.enemyCandyPop(enemy.position.clone());
      }
    }
    final currentBoss = boss;
    if (currentBoss != null &&
        !currentBoss.dead &&
        (currentBoss.x - player.x).abs() < 96 &&
        (currentBoss.y - player.y).abs() <= 72) {
      final enraged = currentBoss.stompHit();
      _registerBossDamage(currentBoss, becameEnraged: enraged);
      hit = true;
    }
    if (hit) {
      player.invincibleTimer = math.max(player.invincibleTimer, 0.28);
      _triggerShake(2);
    }
  }

  void _wakeDawnBridge() {
    final alarm = _dawnAlarm;
    if (alarm != null && alarm.wakeAt(player.position)) {
      final bridge = StagePlatform(
        position: Vector2(
          DawnAlarmCourse.crossingStart * GameConstants.tileSize,
          alarm.y,
        ),
        tiles: DawnAlarmCourse.crossingTiles,
        kind: StagePlatformKind.oneWay,
        underlay: DawnAlarmArt.bridge,
      );
      stagePlatforms.add(bridge);
      world.add(bridge);
      fx.powerUp(alarm.position - Vector2(0, 60));
      AudioService.instance.powerUp();
    }
  }

  void _firePetalVolley() {
    final activeShots = _playerShots.where((shot) => !shot.spent).length;
    final shotCount = math.min(3, GameConstants.maxPlayerShots - activeShots);
    final facing = player.facingRight ? 1.0 : -1.0;
    final middle = (shotCount - 1) / 2;
    final origin =
        player.position + Vector2(facing * 22, -player.hitHeight * 0.58);
    for (var i = 0; i < shotCount; i++) {
      _spawnPlayerShot(
        Vector2(facing, (i - middle) * 0.32),
        isPea: true,
        fromPetalVolley: true,
        speed: 470,
        origin: origin.clone(),
      );
    }
  }

  void setPaused(bool value) {
    userPaused = value;
    if (value) {
      clearInput();
      if (isAttached) renderBox.markNeedsPaint();
    } else if (paused) {
      resumeEngine();
    }
  }

  /// 清空触控/键盘输入，避免暂停后粘键
  void clearInput() {
    leftPressed = false;
    rightPressed = false;
    runPressed = false;
    duckPressed = false;
    upPressed = false;
    downPressed = false;
    jumpHeld = false;
    shootPressed = false;
    jumpPressedEdge = false;
    if (levelReady) {
      player.resetInput();
      player.applyDuck(false);
    }
  }

  /// 三星条件简述（暂停菜单用）
  String starTips() {
    if (totalCoins <= 0) {
      return '★ 通关　★★ 剩≥60秒　★★★ 剩≥90秒';
    }
    final two = (totalCoins * 0.58).ceil();
    final three = (totalCoins * 0.88).ceil();
    return '★ 通关　★★ 糖果≥$two　★★★ 糖果≥$three 且剩≥45秒';
  }

  bool get _phoneViewport => size.y <= 520 && size.x > size.y;
  bool get _focusedCamera => focusCameraOnMobile && _phoneViewport;
  bool get _wideCamera => enableWiderMapCamera && !focusCameraOnMobile;
  bool get _showNextDepth =>
      _wideCamera && levelIndex == GameConstants.depthLevelIndex;

  // Camera composition is independent of the sprite's facing direction.
  double get _cameraBias => enableWiderMapCamera || !_phoneViewport
      ? cameraLeadBias
      : (player.facingRight ? .15 : -.15);
  double _legacyLookAhead = 0;

  double _playCameraZoom() {
    if (_focusedCamera) {
      final cap = levelIndex == GameConstants.depthLevelIndex ? 1.14 : 1.24;
      return (size.x / 585).clamp(1.12, cap);
    }
    if (!_wideCamera) return 1;
    if (!_phoneViewport) return .82;
    // Readable on short landscape phones: keep a minimum world-space height
    // so the lower ledge is visible before the player commits to a descent.
    final minWorldHeight = _showNextDepth ? 560.0 : 480.0;
    final maxZoom = _showNextDepth ? .72 : .76;
    return (size.y / minWorldHeight).clamp(.56, maxZoom);
  }

  double get _cameraYOffset =>
      _showNextDepth ? 60 : (_focusedCamera ? -14 : 30);

  // Only suggest a jump for a gap at the current ground elevation that has
  // a visible landing shortly afterwards. Drops and ladders keep their design.
  bool get _inFlowerShadow {
    if (_flowerWatcher == null || !duckPressed) return false;
    const tile = GameConstants.tileSize;
    final col = (player.position.x / tile).floor();
    return (player.position.y - (level.height - 2) * tile).abs() < 5 &&
        level.tileAt(col, level.height - 3) == SuyanFlowerField.shadowMarker;
  }

  String? get routeCue {
    if (!levelReady || player.dead) return null;
    if (_bridgeGrip?.holding ?? false) {
      return player.position.x >= SuyanLightBridge.balcony.left * GameConstants.tileSize
          ? '松开跳，落到小台'
          : '按住跳，沿灯绳向前';
    }
    if (worldIndex == 4 && levelIndex == 7 && player.x >= 55 * GameConstants.tileSize &&
        player.x < 72 * GameConstants.tileSize) {
      return player.y < (level.height - 5) * GameConstants.tileSize
          ? '向右落到桥上'
          : '对准灯光，停住再向上跳';
    }
    if (!player.visuallyGrounded) return null;
    final dir = player.facingRight ? 1 : -1;
    final tile = GameConstants.tileSize;
    final col = (player.position.x / tile).floor();
    if (worldIndex == 3 && levelIndex == GameConstants.depthLevelIndex &&
        (player.y - QuietDepthGarden.shelfRow * tile).abs() < 7 &&
        col >= QuietDepthGarden.first - 2 && col <= QuietDepthGarden.alcoveEnd) {
      return col >= QuietDepthGarden.eavesEnd
          ? '拿到心后，蹲着向左走'
          : '可以蹲进花门，也能向左下层';
    }
    if (worldIndex == DawnDepthCourse.world &&
        levelIndex == GameConstants.depthLevelIndex) {
      return DawnDepthCourse.cue(col, player.position.y / tile);
    }
    if (worldIndex == 5 && levelIndex == GameConstants.depthLevelIndex) {
      final y = player.y / tile;
      if ((y - LostDepthService.upperRow).abs() < .13 && col >= 41 && col < LostDepthService.throat.right) {
        return col < LostDepthService.throat.left
            ? '短跳去小台，或沿原路下去'
            : '走出右边，落到下方大台';
      }
      if ((y - LostDepthService.catchRow).abs() < .13 &&
          col >= LostDepthService.catcher.left && col < LostDepthService.catcher.right) {
        return '接住了，向右回到主路';
      }
    }
    if (worldIndex == WhiteDepthCourse.world &&
        levelIndex == GameConstants.depthLevelIndex) {
      return WhiteDepthCourse.cue(col, player.position.y / tile);
    }
    if (boss case final rival?
        when worldIndex == 3 && levelIndex == 10 &&
            !rival.dead && (rival.x - player.x).abs() < 12 * tile) {
      final high = player.y < (level.height - 3) * tile;
      return high ? '从高台落下踩头' : '看它跳开，再跳起来踩头';
    }
    if (worldIndex == 0 && levelIndex == GameConstants.depthLevelIndex) {
      if (col >= 23 && col <= 29 && (player.y - LevelCatalog.depthFirstRow * tile).abs() < 4) {
        return '走下去，或空中二段到粉色台';
      }
      if (col >= SuyanDepthEaves.left &&
          col < SuyanDepthEaves.right &&
          (player.y - SuyanDepthEaves.row * tile).abs() < 4) {
        return '右边落回下一层';
      }
    }
    if (worldIndex == 2 && levelIndex == GameConstants.depthLevelIndex) {
      final row = player.y / tile;
      if ((row - 11).abs() < .08 && col >= 33 && col < WhoDepthEcho.mouth.left) {
        return '左边下层，或回头走到洞口';
      }
      if ((row - WhoDepthEcho.row).abs() < .08 &&
          col >= WhoDepthEcho.left && col < WhoDepthEcho.right) {
        return '从左边落回下一层';
      }
    }
    if (worldIndex == 2 &&
        levelIndex == 10 &&
        boss?.dead == false &&
        col >= AnswerCourt.decks.first.left - 3 &&
        col <= AnswerCourt.bossColumn) {
      return player.y <= (level.height - 6) * tile + 4
          ? '看准头顶，从台边落下'
          : '跳上信台，或从地面跳踩';
    }
    if (worldIndex == 2 &&
        levelIndex == 4 &&
        col >= 84 &&
        col < 91 &&
        player.position.y < (level.height - 4) * tile) {
      return '回头看灯下的小路';
    }
    if (_lostMaze case final maze?
        when dir > 0 &&
            col >= LostMazeStairs.shoe.left - 4 &&
            col <= LostMazeStairs.shoe.right + 3 &&
            !maze.unfolded) {
      return '踩小怪上石台，也能走下方';
    }
    if (_echoShell case final shell?
        when dir > 0 &&
            col >= EchoHall.leftWall - 5 &&
            col <= EchoHall.rightWall &&
            player.position.y > shell.floor - 3 * tile) {
      if (shell.returning) return '回声滚回来了，跳过去';
      if (!shell.moving && !shell.spent) return '踩钟壳扫开小怪，或跳上窗台';
    }
    if (_petalBridge case final bloom?) {
      if (!bloom.opened &&
          col >= 67 &&
          col < 76 &&
          player.position.y < (level.height - 4) * tile) {
        return '从下方跳起，顶开花心';
      }
    }
    if (_towerWind != null && col >= 71 && col <= 82) {
      return '跳进风柱，升高后向右走';
    }
    if (_canyonMirror != null &&
        col >= 66 &&
        col <= 74 &&
        player.position.y < (level.height - 4) * tile) {
      return '跳入镜框，轻点左再向右';
    }
    if (worldIndex == 2 &&
        levelIndex == 9 &&
        dir > 0 &&
        col >= 14 &&
        col <= 31) {
      return '连踩三只小怪上高塔，也能走石阶下方';
    }
    if (_mirrorBalance != null && dir > 0 && col >= 13 && col < 33) {
      return '踩桥两边会一起动，也能走水边';
    }
    if (_stormCrates.isNotEmpty && dir > 0) {
      for (final crate in _stormCrates) {
        if ((crate.x - player.x).abs() > 7 * tile ||
            player.y < crate.floor - 2 * tile) {
          continue;
        }
        if (!crate.armed) return '踩影后会落下，也能跳上问号台';
        if (!crate.seated) return '问号落下，跳过地面震波';
      }
    }
    if (_silentTunnel case final membrane?
        when !membrane.opened &&
            dir > 0 &&
            col >= 64 &&
            col <= SilentTunnel.membrane &&
            player.position.y >= membrane.floor - 3 * tile) {
      return '摇杆推到底冲过，也能跳上高台';
    }
    if (_shadowRelay != null && dir > 0 && col >= 54 && col <= 61) {
      return '跳过镜框点亮上泡，跑过去点亮下泡';
    }
    if (_briars.isNotEmpty && dir > 0) {
      if (col >= 114 && col < 119) return '上台取发射器，或走石桥';
      if (gunTimer > 0 && col >= 122 && col <= 143) {
        final feet = player.position.y;
        for (final gate in _briars) {
          if (!gate.clipped && (feet - gate.position.y).abs() <= 3) {
            return '瞄准亮花，按射击开路';
          }
        }
      }
    }
    if (worldIndex == 1 && levelIndex == 1 && dir > 0) {
      final ledge = WhiteManeCave.ledge;
      final height = (level.height - 2 - ledge.rise) * tile;
      if (col >= ledge.end - 3 &&
          col < ledge.end &&
          (player.position.y - height).abs() < 5) {
        return '跑到边上，跳起再闪冲';
      }
    }
    if (worldIndex == 1 &&
        levelIndex == 2 &&
        col >= WhiteReinPasture.spring.col - 5 &&
        col < WhiteReinPasture.spring.col) {
      return '踩弹簧能向前，也能回头';
    }
    if (worldIndex == 1 &&
        levelIndex == 3 &&
        col >= WhiteSaddleCourse.bridgeLeft.start &&
        col < WhiteSaddleCourse.bridgeLeft.end) {
      return player.position.y < (level.height - 6) * tile
          ? '踩马背，接着跳过断桥'
          : '沿下面的石滩走';
    }
    if (worldIndex == 3 && levelIndex == 0) {
      if (col >=
              LevelCatalog.quietFlowerStart - SongWorldTheme.rewardInterval &&
          col < LevelCatalog.quietFlowerStart + SongWorldTheme.rewardInterval) {
        if (_songMagnetTimer > 0) return '慢走，让花瓣靠近';
        return col < LevelCatalog.quietFlowerStart ? '收满八片再慢走' : '跳起来收花';
      }
      if (col >= 44 &&
          col < 48 &&
          player.position.y < (level.height - 5) * tile) {
        return '等花台靠近再走';
      }
    }
    if (_quietBud case final bud?) {
      if (col >= 51 && col < 63 && !bud.bloomed) return '先跳，再用花弹打种子';
      if (col >= 63 && col <= QuietCloud.springColumn + 1 && bud.bloomed) {
        return '跳上叶台，踩新弹垫';
      }
    }
    if (worldIndex == 3 && levelIndex == 1) {
      if (col >= 48 && col < 53) return '沿水跳石岸，或上风铃阶';
      if (col >= 74 &&
          col < 81 &&
          player.position.y >= (level.height - 3) * tile) {
        return '低头穿过叶下';
      }
    }
    if (worldIndex == 5 &&
        levelIndex == 1 &&
        col >= LostTurn.liftStart &&
        col < LostTurn.hatch.$2 &&
        player.position.y <= (level.height - 4) * tile + 3) {
      return col < LostTurn.liftEnd ? '站上台，按住蹲下降' : '朝右走，收好地图';
    }
    if (worldIndex == 4 && levelIndex == 4 && col >= 55 && col < 68) {
      return '蹲过花叶，或从台上跳';
    }
    if (worldIndex == 1 && levelIndex == 4 && col >= 53 && col < 86) {
      return player.y < (level.height - 4) * tile
          ? '站前端向前，回中间停'
          : '跳上浮台，或走浅滩';
    }
    if (worldIndex == 4 && levelIndex == 5 && col >= 54 && col < 65) {
      return '短跳落中间，或长按跳过去';
    }
    if (worldIndex == 1 && levelIndex == 5 && col >= 49 && col < 73) {
      final rise = (level.height - 2) * tile - player.y;
      if (rise >= 475 && col >= 66) return '从右边落回地面';
      if (rise >= 380) return '再往右跳';
      if (rise >= 235) return '向左跳上高台';
      return '连跳向上，或沿街走';
    }
    if (worldIndex == 4 && levelIndex == 10 && col >= 177 && col < 203 &&
        boss?.dead == false) {
      return player.y < (level.height - 4) * tile
          ? '从灯廊跳下，踩它头顶'
          : '绕开陷阱，跳起来踩它';
    }
    if (worldIndex == 1 && levelIndex == 10 && col >= 154 && col < 177 &&
        boss?.dead == false) {
      return boss!.isTelegraphing
          ? '它要冲了，跳起来'
          : '走地面，也可上台踩弹垫';
    }
    if (_crownLedge != null && col >= 51 && col < 80) {
      return col >= DawnCrownCourse.ledge.right &&
              player.y < (level.height - 4) * tile
          ? '往左跳，落在红台上'
          : '走下层，或从右边上台';
    }
    if (_snowBellBridge case final bridge? when col >= 54 && col < 80) {
      if (bridge.solid) return '雪桥开了，往右跳';
      if (_snowFalcon?.isTelegraphing == true) return '它要飞来了，快跳开';
      return player.y <= (level.height - 4) * tile
          ? '在雪铃边等它飞来'
          : '走下层，或上台去雪铃';
    }
    if (_sandRoof case final roof? when col >= 49 && col < 73) {
      if (!roof.solid && player.y < (level.height - 5) * tile) return '取心后向右跳出';
      return player.y <= roof.y + 3 ? '下砸进沙堡，或从顶上走' : '走沙滩，或跳上沙堡';
    }
    if (_seaSlide case final slide? when col >= 50 && col < 73) {
      return player.y <= slide.y + 3 ? '蹲下稳住，再跳上岸' : '走沙路，或跳上海风滑道';
    }
    if (worldIndex == 1 && levelIndex == 8 && col >= 50 && col < 65) {
      return player.y < (level.height - 3) * tile
          ? '轻点跳，贴低风向右'
          : '走谷底，或跳上草台';
    }
    if (_hoopRide case final hoop? when col >= 51 && col < 74) {
      if ((player.y - hoop.deck.y).abs() <= 3) {
        return hoop.nearRim ? '现在跳向右岸' : '站稳等到右上方';
      }
      return '跳上风环，或沿地面走';
    }
    if (_silverLifts case final silver? when col >= 49 && col < 72) {
      if (col >= 64 && player.y <= silver.transferY + 3) return '站稳直到高台';
      if ((player.y - silver.first.y).abs() <= 3) {
        return silver.first.y <= silver.transferY + 3 ? '两台平齐，向右走' : '站稳就会上升';
      }
      return '跳上银台，或沿地面走';
    }
    if (_sunMirrors case final mirrors?
        when dir > 0 && mirrors.litCount < DawnSunCourse.mirrors.length) {
      for (final (i, (x, _)) in DawnSunCourse.mirrors.indexed) {
        if (col >= x - 5 && col < x - 1) {
          return i == 1 ? '按住跳，高镜才会亮' : '向上跳，点亮晨光';
        }
      }
    }
    final tide = _dawnTide;
    if (dir > 0 &&
        tide != null &&
        !tide.finished &&
        tide.x + tile >= player.position.x &&
        col >= DawnTideCourse.trigger - 2 &&
        col < DawnTideCourse.breakwater.right) {
      return '跳过潮水，或在板后等';
    }
    if (worldIndex == 0 &&
        levelIndex == 2 &&
        col >= 61 &&
        col <= SuyanSlope.cartColumn + SuyanSlope.cartTravel &&
        player.position.y <= (level.height - 4) * tile + 5) {
      return col < SuyanSlope.cartColumn ? '走到车后向右推' : '跳上车，顺坡去看风车';
    }
    if (worldIndex == 3 &&
        levelIndex == 4 &&
        dir > 0 &&
        col >= QuietFirefly.launch.left &&
        col < QuietFirefly.second.right &&
        player.position.y <= (level.height - 4) * tile + 5) {
      return '等叶台亮，再跳过去';
    }
    if (_quietVault case final vault?
        when col >= QuietStarVault.lip.left && col <= 101 &&
            player.y <= vault.y + 15) {
      return vault.complete ? '两半合好，前面有爱心' :
          vault.firstCaught ? '落下时穿过后半' : '一跳穿过两半爱心';
    }
    if (_whisperBells case final bells?
        when col >= QuietWhisper.sender - 6 && col <= QuietWhisper.sentry &&
            player.y <= bells.y + 15) {
      return bells.received ? '对面听到了，向前跳' : '向铃发射，等怪物转身';
    }
    if (worldIndex == 5 && levelIndex == 9) {
      final roof = LostRoofReturn.roof;
      final gallery = LostRoofReturn.gallery;
      final floor = (level.height - 2) * tile;
      if (col >= roof.left && col < gallery.right &&
          (player.y - floor + roof.rise * tile).abs() <= 6) {
        return '走出右边，落向阳台';
      }
      if (col >= gallery.left && col < gallery.right &&
          (player.y - floor + gallery.rise * tile).abs() <= 6) {
        return col < LostRoofReturn.secret.col + 2
            ? '向右原路回到街上'
            : '落稳后，蹲下向左进屋';
      }
    }
    if (_wayfinder case final lamp?
        when col >= LostWayfinder.booth.left - 1 &&
            col <= LostWayfinder.steps.last.$1 + 5 && player.y <= lamp.y + 9) {
      return lamp.lit ? '顺着灯光，踩稳每块桥石' : '走进灯光，看清桥石';
    }
    if (_napCloud case final cloud?
        when player.position.y <= (level.height - 5) * tile) {
      if (cloud.state == NapCloudState.sleeping &&
          col >= QuietNap.den.col - 5 &&
          col < QuietNap.den.col + 5) {
        return '蹲下，带小云同行';
      }
      if (cloud.state == NapCloudState.following &&
          col >= QuietNap.den.col &&
          col <= QuietNap.pillow.col + 6) {
        return '带小云到前面休息';
      }
    }
    if (_cometStride case final stride?
        when dir > 0 && stride.onTrack(player.position.x, player.position.y)) {
      return stride.charge >= CometStride.readyAt
          ? '已提速，到边再跳'
          : '顺着星光跑，再跳远';
    }
    if (_hallRoost != null &&
        dir > 0 &&
        col >= QuietHall.boards.left - 7 &&
        col < QuietHall.boards.left) {
      return '木板有声，上廊梁可绕过';
    }
    if (_moonLinks.isNotEmpty &&
        col >= QuietMoonBridge.echoes.first.$1 - 7 &&
        col < QuietMoonBridge.echoes.last.$1 &&
        player.position.y < (level.height - 3) * tile) {
      return '在月影上落脚，接亮下一块';
    }
    if (worldIndex == 0 &&
        levelIndex == 4 &&
        col > SuyanDew.membrane.left &&
        col < SuyanDew.membrane.right - 1 &&
        (player.position.y - (level.height - 2 - SuyanDew.membrane.rise) * tile)
                .abs() <
            5) {
      return '蹲一下，落进露珠';
    }
    if (_windowBells.isNotEmpty && dir > 0 && col >= 10 && col <= 34) {
      return '等晨钟移开再走，也能走下方';
    }
    if (_photoPads.isNotEmpty && dir > 0 && col >= 12 && col <= 34) {
      return '跳到粉色垫上再弹起，也能走下面';
    }
    if (_flowerWatcher != null && col >= SuyanFlowerField.shadows.first.$1 - 2 && col < SuyanFlowerField.watcher) {
      if (_inFlowerShadow) return '花影里，先别起身';
      if (player.position.y >= (level.height - 3) * tile) return '蹲下藏进花影';
    }
    if (_bridgeGrip != null &&
        dir > 0 &&
        col >= SuyanLightBridge.porch.left &&
        col < SuyanLightBridge.porch.right &&
        player.position.y <= (level.height - 4) * tile) {
      return '跳向灯绳，按住不松';
    }
    if (_canyonClimb case final climb?
        when col > SuyanCanyon.leftWall.col &&
            col < SuyanCanyon.rightWall.col &&
            player.position.y < climb.floor - 2 * tile) {
      return '贴墙再跳，左右换边';
    }
    if (_veilWind != null &&
        dir > 0 &&
        col >= SuyanVeil.launchStart &&
        col < SuyanVeil.launchEnd &&
        player.position.y < (level.height - 3) * tile) {
      return '跑向白纱，按住跳';
    }
    final row = (player.position.y / tile).round();
    if (row < 0 || row >= level.height) return null;
    final alarm = _dawnAlarm;
    if (alarm != null && row == level.height - 2) {
      if (!alarm.awake &&
          dir > 0 &&
          col >= DawnAlarmCourse.alarmColumn - 4 &&
          col <= DawnAlarmCourse.alarmColumn + 1) {
        return '下砸开桥，也能跳过去';
      }
      if (alarm.awake &&
          col + dir >= DawnAlarmCourse.crossingStart &&
          col + dir <
              DawnAlarmCourse.crossingStart + DawnAlarmCourse.crossingTiles) {
        return null; // 已铺好桥，不再提示跳地图数据里的缺口。
      }
    }
    final cells = level.rows[row];
    bool hasGround(int x) => x >= 0 && x < cells.length && cells[x] == '#';
    bool gap(int x) => x >= 0 && x < cells.length && cells[x] == ' ';
    if (hasGround(col) && gap(col + dir) && hasGround(col + 2 * dir)) {
      return '前面有缺口，跳过去';
    }
    if (hasGround(col) &&
        gap(col + dir) &&
        gap(col + 2 * dir) &&
        hasGround(col + 3 * dir)) {
      return '前面有缺口，先跑再跳';
    }
    return null;
  }

  double _keepMobilePortraitInView(double center, double viewHeight) {
    if (!_phoneViewport) return center;
    // The tall artwork extends above the collision box. Preserve that margin
    // during a jump even when the smoothing would make the camera lag behind.
    const jumpPortraitHeight = 146.0;
    final ceiling =
        player.position.y +
        viewHeight / 2 -
        jumpPortraitHeight -
        8 / camera.viewfinder.zoom;
    return math.min(center, ceiling);
  }

  void _snapCamera() {
    if (!levelReady || size.x <= 0 || size.y <= 0) {
      return;
    }
    final mapW = level.width * GameConstants.tileSize;
    final mapH = level.height * GameConstants.tileSize;
    final legacyLook = enableWiderMapCamera
        ? 0.0
        : (player.facingRight ? 1.0 : -1.0) *
              GameConstants.cameraLookAhead *
              .55;
    camera.viewfinder.zoom = _playCameraZoom();
    final view = size / camera.viewfinder.zoom;
    var cx = player.position.x + legacyLook + view.x * _cameraBias;
    var cy = player.position.y + _cameraYOffset;
    final halfX = math.min(view.x, mapW) / 2;
    final minX = enableWiderMapCamera ? view.x * _cameraBias : halfX;
    final maxX = enableWiderMapCamera
        ? mapW + view.x * _cameraBias
        : mathMax(minX, mapW - halfX);
    final minY = view.y / 2;
    final maxY = mathMax(minY, mapH - view.y / 2);
    camera.viewfinder.position = Vector2(
      cx.clamp(minX, maxX),
      _keepMobilePortraitInView(cy, view.y).clamp(minY, maxY),
    );
    ambient?.syncViewport(camera.viewfinder.position.x, view.x);
  }

  @override
  void update(double dt) {
    // onLoad 完成前只跑 Flame 基建
    if (!levelReady) {
      super.update(dt);
      return;
    }
    // 真暂停 / 结算：冻结实体（怪、Boss、粒子、玩家计时）
    if (userPaused || _finished) {
      // 等 GameWidget 已挂载再停循环，避免加载时跳过首帧；暂停菜单由 Flutter 独立绘制。
      if (userPaused && isAttached && !paused) pauseEngine();
      return;
    }
    if (_whisperGuard case final guard?) {
      guard.distractionX = _whisperBells?.diversionX ??
          (guard.x > guard.rightBound
              ? (QuietWhisper.sentry + .5) * GameConstants.tileSize
              : null);
    }
    for (final enemy in enemies) {
      final obscured = identical(enemy, _flowerWatcher) && _inFlowerShadow;
      if (obscured) enemy.dropTelegraph();
      enemy
        ..targetX = player.dead || obscured ? null : player.position.x
        ..targetY = player.dead || obscured ? null : player.position.y;
    }
    final currentBoss = boss;
    if (currentBoss != null) {
      currentBoss.targetX = player.dead ? null : player.position.x;
    }
    super.update(dt);

    if (enemies.isNotEmpty && size.x > 0) {
      // 相机为了让人物靠中偏左而整体前移了；敌人是否行动仍以原来的中心为准，
      // 画面偏移不影响关卡节奏。
      final camX =
          camera.viewfinder.position.x -
          size.x / camera.viewfinder.zoom * _cameraBias;
      final viewWidth = size.x / camera.viewfinder.zoom;
      final margin = enableWiderMapCamera
          ? math.max(
              size.x * .85 + 220,
              viewWidth * (.5 + _cameraBias) + GameConstants.tileSize,
            )
          : size.x * .85 + 220;
      for (final e in enemies) {
        e.simActive = (e.position.x - camX).abs() < margin;
      }
    }

    if (player.dead) {
      _clearEnemyShots();
      _clearEnemyTraps();
      _clearEnemyShockwaves();
      _stickySlowTimer = 0;
      player.velocity.y += GameConstants.gravity * dt;
      player.position += player.velocity * dt;
      _updateCamera(dt);
      if (player.position.y > level.height * GameConstants.tileSize + 220) {
        _afterDeath();
      }
      return;
    }

    final clampedDt = dt.clamp(0.0, 1 / 30);
    if (_springLock > 0) {
      _springLock = (_springLock - clampedDt).clamp(0.0, 2.0);
    }
    timeLeft = (timeLeft - clampedDt).clamp(
      0.0,
      GameConstants.timeLimitFor(level.difficulty, mapWidth: level.width),
    );
    if (timeLeft <= 0) {
      _deathFromTimeout = true;
      _hurtOrKill(forceKill: true);
      return;
    }
    _comboTimer = (_comboTimer - clampedDt)
        .clamp(0.0, GameConstants.enemyComboWindow)
        .toDouble();
    if (_comboTimer <= 0) {
      comboCount = 0;
    }
    if (powerTimer > 0) {
      powerTimer -= clampedDt;
      if (powerTimer <= 0) {
        player.poweredUp = false;
      }
    }
    gunTimer = (gunTimer - clampedDt).clamp(0.0, 20.0);
    vehicleTimer = (vehicleTimer - clampedDt).clamp(0.0, 10.0);
    _peaBuddyTimer = (_peaBuddyTimer - clampedDt).clamp(0.0, 30.0);
    _gunCooldown = (_gunCooldown - clampedDt).clamp(0.0, 2.0);
    _plantShotCooldown = (_plantShotCooldown - clampedDt).clamp(0.0, 10.0);
    _updateBonusModes(clampedDt);
    if (gunTimer <= 0) {
      shootPressed = false;
    }
    player
      ..holdingCandyGun = gunTimer > 0
      ..isDriving = vehicleTimer > 0
      ..plantBuddyActive = _peaBuddyTimer > 0;
    _skillDashTimer = (_skillDashTimer - clampedDt).clamp(
      0.0,
      GameConstants.playerDashDurationFor(level.difficulty),
    );
    for (final skill in HeroSkill.values) {
      _skillCooldowns[skill] = ((_skillCooldowns[skill] ?? 0) - clampedDt)
          .clamp(0.0, 30.0);
    }
    _stickySlowTimer = (_stickySlowTimer - clampedDt).clamp(0.0, 2.0);
    player.skillDashing = _skillDashTimer > 0;
    // 归途与白鬃洞穴复用噜妹已有白马动作，不改变速度、碰撞或载具状态。
    if (worldIndex == 1 && levelIndex <= 1 && role == PlayerRole.lumei) {
      player.hasWhiteHorse = player.skillDashing;
    }

    if (_hoopRide case final hoop?) {
      final (dx, dy) = hoop.advance(clampedDt,
          x: player.x, feet: player.y, grounded: player.onGround);
      player.x += dx;
      player.y += dy;
    }

    if (_silverLifts case final silver?) {
      player.y += silver.advance(clampedDt, x: player.x, feet: player.y, grounded: player.onGround);
    }

    for (final platform in stagePlatforms) {
      final wasStandingOnLift =
          platform.kind == StagePlatformKind.verticalMover &&
          platform.solid &&
          player.onGround &&
          (player.position.y - platform.rect.top).abs() <= 2 &&
          _playerHitbox().right > platform.rect.left &&
          _playerHitbox().left < platform.rect.right;
      final nudge =
          platform.coastTravel > 0 &&
          rightPressed &&
          !leftPressed &&
          !duckPressed &&
          !player.flying &&
          (player.onGround || player.coyoteTimer > 0) &&
          (player.position.y - platform.origin.y - GameConstants.tileSize)
                  .abs() <
              6 &&
          player.position.x > platform.origin.x - .9 * GameConstants.tileSize &&
          player.position.x < platform.origin.x;
      var balance = 0.0;
      if (platform.oarTravel > 0 &&
          player.onGround &&
          (player.y - platform.y).abs() <= 3) {
        final weight = (player.x - platform.rect.center.dx) / platform.size.x;
        if (weight.abs() <= .51 && weight.abs() >= .16) {
          balance = weight.sign;
        }
      }
      platform.step(
        clampedDt,
        balance: balance,
        lowering: wasStandingOnLift && (duckPressed || downPressed),
        nudge: nudge,
      );
      if (identical(platform, _seaSlide) && !duckPressed && !downPressed) {
        platform.carriedDx = DawnSlipCourse.drift * clampedDt;
      }
      if (wasStandingOnLift) {
        player.position.y += platform.carriedDy;
      }
    }
    if (_lostMaze case final maze? when maze.release(clampedDt)) {
      AudioService.instance.powerUp();
      fx.jumpDust(Vector2(maze.x, maze.y - 2 * GameConstants.tileSize), tint: MacaronColors.lilac);
    }
    if (_mirrorBalance case final pair?) {
      player.y += pair.advance(clampedDt, player.x, player.y, player.onGround);
    }
    final previousPlayerBox = _playerHitbox();
    _simulatePlayer(clampedDt);
    if (_quietVault case final vault?
        when vault.pass(_playerHitbox(), verticalSpeed: player.velocity.y,
            grounded: player.onGround)) {
      final tile = GameConstants.tileSize;
      final spot = QuietStarVault.reward;
      final floor = (level.height - 2 - spot.rise) * tile;
      final heart = LifeHeart(position: Vector2(spot.col * tile, floor - 18));
      hearts.add(heart);
      world.add(heart);
      AudioService.instance.coin();
      fx.powerUp(heart.position.clone());
    }
    if (_wayfinder case final lamp?
        when lamp.observe(player.x, player.y, grounded: player.onGround)) {
      final tile = GameConstants.tileSize;
      final (col, _, rise) = LostWayfinder.steps.last;
      final floor = (level.height - 2 - rise) * tile;
      final heart = LifeHeart(position: Vector2((col + 4.5) * tile, floor - 18));
      hearts.add(heart);
      world.add(heart);
      AudioService.instance.coin();
      fx.powerUp(heart.position.clone());
    }
    if (_napCloud case final cloud?) {
      if (cloud.guide(
        clampedDt,
        player.position,
        player.facingRight,
        beckon: duckPressed && player.visuallyGrounded,
      )) {
        final heart = LifeHeart(position: cloud.nest + Vector2(20, 13));
        hearts.add(heart);
        world.add(heart);
        AudioService.instance.coin();
        fx.powerUp(cloud.nest.clone());
      }
    }
    if (_hallRoost case final roost?) {
      final tile = GameConstants.tileSize;
      final col = (player.position.x / tile).floor();
      final loud =
          level.tileAt(col, level.height - 3) == QuietHall.boardMarker &&
          (player.position.y - roost.position.y).abs() < 4 &&
          runPressed &&
          !duckPressed &&
          (player.position.x - previousPlayerBox.center.dx).abs() >
              clampedDt * GameConstants.moveSpeed;
      if (roost.hear(clampedDt, runningOnBoards: loud)) {
        AudioService.instance.enemySkill();
        fx.jumpDust(player.position.clone(), tint: MacaronColors.lemon);
        final previous = enemies.length;
        _addEnemy(
          QuietHall.roost * tile,
          roost.position.y - tile,
          tile,
          EnemyKind.swooper,
        );
        if (enemies.length > previous) world.add(enemies.last);
      }
    }
    if (!player.dead &&
        planeTimer <= 0 &&
        (_canyonMirror?.look(
              player.position,
              facingRight: player.facingRight,
              grounded: player.onGround,
            ) ??
            false)) {
      AudioService.instance.powerUp();
    }

    if (_sunMirrors case final mirrors?) {
      if (mirrors.advance(previousPlayerBox, _playerHitbox())) {
        AudioService.instance.coin();
        fx.coinSparkle(player.position - Vector2(0, player.hitHeight));
        final complete = mirrors.litCount == DawnSunCourse.mirrors.length;
        if (complete) timeLeft += DawnSunCourse.completionSeconds;
        fx.heroCallout(
          complete
              ? '晨光全亮，多 ${DawnSunCourse.completionSeconds.toInt()} 秒'
              : '晨光 ${mirrors.litCount}/${DawnSunCourse.mirrors.length}',
          player.position - Vector2(0, player.hitHeight + 16),
        );
      }
    }
    if (!player.dead &&
        (_shadowRelay?.advance(player.position, clampedDt) ?? false)) {
      AudioService.instance.powerUp();
    }
    final tide = _dawnTide;
    if (tide != null) {
      switch (tide.advance(_playerHitbox(), clampedDt)) {
        case DawnTideEvent.warning:
          AudioService.instance.enemySkill();
        case DawnTideEvent.splashed:
          timeLeft = math.max(0, timeLeft - DawnTideSurge.penaltySeconds);
          AudioService.instance.hurt();
          fx.heroCallout('碰到潮水，少 2 秒', player.position - Vector2(0, 46));
        case null:
          break;
      }
    }
    _updateCrouchVisualClearance();
    if (shootPressed) {
      _firePlayerShot();
    }
    _tryPlantShot();
    _emitCosmeticTrail(clampedDt);
    _songMagnetTimer = math.max(0, _songMagnetTimer - clampedDt);
    _attractCoins(clampedDt);
    _resolveCollectibles();
    _resolveBlocks();
    _resolvePowers();
    _resolveFeaturePickups();
    _resolveGardenSeeds();
    _resolveHearts();
    _resolveSprings();
    _resolveCheckpoints();
    if (_echoShell case final shell?) {
      _resolveEchoHall(shell, clampedDt, previousPlayerBox.bottom);
    }
    _resolveEnemies(previousPlayerBottom: previousPlayerBox.bottom);
    _resolveEnemyTraps();
    _resolveMistSignals();
    if (_stormCrates.isNotEmpty && !player.dead) {
      final body = _playerHitbox();
      for (final crate in _stormCrates) {
        switch (crate.advance(
          clampedDt,
          body,
          grounded: player.onGround,
          flying: planeTimer > 0,
        )) {
          case StormCrateEvent.warning:
            AudioService.instance.enemySkill();
          case StormCrateEvent.impact:
            AudioService.instance.stomp();
            fx.jumpDust(crate.position.clone(), tint: MacaronColors.lemon);
          case StormCrateEvent.caught:
            timeLeft = math.max(0, timeLeft - 2);
            AudioService.instance.hurt();
            fx.heroCallout('碰到震波，少 2 秒', player.position - Vector2(0, 46));
          case StormCrateEvent.none:
            break;
        }
      }
    }
    if (_windowBells.isNotEmpty && planeTimer <= 0 && !player.dead) {
      final runner = _playerHitbox();
      for (final bell in _windowBells) {
        if (bell.clipped || !bell.near(runner)) continue;
        bell.clipped = true;
        timeLeft = math.max(0, timeLeft - 2);
        AudioService.instance.hurt();
        fx.heroCallout('碰到晨钟，少 2 秒', player.position - Vector2(0, 46));
      }
    }
    _resolveEnemyShockwaves();
    _resolvePlayerShots();
    if (_briars.isNotEmpty && !player.dead) {
      final body = _playerHitbox();
      if (_briars.any((gate) => !gate.clipped && gate.hazard.overlaps(body))) {
        _hurtOrKill();
      }
    }
    _resolveEnemyShots();
    _resolveBoss();
    _resolveGoal();
    _updateCamera(clampedDt);
    // HUD 约 10 次/秒，配合 ValueListenable 只刷条而不是整页
    _hudAcc += clampedDt;
    if (_hudAcc >= 0.1) {
      _hudAcc = 0;
      _notifyHud();
    }
  }

  void _updateCrouchVisualClearance() {
    player.crouchVisualClearance = double.infinity;
    if (!player.ducking) return;
    final box = _playerHitbox();
    for (final solid in _nearbySolids(box)) {
      if (solid.right > player.position.x - player.size.x / 2 &&
          solid.left < player.position.x + player.size.x / 2 &&
          solid.bottom <= box.top) {
        player.crouchVisualClearance = math.min(
          player.crouchVisualClearance,
          box.bottom - solid.bottom,
        );
      }
    }
  }

  void _clearVehicleDrive() {
    _vehicleCharge = 0;
    _vehicleBoostTimer = 0;
  }

  void _updateVehicleDrive(double dt, bool ducking) {
    _vehicleBoostTimer = math.max(0, _vehicleBoostTimer - dt);
    final grounded = player.onGround || player.coyoteTimer > 0;
    final accelerating =
        player.wantsRun && player.wantsLeft != player.wantsRight;
    if (vehicleTimer <= 0) {
      _clearVehicleDrive();
    } else if (ducking) {
      _vehicleBoostTimer = 0;
      _vehicleCharge = grounded && accelerating
          ? (_vehicleCharge + dt / GameConstants.vehicleChargeTime).clamp(0, 1)
          : 0;
    } else if (_vehicleCharge > 0) {
      if (grounded &&
          accelerating &&
          _vehicleCharge >= GameConstants.vehicleMinCharge) {
        _vehicleBoostTimer = 0.35 + _vehicleCharge * 0.35;
        AudioService.instance.vehicle();
        fx.jumpDust(player.position.clone(), tint: MacaronColors.mint);
      }
      _vehicleCharge = 0;
    }
    player.vehicleBoosting = vehicleBoosting;
  }

  void _simulatePlayer(double dt) {
    final jumpedEdge = jumpPressedEdge;
    jumpPressedEdge = false;
    player.applyInput(
      left: leftPressed,
      right: rightPressed,
      run: runPressed,
      jumpPressed: jumpedEdge,
    );
    // 先处理下蹲，再决定能不能跳
    // 抬头会顶到这段真花棚时，松手仍维持已进入的蹲姿；从外面跑不会自动蹲。
    final flowerRoof = worldIndex == 3 &&
        levelIndex == GameConstants.depthLevelIndex &&
        player.ducking &&
        (player.y - QuietDepthGarden.shelfRow * GameConstants.tileSize).abs() <= 5 &&
        player.x + player.size.x * .325 > QuietDepthGarden.first * GameConstants.tileSize &&
        player.x - player.size.x * .325 < QuietDepthGarden.eavesEnd * GameConstants.tileSize;
    player.applyDuck((duckPressed || flowerRoof) && !player.dead);

    final ducking = player.ducking;
    _updateVehicleDrive(dt, ducking);
    final speed = ducking
        ? GameConstants.playerMoveSpeedFor(level.difficulty) *
              GameConstants.duckMoveSpeedMultiplier
        : (player.wantsRun
              ? GameConstants.playerRunSpeedFor(level.difficulty)
              : GameConstants.playerMoveSpeedFor(level.difficulty));
    final trapSlow = _stickySlowTimer > 0
        ? GameConstants.enemyTrapSlowMultiplier
        : 1.0;
    final vehicleSpeed =
        (vehicleTimer > 0 && player.onGround
            ? speed *
                  GameConstants.playerVehicleSpeedMultiplierFor(
                    level.difficulty,
                  ) *
                  (vehicleBoosting ? GameConstants.vehicleBoostMultiplier : 1)
            : speed) *
        trapSlow;
    if (player.skillDashing) {
      player.velocity.x =
          GameConstants.playerDashSpeedFor(level.difficulty) * _skillDirection;
      player.facingRight = _skillDirection > 0;
    } else if (player.wantsLeft && !player.wantsRight) {
      player.velocity.x = -vehicleSpeed;
      player.facingRight = false;
    } else if (player.wantsRight && !player.wantsLeft) {
      player.velocity.x = vehicleSpeed;
      player.facingRight = true;
    } else {
      player.velocity.x = 0;
    }

    if (vehicleTimer > 0 &&
        (player.onGround || player.coyoteTimer > 0) &&
        !player.skillDashing &&
        !ducking &&
        player.wantsLeft == player.wantsRight) {
      final dir = _autoRamDirection();
      if (dir != 0) {
        // 理想汽车：没人操作时自动朝最近的怪冲撞。
        _vehicleBoostTimer = math.max(_vehicleBoostTimer, 0.2);
        player.velocity.x =
            dir *
            GameConstants.playerRunSpeedFor(level.difficulty) *
            GameConstants.playerVehicleSpeedMultiplierFor(level.difficulty) *
            GameConstants.vehicleBoostMultiplier *
            trapSlow;
        player.facingRight = dir > 0;
        player.vehicleBoosting = true;
      }
    }

    if (_bridgeGrip case final grip?) {
      player.bridgeHanging = grip.follow(
        player.position.x,
        player.position.y,
        held: jumpHeld,
        eligible:
            !ducking &&
            !player.onGround &&
            !player.skillDashing &&
            planeTimer <= 0 &&
            vehicleTimer <= 0,
      );
      if (player.bridgeHanging) {
        player.position.y = grip.feetY;
        player.velocity.y = 0;
        player.velocity.x = player.velocity.x.sign * 290;
        player.onGround = false;
        player.coyoteTimer = 0;
        player.jumpBufferTimer = 0;
        _moveAxis(dt, horizontal: true);
        grip.align(player.position.x);
        return;
      }
    }

    if (player.onGround) {
      player.coyoteTimer = GameConstants.coyoteTime;
      _airHopUsed = false;
    } else {
      player.coyoteTimer -= dt;
    }
    player.jumpBufferTimer -= dt;

    // 蹲着按跳：允许起跳去顶砖；没按跳时绝不自动跳
    final wantJump = jumpedEdge || player.jumpBufferTimer > 0;
    final canJump = player.coyoteTimer > 0 && (!ducking || jumpedEdge);
    if (_cometStride case final stride?) {
      player.velocity.x = stride.adjust(
        dt,
        x: player.position.x,
        feet: player.position.y,
        velocity: player.velocity.x,
        grounded: player.onGround,
        running: player.wantsRun,
        braking: ducking || player.skillDashing || planeTimer > 0 || vehicleTimer > 0,
        takingOff: wantJump && canJump,
      );
      if (wantJump && canJump && stride.charge >= CometStride.readyAt) {
        fx.softTrail(player.position.clone(), MacaronColors.lilac);
      }
    }
    if (wantJump && canJump) {
      player.velocity.y = player.poweredUp
          ? GameConstants.playerPoweredJumpVelocityFor(level.difficulty)
          : GameConstants.playerJumpVelocityFor(level.difficulty);
      player.onGround = false;
      player.coyoteTimer = 0;
      player.jumpBufferTimer = 0;
      player.applyDuck(false);
      AudioService.instance.jump();
      fx.jumpDust(
        player.position.clone(),
        tint: player.poweredUp ? MacaronColors.lilac : null,
      );
    } else if (ducking) {
      player.jumpBufferTimer = 0;
    }

    if (_canyonClimb case final climb?) {
      final kick = climb.take(
        dt,
        player.position.x,
        player.position.y,
        player.size.x * .5,
        request:
            jumpedEdge && !canJump && !ducking && planeTimer <= 0 && !player.skillDashing,
      );
      if (kick != 0) {
        player.velocity.y = GameConstants.playerJumpVelocityFor(level.difficulty) * .935;
        player.jumpBufferTimer = 0;
        _springBoost = true;
        AudioService.instance.jump();
        fx.jumpDust(player.position.clone(), tint: MacaronColors.lemon);
      }
      if (climb.lateralBoost != 0 && !player.skillDashing && planeTimer <= 0) {
        player.velocity.x = climb.lateralBoost;
        player.facingRight = player.velocity.x > 0;
      }
    }

    final flying = planeTimer > 0;
    if (!flying) {
      player.velocity.y += GameConstants.gravity * dt;
    }
    if (_veilWind case final wind?) {
      // 白纱只托住仍在按跳的下降者：不改起跳、水平速度、脚下碰撞。
      final catching =
          !flying &&
          jumpHeld &&
          player.velocity.y > 0 &&
          wind.contains(Offset(player.position.x, player.position.y));
      if (catching) {
        player.velocity.y = math.min(player.velocity.y, 46);
        if (!_caughtVeilWind) {
          fx.softTrail(player.position.clone(), MacaronColors.mint);
        }
      }
      _caughtVeilWind = catching;
    }
    if (flying) {
      // 飞机：完全自由飞行。摇杆 / 方向键控制四个方向，也可以按住「跳」上升、
      // 按住「蹲」下降；什么都不按就停在原地悬停。
      final tile = GameConstants.tileSize;
      final floorY = (level.height - 2) * tile - tile * 0.6;
      final up = jumpHeld || upPressed;
      final down = duckPressed || downPressed;
      var targetY = 0.0;
      if (up && !down) {
        targetY = -300;
      } else if (down && !up) {
        targetY = 300;
      }
      if (player.position.y <= tile * 1.2 && targetY < 0) {
        targetY = 0; // 别飞出地图顶端
      }
      if (player.position.y >= floorY && targetY > 0) {
        targetY = 0;
      }
      player.onGround = false;
      player.velocity.y +=
          (targetY - player.velocity.y) * math.min(1.0, dt * 9);
      final flySpeed = GameConstants.playerRunSpeedFor(level.difficulty) * 1.1;
      if (player.wantsRight && !player.wantsLeft) {
        player.velocity.x = flySpeed;
        player.facingRight = true;
      } else if (player.wantsLeft && !player.wantsRight) {
        player.velocity.x = -flySpeed;
        player.facingRight = false;
      } else {
        player.velocity.x = 0;
      }
    } // 松开跳跃只截断玩家自己起跳的上升段。弹簧是场地给的完整弹射，
    // 不按住跳跃键也要飞完，否则会在垫上反复短跳，水平速度也被清掉。
    final jumpCut = GameConstants.playerJumpCutVelocityFor(level.difficulty);
    if (!flying && !_springBoost && !jumpHeld && player.velocity.y < jumpCut) {
      player.velocity.y = jumpCut;
    }
    if (player.velocity.y >= 0) {
      _springBoost = false;
    }
    if (player.velocity.y > 1400) {
      player.velocity.y = 1400;
    }

    if (!flying &&
        (_towerWind?.lift(player.position, player.velocity) ?? false)) {
      player.onGround = false;
    }
    final fallingSpeed = player.velocity.y;
    final wasRising = fallingSpeed < 0;
    var airDrift = 0.0;
    if (worldIndex == 1 && levelIndex == 8 && !player.onGround && !flying) {
      const tile = GameConstants.tileSize;
      airDrift = WhiteMeadowCourse.crosswind(
        player.x / tile,
        (level.height - 2) * tile - player.y,
      );
    }
    _moveAxis(dt, horizontal: true, extraX: airDrift * dt);
    final feetBefore = player.position.y;
    _moveAxis(dt, horizontal: false);
    if (wasRising &&
        !flying &&
        _petalBridge != null &&
        _petalBridge!.tap(_playerHitbox(), true)) {
      player.velocity.y = 85;
      AudioService.instance.powerUp();
    }
    _landOnStagePlatforms(feetBefore, dt);
    if (_photoPads.isNotEmpty && !flying) {
      for (final pad in _photoPads) {
        final impulse = pad.press(
          x: player.x,
          before: feetBefore,
          feet: player.y,
          speed: fallingSpeed,
          contact: player.onGround,
        );
        if (impulse > 0) {
          player.velocity.y = -impulse;
          player.onGround = false;
          player.coyoteTimer = 0;
          player.jumpBufferTimer = 0;
          _springBoost = true;
          AudioService.instance.jump();
          fx.springPop(pad.position.clone());
          break;
        }
      }
    }

    if (wasRising || player.velocity.y <= 0) {
      _tryHeadBumpBlocks();
    }

    if (player.position.y >
        level.height * GameConstants.tileSize + GameConstants.tileSize) {
      _hurtOrKill(forceKill: true);
    }
  }

  /// 最近的、同一高度且中间路面连续（没有坑）的怪所在方向：-1 / 1，没有则 0。
  /// 先看面朝的方向，再看身后；超过 460 像素的不追。
  double _autoRamDirection() {
    final tile = GameConstants.tileSize;
    final row = ((player.position.y + 4) / tile).floor(); // 脚下一格
    bool roadClear(double fromX, double toX) {
      final a = (math.min(fromX, toX) / tile).floor();
      final b = (math.max(fromX, toX) / tile).floor();
      for (var x = a; x <= b; x++) {
        final t = level.tileAt(x, row);
        if (t != '#' && t != '=' && t != '?') {
          return false;
        }
      }
      return true;
    }

    double best = 0;
    var bestDist = 460.0;
    for (final enemy in enemies) {
      if (enemy.dead) {
        continue;
      }
      final dx = enemy.position.x - player.position.x;
      final dy = (enemy.position.y - player.position.y).abs();
      if (dy > 60 || dx.abs() < 24 || dx.abs() > bestDist) {
        continue;
      }
      final dir = dx > 0 ? 1.0 : -1.0;
      final facing = player.facingRight ? 1.0 : -1.0;
      // 面朝方向的怪优先：背后的要近一半才值得掉头。
      final dist = dx.abs() * (dir == facing ? 1.0 : 2.0);
      if (dist >= bestDist || !roadClear(player.position.x, enemy.position.x)) {
        continue;
      }
      bestDist = dist;
      best = dir;
    }
    return best;
  }

  @visibleForTesting
  double autoRamDirectionForTest() => _autoRamDirection();

  void _moveAxis(double dt, {required bool horizontal, double extraX = 0}) {
    final delta = horizontal
        ? Vector2(player.velocity.x * dt + extraX, 0)
        : Vector2(0, player.velocity.y * dt);
    player.position += delta;
    if (_silentTunnel case final membrane?
        when horizontal && !membrane.opened && delta.x != 0) {
      // 声膜是立面，脚下的普通地板照旧结算。用站姿宽度做碰撞和回退，
      // 不让窄拾取盒把慢步停在膜前时的位置反复顶动。
      final body = Rect.fromCenter(
        center: _playerHitbox().center,
        width: player.size.x,
        height: player.hitHeight * .9,
      );
      if (membrane.wall.overlaps(body)) {
        if (membrane.strike(
          body,
          groundedSprint: player.onGround &&
              runPressed &&
              rightPressed &&
              !leftPressed &&
              planeTimer <= 0 &&
              player.velocity.x > GameConstants.moveSpeed,
        )) {
          AudioService.instance.powerUp();
          fx.jumpDust(player.position.clone(), tint: MacaronColors.mint);
        } else {
          final half = player.size.x * .5;
          player.position.x = delta.x > 0
              ? membrane.wall.left - half
              : membrane.wall.right + half;
          player.velocity.x = 0;
        }
      }
    }
    final hitbox = _playerHitbox();
    final solids = _nearbySolids(hitbox);
    player.onGround = false;
    for (final solid in solids) {
      if (!hitbox.overlaps(solid)) {
        continue;
      }
      if (horizontal) {
        final isGroundContact =
            player.velocity.y >= 0 &&
            solid.top >= hitbox.bottom - 4 &&
            solid.top <= player.position.y + 4;
        if (isGroundContact) {
          continue;
        }
        if (delta.x > 0) {
          player.position.x = solid.left - player.size.x * 0.5;
        } else if (delta.x < 0) {
          player.position.x = solid.right + player.size.x * 0.5;
        }
        player.velocity.x = 0;
      } else {
        if (delta.y > 0) {
          player.position.y = solid.top;
          player.velocity.y = 0;
          player.onGround = true;
          if (_pounding) {
            _landPound();
          }
        } else if (delta.y < 0) {
          player.position.y = solid.bottom + player.hitHeight;
          player.velocity.y = 0;
          _bumpBlocksAbove(solid);
        }
      }
    }
  }

  void _collectStagePlatforms(double tile) {
    final moonStones = <StagePlatform>[];
    final silverDecks = <StagePlatform>[];
    for (var y = 0; y < level.height; y++) {
      var x = 0;
      while (x < level.width) {
        final marker = level.tileAt(x, y);
        final moonStone = worldIndex == 3 && levelIndex == 3 && marker == '*';
        final relay = _shadowRelay;
        final upperBubble = marker == ShadowBubbleCourse.highMarker;
        final bubble =
            relay != null &&
            (upperBubble || marker == ShadowBubbleCourse.lowMarker);
        final lampNiche = worldIndex == 2 && levelIndex == 4 && marker == 'a';
        final firefly =
            worldIndex == 3 &&
            levelIndex == 4 &&
            (marker == QuietFirefly.amber || marker == QuietFirefly.jade);
        final dew =
            worldIndex == 0 && levelIndex == 4 && marker == SuyanDew.marker;
        final silver = worldIndex == 1 && levelIndex == 6 && marker == 'i';
        final finaleLedge = worldIndex == 4 && levelIndex == 10 &&
            marker == DawnFinaleCourse.ledgeMarker;
        final whiteTread = worldIndex == 1 && levelIndex == 10 &&
            marker == WhiteFinaleCourse.tread;
        final crownLedge = worldIndex == 4 &&
            levelIndex == 9 && marker == DawnCrownCourse.marker;
        final snowBridge = worldIndex == 1 &&
            levelIndex == 9 && marker == WhiteSnowCourse.marker;
        final sandRoof = worldIndex == 4 && levelIndex == 8 && marker == 'l';
        final seaSlide = worldIndex == 4 && levelIndex == 6 && marker == 'j';
        final letterDeck = worldIndex == 2 &&
            levelIndex == 10 &&
            marker == AnswerCourt.deckMarker;
        final hoop = worldIndex == 1 && levelIndex == 7 && marker == 'k';
        final mirrorSpan = worldIndex == 2 && levelIndex == 5 && marker == 'q';
        final petal = _petalBridge;
        final petalLeaf = petal != null && marker == 'p';
        final wayfinderDeck = _wayfinder != null && marker == LostWayfinder.pathMarker;
        final cometTrack = _cometStride != null && marker == QuietComet.marker;
        if (!finaleLedge && !whiteTread && !letterDeck && !crownLedge && !snowBridge && !sandRoof && !wayfinderDeck && !hoop && !silver &&
            !cometTrack &&
            !seaSlide &&
            !mirrorSpan &&
            !petalLeaf &&
            !lampNiche &&
            !moonStone &&
            !bubble &&
            !firefly &&
            !dew &&
            !'UXOI>~'.contains(marker)) {
          x++;
          continue;
        }
        final start = x;
        while (x < level.width && level.tileAt(x, y) == marker) {
          x++;
        }
        if (wayfinderDeck) {
          final lamp = _wayfinder!;
          final i = LostWayfinder.steps.indexWhere((step) => step.$1 == start);
          if (i < 0) continue;
          stagePlatforms.add(StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) => LostWayfinderArt.drawStep(
              canvas, size, lit: lamp.lit, done: lamp.visited(i)),
          ));
          continue;
        }
        if (firefly) {
          stagePlatforms.add(
            FireflyDeck(
              position: Vector2(start * tile, y * tile),
              tiles: x - start,
              jade: marker == QuietFirefly.jade,
            ),
          );
          continue;
        }
        if (dew) {
          stagePlatforms.add(
            DewMembrane(
              position: Vector2(start * tile, y * tile),
              tiles: x - start,
            ),
          );
          continue;
        }
        if (seaSlide || silver) {
          final platform = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: seaSlide ? DawnSlipArt.drawBoard : WhiteSilverArt.drawDeck,
          );
          if (seaSlide) {
            _seaSlide = platform;
          } else {
            silverDecks.add(platform);
          }
          stagePlatforms.add(platform);
          continue;
        }
        if (hoop) {
          final platform = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: WhiteHoopArt.drawDeck,
          );
          _hoopRide = WhiteHoopRide(platform);
          stagePlatforms.add(platform);
          continue;
        }
        if (crownLedge) {
          final ledge = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: DawnCrownArt.drawLedge,
          );
          _crownLedge = ledge;
          stagePlatforms.add(ledge);
          continue;
        }
        if (snowBridge) {
          late final StagePlatform bridge;
          bridge = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) =>
                WhiteSnowArt.drawBridge(canvas, size, bridge.solid),
          );
          bridge.solid = false;
          _snowBellBridge = bridge;
          stagePlatforms.add(bridge);
          continue;
        }
        if (sandRoof) {
          late final StagePlatform roof;
          roof = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) =>
                DawnSandArt.drawRoof(canvas, size, solid: roof.solid),
          );
          _sandRoof = roof;
          stagePlatforms.add(roof);
          continue;
        }
        final kind = switch (marker) {
          'X' => StagePlatformKind.crumble,
          'O' => StagePlatformKind.mover,
          '>' => StagePlatformKind.coastCart,
          'I' => StagePlatformKind.verticalMover,
          _ => StagePlatformKind.oneWay,
        };
        final lostPedal =
            worldIndex == 5 &&
            levelIndex == 1 &&
            marker == 'I' &&
            start == LostTurn.liftStart;
        final slopeCart = worldIndex == 0 && levelIndex == 2 && marker == '>';
        if (mirrorSpan) {
          late final CanyonMirrorGate gate;
          final deck = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) => gate.drawSpan(canvas, size),
          )..solid = false;
          gate = CanyonMirrorGate((level.height - 2) * tile, deck);
          world.add(gate);
          _canyonMirror = gate;
          stagePlatforms.add(deck);
          continue;
        }
        if (petalLeaf) {
          final platform = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) => petal.drawLeaf(canvas, size, start * tile),
          );
          petal.addLeaf(platform);
          stagePlatforms.add(platform);
          continue;
        }
        if (bubble) {
          late final StagePlatform deck;
          deck = StagePlatform(
            position: Vector2(start * tile, y * tile),
            tiles: x - start,
            kind: StagePlatformKind.oneWay,
            paintSurface: (canvas, size) => ShadowBubbleArt.drawBubbles(
              canvas,
              size,
              upper: upperBubble,
              solid: deck.solid,
            ),
          );
          relay.addDeck(deck, high: upperBubble);
          stagePlatforms.add(deck);
          continue;
        }
        late final StagePlatform platform;
        platform = StagePlatform(
          position: Vector2(start * tile, y * tile),
          tiles: x - start,
          kind: kind,
          pedalTravel: lostPedal ? LostTurn.liftDrop * tile : 0,
          oarTravel: marker == '~'
              ? (WhiteRiverCourse.boat.dock - WhiteRiverCourse.boat.start) * tile
              : 0,
          coastTravel: slopeCart
              ? math.max(0, level.rows[y].indexOf('<', x) - start) * tile
              : 0,
          paintSurface: letterDeck
              ? AnswerCourtArt.drawDeck
              : _windowBells.isNotEmpty &&
                  marker == 'U' &&
                  (start == 10 || start == 23 || start == 38)
              ? SuyanBellArt.drawRail
              : cometTrack
              ? QuietCometArt.drawTrack
              : _silentTunnel != null &&
                  marker == 'U' &&
                  (start == SilentTunnel.stair || start == SilentTunnel.roof)
              ? SilentTunnelMembrane.drawRoof
              : _echoShell != null &&
                  marker == 'U' &&
                  (start == EchoHall.balcony || start == EchoHall.gallery)
              ? EchoHallArt.drawBalcony
              : lampNiche && start == LampSteps.niche.$1
              ? LampStepsArt.draw
              : moonStone
              ? (canvas, size) => QuietMoonBridgeArt.drawStone(
                  canvas,
                  size,
                  solid: platform.solid,
                )
              : marker == '~'
              ? WhiteRiverArt.drawBoat
              : slopeCart
              ? SuyanSlopeArt.drawCart
              : lostPedal
              ? LostTurnArt.drawLift
              : worldIndex == 5 &&
                    levelIndex == 3 &&
                    marker == 'U' &&
                    (start == BriarCorridor.railFoot.$1 ||
                        start == BriarCorridor.railCrown.$1)
              ? BriarArt.drawRail
              : worldIndex == 3 &&
                    levelIndex == 2 &&
                    marker == 'U' &&
                    start == QuietCloud.islandStart
              ? QuietCloudArt.drawIsland
              : worldIndex == 3 &&
                    levelIndex == 1 &&
                    marker == 'U' &&
                    QuietSteps.stairTreads.any((step) => step.$1 == start)
              ? QuietStepsArt.drawTread
              : worldIndex == 1 &&
                    levelIndex == 3 &&
                    marker == 'U' &&
                    (start == WhiteSaddleCourse.bridgeLeft.start ||
                        start == WhiteSaddleCourse.bridgeRight.start)
              ? WhiteSaddleArt.drawDeck
              : worldIndex == 1 && levelIndex == 5 &&
                    marker == 'U' &&
                    WhiteSpiralCourse.treads.any((t) =>
                        start == t.$1 && y == level.height - 3 - t.$3)
              ? WhiteSpiralArt.drawTread
              : null,
          underlay:
              worldIndex == 4 &&
                  levelIndex == 0 &&
                  marker == 'O' &&
                  start == LevelCatalog.dawnTrain.start
              ? DawnArt.train
              : worldIndex == 1 && levelIndex == 2
              ? WhiteReinArt.deckAt(start)
              : worldIndex == 5 &&
                    levelIndex == 2 &&
                    marker == 'X' &&
                    start == LostSeam.seam.$1
              ? LostSeamArt.strands
              : null,
        );
        if (moonStone) {
          platform.solid = false;
          moonStones.add(platform);
        }
        stagePlatforms.add(platform);
      }
    }
    if (moonStones.isNotEmpty) {
      moonStones.sort((a, b) => a.origin.x.compareTo(b.origin.x));
      moonStones.first.solid = true;
      for (var i = 1; i < moonStones.length; i++) {
        _moonLinks[moonStones[i - 1]] = moonStones[i];
      }
    }
    if (silverDecks.length == 2) {
      silverDecks.sort((a, b) => a.x.compareTo(b.x));
      _silverLifts = SilverLiftPair(silverDecks[0], silverDecks[1],
          (level.height - 2 - WhiteSilverCourse.ledge.rise) * tile);
    }
  }

  /// 单向、碎裂、移动台都只接从上方落下的脚。上升和侧面穿过，不改水平速度。
  void _landOnStagePlatforms(double feetBefore, double dt) {
    final wasOnCrown = _onCrownLedge;
    _onCrownLedge = false;
    if (player.velocity.y < 0) {
      return;
    }
    final box = _playerHitbox();
    StagePlatform? landed;
    var landingY = double.infinity;
    for (final platform in stagePlatforms) {
      if (!platform.solid) {
        continue;
      }
      final tilted = platform is MirrorBalanceDeck;
      final top = tilted ? platform.topAt(player.x) : platform.rect.top;
      final slopedContact = tilted && (feetBefore - top).abs() <= 5;
      final crossedDown = feetBefore <= top + 8 &&
          (player.position.y >= top || slopedContact);
      final overlapsX =
          box.right > platform.rect.left && box.left < platform.rect.right;
      if (!crossedDown || !overlapsX) {
        continue;
      }
      if (platform is DewMembrane &&
          platform.letsThrough(
            feetBefore,
            player.position.x,
            duckPressed || downPressed,
          )) {
        continue;
      }
      if (identical(platform, _crownLedge) &&
          !DawnCrownCourse.supports(player.velocity.x, wasOnCrown)) {
        continue;
      }
      if (top < landingY) {
        landed = platform;
        landingY = top;
      }
    }
    if (landed == null) {
      return;
    }
    _onCrownLedge = identical(landed, _crownLedge);
    player.position.y = landingY;
    player.velocity.y = 0;
    player.onGround = true;
    if (landed.carriedDx != 0) {
      player.position.x += landed.carriedDx;
    }
    landed.noteLanding(dt);
    if (_moonLinks[landed] case final next? when !next.solid) {
      next.solid = true;
      AudioService.instance.coin();
      fx.powerUp(next.position + Vector2(next.size.x * .5, 0));
    }
    if (_pounding && identical(landed, _sandRoof)) {
      landed.solid = false;
      fx.jumpDust(player.position.clone(), tint: MacaronColors.lemon);
    }
    if (_pounding) {
      _landPound();
    }
  }

  void _bumpBlocksAbove(Rect solid) {
    final probe = solid.inflate(6);
    for (final b in blocks) {
      if (b.used) {
        continue;
      }
      final r = Rect.fromLTWH(b.position.x, b.position.y, b.size.x, b.size.y);
      if (r.overlaps(probe)) {
        _activateBlock(b);
        break;
      }
    }
  }

  /// 头顶扫问号砖：用宽松重叠，避免撞墙后判定失效
  void _tryHeadBumpBlocks() {
    final box = _playerHitbox();
    final headZone = Rect.fromLTRB(
      box.left + 2,
      box.top - 16,
      box.right - 2,
      box.top + 14,
    );
    for (final b in blocks) {
      if (b.used) {
        continue;
      }
      final r = Rect.fromLTWH(b.position.x, b.position.y, b.size.x, b.size.y);
      final aboveFeet = r.bottom <= player.position.y - 4;
      if (aboveFeet && (headZone.overlaps(r) || box.overlaps(r))) {
        _activateBlock(b);
        if (player.velocity.y < 0) {
          player.velocity.y = 80;
        }
        final minFeet = r.bottom + player.hitHeight;
        if (player.position.y < minFeet) {
          player.position.y = minFeet;
        }
        break;
      }
    }
  }

  void _activateBlock(QuestionBlock b) {
    if (b.used) {
      return;
    }
    b.hit();
    _spawnFromBlock(b);
    fx.blockBump(Vector2(b.position.x + 24, b.position.y));
    AudioService.instance.surprise();
  }

  void _spawnFromBlock(QuestionBlock b) {
    final roll = (b.position.x ~/ 48) % 3;
    final pos = Vector2(b.position.x + 24, b.position.y - 20);
    if (roll == 0) {
      final c = MacaronCoin(theme: songTheme, position: pos);
      coins.add(c);
      totalCoins++;
      world.add(c);
    } else if (roll == 1) {
      final p = PowerMacaron(position: pos);
      powers.add(p);
      world.add(p);
    } else {
      // 即时积分糖：只加分，不计入收集分母，避免打乱三星
      score += GameConstants.coinScore;
      world.add(ScoreCandyBurst(position: pos.clone()));
      fx.coinSparkle(pos.clone());
    }
  }

  Rect _playerHitbox() {
    final h = player.hitHeight;
    return Rect.fromCenter(
      center: Offset(player.position.x, player.position.y - h / 2),
      width: player.size.x * 0.65,
      height: h * 0.9,
    );
  }

  Rect _bossHitbox(MacaronBoss boss) => Rect.fromCenter(
    center: Offset(boss.position.x, boss.position.y - boss.size.y / 2),
    width: boss.size.x * 0.8,
    height: boss.size.y * 0.85,
  );

  Rect _enemyHitbox(SoftEnemy enemy) => Rect.fromCenter(
    center: Offset(enemy.position.x, enemy.position.y - enemy.size.y / 2),
    width: enemy.size.x * 0.8,
    height: enemy.size.y * 0.8,
  );

  /// 强化状态的磁吸：附近的金币会飞向玩家，越近越快。
  static const double coinMagnetRadius = 160;
  static const double coinMagnetSpeed = 520;

  @visibleForTesting
  void attractCoinsForTest(double dt) => _attractCoins(dt);

  void _attractCoins(double dt) {
    // 拿着 AK-47 时是“零元购”：吸力范围翻倍，路过的糖果全拿走。
    final freeShopping = gunTimer > 0;
    if ((!player.poweredUp && !freeShopping && _songMagnetTimer <= 0) ||
        player.dead) {
      return;
    }
    // 夜庭的悬花比普通吸引半径高半格。只在花窗下轻步且已集齐八片时，
    // 把原有三秒吸引扩展一圈；跳跃、飞行、疾跑和其他关卡照旧。
    const start = LevelCatalog.quietFlowerStart;
    const end = start + SongWorldTheme.rewardInterval;
    const tile = GameConstants.tileSize;
    final quietWalk =
        worldIndex == 3 &&
        levelIndex == 0 &&
        _songMagnetTimer > 0 &&
        !player.flying &&
        player.position.y >= (level.height - 2) * tile &&
        player.position.x >= (start - 3) * tile &&
        player.position.x < (end + 2) * tile &&
        player.velocity.x.abs() <=
            GameConstants.playerMoveSpeedFor(level.difficulty);
    final radius = freeShopping
        ? coinMagnetRadius * 2.4
        : quietWalk
        ? 5 * tile
        : coinMagnetRadius;
    final target = Vector2(
      player.position.x,
      player.position.y - player.size.y * 0.5,
    );
    for (final coin in coins) {
      if (coin.collected) {
        continue;
      }
      final dx = target.x - coin.position.x;
      if (dx.abs() > radius) continue;
      final dy = target.y - coin.position.y;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance > radius || distance < 1) {
        continue;
      }
      final pull = coinMagnetSpeed * (1.4 - distance / radius);
      final step = math.min(distance, pull * dt);
      coin.position.setValues(
        coin.position.x + dx * step / distance,
        coin.position.y + dy * step / distance,
      );
    }
  }

  void _resolveCollectibles() {
    final box = _playerHitbox();
    for (final coin in coins) {
      if (coin.collected) {
        continue;
      }
      final x = coin.position.x;
      final y = coin.position.y;
      if (x + coin.size.x / 2 > box.left &&
          x - coin.size.x / 2 < box.right &&
          y + coin.size.y / 2 > box.top &&
          y - coin.size.y / 2 < box.bottom) {
        coin.collected = true;
        coin.removeWithPop();
        collected++;
        player.coins++;
        score += GameConstants.coinScore;
        final note = levelIndex < GameConstants.depthLevelIndex
            ? phrase.pickup(airborne: !player.onGround)
            : null;
        AudioService.instance.collectNote(note ?? AudioCue.coin);
        if (levelIndex < GameConstants.depthLevelIndex &&
            collected <= photoTarget) {
          _backdrop.develop(collected / photoTarget);
        }
        if (collected == photoTarget && photoDeveloped) {
          final photo = LyricWorld.snapshotIndex(worldIndex, levelIndex);
          fx.stars.burst(SparkEvent.phrase, box.center, songTheme.light);
          if (note == null) AudioService.instance.surprise();
          fx.heroCallout(
            LyricWorld.snapshots[photo],
            player.position + Vector2(-28, -player.hitHeight - 24),
          );
        } else if (note != null && phrase.pattern != null) {
          fx.stars.burst(SparkEvent.phrase, box.center, songTheme.light);
        }
        fx.coinSparkle(coin.position.clone());
        if (songRewardProgress == 0) {
          _applySongReward();
        }
      }
    }
  }

  void _applySongReward() {
    switch (songTheme) {
      case SongWorldTheme.firstLove:
        player.invincibleTimer = math.max(player.invincibleTimer, 2);
      case SongWorldTheme.whiteHorse:
        _skillCooldowns[HeroSkill.dash] = 0;
      case SongWorldTheme.reflection:
        _skillCooldowns[HeroSkill.shield] = 0;
      case SongWorldTheme.quietLove:
        _songMagnetTimer = 3;
      case SongWorldTheme.dawn:
        timeLeft += 2;
      case SongWorldTheme.lost:
        _skillCooldowns[HeroSkill.grapple] = 0;
    }
    fx.heroCallout(
      songTheme.rewardName,
      player.position + Vector2(0, -player.hitHeight * 0.55),
    );
  }

  void _resolveBlocks() {
    // 上升或刚顶到天花板时都再扫一次，避免漏判
    if (player.velocity.y > 120) {
      return;
    }
    _tryHeadBumpBlocks();
  }

  void _resolvePowers() {
    final box = _playerHitbox();
    for (final p in powers) {
      if (p.collected) {
        continue;
      }
      final r = Rect.fromCenter(
        center: Offset(p.position.x, p.position.y),
        width: p.size.x,
        height: p.size.y,
      );
      if (box.overlaps(r)) {
        p.collected = true;
        p.removeFromParent();
        player.grantPower();
        powerTimer = GameConstants.playerPowerUpDurationFor(level.difficulty);
        score += 300;
        AudioService.instance.powerUp();
        fx.powerUp(p.position.clone());
      }
    }
  }

  void _resolveFeaturePickups() {
    final box = _playerHitbox();
    for (final pickup in gunPickups) {
      if (pickup.collected) {
        continue;
      }
      final hitbox = Rect.fromCenter(
        center: Offset(pickup.position.x, pickup.position.y),
        width: pickup.size.x * 0.8,
        height: pickup.size.y * 0.8,
      );
      if (box.overlaps(hitbox)) {
        pickup.collected = true;
        pickup.removeFromParent();
        final gunDuration = level.levelIndex == GameConstants.levelsPerWorld - 1
            ? GameConstants.playerBossGunDurationFor(level.difficulty)
            : GameConstants.playerGunDurationFor(level.difficulty);
        gunTimer = math.max(gunTimer, gunDuration);
        score += 150;
        AudioService.instance.powerUp();
        fx.powerUp(pickup.position.clone());
        fx.heroCallout(
          'AK-47 · 零元购！',
          player.position + Vector2(0, -player.hitHeight * 0.55),
        );
        _notifyHud();
      }
    }
    for (final pickup in vehiclePickups) {
      if (pickup.collected) {
        continue;
      }
      final hitbox = Rect.fromCenter(
        center: Offset(pickup.position.x, pickup.position.y),
        width: pickup.size.x * 0.9,
        height: pickup.size.y * 0.9,
      );
      if (box.overlaps(hitbox)) {
        pickup.collected = true;
        pickup.removeFromParent();
        vehicleTimer = math.max(
          vehicleTimer,
          GameConstants.playerVehicleDurationFor(level.difficulty),
        );
        player.isDriving = true;
        score += 200;
        AudioService.instance.vehicle();
        if (gumTimer <= 0) AudioService.instance.startTheme('march');
        fx.powerUp(pickup.position.clone());
        fx.heroCallout(
          '理想，启动！',
          player.position + Vector2(0, -player.hitHeight * 0.55),
        );
        _notifyHud();
      }
    }
    for (final pickup in bonusPickups) {
      if (pickup.collected) {
        continue;
      }
      final hitbox = Rect.fromCenter(
        center: Offset(pickup.position.x, pickup.position.y),
        width: pickup.size.x * 0.9,
        height: pickup.size.y * 0.9,
      );
      if (!box.overlaps(hitbox)) {
        continue;
      }
      pickup.collected = true;
      pickup.removeFromParent();
      score += 200;
      AudioService.instance.powerUp();
      fx.powerUp(pickup.position.clone());
      final at = player.position + Vector2(0, -player.hitHeight * 0.55);
      switch (pickup.kind) {
        case BonusKind.superman:
          superTimer = superDuration;
          fx.heroCallout('超人模式！', at);
        case BonusKind.plane:
          planeTimer = planeDuration;
          player.onGround = false;
          player.velocity.y = -220;
          fx.heroCallout('起飞！摇杆控制方向', at);
        case BonusKind.gum:
          gumTimer = gumDuration;
          AudioService.instance.startTheme('gum');
          fx.heroCallout('我从山中来，带着兰花草', at);
      }
      _notifyHud();
    }
  }

  /// 道具计时、状态同步和音乐切换（理想进行曲 / 口香糖旋律 / 飞机收尾音）。
  void _updateBonusModes(double dt) {
    final hadPlane = planeTimer > 0;
    superTimer = (superTimer - dt).clamp(0.0, superDuration);
    planeTimer = (planeTimer - dt).clamp(0.0, planeDuration);
    gumTimer = (gumTimer - dt).clamp(0.0, gumDuration);
    _beamCooldown = math.max(0, _beamCooldown - dt);
    player
      ..superMode = superTimer > 0
      ..flying = planeTimer > 0
      ..gumBubble = gumTimer > 0;
    if (hadPlane && planeTimer <= 0) {
      fx.heroCallout(
        'Mamba out',
        player.position + Vector2(-30, -player.hitHeight),
      );
      AudioService.instance.mambaOut();
    }
    final audio = AudioService.instance;
    final want = gumTimer > 0 ? 'gum' : (vehicleTimer > 0 ? 'march' : null);
    if (want != null) {
      audio.startTheme(want);
    } else if (audio.marchPlaying) {
      audio.stopTheme();
    }
    if (superTimer > 0 && _beamCooldown <= 0) {
      _fireEyeBeam();
    }
  }

  /// 超人模式：自动向面朝方向最近的怪（或 Boss）喷射眼睛射线。
  void _fireEyeBeam() {
    final dir = player.facingRight ? 1.0 : -1.0;
    final eye = player.position + Vector2(dir * 8, -player.hitHeight * 0.8);
    SoftEnemy? target;
    var best = 420.0;
    for (final enemy in enemies) {
      if (enemy.dead) {
        continue;
      }
      final dx = (enemy.position.x - player.position.x) * dir;
      final dy = enemy.position.y - player.position.y;
      if (dx < 0 || dx > best || dy.abs() > 150) {
        continue;
      }
      best = dx;
      target = enemy;
    }
    final currentBoss = boss;
    final bossDx = currentBoss == null
        ? double.infinity
        : (currentBoss.position.x - player.position.x) * dir;
    final bossInRange =
        currentBoss != null &&
        !currentBoss.dead &&
        bossDx >= 0 &&
        bossDx <= 420;
    if (bossInRange && bossDx < best) {
      target = null;
    }
    if (target == null && !bossInRange) {
      return;
    }
    _beamCooldown = 0.45;
    AudioService.instance.shoot();
    if (target != null) {
      final victim = target;
      fx.eyeBeam(eye, Vector2(victim.position.x, victim.position.y - 14));
      _defeatEnemy(victim);
      fx.stompKill(victim.position.clone());
    } else if (currentBoss != null) {
      fx.eyeBeam(
        eye,
        Vector2(currentBoss.position.x, currentBoss.position.y - 40),
      );
      final wasEnraged = currentBoss.enraged;
      if (currentBoss.tryProjectileHit()) {
        _registerBossDamage(
          currentBoss,
          becameEnraged: !wasEnraged && currentBoss.enraged,
          hit: _BossHit.projectile,
        );
      }
    }
  }

  void _resolveGardenSeeds() {
    final box = _playerHitbox();
    for (final seed in peaSeeds) {
      if (seed.collected) {
        continue;
      }
      final hitbox = Rect.fromCenter(
        center: Offset(seed.position.x, seed.position.y),
        width: seed.size.x * 0.85,
        height: seed.size.y * 0.85,
      );
      if (!box.overlaps(hitbox)) {
        continue;
      }
      seed.collected = true;
      seed.removeFromParent();
      _peaBuddyTimer = math.max(
        _peaBuddyTimer,
        GameConstants.gardenBuddyDurationFor(level.difficulty),
      );
      player.plantBuddyActive = true;
      score += 250;
      AudioService.instance.powerUp();
      fx.powerUp(seed.position.clone());
      fx.heroCallout(
        '小芽，交给你了！',
        player.position + Vector2(0, -player.hitHeight * 0.55),
      );
      _notifyHud();
      break;
    }
  }

  void _resolveHearts() {
    final box = _playerHitbox();
    for (final h in hearts) {
      if (h.collected) {
        continue;
      }
      final r = Rect.fromCenter(
        center: Offset(h.position.x, h.position.y),
        width: h.size.x,
        height: h.size.y,
      );
      if (box.overlaps(r)) {
        h.collected = true;
        h.removeFromParent();
        if (lives < GameConstants.maxLives) {
          lives++;
        }
        score += 500;
        AudioService.instance.powerUp();
        fx.powerUp(h.position.clone());
      }
    }
  }

  void _emitCosmeticTrail(double dt) {
    final id = player.cosmeticId;
    if (id != 'mint_trail' &&
        id != 'sparkle_shoes' &&
        id != 'strawberry_cape') {
      return;
    }
    if (player.velocity.x.abs() < 40 && player.onGround) {
      return;
    }
    _trailAcc += dt;
    if (_trailAcc < 0.05) {
      return;
    }
    _trailAcc = 0;
    final color = id == 'mint_trail'
        ? MacaronColors.mint
        : (id == 'sparkle_shoes' ? MacaronColors.lemon : MacaronColors.rose);
    fx.softTrail(
      player.position + Vector2(player.facingRight ? -10 : 10, -18),
      color,
    );
  }

  void _resolveSprings() {
    if (_springLock > 0 || player.velocity.y <= 40) {
      return;
    }
    final box = _playerHitbox();
    for (final s in springs) {
      final r = Rect.fromLTWH(s.position.x, s.position.y, s.size.x, s.size.y);
      if (box.overlaps(r)) {
        s.bounce();
        player.velocity.y =
            GameConstants.playerPoweredJumpVelocityFor(level.difficulty) * 1.05;
        _springBoost = true;
        player.onGround = false;
        player.jumpBufferTimer = 0;
        _springLock = 0.22;
        AudioService.instance.spring();
        fx.springPop(Vector2(s.position.x + 24, s.position.y));
        break;
      }
    }
  }

  void _resolveCheckpoints() {
    final box = _playerHitbox();
    for (final k in checkpoints) {
      if (k.activated) {
        continue;
      }
      final r = Rect.fromCenter(
        center: Offset(k.position.x, k.position.y - k.size.y / 2),
        width: k.size.x,
        height: k.size.y,
      );
      if (box.overlaps(r)) {
        k.activate();
        spawnPoint = k.position.clone();
        score += 50;
        if (player.cosmeticId == 'sunflower_buddy' &&
            lives < GameConstants.maxLives) {
          lives++;
          _notifyHud();
        }
        AudioService.instance.checkpoint();
        fx.powerUp(k.position.clone());
      }
    }
  }

  /// 旧街的第一只飞鸟从画面右侧飞入。按镜头宽度计算航程，松开摇杆和
  /// 继续向前跑都能目睹花散，原有地面教学与两条岔路均不增加碰撞。
  void greetFirstFlight(double bloomTime) {
    if (_welcomedFirstFlight || worldIndex != 0 || levelIndex != 0 ||
        !levelReady || !camera.isMounted || player.dead || bloomTime <= 0 ||
        player.x > 37 * GameConstants.tileSize) {
      return;
    }
    final view = camera.visibleWorldRect;
    if (!view.isFinite || view.isEmpty) return;
    final from = view.right + 42;
    final flight = view.width * .3 + 42;
    final bird = SoftEnemy(
      position: Vector2(from, player.y - view.height * .18),
      kind: EnemyKind.swooper,
      worldIndex: worldIndex,
      levelIndex: levelIndex,
      leftBound: view.left,
      rightBound: from,
      difficulty: level.difficulty,
      speed: flight / bloomTime,
      canSwoopAt: (_) => false,
    )..dir = -1;
    _welcomedFirstFlight = true;
    _firstFlightGuest = bird;
    enemies.add(bird);
    world.add(bird);
  }

  /// 中途落水或移动到镜头外不计击杀，不把教学飞鸟留给下次复活。
  void dismissFlightGuest() {
    final bird = _firstFlightGuest;
    _firstFlightGuest = null;
    if (bird != null && enemies.remove(bird)) bird.removeFromParent();
  }

  /// 恋语花散只命中这一刻镜头里的怪物。保留场地机关和镜头外的敌人。
  int clearVisibleEnemiesForLove() {
    if (!levelReady || !camera.isMounted || userPaused || _finished ||
        player.dead || player.reachedGoal) {
      return 0;
    }
    final view = camera.visibleWorldRect;
    if (view.isEmpty || !view.isFinite) return 0;
    final before = kills;
    for (final enemy in List<SoftEnemy>.of(enemies)) {
      if (enemy.dead || !_inBloom(view, enemy)) continue;
      _defeatEnemy(enemy, blossom: true);
    }
    final rival = boss;
    if (rival != null && !rival.dead && _inBloom(view, rival)) {
      while (!rival.dead) {
        final enraged = rival.stompHit();
        _registerBossDamage(rival, becameEnraged: enraged, hit: _BossHit.blossom);
      }
    }
    if (kills != before) _notifyHud();
    return kills - before;
  }

  // 走实际镜头的世界坐标，不能用带预加载余量的 simActive。
  // 大图外沿比碰撞盒宽，脚底已出画而翅膀仍在画面中时也要命中。
  bool _inBloom(Rect view, PositionComponent actor) {
    if (view.overlaps(actor.toAbsoluteRect())) return true;
    if (!GuardianArt.ready) return false;
    final art = switch (actor) {
      SoftEnemy e => GuardianArt.enemyBounds(e.kind, e.size.toSize(), e.isTelegraphing),
      MacaronBoss b => GuardianArt.guardianSize * GuardianArt.guardianScale(b.isTelegraphing),
      _ => Size.zero,
    };
    return view.overlaps(
      Rect.fromLTWH(actor.x - art.width / 2, actor.y - art.height, art.width, art.height),
    );
  }

  /// 屋檐可以绕到首领背后。越出战场后给出回程，只有碰过锁旗才有返程。
  BossShortcut? get bossShortcut {
    final rival = boss;
    final flag = goal;
    if (!levelReady || rival == null || flag == null || _finished ||
        userPaused || player.dead) {
      return null;
    }
    const tile = GameConstants.tileSize;
    if (player.y > (level.height - 1) * tile) return null;
    if (!rival.dead && player.x > rival.rightBound + 6 * tile) {
      return BossShortcut.arena;
    }
    if (rival.dead && _touchedLockedFlag && player.x < flag.x - 5 * tile) {
      return BossShortcut.flag;
    }
    return null;
  }

  String? get bossCue {
    final rival = boss;
    if (!levelReady || rival == null || rival.dead || player.dead) return null;
    const tile = GameConstants.tileSize;
    if (player.x < 8 * tile) return '从上面踩，别正面撞';
    if (player.x < rival.leftBound - 12 * tile || bossShortcut != null) {
      return null;
    }
    if (player.x > rival.rightBound + tile) {
      return '向左回头踩，还差 ${rival.hp} 次';
    }
    if (worldIndex == 0 && player.visuallyGrounded &&
        player.y <= (level.height - 6) * tile + 4) {
      return '从屋檐右边落下，回头踩';
    }
    if (rival.canReceiveProjectile && weaponVisible) return '面向首领，按住射击';
    if (rival.isSlamming) return '躲开重砸，落地后再踩';
    return '踩首领头顶，还差 ${rival.hp} 次';
  }

  /// 两处都落在跑道上。回首领时保留远端检查点，打完后仍可从那里复活。
  bool takeBossShortcut(BossShortcut destination) {
    if (bossShortcut != destination) return false;
    const tile = GameConstants.tileSize;
    final landing = switch (destination) {
      BossShortcut.arena => boss!.leftBound - 5 * tile,
      BossShortcut.flag => goal!.x - 2 * tile,
    };
    clearInput();
    _clearVehicleDrive();
    _skillDashTimer = 0;
    _pounding = _airHopUsed = _springBoost = false;
    player
      ..position.setValues(landing, (level.height - 2) * tile)
      ..velocity.setZero()
      ..onGround = true
      ..jumpBufferTimer = 0
      ..facingRight = true
      ..pounding = false
      ..skillDashing = false
      ..vehicleBoosting = false;
    if (destination == BossShortcut.arena) {
      _arenaRetry = player.position.clone();
    } else {
      _touchedLockedFlag = false;
    }
    _snapCamera();
    fx.powerUp(player.position.clone());
    AudioService.instance.checkpoint();
    _notifyHud();
    return true;
  }

  void _resolveBoss() {
    final b = boss;
    if (b == null || b.dead) {
      return;
    }
    final box = _playerHitbox();
    if (!box.overlaps(_bossHitbox(b))) {
      return;
    }
    if (player.velocity.y > 0 &&
        player.position.y - player.size.y * 0.2 <
            b.position.y - b.size.y * 0.35) {
      final becameEnraged = b.stompHit();
      player.velocity.y = GameConstants.jumpVelocity * 0.6;
      // 与下砸相同：刚踩中的弹起还叠在身体上，给一小段无敌离开碰撞。
      player.invincibleTimer = math.max(player.invincibleTimer, 0.28);
      _registerBossDamage(b, becameEnraged: becameEnraged);
    } else if (b.isSlamming || !player.isInvincible) {
      _hurtOrKill();
    }
  }

  void _registerBossDamage(
    MacaronBoss boss, {
    required bool becameEnraged,
    _BossHit hit = _BossHit.stomp,
  }) {
    score += GameConstants.enemyScore;
    if (hit == _BossHit.projectile) {
      _triggerShake(0.8);
      fx.enemyCandyPop(boss.position.clone());
    } else if (hit == _BossHit.stomp) {
      _triggerShake(boss.enraged ? 1.8 : 1.4);
      AudioService.instance.stomp();
      fx.stompKill(boss.position.clone());
    }
    if (becameEnraged) {
      if (hit != _BossHit.blossom) fx.powerUp(boss.position.clone());
      score += 200;
      gunTimer = math.max(
        gunTimer,
        GameConstants.playerBossGunDurationFor(level.difficulty),
      );
      player.holdingCandyGun = gunTimer > 0;
    }
    if (!boss.dead) {
      return;
    }
    kills++;
    score += 1200;
    fx.stars.burst(
      SparkEvent.finale,
      boss.position.toOffset().translate(0, -38),
      songTheme.light,
    );
    boss.removeFromParent();
    for (var i = 0; i < 6; i++) {
      final coin = MacaronCoin(
        theme: songTheme,
        position: boss.position + Vector2((i - 2.5) * 16.0, -40),
      );
      coins.add(coin);
      totalCoins++;
      world.add(coin);
    }
    final power = PowerMacaron(position: boss.position + Vector2(0, -60));
    powers.add(power);
    world.add(power);
  }

  void _resolveEchoHall(EchoHallShell shell, double dt, double previousFeet) {
    if (player.dead || shell.spent) return;
    final before = shell.hitbox;
    if (shell.roll(dt)) {
      AudioService.instance.enemySkill();
      fx.jumpDust(shell.position.clone(), tint: MacaronColors.lilac);
    }
    if (shell.moving) {
      final swept = before.expandToInclude(shell.hitbox);
      for (final enemy in List<SoftEnemy>.of(enemies)) {
        if (enemy.dead || !swept.overlaps(_enemyHitbox(enemy))) continue;
        final killed = enemy.takeStomp();
        if (killed) {
          _defeatEnemy(enemy);
          fx.stompKill(enemy.position.clone());
        }
      }
    }
    if (planeTimer > 0) return;
    switch (shell.touch(_playerHitbox(), previousFeet)) {
      case EchoShellAction.kicked:
      case EchoShellAction.stompedReturn:
        if (player.velocity.y > 0) {
          player.velocity.y = GameConstants.jumpVelocity * .55;
        }
        AudioService.instance.stomp();
        fx.stompKill(shell.position.clone());
      case EchoShellAction.hit:
        _hurtOrKill();
      case EchoShellAction.none:
        break;
    }
  }

  bool _relayEnemy(SoftEnemy enemy) {
    if (enemy.kind != EnemyKind.walker) return false;
    const tile = GameConstants.tileSize;
    final col = (enemy.x / tile).floor();
    final height = level.height - 2 - enemy.y / tile;
    if (worldIndex == 1 && levelIndex == 3) {
      return col == WhiteSaddleCourse.hangingFoal && height == 4;
    }
    return worldIndex == 2 && levelIndex == 9 &&
        NamelessTower.steps.any((step) => step.col == col && step.rise == height);
  }

  String? get blossomStepHint {
    if (!_bloomRelay || player.dead || !player.visuallyGrounded) return null;
    const tile = GameConstants.tileSize;
    final col = (player.x / tile).floor();
    if (worldIndex == 1 && col >= WhiteSaddleCourse.bridgeLeft.start &&
        col < WhiteSaddleCourse.bridgeLeft.end &&
        player.y < (level.height - 6) * tile) {
      return _petalSteps.isEmpty ? '沿下面的石滩走' : '踩花瓣，接着跳过断桥';
    }
    if (worldIndex == 2 && player.facingRight && col >= 14 && col <= 31) {
      if (_petalSteps.isNotEmpty) return '踩花瓣接力上高塔，也能走下方';
      if (!enemies.any(_relayEnemy)) return '沿石阶下方走';
    }
    return null;
  }

  bool _landingOn(Rect box, double previous, Rect target) =>
      box.bottom > previous && previous <= target.top + 12;

  void _stompBounce() {
    if (player.velocity.y > 0) {
      player.velocity.y = GameConstants.jumpVelocity * 0.55;
    }
    _triggerShake(1);
    AudioService.instance.stomp();
  }

  void _catchPetalStep(Rect box, double previous) {
    if (player.dead || player.ducking || planeTimer > 0 || player.velocity.y <= 0) {
      return;
    }
    for (final step in _petalSteps) {
      if (!box.overlaps(step.hitbox) || !_landingOn(box, previous, step.hitbox)) {
        continue;
      }
      _petalSteps.remove(step);
      step.removeFromParent();
      _stompBounce();
      fx.jumpDust(step.position.clone(), tint: const Color(0xffff98b4));
      return;
    }
  }

  void _resolveEnemies({required double previousPlayerBottom}) {
    final box = _playerHitbox();
    if (_petalSteps.isNotEmpty) _catchPetalStep(box, previousPlayerBottom);
    for (final enemy in List<SoftEnemy>.from(enemies)) {
      if (enemy.dead || identical(enemy, _firstFlightGuest)) {
        continue;
      }
      final e = _enemyHitbox(enemy);
      if (!box.overlaps(e)) {
        continue;
      }
      if (player.skillDashing && player.velocity.x.abs() > 80) {
        final killed = enemy.takeStomp();
        AudioService.instance.stomp();
        if (killed) {
          fx.stompKill(enemy.position.clone());
          _defeatEnemy(enemy);
        } else {
          score += 50;
          fx.enemyCandyPop(enemy.position.clone());
        }
        continue;
      }
      if (planeTimer > 0) {
        _defeatEnemy(enemy);
        AudioService.instance.stomp();
        fx.stompKill(enemy.position.clone());
        continue;
      }
      if (vehicleTimer > 0 &&
          (player.onGround || player.coyoteTimer > 0) &&
          player.velocity.x.abs() > 80) {
        _ramEnemy(enemy);
        continue;
      }
      if (player.ducking && enemy.kind == EnemyKind.walker) {
        continue;
      }
      // Ground resolution may clamp a fast landing below the enemy's top.
      if (_landingOn(box, previousPlayerBottom, e)) {
        final killed = enemy.takeStomp();
        _stompBounce();
        fx.stompKill(enemy.position.clone());
        if (killed) {
          _defeatEnemy(enemy);
        } else {
          score += 50;
        }
      } else {
        _hurtOrKill();
      }
    }
  }

  void _ramEnemy(SoftEnemy enemy) {
    final crush =
        vehicleBoosting ||
        (enemy.kind != EnemyKind.bruiser && enemy.kind != EnemyKind.shell);
    if (crush) {
      _defeatEnemy(enemy);
      AudioService.instance.stomp();
      fx.stompKill(enemy.position.clone());
    } else {
      enemy.takeStomp();
      score += 50;
      fx.enemyCandyPop(enemy.position.clone());
      player.velocity.x = player.facingRight ? -220 : 220;
      player.velocity.y = GameConstants.jumpVelocity * 0.45;
      player.invincibleTimer = math.max(player.invincibleTimer, 0.28);
      AudioService.instance.stomp();
    }
  }

  void _defeatEnemy(SoftEnemy enemy, {bool blossom = false}) {
    if (!enemies.remove(enemy)) return;
    if (blossom && _relayEnemy(enemy)) {
      final step = PetalStep(_enemyHitbox(enemy));
      _bloomRelay = true;
      _petalSteps.add(step);
      world.add(step);
    }
    while (!enemy.dead) {
      enemy.takeStomp();
    }
    enemy.removeWithFade(blossom: blossom);
    final previousCombo = comboCount;
    comboCount = _comboTimer > 0
        ? math.min(comboCount + 1, GameConstants.maxEnemyCombo).toInt()
        : 1;
    _comboTimer = GameConstants.enemyComboWindow;
    final comboBonus = GameConstants.enemyComboBonusFor(comboCount);
    final baseScore =
        GameConstants.enemyScore * (enemy.kind == EnemyKind.bruiser ? 2 : 1);
    kills++;
    score += baseScore + comboBonus;
    // 保留连击和分数。大招统一发声，避免同时响起多次击杀提示。
    if (blossom) return;
    if (comboCount == 1) {
      AudioService.instance.killSting();
    } else if (comboCount == 2 || comboCount == 4) {
      AudioService.instance.combo();
      fx.stars.burst(
        SparkEvent.combo,
        enemy.position.toOffset().translate(0, -20),
        const Color(0xffff598a),
      );
    }
    if (comboCount > 1 && comboCount > previousCombo) {
      fx.heroCallout('连击 x$comboCount +$comboBonus', enemy.position);
    }
  }

  /// 糖枪和花弹的判定向上多 10 像素，够到怪扔出的糖豆；打不着贴地糖波。
  bool _swatEnemyCandy(PlayerCandyShot shot) {
    final swat = Rect.fromLTRB(
      shot.hitbox.left,
      shot.hitbox.top - 10,
      shot.hitbox.right,
      shot.hitbox.bottom,
    );
    var hit = false;
    for (final enemyShot in List<EnemyCandyShot>.from(_enemyShots)) {
      if (enemyShot.spent || !swat.overlaps(enemyShot.hitbox)) {
        continue;
      }
      enemyShot.consume();
      hit = true;
    }
    return hit;
  }

  void _resolvePlayerShots() {
    for (final shot in List<PlayerCandyShot>.from(_playerShots)) {
      if (shot.spent) {
        continue;
      }
      final hitbox = shot.hitbox;
      final blocked = _nearbySolids(hitbox)
          .any((solid) => solid.overlaps(hitbox));
      if (blocked) {
        shot.consume();
        continue;
      }
      if (_briars.isNotEmpty && !shot.fromPlant && !shot.fromPetalVolley) {
        for (final gate in _briars) {
          if (gate.clipped || !gate.knot.overlaps(hitbox)) continue;
          gate.clipped = true;
          shot.consume();
          AudioService.instance.powerUp();
          fx.powerUp(gate.position + Vector2(0, -44));
          break;
        }
        if (shot.spent) continue;
      }
      if (_whisperBells case final bells?
          when !shot.fromPlant && bells.strike(hitbox)) {
        shot.consume();
        AudioService.instance.coin();
        fx.heroCallout('耳语过桥了', bells.position - Vector2(0, 82));
        continue;
      }
      final bud = _quietBud;
      final springPoint = _quietSpringPoint;
      if (bud != null &&
          springPoint != null &&
          shot.fromPetalVolley &&
          bud.bloomAgainst(hitbox)) {
        final pad = SpringPad(position: springPoint.clone());
        springs.add(pad);
        world.add(pad);
        shot.consume();
        AudioService.instance.powerUp();
        fx.powerUp(bud.position.clone());
        continue;
      }
      if (!shot.fromPlant && _swatEnemyCandy(shot)) {
        shot.consume();
        fx.enemyCandyPop(shot.position.clone());
        continue;
      }
      _hitShotTarget(shot, hitbox);
    }
    _playerShots.removeWhere((shot) => shot.spent);
  }

  void _hitShotTarget(PlayerCandyShot shot, Rect hitbox) {
    final currentBoss = boss;
    if (currentBoss != null &&
        !currentBoss.dead &&
        hitbox.overlaps(_bossHitbox(currentBoss))) {
      final wasEnraged = currentBoss.enraged;
      shot.consume();
      if (currentBoss.tryProjectileHit()) {
        _registerBossDamage(
          currentBoss,
          becameEnraged: !wasEnraged && currentBoss.enraged,
          hit: _BossHit.projectile,
        );
      } else {
        fx.enemyCandyPop(shot.position.clone());
      }
      return;
    }
    for (final enemy in List<SoftEnemy>.from(enemies)) {
      if (enemy.dead) {
        continue;
      }
      final enemyBox = _enemyHitbox(enemy);
      if (!hitbox.overlaps(enemyBox)) {
        continue;
      }
      if (enemy.isGuarding) {
        shot.consume();
        fx.enemyCandyPop(shot.position.clone());
        break;
      }
      if (shot.fromPlant && _plantPeaGlances(enemy)) {
        continue;
      }
      final killed = enemy.takeStomp();
      shot.consume();
      if (killed) {
        _defeatEnemy(enemy);
        fx.stompKill(enemy.position.clone());
      } else {
        score += 50;
        fx.enemyCandyPop(enemy.position.clone());
      }
      AudioService.instance.stomp();
      break;
    }
  }

  void _resolveEnemyShots() {
    if (player.dead) {
      _clearEnemyShots();
      return;
    }
    final playerBox = _playerHitbox();
    for (final shot in List<EnemyCandyShot>.from(_enemyShots)) {
      if (shot.spent) {
        continue;
      }
      final hitbox = shot.hitbox;
      final blocked = _nearbySolids(hitbox)
          .any((solid) => solid.overlaps(hitbox));
      if (blocked) {
        fx.enemyCandyPop(shot.position.clone());
        shot.consume();
      } else if (playerBox.overlaps(hitbox)) {
        fx.enemyCandyPop(shot.position.clone());
        shot.consume();
        _hurtOrKill();
      }
    }
    _enemyShots.removeWhere((shot) => shot.spent);
  }

  void _resolveEnemyTraps() {
    if (player.dead) {
      _clearEnemyTraps();
      return;
    }
    final playerBox = _playerHitbox();
    for (final trap in List<StickyCandyPatch>.from(_enemyTraps)) {
      if (!trap.armed || player.isInvincible) {
        continue;
      }
      if (!playerBox.overlaps(trap.hitbox)) {
        continue;
      }
      trap.consume();
      _stickySlowTimer = GameConstants.enemyTrapSlowDuration;
      fx.enemyTrapHit(trap.position.clone());
      break;
    }
    _enemyTraps.removeWhere((trap) => trap.spent);
  }

  void _resolveMistSignals() {
    if (_mistSignals.isEmpty ||
        player.isInvincible ||
        gumTimer > 0 ||
        planeTimer > 0) {
      return;
    }
    final box = _playerHitbox();
    if (_mistSignals.any((signal) => signal.catches(box))) {
      _stickySlowTimer = GameConstants.enemyTrapSlowDuration;
      fx.enemyTrapHit(player.position.clone());
    }
  }

  void _resolveEnemyShockwaves() {
    if (player.dead) {
      _clearEnemyShockwaves();
      return;
    }
    final playerBox = _playerHitbox();
    for (final wave in List<CandyShockwave>.from(_enemyShockwaves)) {
      if (wave.spent || !playerBox.overlaps(wave.sweptHitbox)) {
        continue;
      }
      fx.enemyCandyPop(wave.position.clone());
      wave.consume();
      _hurtOrKill();
      if (player.dead) {
        break;
      }
    }
    _enemyShockwaves.removeWhere((wave) => wave.spent);
  }

  void _hurtOrKill({bool forceKill = false}) {
    if (!forceKill && (player.isInvincible || gumTimer > 0 || planeTimer > 0)) {
      return;
    }
    comboCount = 0;
    _comboTimer = 0;
    if (!forceKill && vehicleTimer > 0) {
      vehicleTimer = 0;
      _clearVehicleDrive();
      player.vehicleBoosting = false;
      player.isDriving = false;
      player.hurtFlash();
      AudioService.instance.hurt();
      _notifyHud();
      return;
    }
    if (!forceKill && player.poweredUp) {
      player.poweredUp = false;
      powerTimer = 0;
      player.hurtFlash();
      AudioService.instance.hurt();
      return;
    }
    AudioService.instance.hurt();
    _skillDashTimer = 0;
    player.skillDashing = false;
    _pounding = false;
    player.pounding = false;
    _airHopUsed = false;
    _springBoost = false;
    _clearVehicleDrive();
    player.vehicleBoosting = false;
    player.kill();
  }

  void _afterDeath() {
    _napCloud?.cancelEscort();
    _whisperBells?.reset();
    _quietVault?.cancel();
    _wayfinder?.reset();
    _songMagnetTimer = 0;
    _clearEnemyShots();
    _clearEnemyTraps();
    _clearEnemyShockwaves();
    _stickySlowTimer = 0;
    _peaBuddyTimer = 0;
    comboCount = 0;
    _comboTimer = 0;
    for (final shot in _playerShots) {
      shot.consume();
    }
    _playerShots.clear();
    gunTimer = 0;
    vehicleTimer = 0;
    superTimer = 0;
    planeTimer = 0;
    gumTimer = 0;
    AudioService.instance.stopTheme();
    _clearVehicleDrive();
    shootPressed = false;
    lives--;
    _notifyHud();
    if (lives <= 0) {
      _finished = true;
      onGameOver?.call();
      return;
    }
    onLoseLife?.call();
    _shadowRelay?.reset();
    _canyonMirror?.reset();
    _echoShell?.reset();
    for (final crate in _stormCrates) {
      crate.reset();
    }
    final retry = boss?.dead == false ? _arenaRetry : null;
    player.reviveAt((retry ?? spawnPoint).clone());
    // 仅超时死亡才续时，防止摔坑刷时间
    if (_deathFromTimeout) {
      timeLeft = 28;
      _deathFromTimeout = false;
    }
    _snapCamera();
  }

  void _resolveGoal() {
    final flag = goal;
    if (flag == null || _finished || player.dead ||
        (flag.x - player.x).abs() > flag.width + player.width) {
      return;
    }
    final box = _playerHitbox();
    final g = Rect.fromCenter(
      center: Offset(flag.x, flag.y - flag.height / 2),
      width: flag.width,
      height: flag.height,
    );
    if (!box.overlaps(g)) return;
    if (boss?.dead == false) {
      _touchedLockedFlag = true;
      return;
    }
    _finished = true;
    player.reachedGoal = true;
    fx.winConfetti(flag.position.clone());
    final timeBonus = (timeLeft.floor() * GameConstants.timeBonusPerSecond);
    score += GameConstants.clearBonus + timeBonus;
    AudioService.instance.win();
    onWin?.call(
      LevelResult(
        cleared: true,
        score: score,
        coins: collected,
        stars: starRating(),
        kills: kills,
        timeLeft: timeLeft.floor(),
        bossCleared: boss != null,
      ),
    );
  }

  void _triggerShake([double mag = 1]) {
    _shakeTimer = 0.18;
    _shakeMag = mag;
  }

  /// 相机比人物多带一点前方：人物落在屏幕宽度约 38% 的位置（中偏左），
  /// 左下角的轮盘不会挡住人物，前方的路也看得更远。
  static const double cameraLeadBias = 0.12;

  @visibleForTesting
  static double dampCamera(
    double current,
    double target,
    double rate,
    double dt,
  ) => current + (target - current) * (1 - math.exp(-rate * math.max(0, dt)));

  @visibleForTesting
  void updateCameraForTesting(double dt) => _updateCamera(dt);

  void _updateCamera(double dt) {
    if (size.x <= 0 || size.y <= 0) {
      return;
    }
    if (_shakeTimer > 0) {
      _shakeTimer = (_shakeTimer - dt).clamp(0.0, 1.0);
    }
    final mapW = level.width * GameConstants.tileSize;
    final mapH = level.height * GameConstants.tileSize;
    final want = enableWiderMapCamera
        ? 0.0
        : (player.facingRight ? 1.0 : -1.0) *
              GameConstants.cameraLookAhead *
              (player.wantsRun ? 1.0 : .55);
    _legacyLookAhead = dampCamera(_legacyLookAhead, want, 6, dt);
    final view = size / camera.viewfinder.zoom;
    var cx = player.position.x + _legacyLookAhead + view.x * _cameraBias;
    var cy = player.position.y + _cameraYOffset;
    if (_shakeTimer > 0) {
      final s = _shakeMag * (_shakeTimer / 0.18);
      final amp = GameConstants.cameraShakeMax * s * 0.3;
      cx += math.sin(_shakeTimer * 42) * amp;
      cy += math.cos(_shakeTimer * 38) * amp * 0.7;
    }
    final halfX = math.min(view.x, mapW) / 2;
    final minX = enableWiderMapCamera ? view.x * _cameraBias : halfX;
    final maxX = enableWiderMapCamera
        ? mapW + view.x * _cameraBias
        : mathMax(minX, mapW - halfX);
    final minY = view.y / 2;
    final maxY = mathMax(minY, mapH - view.y / 2);
    cx = cx.clamp(minX, maxX);
    cy = cy.clamp(minY, maxY);
    final cur = camera.viewfinder.position;
    var nextX = dampCamera(cur.x, cx, 8, dt);
    if (enableWiderMapCamera) {
      // Don't let smoothing move the hero past the center during a dash.
      nextX = nextX.clamp(
        player.position.x + view.x * .06,
        player.position.x + view.x * .18,
      );
    }
    camera.viewfinder.position = Vector2(
      nextX.clamp(minX, maxX),
      _keepMobilePortraitInView(
        dampCamera(cur.y, cy, 8, dt),
        view.y,
      ).clamp(minY, maxY),
    );
    ambient?.syncViewport(camera.viewfinder.position.x, view.x);
  }

  int starRating() {
    var stars = 1;
    if (totalCoins <= 0) {
      if (timeLeft >= 90) {
        return 3;
      }
      if (timeLeft >= 60) {
        return 2;
      }
      return 1;
    }
    if (collected >= (totalCoins * 0.58).ceil()) {
      stars = 2;
    }
    if (collected >= (totalCoins * 0.88).ceil() && timeLeft >= 45) {
      stars = 3;
    }
    return stars;
  }

  Paint? _skyPaint;
  Size? _skySize;
  Color? _skyTop;
  Color? _skyBottom;

  @override
  void render(Canvas canvas) {
    final rect = Offset.zero & size.toSize();
    if (_skySize != rect.size ||
        _skyTop != palette.skyTop ||
        _skyBottom != palette.skyBottom) {
      _skySize = rect.size;
      _skyTop = palette.skyTop;
      _skyBottom = palette.skyBottom;
      _skyPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.skyTop, palette.skyBottom],
        ).createShader(rect);
    }
    canvas.drawRect(rect, _skyPaint!);
    super.render(canvas);
  }
}
