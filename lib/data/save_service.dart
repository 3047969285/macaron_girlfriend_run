import 'package:shared_preferences/shared_preferences.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/shop_catalog.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';

/// 不同篇章独立保存进度。切换到相册篇后，旧客户端也不能覆盖新进度。
enum SaveSlot {
  classic(''),
  album('album.v1.');

  const SaveSlot(this.prefix);
  final String prefix;
}

/// 本地进度与设置存档
class SaveService {
  SaveService._();
  static final SaveService instance = SaveService._();

  SaveSlot _slot = SaveSlot.classic;
  String _progress(String name) => '${_slot.prefix}$name';

  String get _keyUnlocked => _progress('unlocked_level');
  String get _keyStars => _progress('stars_map');
  String get _keyBestScore => _progress('best_score_map');
  static const _keyFpsMode = 'fps_mode';
  static const _keyRole = 'player_role_v2';
  static const _keySound = 'sound_on';
  static const _keyMusic = 'music_on';
  static const _keyLoveVoice = 'love_voice_on';
  static const _keyHaptic = 'haptic_on';
  String get _keyTutorial => _progress('tutorial_done');
  String get _keyTotalCoins => _progress('total_coins');
  String get _keyTotalScore => _progress('total_score');
  String get _keyClears => _progress('clear_count');
  String get _keyEnemyKills => _progress('enemy_kills');
  String get _keyBossClears => _progress('boss_clears');
  String get _keyWallet => _progress('wallet_coins');
  String get _keyOwnedCosmetics => _progress('owned_cosmetics');
  String get _keyEquippedCosmetic => _progress('equipped_cosmetic');
  static const _keySoundVol = 'sound_volume';
  static const _keyMusicVol = 'music_volume';
  String get _keySeenAchievements => _progress('seen_achievements');
  String get _keyLastWorld => _progress('last_world');
  String get _keyLastLevel => _progress('last_level');
  String get _keyFirstPhrase => _progress('story.first_phrase.v1');
  String get _keyAllClearSeen => _progress('all_clear_seen');
  static const _keyControlScale = 'control_scale';

  SharedPreferences? _prefs;

  // 歌曲世界作品独立存放，不参与经典关卡、解锁或积分。
  static const _keySongWorldPostcard = 'song_world.suyan.postcard.v1';

  String? get songWorldPostcard => _prefs?.getString(_keySongWorldPostcard);

  Future<bool> saveSongWorldPostcard(String phrase) async =>
      await _prefs?.setString(_keySongWorldPostcard, phrase) ?? false;

  Duration? songPosition(int song) {
    final millis = _prefs?.getInt(_progress('song_position_$song'));
    return millis == null || millis < 0 ? null : Duration(milliseconds: millis);
  }

  Future<void> setSongPosition(int song, Duration position) async {
    await _prefs?.setInt(
      _progress('song_position_$song'),
      position.inMilliseconds,
    );
  }

  Future<void> init({SaveSlot slot = SaveSlot.classic}) async {
    _prefs = await SharedPreferences.getInstance();
    _slot = slot;
    await _bindLegacyChoices();
    if (_prefs?.containsKey(_keyWallet) != true) {
      await _prefs?.setInt(_keyWallet, totalCoins);
    }
    final owned = ownedCosmeticIds;
    if (!owned.contains(ShopCatalog.defaultId)) {
      await _prefs?.setString(
        _keyOwnedCosmetics,
        _encodeSet({...owned, ShopCatalog.defaultId}),
      );
    }
  }

  int get unlockedGlobalIndex => _prefs?.getInt(_keyUnlocked) ?? 0;

  Future<void> unlockThrough(int globalIndex) async {
    final current = unlockedGlobalIndex;
    if (globalIndex > current) {
      await _prefs?.setInt(_keyUnlocked, globalIndex);
    }
  }

  int starsOf(int globalIndex) {
    final map = _decodeMap(_prefs?.getString(_keyStars) ?? '');
    return map[globalIndex] ?? 0;
  }

  Future<void> setStars(int globalIndex, int stars) async {
    final map = _decodeMap(_prefs?.getString(_keyStars) ?? '');
    final prev = map[globalIndex] ?? 0;
    if (stars > prev) {
      map[globalIndex] = stars.clamp(0, 3);
      await _prefs?.setString(_keyStars, _encodeMap(map));
    }
  }

