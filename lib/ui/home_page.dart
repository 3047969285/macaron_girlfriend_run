import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/lumei_look.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/download_settings.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/ui/download_settings_web.dart';
import 'package:macaron_girlfriend_run/ui/input_mode.dart';
import 'package:macaron_girlfriend_run/ui/home_cover.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';
import 'package:macaron_girlfriend_run/ui/menu_page.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/runner_portrait.dart';
import 'package:macaron_girlfriend_run/ui/shop_page.dart';

part 'settings_page.dart';

/// 首页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static (int, int) get playTarget {
    final target = SaveService.instance.continuePlayTarget();
    return target.$1 < SongProfile.songs.length
        ? target
        : (SongProfile.songs.length - 1, GameConstants.levelsPerWorld - 1);
  }

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget page) async {
    await AudioService.instance.click();
    if (!mounted) {
      return;
    }
    await Navigator.push(context, CupertinoPageRoute<void>(builder: (_) => page));
    _refresh();
  }

  Future<void> _switchRunner() async {
    final save = SaveService.instance;
    final next = (save.playerRole.index + 1) % PlayerRole.values.length;
    await save.setPlayerRole(PlayerRole.values[next]);
    _refresh();
    await AudioService.instance.click();
  }

  Future<void> _continue() async {
    final pos = HomePage.playTarget;
    AudioService.instance.prepareBgmFromGesture(pos.$1);
    await AudioService.instance.click();
    if (!mounted) return;
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) =>
            PlayPage(worldIndex: pos.$1, levelIndex: pos.$2, origin: PlayOrigin.home),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final (world, level) = HomePage.playTarget;
    final save = SaveService.instance;
    return HomeCover(
      world: world,
      level: level,
      cleared: save.unlockedGlobalIndex.clamp(0, SongProfile.storyLevels),
      onContinue: _continue,
      role: save.playerRole,
      onSwitch: _switchRunner,
      onMap: () => _open(WorldMapPage(initialWorld: world)),
      onShop: () => _open(const ShopPage()),
      onHow: () => _open(const HowToPlayPage()),
      onTasks: () => _open(const AchievementsPage()),
      onSettings: () => _open(const SettingsPage()),
      portrait: save.playerRole == PlayerRole.boyfriend && save.equippedCosmeticId == 'classic',
      hero: _HeroFigure(role: save.playerRole, cosmeticId: save.equippedCosmeticId),
    );
  }
}

/// 马卡龙与夹心组成音符的符头，按歌曲换色。
class MacaronMark extends CustomPainter {
  const MacaronMark(this.theme);
  final SongWorldTheme theme;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64);
    final ink = Paint()..color = theme.dark;
    canvas.drawPath(
      Path()
        ..moveTo(38, 39)
        ..lineTo(38, 5)
        ..quadraticBezierTo(60, 7, 60, 22)
        ..quadraticBezierTo(54, 15, 43, 15)
        ..lineTo(43, 39)
        ..close(),
      ink,
    );
    canvas.translate(24, 42);
    canvas.rotate(-.32);
    void shell(Rect rect, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(17)),
      Paint()..color = color,
    );
    shell(const Rect.fromLTWH(-22, -16, 44, 34), theme.dark);
    shell(const Rect.fromLTWH(-20, -14, 40, 29), theme.light);
    shell(const Rect.fromLTWH(-22, -3, 44, 9), theme.dark);
    shell(const Rect.fromLTWH(-20, -1, 40, 5), Colors.white);
    shell(const Rect.fromLTWH(-10, -10, 12, 3), Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(MacaronMark old) => old.theme != theme;
}

class _HeroFigure extends StatefulWidget {
  const _HeroFigure({required this.role, required this.cosmeticId});

  final PlayerRole role;
  final String cosmeticId;

  @override
  State<_HeroFigure> createState() => _HeroFigureState();
}

class _HeroFigureState extends State<_HeroFigure> {
  late GirlfriendPlayer _player;
  Future<void>? _art;

