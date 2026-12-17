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
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/input_mode.dart';
import 'package:macaron_girlfriend_run/ui/home_cover.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/shop_page.dart';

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
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(builder: (_) => page),
    );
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
    await AudioService.instance.click();
    if (!mounted) return;
    final pos = HomePage.playTarget;
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => PlayPage(
          worldIndex: pos.$1,
          levelIndex: pos.$2,
          origin: PlayOrigin.home,
        ),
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
      portrait:
          save.playerRole == PlayerRole.boyfriend &&
          save.equippedCosmeticId == 'classic',
      hero: _HeroFigure(
        role: save.playerRole,
        cosmeticId: save.equippedCosmeticId,
      ),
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
      _player =
          GirlfriendPlayer(role: widget.role, cosmeticId: widget.cosmeticId)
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
      colors: [
        Colors.transparent,
        Colors.white,
        Colors.white,
        Colors.transparent,
      ],
      stops: [0, .026, .74, 1],
    ).createShader(rect),
    child: Image.asset(
      BoyfriendArt.portrait,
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
        builder: (context, state) =>
            state.connectionState == ConnectionState.done
            ? CustomPaint(
                key: ValueKey(widget.cosmeticId),
                painter: _HeroPainter(_player),
              )
            : const SizedBox.expand(),
      );
    }
    // 首页直接读透明原画，避免低分辨率的游戏动作帧被放大。
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          role == PlayerRole.lumei
              ? LumeiArt.asset
              : 'assets/character/hero.webp',
          filterQuality: FilterQuality.high,
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) =>
              CustomPaint(painter: _HeroPainter(_player)),
        ),
        if (widget.cosmeticId != 'classic')
          CustomPaint(
            painter: _HeroPainter(_player, overlay: widget.cosmeticId),
          ),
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
    canvas.translate(size.width * (pink ? .585 : .5), size.height);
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
  bool shouldRepaint(_HeroPainter old) =>
      old.player != player || old.overlay != overlay;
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
    onTapDown: widget.onTap == null
        ? null
        : (_) => setState(() => _pressed = true),
    onTapUp: widget.onTap == null
        ? null
        : (_) => setState(() => _pressed = false),
    onTapCancel: widget.onTap == null
        ? null
        : () => setState(() => _pressed = false),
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
    final starLine = stars > 0
        ? '历史最高 ${List.filled(stars, '★').join()} · 纪录 $best'
        : '尚未通关 · 冲一颗星试试';
    await showMacaronDialog<void>(
      context: context,
      title: isBoss ? 'Boss 关预览' : '关卡预览',
      body:
          '${SongProfile.of(selectedWorld).title} · ${chapter.name}\n'
          '$name\n'
          '${SongWorldTheme.forWorld(selectedWorld).signatureSkill.shortLabel} · ${SongWorldTheme.forWorld(selectedWorld).skillTip}\n'
          '$starLine\n'
          '${isBoss ? '先踩扁 Boss 才能摸旗\n' : ''}'
          '${LyricWorld.memories[selectedWorld].clue}',
      actions: [
        MacaronDialogAction(
          label: '再逛逛',
          onPressed: (ctx) => Navigator.pop(ctx),
        ),
        MacaronDialogAction(
          label: '开始',
          primary: true,
          onPressed: (ctx) {
            Navigator.pop(ctx);
            Navigator.push(
              context,
              CupertinoPageRoute<void>(
                builder: (_) =>
                    PlayPage(worldIndex: selectedWorld, levelIndex: level),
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
      backgroundColor: Color.lerp(theme.light, MacaronColors.softWhite, .92),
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
    final height = wide
        ? (contentHeight / chapters.length).clamp(76.0, 222.0)
        : 109.0;
    final cover = _TrackCover(world);
    final list = SingleChildScrollView(
      key: ValueKey(world),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!wide) SizedBox(height: 186, child: cover),
          for (var i = 0; i < chapters.length; i++)
            _chapterRow(
              chapters[i],
              i,
              levels[i],
              unlocked,
              theme,
              height,
              spacing,
            ),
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

  Widget _chapterHeading(
    LyricChapter chapter,
    int index,
    SongWorldTheme theme,
    double height,
  ) {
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
            final tabWidth = (box.maxWidth / SongProfile.songs.length).clamp(
              85.0,
              200.0,
            );
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < SongProfile.songs.length; i++)
                    SizedBox(width: tabWidth, child: _trackTab(i, theme)),
                ],
              ),
            );
          },
        ),
      ),
    ],
  );

  Widget _trackTab(int index, SongWorldTheme theme) {
    final active = index == world;
    final ink = active ? Colors.white : MacaronColors.cocoa;
    return Semantics(
      selected: active,
      button: true,
      child: Builder(
        builder: (context) => InkWell(
          onTap: () {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 180),
              alignment: .5,
            );
            setState(() => world = index);
          },
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: active ? theme.dark : Colors.white,
              borderRadius: BorderRadius.circular(14),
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
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(
        builder: (_) => PlayPage(
          worldIndex: world,
          levelIndex: GameConstants.depthLevelIndex,
        ),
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
        ? const Color(0xff716875)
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
          child: CustomPaint(
            painter: _RouteStamp(theme, level, current),
            child: _levelLabel(level, global, locked, color),
          ),
        ),
      ),
    );
  }

  BoxDecoration _tileBackground(
    SongWorldTheme theme,
    bool current,
    bool locked,
  ) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: current
            ? <Color>[Color.lerp(theme.dark, theme.light, .23)!, theme.dark]
            : [
                Colors.white,
                Color.lerp(Colors.white, theme.light, locked ? 0.12 : 0.32)!,
              ],
      ),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(
        color: theme.dark.withValues(alpha: locked ? .09 : .24),
      ),
      boxShadow: locked
          ? null
          : [
              BoxShadow(
                color: theme.dark.withValues(alpha: .13),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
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

/// 关卡小票上的远山和金色星轨只在边缘绘制，不盖住关名。
class _RouteStamp extends CustomPainter {
  const _RouteStamp(this.theme, this.level, this.current);
  final SongWorldTheme theme;
  final int level;
  final bool current;

  @override
  void paint(Canvas canvas, Size s) {
    final ink = Paint()
      ..color = current ? Colors.white24 : theme.dark.withValues(alpha: .14);
    final w = s.width, h = s.height;
    final ridge = Path()..moveTo(1, h - 1);
    for (var i = 0; i < 9; i++) {
      final x = (i + .5) * w / 9;
      final y = h * (.95 - ((i * 3 + level * 5 + theme.index) % 7) * .019);
      ridge.quadraticBezierTo(x, y, (i + 1) * w / 9, h - 1);
    }
    canvas.drawPath(ridge..close(), ink);
    final x = w - 12, y = h * .22;
    canvas.drawPath(
      Path()
        ..moveTo(x, y - 6)
        ..quadraticBezierTo(x, y, x + 5, y)
        ..quadraticBezierTo(x, y, x, y + 6)
        ..quadraticBezierTo(x, y, x - 5, y)
        ..quadraticBezierTo(x, y, x, y - 6),
      ink,
    );
    canvas.drawCircle(Offset(x - 7, y - 3), 1.4, ink);
  }

  @override
  bool shouldRepaint(_RouteStamp old) =>
      level != old.level || theme != old.theme || current != old.current;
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
          style: TextStyle(
            fontSize: 11,
            color: theme.dark,
            fontWeight: FontWeight.w600,
          ),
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
            image: songLandscape(world),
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
                const Icon(
                  Icons.photo_camera_rounded,
                  size: 16,
                  color: Colors.white,
                ),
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _storyDetails(theme),
              ),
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
        '在首页点跑者名字就能换人。连吃三颗糖，或连续跑七秒，就会自动起舞。普通跑动时展翼飞起，冲刺、下楼或有路线提示时贴地展翼，照常按跳。\n'
        '${role.flightHint}。左右控制方向，按下提前落地。二十秒后能再次蓄力。\n'
        '${role.routeHint}每组收齐三件信物，另加 ${3 * GameConstants.coinScore} 分。',
  );

  @override
  Widget build(BuildContext context) {
    return _SimplePage(
      title: '玩法说明',
      children: [
        _TipCard(
          icon: Icons.flag_outlined,
          title: '本关目标',
          body:
              '限时内跑到旗杆通关。第 11 关是 Boss 关，需先踩扁大 Boss 才能摸旗。\n每关前三颗糖，跳着吃，音会更高。纸鸟记住《素颜》的三个音，在《Lost》里回给你。',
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
          body:
              '通关 1 星；收集约 58% 以上 2 星；约 88% 且剩余 45 秒以上 3 星。\n开局 3 命，检查点只在本局有效。',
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
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, MacaronColors.blush.withValues(alpha: 0.25)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: MacaronColors.rose),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: MacaronColors.cocoa,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: MacaronColors.cocoa.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 成就页
class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list = SaveService.instance.achievements();
    final done = list.where((e) => e.unlocked).length;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF1E4EA), MacaronColors.cream, Color(0xFFE4EEEC)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _pageHeader(context, '甜蜜任务'),
              _progressSummary(done, list.length),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final a = list[i];
                    return _AchievementCard(item: a);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progressSummary(int done, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Text('🎀', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '已完成 $done / $total 项甜蜜挑战',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: MacaronColors.cocoa,
                ),
              ),
            ),
            Text(
              '${((done / total) * 100).round()}%',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: MacaronColors.rose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.item});

  final AchievementItem item;

  @override
  Widget build(BuildContext context) {
    final unlocked = item.unlocked;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: unlocked
              ? [Colors.white, MacaronColors.lemon.withValues(alpha: 0.35)]
              : [
                  Colors.white.withValues(alpha: 0.92),
                  MacaronColors.blush.withValues(alpha: 0.12),
                ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked
              ? MacaronColors.rose.withValues(alpha: 0.55)
              : Colors.white,
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked
                  ? MacaronColors.rose.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.05),
            ),
            child: Text(
              unlocked ? item.icon : '🔒',
              style: const TextStyle(fontSize: 26),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: unlocked
                              ? MacaronColors.cocoa
                              : MacaronColors.cocoa.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                    if (unlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: MacaronColors.rose,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '完成',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.desc,
                  style: TextStyle(
                    color: MacaronColors.cocoa.withValues(alpha: 0.58),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: item.ratio,
                    minHeight: 8,
                    color: unlocked ? MacaronColors.mint : MacaronColors.rose,
                    backgroundColor: MacaronColors.blush.withValues(
                      alpha: 0.28,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${item.progress} / ${item.target}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MacaronColors.cocoa.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 关于页
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _SimplePage(
      title: '关于',
      children: [
        Text(
          '马卡龙跑酷',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        Text('版本 1.5.0 · 完全体'),
        SizedBox(height: 10),
        Text(
          '原创甜蜜平台跳跃单机。${SongProfile.songs.length * GameConstants.levelsPerWorld} 关、真暂停、Boss 血条、检查点、狂暴 Boss、'
          '耐打红胖怪、糖果商店、真拖尾外观、视差、分世界 BGM、键盘操作、'
          '关卡预览与通关仪式、本地存档，无联网无广告。'
          '已优化继续冒险、粘键、超时续时、问号砖三星、触控反馈、'
          '相机前瞻、长关性能与 iPhone 网页加载。',
        ),
        SizedBox(height: 10),
        Text('隐私：进度仅保存在本机，无账号、无联网、无广告追踪。'),
        SizedBox(height: 10),
        Text('适龄提示：休闲益智，建议 4+。'),
      ],
    );
  }
}

/// 设置页
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

/// 音量滑块规则：开关关时显示 0；拖到 0 即关，大于 0 即开。
class AudioSliderRules {
  AudioSliderRules._();

  /// enabled 为 false 时返回 0，否则返回 volume。
  static double display({required bool enabled, required double volume}) =>
      enabled ? volume : 0;

  /// 返回新的开关和音量：(enabled: value > 0, volume: value)。
  static ({bool enabled, double volume}) apply(double value) =>
      (enabled: value > 0, volume: value);
}

class _SettingsPageState extends State<SettingsPage> {
  late int fpsMode;
  late int webFrameLimit;
  late PlayerRole role;
  late bool sound;
  late bool music;
  late bool haptic;
  late double soundVol;
  late double musicVol;
  late double controlScale;

  @override
  void initState() {
    super.initState();
    fpsMode = SaveService.instance.fpsMode;
    webFrameLimit = SaveService.instance.webFrameLimit;
    role = SaveService.instance.playerRole;
    sound = SaveService.instance.soundEnabled;
    music = SaveService.instance.musicEnabled;
    haptic = SaveService.instance.hapticEnabled;
    soundVol = SaveService.instance.soundVolume;
    musicVol = SaveService.instance.musicVolume;
    controlScale = SaveService.instance.controlScale;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MacaronColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _pageHeader(context, '设置'),
            _section('音效与触感'),
            ListTile(
              title: const Text('音效音量'),
              subtitle: Slider(
                value: AudioSliderRules.display(
                  enabled: sound,
                  volume: soundVol,
                ),
                activeColor: MacaronColors.rose,
                onChanged: (v) async {
                  final r = AudioSliderRules.apply(v);
                  setState(() {
                    sound = r.enabled;
                    soundVol = r.volume;
                  });
                  await SaveService.instance.setSoundEnabled(r.enabled);
                  await SaveService.instance.setSoundVolume(r.volume);
                  await AudioService.instance.applyVolumes();
                },
              ),
            ),
            ListTile(
              title: const Text('音乐音量'),
              subtitle: Slider(
                value: AudioSliderRules.display(
                  enabled: music,
                  volume: musicVol,
                ),
                activeColor: MacaronColors.lilac,
                onChanged: (v) async {
                  final r = AudioSliderRules.apply(v);
                  final wasAudible = music && musicVol > 0;
                  setState(() {
                    music = r.enabled;
                    musicVol = r.volume;
                  });
                  await SaveService.instance.setMusicEnabled(r.enabled);
                  await SaveService.instance.setMusicVolume(r.volume);
                  await AudioService.instance.applyVolumes();
                  if (wasAudible && !r.enabled) {
                    // ignore: unawaited_futures
                    AudioService.instance.stopBgm();
                  } else if (!wasAudible && r.enabled) {
                    // ignore: unawaited_futures
                    AudioService.instance.resumeBgm();
                  }
                },
              ),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: const Icon(CupertinoIcons.music_note_2),
              title: const Text('音乐来源与授权'),
              subtitle: const Text('Kevin MacLeod · CC BY 4.0'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: const [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Slow Jam — Kevin MacLeod\n'
                    'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1600015',
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Smooth Lovin — Kevin MacLeod\n'
                    'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1700077',
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Morning — Kevin MacLeod\n'
                    'https://incompetech.com/music/royalty-free/index.html?isrc=USUAN2300003',
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '每个世界循环播放对应歌曲，进关后可在设置中调整音量。\n'
                    '许可：Creative Commons Attribution 4.0 International\n'
                    'https://creativecommons.org/licenses/by/4.0/',
                  ),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('震动反馈'),
              value: haptic,
              activeThumbColor: MacaronColors.rose,
              onChanged: (v) async {
                setState(() => haptic = v);
                await SaveService.instance.setHapticEnabled(v);
              },
            ),
            _section('触控'),
            ListTile(
              title: const Text('按钮大小'),
              subtitle: Slider(
                value: controlScale,
                min: 0.85,
                max: 1.25,
                divisions: 8,
                label: controlScale.toStringAsFixed(2),
                activeColor: MacaronColors.mint,
                onChanged: (v) async {
                  setState(() => controlScale = v);
                  await SaveService.instance.setControlScale(v);
                },
              ),
            ),
            if (kIsWeb) ...[
              _section('画面刷新率'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final option in const [
                    (0, '自动'),
                    (120, '120 帧上限'),
                    (60, '60 帧上限'),
                    (30, '30 帧省电'),
                  ])
                    ChoiceChip(
                      label: Text(option.$2),
                      selected: webFrameLimit == option.$1,
                      selectedColor: MacaronColors.blush,
                      onSelected: (selected) async {
                        if (!selected) return;
                        setState(() => webFrameLimit = option.$1);
                        await SaveService.instance.setWebFrameLimit(option.$1);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '设备和浏览器支持高刷新率时才可能达到 120 帧。上限只限制关卡画面重绘，不改变操作和游戏速度。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
            ] else if (FpsBootstrap.isSupported) ...[
              _section('帧率'),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in const [
                    (0, '自动'),
                    (1, '60'),
                    (2, '90'),
                    (3, '120'),
                  ])
                    ChoiceChip(
                      label: Text(e.$2),
                      selected: fpsMode == e.$1,
                      selectedColor: MacaronColors.blush,
                      onSelected: (_) async {
                        setState(() => fpsMode = e.$1);
                        await SaveService.instance.setFpsMode(e.$1);
                        await FpsBootstrap.applyMode(e.$1);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            _section('角色外观'),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  avatar: Image.asset(
                    LumeiArt.asset,
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.favorite, size: 16),
                  ),
                  label: const Text('噜妹'),
                  selected: role == PlayerRole.lumei,
                  selectedColor: MacaronColors.blush,
                  onSelected: (_) async {
                    setState(() => role = PlayerRole.lumei);
                    await SaveService.instance.setPlayerRole(PlayerRole.lumei);
                  },
                ),
                ChoiceChip(
                  label: const Text('女友'),
                  selected: role == PlayerRole.girlfriend,
                  selectedColor: MacaronColors.blush,
                  onSelected: (_) async {
                    setState(() => role = PlayerRole.girlfriend);
                    await SaveService.instance.setPlayerRole(
                      PlayerRole.girlfriend,
                    );
                  },
                ),
                ChoiceChip(
                  label: const Text('男友'),
                  selected: role == PlayerRole.boyfriend,
                  selectedColor: MacaronColors.sky,
                  onSelected: (_) async {
                    setState(() => role = PlayerRole.boyfriend);
                    await SaveService.instance.setPlayerRole(
                      PlayerRole.boyfriend,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '更多装扮请去首页「糖果商店」',
              style: TextStyle(fontSize: 12, color: MacaronColors.cocoa),
            ),
            const SizedBox(height: 16),
            _section('教程与存档'),
            ListTile(
              title: const Text('重看新手教程'),
              subtitle: const Text('下次进关卡时再次显示'),
              trailing: const Icon(CupertinoIcons.refresh),
              onTap: () async {
                await SaveService.instance.resetTutorial();
                if (!context.mounted) {
                  return;
                }
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('已重置教程，下次进关会再出现')));
              },
            ),
            ListTile(
              title: const Text('清除游戏进度'),
              subtitle: const Text('星级、解锁、钱包与外观购买会清空'),
              trailing: const Icon(
                CupertinoIcons.trash,
                color: MacaronColors.rose,
              ),
              onTap: () async {
                final ok = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (ctx) => CupertinoAlertDialog(
                    title: const Text('确认清档？'),
                    content: const Text('此操作不可撤销，音量与帧率设置会保留'),
                    actions: [
                      CupertinoDialogAction(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                      ),
                      CupertinoDialogAction(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('清除'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await SaveService.instance.resetProgress();
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('进度已清除')));
                  }
                }
              },
            ),
            ListTile(
              title: const Text('关于'),
              trailing: const Icon(CupertinoIcons.info),
              onTap: () => Navigator.push(
                context,
                CupertinoPageRoute<void>(builder: (_) => const AboutPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(
      t,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: MacaronColors.cocoa.withValues(alpha: 0.55),
      ),
    ),
  );
}

class _SimplePage extends StatelessWidget {
  const _SimplePage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MacaronColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            _pageHeader(context, title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  for (final c in children) ...[
                    DefaultTextStyle.merge(
                      style: const TextStyle(
                        fontFamily: MacaronColors.fontFamily,
                        fontFamilyFallback: MacaronColors.fontFallback,
                        color: MacaronColors.cocoa,
                        height: 1.45,
                        fontSize: 14,
                      ),
                      child: c,
                    ),
                    const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _pageHeader(BuildContext context, String title) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
    child: Row(
      children: [
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back, color: MacaronColors.cocoa),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: MacaronColors.cocoa,
          ),
        ),
      ],
    ),
  );
}