  int bestScoreOf(int globalIndex) {
    final map = _decodeMap(_prefs?.getString(_keyBestScore) ?? '');
    return map[globalIndex] ?? 0;
  }

  Future<void> setBestScore(int globalIndex, int score) async {
    final map = _decodeMap(_prefs?.getString(_keyBestScore) ?? '');
    final prev = map[globalIndex] ?? 0;
    if (score > prev) {
      map[globalIndex] = score;
      await _prefs?.setString(_keyBestScore, _encodeMap(map));
    }
  }

  int get fpsMode => _prefs?.getInt(_keyFpsMode) ?? 0;

  Future<void> setFpsMode(int mode) async {
    await _prefs?.setInt(_keyFpsMode, mode.clamp(0, 3));
  }

  static const _keyWebFrameLimit = 'web_frame_limit';

  int get webFrameLimit =>
      _normalizeWebFrameLimit(_prefs?.getInt(_keyWebFrameLimit) ?? 0);

  Future<void> setWebFrameLimit(int value) async {
    await _prefs?.setInt(_keyWebFrameLimit, _normalizeWebFrameLimit(value));
  }

  static int _normalizeWebFrameLimit(int value) =>
      value == 30 || value == 60 || value == 120 ? value : 0;

  PlayerRole get playerRole {
    final v = _prefs?.getString(_keyRole);
    if (v == PlayerRole.boyfriend.name) {
      return PlayerRole.boyfriend;
    }
    if (v == PlayerRole.girlfriend.name) {
      return PlayerRole.girlfriend;
    }
    return PlayerRole.lumei;
  }

  Future<void> setPlayerRole(PlayerRole role) async {
    await _prefs?.setString(_keyRole, role.name);
  }

  bool get soundEnabled => _prefs?.getBool(_keySound) ?? true;

  Future<void> setSoundEnabled(bool v) async {
    await _prefs?.setBool(_keySound, v);
  }

  bool get loveVoiceEnabled => _prefs?.getBool(_keyLoveVoice) ?? true;

  Future<void> setLoveVoiceEnabled(bool enabled) async {
    await _prefs?.setBool(_keyLoveVoice, enabled);
  }

  bool get musicEnabled => _prefs?.getBool(_keyMusic) ?? true;

  Future<void> setMusicEnabled(bool v) async {
    await _prefs?.setBool(_keyMusic, v);
  }

  bool get hapticEnabled => _prefs?.getBool(_keyHaptic) ?? true;

  Future<void> setHapticEnabled(bool v) async {
    await _prefs?.setBool(_keyHaptic, v);
  }

  double get soundVolume =>
      (_prefs?.getDouble(_keySoundVol) ?? 0.88).clamp(0.0, 1.0);

  Future<void> setSoundVolume(double v) async {
    await _prefs?.setDouble(_keySoundVol, v.clamp(0.0, 1.0));
  }

  double get musicVolume =>
      (_prefs?.getDouble(_keyMusicVol) ?? 0.42).clamp(0.0, 1.0);

  Future<void> setMusicVolume(double v) async {
    await _prefs?.setDouble(_keyMusicVol, v.clamp(0.0, 1.0));
  }

  bool get tutorialDone => _prefs?.getBool(_keyTutorial) ?? false;

  Future<void> setTutorialDone() async {
    await _prefs?.setBool(_keyTutorial, true);
  }

  Future<void> resetTutorial() async {
    await _prefs?.setBool(_keyTutorial, false);
  }

  int get totalCoins => _prefs?.getInt(_keyTotalCoins) ?? 0;
  int get totalScore => _prefs?.getInt(_keyTotalScore) ?? 0;
  int get clearCount => _prefs?.getInt(_keyClears) ?? 0;
  int get enemyKills => _prefs?.getInt(_keyEnemyKills) ?? 0;
  int get bossClears => _prefs?.getInt(_keyBossClears) ?? 0;
  int get walletCoins => _prefs?.getInt(_keyWallet) ?? totalCoins;