  @override
  void initState() {
    super.initState();
    _player = GirlfriendPlayer(role: widget.role, cosmeticId: widget.cosmeticId)
      ..onGround = true;
    // 先走到一个睁眼的时刻；立绘之后不再更新。
    _player.update(0.6);
    if (widget.role == PlayerRole.boyfriend) _art = BoyfriendArt.preload();
  }

  @override
  void didUpdateWidget(covariant _HeroFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role) {
      if (widget.role == PlayerRole.boyfriend) _art = BoyfriendArt.preload();
      _player = GirlfriendPlayer(role: widget.role, cosmeticId: widget.cosmeticId)
        ..onGround = true
        ..update(0.6);
    } else {
      _player.cosmeticId = widget.cosmeticId;
    }
  }

  Widget _boyfriendPortrait() => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
      stops: [0, .026, .74, 1],
    ).createShader(rect),
    child: Image.asset(
      widget.role.portraitAsset,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => CustomPaint(painter: _HeroPainter(_player)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    if (role == PlayerRole.boyfriend) {
      if (widget.cosmeticId == 'classic') return _boyfriendPortrait();
      return FutureBuilder<void>(
        future: _art,
        builder: (context, state) => state.connectionState == ConnectionState.done
            ? CustomPaint(key: ValueKey(widget.cosmeticId), painter: _HeroPainter(_player))
            : const SizedBox.expand(),
      );
    }
    // 首页直接读透明原画，避免低分辨率的游戏动作帧被放大。
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          role.portraitAsset,
          filterQuality: FilterQuality.high,
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => CustomPaint(painter: _HeroPainter(_player)),
        ),
        if (widget.cosmeticId != 'classic')
          CustomPaint(painter: _HeroPainter(_player, overlay: widget.cosmeticId)),
      ],
    );
  }
}

class _HeroPainter extends CustomPainter {
  _HeroPainter(this.player, {this.overlay});

  final GirlfriendPlayer player;
  final String? overlay;

