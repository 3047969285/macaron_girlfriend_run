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
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/input_mode.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:macaron_girlfriend_run/ui/shop_page.dart';
import 'package:macaron_girlfriend_run/ui/song_world_page.dart';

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
    final unlocked = SaveService.instance.unlockedGlobalIndex;
    final visibleLevels =
        SongProfile.songs.length * GameConstants.levelsPerWorld;
    final unlockedLevels = (unlocked + 1).clamp(0, visibleLevels);
    final (world, level) = HomePage.playTarget;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final landscape = constraints.maxWidth >= constraints.maxHeight * 1.1;
          final menu = _HomeMenu(
            level: level,
            unlocked: unlockedLevels,
            total: visibleLevels,
            world: world,
            compact: constraints.maxHeight < 420,
            onContinue: _continue,
            onSongWorld: () => _open(const SongWorldPage()),
            onMap: () => _open(WorldMapPage(initialWorld: world)),
            onShop: () => _open(const ShopPage()),
            onHow: () => _open(const HowToPlayPage()),
            onTasks: () => _open(const AchievementsPage()),
            onSettings: () => _open(const SettingsPage()),
          );
          final hero = _HeroFigure(
            role: SaveService.instance.playerRole,
            cosmeticId: SaveService.instance.equippedCosmeticId,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: songLandscape(world),
                fit: BoxFit.cover,
                alignment: Alignment.centerLeft,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: MacaronColors.cream),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: landscape
                        ? Alignment.centerLeft
                        : Alignment.topCenter,
                    end: landscape
                        ? Alignment.centerRight
                        : Alignment.bottomCenter,
                    colors: const [
                      Color(0x00fff9f5),
                      Color(0x33fff9f5),
                      Color(0xf5fff9f5),
                      Color(0xfffff9f5),
                    ],
                    stops: const [0, .26, .57, 1],
                  ),
                ),
              ),
              SafeArea(
                child: landscape
                    ? Row(
                        children: [
                          Expanded(flex: 4, child: hero),
                          Expanded(
                            flex: 6,
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  8,
                                  22,
                                  8,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 388,
                                  ),
                                  child: menu,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(flex: 4, child: hero),
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(28, 4, 28, 20),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 388,
                                  ),
                                  child: menu,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 标题与当前进度使用同一首歌的配色。
class _HomeMenu extends StatelessWidget {
  const _HomeMenu({
    required this.level,
    required this.unlocked,
    required this.total,
    required this.world,
    required this.compact,
    required this.onContinue,
    required this.onSongWorld,
    required this.onMap,
    required this.onShop,
    required this.onHow,
    required this.onTasks,
    required this.onSettings,
  });

  final int level, unlocked, total;
  final int world;
  final bool compact;
  final VoidCallback onContinue;
  final VoidCallback onSongWorld;
  final VoidCallback onMap;
  final VoidCallback onShop;
  final VoidCallback onHow;
  final VoidCallback onTasks;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = SongWorldTheme.forWorld(world);
    final accent = theme.dark;
    final ink = Color.lerp(accent, MacaronColors.cocoa, .42)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              CustomPaint(
                size: Size.square(compact ? 54 : 68),
                painter: MacaronMark(theme),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '马卡龙跑酷',
                    style: TextStyle(
                      fontSize: compact ? 32 : 40,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: ink,
                    ),
                  ),
                  Text(
                    'MACARON RUN',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                      letterSpacing: compact ? 6 : 8,
                      fontSize: compact ? 10 : 12,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 18 : 30),
        Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: accent, size: 19),
            const SizedBox(width: 5),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${SongProfile.of(world).title}   ·   ${(level + 1).toString().padLeft(2, "0")}  ${LevelNames.of(world, level)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '已解锁 $unlocked / $total',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < SongProfile.songs.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: LinearProgressIndicator(
                  value: (unlocked / GameConstants.levelsPerWorld - i).clamp(
                    0.0,
                    1.0,
                  ),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(3),
                  backgroundColor: accent.withValues(alpha: .13),
                  color: accent,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: compact ? 13 : 20),
        Row(
          children: [
            for (final (title, icon, onTap, featured) in [
              ('经典跑酷', Icons.play_arrow_rounded, onContinue, false),
              ('歌曲世界', Icons.graphic_eq_rounded, onSongWorld, true),
            ]) ...[
              if (featured) const SizedBox(width: 9),
              Expanded(
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  onPressed: onTap,
                  child: Container(
                    height: compact ? 52 : 60,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: featured ? null : MacaronColors.softWhite,
                      gradient: featured
                          ? LinearGradient(colors: [ink, accent])
                          : null,
                      border: Border.all(color: accent.withValues(alpha: .28)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          Icon(
                            icon,
                            size: 21,
                            color: featured ? Colors.white : ink,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: compact ? 16 : 18,
                              fontWeight: FontWeight.w800,
                              color: featured ? Colors.white : ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: compact ? 10 : 18),
        Row(
          children: [
            for (final (label, icon, tap) in [
              ('选关地图', Icons.map_outlined, onMap),
              ('糖果商店', Icons.shopping_bag_outlined, onShop),
              ('玩法', Icons.sports_esports_outlined, onHow),
              ('任务', Icons.emoji_events_outlined, onTasks),
              ('设置', Icons.settings_outlined, onSettings),
            ])
              Expanded(
                child: CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 5,
                  ),
                  minimumSize: const Size(0, 48),
                  onPressed: tap,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 21, color: accent),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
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

  @override
  void initState() {
    super.initState();
    _player = GirlfriendPlayer(role: widget.role, cosmeticId: widget.cosmeticId)
      ..onGround = true;
    // 先走到一个睁眼的时刻；立绘之后不再更新。
    _player.update(0.6);
  }

  @override
  void didUpdateWidget(covariant _HeroFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role) {
      _player =
          GirlfriendPlayer(role: widget.role, cosmeticId: widget.cosmeticId)
            ..onGround = true
            ..update(0.6);
    } else {
      _player.cosmeticId = widget.cosmeticId;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.role != PlayerRole.girlfriend) {
      return CustomPaint(
        painter: _HeroPainter(_player),
        child: const SizedBox.expand(),
      );
    }
    // 女主用写实立绘（透明背景 PNG），脚下垫一圈柔和的地面阴影。
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight * 0.92;
        return Stack(
          children: [
            Align(
              alignment: const Alignment(0, 0.9),
              child: Container(
                width: h * 0.4,
                height: h * 0.045,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h),
                  color: const Color(0xFF2E2433).withValues(alpha: 0.16),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.93),
              child: Image.asset(
                'assets/character/hero.webp',
                height: h,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _HomeCosmeticPainter(_player, widget.cosmeticId, h),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HomeCosmeticPainter extends CustomPainter {
  _HomeCosmeticPainter(this.player, this.cosmeticId, this.height);
  final GirlfriendPlayer player;
  final String cosmeticId;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, (size.height - height) * .965 + height);
    canvas.scale(height / player.size.y);
    player.paintCosmeticOverlay(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HomeCosmeticPainter old) =>
      old.cosmeticId != cosmeticId ||
      old.height != height ||
      old.player != player;
}

class _HeroPainter extends CustomPainter {
  _HeroPainter(this.player);

  final GirlfriendPlayer player;

  @override
  void paint(Canvas canvas, Size size) {
    final target = size.height * 0.56;
    final k = target / player.size.y;
    final feet = Offset(size.width * 0.5, size.height * 0.78);
    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    canvas.scale(k);
    canvas.translate(-player.size.x / 2, -player.size.y);
    player.render(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroPainter oldDelegate) => true;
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
          '进关后可暂停查看三星条件',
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
    final unlocked = SaveService.instance.unlockedGlobalIndex;
    final theme = SongWorldTheme.forWorld(world);
    final chapters = LyricWorld.chaptersFor(world);
    final levels = [
      for (final chapter in chapters)
        [
          for (var level = 0; level < GameConstants.levelsPerWorld; level++)
            if (LyricWorld.chapterFor(world, level) == chapter) level,
          if (chapter == chapters.last) GameConstants.depthLevelIndex,
        ],
    ];
    return Scaffold(
      backgroundColor: Color.lerp(theme.light, MacaronColors.softWhite, .92),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 740),
            child: LayoutBuilder(
              builder: (context, box) {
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
                        SizedBox(
                          height: height,
                          child: Column(
                            children: [
                              SizedBox(
                                height: height < 94 ? 22 : 30,
                                child: Row(
                                  children: [
                                    Text(
                                      chapters[i].name,
                                      style: TextStyle(
                                        fontSize: height < 94 ? 13 : 15,
                                        fontWeight: FontWeight.w800,
                                        color: theme.dark,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Divider(
                                        color: theme.dark.withValues(
                                          alpha: .15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final level in levels[i]) ...[
                                      if (level != levels[i].first)
                                        SizedBox(width: spacing * .6),
                                      Expanded(
                                        child: _levelTile(
                                          level,
                                          unlocked,
                                          theme,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 3),
                            ],
                          ),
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
              },
            ),
          ),
        ),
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
    final boss = level == GameConstants.levelsPerWorld - 1;
    final global = SaveService.toGlobal(world, level);
    final locked = depth
        ? unlocked < (world + 1) * GameConstants.levelsPerWorld
        : global > unlocked;
    final current = !depth && global == unlocked;
    final stars = locked || depth ? 0 : SaveService.instance.starsOf(global);
    final best = locked || depth ? 0 : SaveService.instance.bestScoreOf(global);
    final title = depth ? '歌曲深处' : LevelNames.of(world, level);
    final color = current
        ? Colors.white
        : locked
        ? const Color(0xff716875)
        : theme.dark;
    final symbol = depth
        ? Icons.south_rounded
        : boss
        ? Icons.emoji_events_rounded
        : null;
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
          decoration: BoxDecoration(
            color: current
                ? theme.dark
                : locked
                ? Colors.white.withValues(alpha: .59)
                : Colors.white,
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
          ),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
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
                        locked
                            ? Icons.lock_outline_rounded
                            : Icons.play_arrow_rounded,
                        size: 15,
                        color: color,
                      ),
                    ] else
                      for (var i = 0; i < stars; i++)
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xffcd841d),
                          size: 14,
                        ),
                  ],
                ),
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
          ),
        ),
      ),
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
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.graphic_eq_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'TRACK  0${world + 1}    /    ${SongProfile.of(world).bpm} BPM',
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
                      alignment: Alignment.bottomLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              '${WorldCatalog.paletteOf(world).displayName} · 选关',
                              key: ValueKey(world),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(blurRadius: 6, color: Colors.black54),
                                ],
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
                      ),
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

/// 玩法说明
class HowToPlayPage extends StatelessWidget {
  const HowToPlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _SimplePage(
      title: '玩法说明',
      children: [
        _TipCard(
          icon: Icons.flag_outlined,
          title: '本关目标',
          body: '限时内跑到旗杆通关。第 11 关是 Boss 关，需先踩扁大 Boss 才能摸旗。',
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
    final list = SaveService.instance
        .achievements()
        .where(
          (item) =>
              SongProfile.songs.length >= GameConstants.worldCount ||
              item.title != '蜜月终章',
        )
        .toList();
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                          '已完成 $done / ${list.length} 项甜蜜挑战',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: MacaronColors.cocoa,
                          ),
                        ),
                      ),
                      Text(
                        '${((done / list.length) * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MacaronColors.rose,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