  Future<void> addRunStats({
    required int coins,
    required int score,
    required int kills,
    required bool cleared,
    bool bossCleared = false,
  }) async {
    await _prefs?.setInt(_keyTotalCoins, totalCoins + coins);
    await _prefs?.setInt(_keyWallet, walletCoins + coins);
    await _prefs?.setInt(_keyTotalScore, totalScore + score);
    await _prefs?.setInt(_keyEnemyKills, enemyKills + kills);
    if (cleared) {
      await _prefs?.setInt(_keyClears, clearCount + 1);
    }
    if (bossCleared) {
      await _prefs?.setInt(_keyBossClears, bossClears + 1);
    }
  }

  /// 世界通关一次性糖果奖励
  Future<int> grantWorldClearBonus(int worldIndex) async {
    final key = _progress('world_clear_bonus_$worldIndex');
    if (_prefs?.getBool(key) == true) {
      return 0;
    }
    final bonus = 60 + worldIndex * 15;
    await _prefs?.setBool(key, true);
    await _prefs?.setInt(_keyWallet, walletCoins + bonus);
    return bonus;
  }

  Set<String> get ownedCosmeticIds {
    final raw = _prefs?.getString(_keyOwnedCosmetics) ?? ShopCatalog.defaultId;
    return _decodeSet(raw);
  }

  String get equippedCosmeticId =>
      _prefs?.getString(_keyEquippedCosmetic) ?? ShopCatalog.defaultId;

  Future<bool> purchaseCosmetic(String id) async {
    final item = ShopCatalog.of(id);
    final owned = ownedCosmeticIds;
    if (owned.contains(id)) {
      return true;
    }
    if (walletCoins < item.price) {
      return false;
    }
    await _prefs?.setInt(_keyWallet, walletCoins - item.price);
    owned.add(id);
    await _prefs?.setString(_keyOwnedCosmetics, _encodeSet(owned));
    return true;
  }

  Future<void> equipCosmetic(String id) async {
    if (!ownedCosmeticIds.contains(id)) {
      return;
    }
    await _prefs?.setString(_keyEquippedCosmetic, id);
  }

  Set<String> get seenAchievementIds {
    return _decodeSet(_prefs?.getString(_keySeenAchievements) ?? '');
  }

  Future<void> markAchievementsSeen(Iterable<String> ids) async {
    final next = {...seenAchievementIds, ...ids};
    await _prefs?.setString(_keySeenAchievements, _encodeSet(next));
  }

  /// 返回本轮新解锁的成就标题
  Future<List<AchievementItem>> takeNewlyUnlockedAchievements() async {
    final all = achievements();
    final seen = seenAchievementIds;
    final fresh = all
        .where((a) => a.unlocked && !seen.contains(a.title))
        .toList();
    if (fresh.isNotEmpty) {
      await markAchievementsSeen(fresh.map((e) => e.title));
    }
    return fresh;
  }

  int get lastWorldIndex => _prefs?.getInt(_keyLastWorld) ?? 0;
  int get lastLevelIndex => _prefs?.getInt(_keyLastLevel) ?? 0;

  Future<void> setLastPlayed(int world, int level) async {
    await _prefs?.setInt(_keyLastWorld, world);
    await _prefs?.setInt(_keyLastLevel, level);
  }

  /// 继续冒险：未通关重试本关；已通关则去当前最远可玩关
  (int, int) continuePlayTarget() {
    final frontier = unlockedGlobalIndex.clamp(
      0,
      GameConstants.totalLevels - 1,
    );
    final last = toGlobal(lastWorldIndex, lastLevelIndex);
    if (last <= frontier && starsOf(last) == 0) {
      return (
        lastWorldIndex.clamp(0, GameConstants.worldCount - 1),
        lastLevelIndex.clamp(0, GameConstants.levelsPerWorld - 1),
      );
    }
    return fromGlobal(frontier);
  }

  static const _keyCloseCamera = 'close_camera_v2';
  bool get closeCamera => _prefs?.getBool(_keyCloseCamera) ?? false;

  Future<void> setCloseCamera(bool enabled) async {
    await _prefs?.setBool(_keyCloseCamera, enabled);
  }

  /// 触控按钮缩放 0.85～1.25
  double get controlScale =>
      (_prefs?.getDouble(_keyControlScale) ?? 1.0).clamp(0.85, 1.25);