  @override
  void paint(Canvas canvas, Size size) {
    final pink = player.role == PlayerRole.lumei;
    final male = player.role == PlayerRole.boyfriend;
    final k =
        size.height /
        (pink
            ? LumeiArt.height
            : male
            ? BoyfriendFrame.idle.height
            : player.size.y);
    canvas.save();
    canvas.translate(size.width / 2, size.height);
    canvas.scale(k);
    if (overlay != null) {
      player.paintCosmeticOverlay(canvas);
    } else if (pink) {
      LumeiLook.paint(canvas);
    } else {
      canvas.translate(-player.size.x / 2, -player.size.y);
      if (!male || !BoyfriendArt(player).draw(canvas)) player.render(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroPainter old) => old.player != player || old.overlay != overlay;
}

/// 选关反馈
class LevelTileFeedback extends StatefulWidget {
  const LevelTileFeedback({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  State<LevelTileFeedback> createState() => _LevelTileFeedbackState();
}

class _LevelTileFeedbackState extends State<LevelTileFeedback> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.onTap,
    onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
    onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
    onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
    child: AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}

class WorldMapPage extends StatefulWidget {
  const WorldMapPage({super.key, this.initialWorld = 0});

  /// 超出 0..worldCount-1 时夹紧。
  final int initialWorld;

  @override
  State<WorldMapPage> createState() => _WorldMapPageState();
}

class _WorldMapPageState extends State<WorldMapPage> {
  late int world;

  int _clampWorld(int index) => index.clamp(0, SongProfile.songs.length - 1);

  @override
  void initState() {
    super.initState();
    world = _clampWorld(widget.initialWorld);
  }

  @override
  void didUpdateWidget(covariant WorldMapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialWorld != widget.initialWorld) {
      world = _clampWorld(widget.initialWorld);
    }
  }

  Future<void> _openLevel(int level) async {
    final selectedWorld = world;
    await AudioService.instance.click();
    if (!mounted) {
      return;
    }
    final name = LevelNames.of(selectedWorld, level);
    final global = SaveService.toGlobal(selectedWorld, level);
    final chapter = LyricWorld.chapterFor(selectedWorld, level);
    final stars = SaveService.instance.starsOf(global);
    final best = SaveService.instance.bestScoreOf(global);
    final isBoss = level == GameConstants.levelsPerWorld - 1;
    final starLine = stars > 0 ? '历史最高 ${List.filled(stars, '★').join()} · 纪录 $best' : '首次挑战';
    await showMacaronDialog<void>(
      context: context,
      title: isBoss ? 'Boss 关预览' : '关卡预览',
      body:
          '${SongProfile.of(selectedWorld).title} · ${chapter.name}\n'
          '$name\n'
          '${SongWorldTheme.forWorld(selectedWorld).signatureSkill.shortLabel} · ${SongWorldTheme.forWorld(selectedWorld).skillTip}\n'
          '$starLine\n'
          '${isBoss ? '跳踩首领，或在它入镜时释放「恋语花散」。\n' : ''}'
          '${LyricWorld.memories[selectedWorld].clue}',
      actions: [
        MacaronDialogAction(label: '再逛逛', onPressed: (ctx) => Navigator.pop(ctx)),
        MacaronDialogAction(
          label: '开始',
          primary: true,
          onPressed: (ctx) {
            AudioService.instance.prepareBgmFromGesture(selectedWorld);
            Navigator.pop(ctx);
            Navigator.push(
              context,
              CupertinoPageRoute<void>(
                builder: (_) => PlayPage(worldIndex: selectedWorld, levelIndex: level),
              ),
            ).then((_) {
              if (mounted) {
                setState(() {});
              }
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = SongWorldTheme.forWorld(world);
    return Scaffold(
      backgroundColor: Keepsake.page,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 740),
            child: LayoutBuilder(builder: (_, box) => _layoutMap(box, theme)),
          ),
        ),
      ),
    );
  }

  Widget _layoutMap(BoxConstraints box, SongWorldTheme theme) {
    final unlocked = SaveService.instance.unlockedGlobalIndex;
    final chapters = LyricWorld.chaptersFor(world);
    final levels = [
      for (final chapter in chapters)
        [
          for (var level = 0; level < GameConstants.levelsPerWorld; level++)
            if (LyricWorld.chapterFor(world, level) == chapter) level,
          if (chapter == chapters.last) GameConstants.depthLevelIndex,
        ],
    ];
    final wide = box.maxWidth >= 620 && box.maxHeight >= 260;
    final spacing = box.maxWidth >= 800 ? 14.0 : 8.0;
    final contentHeight = box.maxHeight - 44 - spacing * 3;
    final height = wide ? (contentHeight / chapters.length).clamp(76.0, 222.0) : 109.0;
    final cover = _TrackCover(world);
    final list = SingleChildScrollView(
      key: ValueKey(world),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!wide) SizedBox(height: 186, child: cover),
          for (var i = 0; i < chapters.length; i++)
            _chapterRow(chapters[i], i, levels[i], unlocked, theme, height, spacing),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.all(spacing),
      child: Column(
        children: [
          _trackTabs(theme),
          SizedBox(height: spacing),
          Expanded(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 34, child: cover),
                      SizedBox(width: spacing),
                      Expanded(flex: 66, child: list),
                    ],
                  )
                : list,
          ),
        ],
      ),
    );
  }

  Widget _chapterRow(
    LyricChapter chapter,
    int index,
    List<int> levels,
    int unlocked,
    SongWorldTheme theme,
    double height,
    double spacing,
  ) {
    return SizedBox(
      height: height,
      child: Column(
        children: [
          _chapterHeading(chapter, index, theme, height),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final level in levels) ...[
                  if (level != levels.first) SizedBox(width: spacing * .6),
                  Expanded(child: _levelTile(level, unlocked, theme)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 3),
        ],
      ),
    );
  }