  Future<void> setControlScale(double v) async {
    await _prefs?.setDouble(_keyControlScale, v.clamp(0.85, 1.25));
  }

  // 三位分别记录收下前三颗糖时有没有起跳。全程在地面上也是有效旋律。
  int? get firstPhrase {
    final value = _prefs?.get(_keyFirstPhrase);
    return value is int && value >= 0 && value < 8 ? value : null;
  }

  Future<void> rememberPhrase(int? pattern) async {
    if (pattern == null || pattern < 0 || pattern > 7 || firstPhrase != null) {
      return;
    }
    await _prefs?.setInt(_keyFirstPhrase, pattern);
  }

  String get _legacyChoices => _progress('story.paths.v1');
  String _choices(PlayerRole role) => _progress('story.paths.v2.${role.name}');
  String _face(PlayerRole role) => _progress('story.face.v1.${role.name}');

  String get _legacyOwner => _progress('story.paths.v1.owner');

  // 只给旧路线标一次主人。保留原始记录，新选择写入角色自己的存档。
  Future<void> _bindLegacyChoices() async {
    final prefs = _prefs!;
    if (prefs.containsKey(_legacyOwner) ||
        prefs.get(_legacyChoices) is! String) {
      return;
    }
    try {
      await prefs.setString(_legacyOwner, playerRole.name);
    } catch (_) {
      // 禁用持久化时不阻断游戏启动。
    }
  }

  String _paths(PlayerRole role) {
    final saved = _prefs?.get(_choices(role));
    final owned = _prefs?.get(_legacyOwner) == role.name;
    final data = saved ?? (owned ? _prefs?.get(_legacyChoices) : null);
    return data is String && data.length <= SongProfile.storyLevels ? data : '';
  }

  bool hasSeenFace(PlayerRole role) => _prefs?.get(_face(role)) == true;

  Future<void> rememberFace(PlayerRole role) async {
    try {
      await _prefs?.setBool(_face(role), true);
    } catch (_) {
      // 存储空间不足时，下次进入仍能从相认开始。
    }
  }

  // 只在整场戏或选择变化时更新已读版本。旧记录和已选路线留在原键中。
  int _storyEdition(int global) {
    const chapter = GameConstants.levelsPerWorld;
    if (global ~/ chapter == 2 || global == 6 || global == 3 * chapter + 8) {
      return 4;
    }
    final last = (global + 1) % GameConstants.levelsPerWorld == 0;
    final reunion = global >= SongProfile.storyLevels - GameConstants.levelsPerWorld;
    return global == 0 || last || reunion ? 3 : 2;
  }

  String _readKey(PlayerRole role, {required int version}) =>
      _progress('story.read.v$version.${role.name}');

  // 每关一位，只记最近读完的那条路线。旧档、坏档都当作第一次见到。
  String _readPaths(String key) {
    final saved = _prefs?.get(key);
    return saved is String && saved.length <= SongProfile.storyLevels ? saved : '';
  }

  int? lastReadPath(int global, PlayerRole role) {
    final key = _readKey(role, version: _storyEdition(global));
    final text = _readPaths(key);
    if (global < 0 || global >= text.length) return null;
    return int.tryParse(text[global]);
  }

  Future<void> rememberReadPath(int global, PlayerRole role, int path) async {
    if (global < 0 || global >= SongProfile.storyLevels || path < 0 || path > 8) {
      return;
    }
    final key = _readKey(role, version: _storyEdition(global));
    final text = _readPaths(key);
    final next = text.padRight(global + 1, '-').replaceRange(global, global + 1, '$path');
    if (next == text) return;
    try {
      await _prefs?.setString(key, next);
    } catch (_) {
      // 浏览器存储受限时，仍然可以领取奖励并解锁下一关。
    }
  }

  /// 全局关卡号从零开始。空位表示旧存档或还没做过选择。
  bool? storyChoice(int global, {PlayerRole? role}) {
    final text = _paths(role ?? playerRole);
    if (global < 0 || global >= text.length) return null;
    return switch (text[global]) {
      'a' => false,
      'b' => true,
      _ => null,
    };
  }

  Future<void> keepStoryChoice(
    int global,
    bool alternate, {
    PlayerRole? role,
  }) async {
    final count = SongProfile.storyLevels;
    if (global < 0 || global >= count) return;
    final owner = role ?? playerRole;
    final key = _choices(owner);
    final paths = _paths(owner);
    final next = paths
        .padRight(global + 1, '-')
        .replaceRange(global, global + 1, alternate ? 'b' : 'a');
    try {
      await _prefs?.setString(key, next);
    } catch (_) {
      // 浏览器禁用持久化时，仍允许完成本次结算。
    }
  }

  String get _keySnapshots => _progress('snapshots');
  int get _snapshots => _prefs?.getInt(_keySnapshots) ?? 0;

  List<int> get snapshotIndices {
    final bits = _snapshots;
    return [
      for (var i = 0; i < LyricWorld.snapshots.length; i++)
        if (bits & (1 << i) != 0) i,
    ];
  }

  bool hasSnapshot(int index) =>
      index >= 0 &&
      index < LyricWorld.snapshots.length &&
      _snapshots & (1 << index) != 0;

  Future<bool> keepSnapshot(int index) async {
    if (index < 0 ||
        index >= LyricWorld.snapshots.length ||
        hasSnapshot(index)) {
      return false;
    }
    return await _prefs?.setInt(_keySnapshots, _snapshots | (1 << index)) ??
        false;
  }

  bool get allClearCelebrated => _prefs?.getBool(_keyAllClearSeen) ?? false;

  Future<void> setAllClearCelebrated() async {
    await _prefs?.setBool(_keyAllClearSeen, true);
  }

  bool get isAllLevelsCleared => unlockedGlobalIndex >= SongProfile.storyLevels;

  /// 清除进度保留音量与帧率设置
  Future<void> resetProgress() async {
    await _prefs?.remove(_keyUnlocked);
    await _prefs?.remove(_keyStars);
    await _prefs?.remove(_keyBestScore);
    await _prefs?.remove(_keyTotalCoins);
    await _prefs?.remove(_keyTotalScore);
    await _prefs?.remove(_keyClears);
    await _prefs?.remove(_keyEnemyKills);
    await _prefs?.remove(_keyBossClears);
    await _prefs?.remove(_keyWallet);
    await _prefs?.remove(_keyOwnedCosmetics);
    await _prefs?.remove(_keyEquippedCosmetic);
    await _prefs?.remove(_keySeenAchievements);
    await _prefs?.remove(_keyLastWorld);
    await _prefs?.remove(_keyLastLevel);
    await _prefs?.remove(_keyAllClearSeen);
    await _prefs?.remove(_keyFirstPhrase);
    await _prefs?.remove(_legacyChoices);
    await _prefs?.remove(_legacyOwner);
    for (final role in PlayerRole.values) {
      await _prefs?.remove(_choices(role));
      await _prefs?.remove(_face(role));
      for (final version in const [1, 2, 3]) {
        await _prefs?.remove(_readKey(role, version: version));
      }
    }
    await _prefs?.remove(_keySnapshots);
    for (var w = 0; w < GameConstants.worldCount; w++) {
      await _prefs?.remove(_progress('world_clear_bonus_$w'));
    }
    for (var song = 0; song < SongProfile.songs.length; song++) {
      // 旧版开场翻页记录仅在玩家主动重置时清理。
      await _prefs?.remove(_progress('story.intro.v1.$song'));
      await _prefs?.remove(_progress('song_position_$song'));
    }
    await _prefs?.setBool(_keyTutorial, false);
    await _prefs?.setString(_keyOwnedCosmetics, ShopCatalog.defaultId);
    await _prefs?.setString(_keyEquippedCosmetic, ShopCatalog.defaultId);
    await _prefs?.setInt(_keyWallet, 0);
  }

  int get totalStars {
    final map = _decodeMap(_prefs?.getString(_keyStars) ?? '');
    return map.values.fold<int>(0, (a, b) => a + b);
  }

  int get bestScoreOverall {
    final map = _decodeMap(_prefs?.getString(_keyBestScore) ?? '');
    if (map.isEmpty) {
      return 0;
    }
    return map.values.reduce((a, b) => a > b ? a : b);
  }