  Widget _chapterHeading(LyricChapter chapter, int index, SongWorldTheme theme, double height) {
    return SizedBox(
      height: height < 94 ? 22 : 30,
      child: Row(
        children: [
          Text(
            chapter.name,
            style: TextStyle(
              fontSize: height < 94 ? 13 : 15,
              fontWeight: FontWeight.w800,
              color: theme.dark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Divider(color: theme.dark.withValues(alpha: .15))),
          const SizedBox(width: 8),
          _MemoryTarget(world, index, theme),
        ],
      ),
    );
  }

  Widget _trackTabs(SongWorldTheme theme) => Row(
    children: [
      CupertinoButton(
        minimumSize: const Size(44, 44),
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.pop(context),
        child: Icon(CupertinoIcons.back, color: theme.dark),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) {
            final tabWidth = (box.maxWidth / SongProfile.songs.length).clamp(85.0, 200.0);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < SongProfile.songs.length; i++)
                    SizedBox(width: tabWidth, child: _trackTab(i)),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );

  void _showTrack(BuildContext context, int index) {
    Scrollable.ensureVisible(context, duration: Keepsake.motion(context, 180), alignment: .5);
    setState(() => world = index);
  }

  Widget _trackTab(int index) {
    final active = index == world;
    final ink = active ? Keepsake.rose : Keepsake.muted;
    return Semantics(
      selected: active,
      button: true,
      child: Builder(
        builder: (context) => InkWell(
          onTap: () => _showTrack(context, index),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: Keepsake.motion(context, 160),
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: active ? 2 : 1,
                  color: active ? Keepsake.rose : Keepsake.line,
                ),
              ),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      SongProfile.of(index).title,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    Text(
                      WorldCatalog.paletteOf(index).displayName,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.4,
                        color: ink.withValues(alpha: active ? .9 : .72),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDepth() async {
    AudioService.instance.prepareBgmFromGesture(world);
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => PlayPage(worldIndex: world, levelIndex: GameConstants.depthLevelIndex),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _levelTile(int level, int unlocked, SongWorldTheme theme) {
    final depth = level == GameConstants.depthLevelIndex;
    final global = SaveService.toGlobal(world, level);
    final locked = depth
        ? unlocked < (world + 1) * GameConstants.levelsPerWorld
        : global > unlocked;
    final current = !depth && global == unlocked;
    final color = current
        ? Colors.white
        : locked
        ? Keepsake.muted
        : theme.dark;
    return Semantics(
      button: true,
      enabled: !locked,
      hint: locked ? (depth ? '通关 Boss 解锁' : '尚未解锁') : null,
      child: LevelTileFeedback(
        onTap: locked
            ? null
            : depth
            ? _openDepth
            : () => _openLevel(level),
        child: Container(
          decoration: _tileBackground(theme, current, locked),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: _levelLabel(level, global, locked, color),
        ),
      ),
    );
  }

  BoxDecoration _tileBackground(SongWorldTheme theme, bool current, bool locked) {
    return BoxDecoration(
      color: current
          ? Keepsake.ink
          : locked
          ? const Color(0xfff2efe9)
          : Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(
        color: locked || current ? Colors.transparent : theme.dark.withValues(alpha: .2),
      ),
    );
  }

  Widget _levelLabel(int level, int global, bool locked, Color color) {
    final depth = level == GameConstants.depthLevelIndex;
    final stars = locked || depth ? 0 : SaveService.instance.starsOf(global);
    final best = locked || depth ? 0 : SaveService.instance.bestScoreOf(global);
    final title = depth ? '歌曲深处' : LevelNames.of(world, level);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _levelStatus(level, locked, color, stars),
          const SizedBox(height: 3),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              height: 1.3,
              color: color,
            ),
          ),
          if (best > 0 || depth)
            Text(
              depth ? (locked ? '通关 Boss 解锁' : '一路向下') : '纪录 $best',
              style: TextStyle(fontSize: 10, height: 1.3, color: color),
            ),
        ],
      ),
    );
  }

  Widget _levelStatus(int level, bool locked, Color color, int stars) {
    final depth = level == GameConstants.depthLevelIndex;
    final boss = level == GameConstants.levelsPerWorld - 1;
    final symbol = depth
        ? Icons.south_rounded
        : boss
        ? Icons.emoji_events_rounded
        : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (symbol != null) Icon(symbol, color: color, size: 17),
        if (!depth)
          Text(
            (level + 1).toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 17,
              height: 1.15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        if (locked || stars == 0) ...[
          const SizedBox(width: 4),
          Icon(
            locked ? Icons.lock_outline_rounded : Icons.play_arrow_rounded,
            size: 15,
            color: color,
          ),
        ] else
          for (var i = 0; i < stars; i++)
            const Icon(Icons.star_rounded, color: Color(0xffcd841d), size: 14),
      ],
    );
  }
}