  /// 成就进度文案
  List<AchievementItem> achievements() {
    return [
      AchievementItem(
        title: '初出茅庐',
        desc: '通关任意 1 关',
        icon: '🌱',
        progress: clearCount.clamp(0, 1),
        target: 1,
      ),
      AchievementItem(
        title: '糖果收集者',
        desc: '累计收集 50 颗马卡龙',
        icon: '🍬',
        progress: totalCoins.clamp(0, 50),
        target: 50,
      ),
      AchievementItem(
        title: '甜妹战士',
        desc: '踩扁 20 只小怪',
        icon: '🥊',
        progress: enemyKills.clamp(0, 20),
        target: 20,
      ),
      AchievementItem(
        title: '星光满天',
        desc: '累计获得 30 星',
        icon: '⭐',
        progress: totalStars.clamp(0, 30),
        target: 30,
      ),
      AchievementItem(
        title: '世界旅人',
        desc: '解锁第 3 世界',
        icon: '🗺️',
        progress: (unlockedGlobalIndex >= GameConstants.levelsPerWorld * 2)
            ? 1
            : 0,
        target: 1,
      ),
      AchievementItem(
        title: '满分挑战',
        desc: '任意关卡拿到 3 星',
        icon: '👑',
        progress: _hasTripleStar() ? 1 : 0,
        target: 1,
      ),
      ..._collectionMilestones(),
    ];
  }

  List<AchievementItem> _collectionMilestones() {
    final owned = ownedCosmeticIds.length;
    return [
      AchievementItem(
        title: '时尚达人',
        desc: '购买任意 1 件外观',
        icon: '👗',
        progress: (owned > 1) ? 1 : 0,
        target: 1,
      ),
      AchievementItem(
        title: '蜜月终章',
        desc: '通关全部 ${SongProfile.storyLevels} 关',
        icon: '💍',
        progress: isAllLevelsCleared ? 1 : 0,
        target: 1,
      ),
      AchievementItem(
        title: 'Boss 猎人',
        desc: '打倒 3 次世界 Boss',
        icon: '🐉',
        progress: bossClears.clamp(0, 3),
        target: 3,
      ),
      AchievementItem(
        title: '糖果富翁',
        desc: '累计收集 200 颗马卡龙',
        icon: '💰',
        progress: totalCoins.clamp(0, 200),
        target: 200,
      ),
      AchievementItem(
        title: '衣帽间达人',
        desc: '拥有至少 3 件外观',
        icon: '✨',
        progress: owned.clamp(0, 3),
        target: 3,
      ),
    ];
  }

  bool _hasTripleStar() {
    final map = _decodeMap(_prefs?.getString(_keyStars) ?? '');
    return map.values.any((v) => v >= 3);
  }

  static int toGlobal(int world, int level) =>
      world * GameConstants.levelsPerWorld + level;

  static (int world, int level) fromGlobal(int global) {
    final w = global ~/ GameConstants.levelsPerWorld;
    final l = global % GameConstants.levelsPerWorld;
    return (w, l);
  }

  Map<int, int> _decodeMap(String raw) {
    if (raw.isEmpty) {
      return {};
    }
    final map = <int, int>{};
    for (final part in raw.split(';')) {
      if (part.isEmpty) {
        continue;
      }
      final kv = part.split(':');
      if (kv.length != 2) {
        continue;
      }
      final k = int.tryParse(kv[0]);
      final v = int.tryParse(kv[1]);
      if (k == null || v == null) {
        continue;
      }
      map[k] = v;
    }
    return map;
  }

  String _encodeMap(Map<int, int> map) =>
      map.entries.map((e) => '${e.key}:${e.value}').join(';');

  Set<String> _decodeSet(String raw) {
    if (raw.isEmpty) {
      return {};
    }
    return raw.split(';').where((e) => e.isNotEmpty).toSet();
  }

  String _encodeSet(Set<String> set) => set.join(';');
}

/// 成就条目
class AchievementItem {
  const AchievementItem({
    required this.title,
    required this.desc,
    required this.progress,
    required this.target,
    this.icon = '🎀',
  });

  final String title;
  final String desc;
  final String icon;
  final int progress;
  final int target;

  bool get unlocked => progress >= target;

  double get ratio => target <= 0 ? 0 : (progress / target).clamp(0.0, 1.0);
}