class _MemoryTarget extends StatelessWidget {
  const _MemoryTarget(this.world, this.chapter, this.theme);
  final int world;
  final int chapter;
  final SongWorldTheme theme;

  @override
  Widget build(BuildContext context) {
    final index = world * LyricWorld.targets.length + chapter;
    final found = SaveService.instance.hasSnapshot(index);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          found ? Icons.photo_rounded : Icons.photo_camera_outlined,
          size: 14,
          color: theme.dark,
        ),
        const SizedBox(width: 4),
        Text(
          found ? '已收好' : '单关收集 ${LyricWorld.targets[chapter]} 个',
          style: TextStyle(fontSize: 11, color: theme.dark, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _TrackCover extends StatelessWidget {
  const _TrackCover(this.world);
  final int world;

  @override
  Widget build(BuildContext context) {
    final theme = SongWorldTheme.forWorld(world);
    final shade = Color.lerp(theme.dark, Colors.black, .42)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: theme.dark),
          Image(
            image: songLandscape(world, compact: kIsWeb),
            filterQuality: FilterQuality.high,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, _, _) => ColoredBox(color: theme.light),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  shade.withValues(alpha: .48),
                  Colors.transparent,
                  shade.withValues(alpha: .88),
                  shade,
                ],
                stops: const [0, .28, .78, 1],
              ),
            ),
          ),
          _coverCaption(theme),
        ],
      ),
    );
  }

  Widget _coverCaption(SongWorldTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                const Icon(Icons.photo_camera_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  '回忆  0${world + 1}   /   0${SongProfile.songs.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: FittedBox(fit: BoxFit.scaleDown, child: _storyDetails(theme)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _storyDetails(SongWorldTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _coverTitle(),
        const SizedBox(height: 5),
        SizedBox(
          width: 206,
          child: Text(
            SaveService.instance.unlockedGlobalIndex >=
                    (world + 1) * GameConstants.levelsPerWorld
                ? LyricWorld.memories[world].ending
                : LyricWorld.memories[world].clue,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Color(0xffffe3b2),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          '${theme.signatureSkill.shortLabel}   ·   ${theme.skillTip}',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 206,
          child: Text(
            theme.rewardDescription,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _coverTitle() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Text(
        '${WorldCatalog.paletteOf(world).displayName} · 选关',
        key: ValueKey(world),
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
        ),
      ),
    );
  }
}

/// 玩法说明
class HowToPlayPage extends StatelessWidget {
  const HowToPlayPage({super.key});

  Widget _powerTip(PlayerRole role) => _TipCard(
    icon: Icons.favorite_outline,
    title: '爱的力量 · ${role.moveName}',
    body:
        '移动中连吃三颗糖，每颗相隔不到五秒，或连续跑七秒。落地后保持方向，松开跳和蹲，就会自动起舞。冲刺、下楼或有路线提示时贴地展翼，仍能跳。\n'
        '${role.flightHint}。左右控制方向，按下提前落地。收翼落地，等「散」字亮起，屏幕里的怪物和首领就会一起消失。从展翼开始，冷却二十秒。\n'
        '${role.routeHint}每组收齐三件信物，另加 ${3 * GameConstants.coinScore} 分。',
  );

  @override
  Widget build(BuildContext context) {
    return MenuPage(
      title: '玩法说明',
      children: [
        _TipCard(
          icon: Icons.flag_outlined,
          title: '本关目标',
          body:
              '限时内跑到旗杆通关。第 11 关先击败首领再碰旗。错过时，点上方「返回首领」或按 R。\n每关前三颗糖，跳着吃，音会更高。纸鸟记住《素颜》的三个音，在《Lost》里回给你。',
        ),
        SizedBox(height: 10),
        _TipCard(
          icon: Icons.sports_esports_outlined,
          title: '操作',
          body:
              '触控：${InputModeRules.touchLines.join(' · ')}\n'
              '键盘：${InputModeRules.keyboardLines.join(' · ')}',
        ),
        SizedBox(height: 10),
        _powerTip(SaveService.instance.playerRole),
        SizedBox(height: 10),
        _TipCard(
          icon: Icons.outlined_flag,
          title: '检查点与敌人',
          body:
              '蓝色小旗：摸到后本局复活点前移。\n'
              '看头顶预警：粉怪射糖可蹲躲、橙怪扑击、红胖冲撞、薄荷怪设陷阱、蓝飞怪俯冲。\n'
              '红胖和糖壳要踩两次；滚轮平时就快，糖泡会整只弹起再落下。Boss 半血狂暴并跳砸。',
        ),
        SizedBox(height: 10),
        _TipCard(
          icon: Icons.mail_outline,
          title: '纸鸟与倒影',
          body:
              '跳起接住跑道上的合照、黄伞等信物，读到对方的悄悄话。错过仍能前进。\n走进回忆后，点亮物件或按空格调查，逐张读完。遇到选择时点选回答，或按数字 1、2。\n点「纸鸟」或按 E，画线接住两半心。按空格或点「翻面」切换水面和倒影。',
        ),
        SizedBox(height: 10),
        _TipCard(
          icon: Icons.help_outline,
          title: '机关与商店',
          body:
              '顶「?」砖：糖 / 超级跳 / 积分糖特效。\n'
              '天空三色台：蓝虚线从下面跳得穿、黄台站久会塌、紫台会带着人左右走。\n'
              '关卡糖果进钱包，首页「糖果商店」可换外观。',
        ),
        SizedBox(height: 10),
        _TipCard(
          icon: Icons.star_outline,
          title: '评分与生命',
          body: '通关 1 星；收集约 58% 以上 2 星；约 88% 且剩余 45 秒以上 3 星。\n开局 3 命，检查点只在本局有效。',
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Keepsake.rose, size: 24),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 5),
              Text(body, style: const TextStyle(height: 1.68, color: Keepsake.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list = SaveService.instance.achievements();
    final done = list.where((e) => e.unlocked).length;
    return MenuPage(
      title: '甜蜜任务',
      summary: '已完成 $done / ${list.length} 项甜蜜挑战',
      children: [for (final item in list) _achievement(item)],
    );
  }

  Widget _achievement(AchievementItem item) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Row(
      children: [
        Icon(
          item.unlocked ? Icons.task_alt_rounded : Icons.radio_button_unchecked_rounded,
          size: 23,
          color: item.unlocked ? Keepsake.rose : Keepsake.muted,
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${item.progress} / ${item.target}',
                    style: const TextStyle(color: Keepsake.muted),
                  ),
                ],
              ),
              Text(item.desc, style: const TextStyle(color: Keepsake.muted, fontSize: 13)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                minHeight: 3,
                value: item.ratio,
                backgroundColor: Keepsake.line,
                color: item.unlocked ? Keepsake.rose : Keepsake.muted,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 关于页
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuPage(
      title: '关于',
      children: [
        Text(GameTitle.chinese, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        Text('${GameTitle.english}   /   遗失的六首歌'),
        SizedBox(height: 12),
        Text('六颗马卡龙，一张空了一半的合照。跟着纸鸟，再走一遍我们相遇的路。'),
        SizedBox(height: 18),
        Text('隐私与存档', style: TextStyle(fontWeight: FontWeight.w700)),
        Text('游戏进度保存在当前设备。网页版需要联网下载资源，缓存后可离线游玩。同步歌词需要网络。'),
      ],
    );
  }
}
