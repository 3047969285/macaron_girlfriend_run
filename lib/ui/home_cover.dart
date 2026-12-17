import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoButton;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/memory_album.dart';

const _paper = Color(0xfffff8e9);
const _gold = Color(0xffffdc97);
const _ink = Color(0xff4b2331);
const _soft = [
  Shadow(color: Color(0xcd21121b), offset: Offset(0, 2), blurRadius: 6),
];
const _title = TextStyle(
  fontFamily: 'LetterSerif',
  fontFamilyFallback: [MacaronColors.fontFamily, ...MacaronColors.fontFallback],
  color: _paper,
  fontWeight: FontWeight.w800,
  height: 1.16,
  shadows: _soft,
);

/// 封面将跑酷入口和剧情留在左侧，照片与角色占据右侧的街景。
class HomeCover extends StatelessWidget {
  const HomeCover({
    super.key,
    required this.world,
    required this.level,
    required this.cleared,
    required this.hero,
    this.portrait = false,
    required this.role,
    required this.onSwitch,
    required this.onContinue,
    required this.onMap,
    required this.onShop,
    required this.onHow,
    required this.onTasks,
    required this.onSettings,
  });

  final int world, level, cleared;
  final Widget hero;
  final bool portrait;
  final PlayerRole role;
  final VoidCallback onSwitch;
  final VoidCallback onContinue, onMap, onShop, onHow, onTasks, onSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff36202a),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: playLandscape(world, level, View.of(context).physicalSize),
            fit: BoxFit.cover,
            alignment: const Alignment(.18, 0),
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xc7221322),
                  Color(0x9025111f),
                  Color(0x0022101c),
                ],
                stops: [0, .34, .74],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x81301e24),
                  Color(0x00180c16),
                  Color(0x00200b14),
                  Color(0xbd21111c),
                ],
                stops: [0, .22, .65, 1],
              ),
            ),
          ),
          SafeArea(child: LayoutBuilder(builder: _layout)),
        ],
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints box) {
    final size = box.biggest;
    final w = size.width, h = size.height;
    final compact = h < 480 || w < 760;
    final margin = w * (compact ? .048 : .073);
    final figureHeight = math.min(h * .54, w * .48);
    final foot = Offset(w * .757, math.min(h * .816, h - 49));
    final albumWidth = math.min(w * .39, compact ? 166.0 : 224.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        _flight(context),
        if (portrait)
          Positioned(
            right: w * .02,
            top: compact ? math.max(h * .15, 52.0) : h * .148,
            bottom: 0,
            width: w * .5,
            child: hero,
          )
        else
          Positioned(
            left: foot.dx - figureHeight * .39,
            top: foot.dy - figureHeight,
            width: figureHeight * .78,
            height: figureHeight,
            child: CustomPaint(painter: const _GroundLight(), child: hero),
          ),
        Positioned(
          top: h * (compact ? .022 : .055),
          right: margin * .76,
          width: albumWidth,
          child: MemoryAlbum(
            completed: cleared ~/ GameConstants.levelsPerWorld,
            compact: compact,
          ),
        ),
        Positioned(
          left: margin,
          top: h * (compact ? .025 : .08),
          bottom: math.max(44.0, h * (compact ? .156 : .14)),
          width: math.min(w * (compact ? .5 : .465), h * 1.19),
          child: _caption(compact),
        ),
        Positioned(
          left: margin,
          bottom: compact ? 0 : h * .045,
          width: math.min(w - margin * 2, compact ? 459.0 : 600.0),
          child: _navigation(compact),
        ),
      ],
    );
  }

  Widget _flight(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          duration: still ? Duration.zero : const Duration(milliseconds: 2100),
          tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
          curve: Curves.easeInOutCubic,
          builder: (_, t, _) => CustomPaint(painter: _PostFlight(t)),
        ),
      ),
    );
  }

  Widget _caption(bool compact) {
    final clue = SaveService.instance.isAllLevelsCleared
        ? LyricWorld.memories.last.ending
        : LetterStory.forStage(world, level)?.opening ??
              LyricWorld.memories[world].clue;
    final width = compact ? 328.0 : 568.0;
    return FittedBox(
      fit: BoxFit.contain,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(compact),
            SizedBox(height: compact ? 7 : 15),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                clue,
                style: _title.copyWith(
                  fontSize: compact ? 16.5 : 24,
                  height: 1.45,
                  letterSpacing: compact ? .7 : 1.4,
                ),
              ),
            ),
            SizedBox(height: compact ? 18 : 46),
            _actions(compact),
            SizedBox(height: compact ? 13 : 29),
            _progress(compact),
          ],
        ),
      ),
    );
  }

  Widget _switcher(bool compact) {
    return Expanded(
      child: Align(
        alignment: Alignment.centerRight,
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          onPressed: onSwitch,
          child: Semantics(
            label: '切换跑者，当前${role.runnerName}，${role.moveName}',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.swap_horiz_rounded,
                    color: _gold,
                    size: compact ? 20 : 26,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${role.runnerName} · ${role.moveName}',
                    style: _title.copyWith(fontSize: compact ? 16 : 22),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: compact ? 24 : 42, height: 1.5, color: _gold),
            SizedBox(width: compact ? 8 : 14),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '遗失的六首歌',
                  style: _title.copyWith(
                    color: _gold,
                    fontSize: compact ? 16 : 24,
                    letterSpacing: compact ? 4 : 8,
                  ),
                ),
              ),
            ),
            _switcher(compact),
          ],
        ),
        SizedBox(height: compact ? 6 : 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '马卡龙跑酷',
            style: _title.copyWith(
              fontSize: compact ? 58 : 102,
              letterSpacing: compact ? 3 : 6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _actions(bool compact) {
    final height = compact ? 54.0 : 80.0;
    return Row(
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onContinue,
          child: CustomPaint(
            painter: const _Ticket(),
            child: SizedBox(
              height: height,
              width: compact ? 172 : 275,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      size: height * .62,
                      color: _ink,
                    ),
                    SizedBox(width: height * .09),
                    Text(
                      '经典跑酷',
                      style: _title.copyWith(
                        shadows: const [],
                        fontSize: height * .41,
                        letterSpacing: height * .07,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: compact ? 22 : 48),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _link('选关地图', Icons.map_outlined, onMap, compact ? 17 : 25),
          ),
        ),
      ],
    );
  }

  Widget _progress(bool compact) {
    final stage = (level + 1).toString().padLeft(2, '0');
    final song = SongProfile.of(world).title;
    return Column(
      children: [
        DefaultTextStyle.merge(
          style: TextStyle(
            color: _paper,
            fontSize: compact ? 15 : 21,
            fontWeight: FontWeight.w600,
            letterSpacing: .6,
            shadows: _soft,
          ),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$song   ·   $stage  ${LevelNames.of(world, level)}',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '已通关 $cleared / ${SongProfile.storyLevels}',
                style: const TextStyle(color: _gold),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 7 : 12),
        Row(
          children: [
            for (var i = 0; i < SongProfile.songs.length; i++) ...[
              if (i != 0) SizedBox(width: compact ? 4 : 7),
              Expanded(
                child: LinearProgressIndicator(
                  minHeight: compact ? 2 : 3,
                  value: (cleared / GameConstants.levelsPerWorld - i).clamp(
                    0.0,
                    1.0,
                  ),
                  backgroundColor: const Color(0x59fff3e1),
                  color: _gold,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _navigation(bool compact) {
    final size = compact ? 14.0 : 17.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: _link('糖果商店', Icons.shopping_bag_outlined, onShop, size),
        ),
        Flexible(
          flex: 2,
          child: _link('玩法', Icons.sports_esports_outlined, onHow, size),
        ),
        Flexible(
          flex: 2,
          child: _link('任务', Icons.emoji_events_outlined, onTasks, size),
        ),
        Flexible(
          flex: 2,
          child: _link('设置', Icons.settings_outlined, onSettings, size),
        ),
      ],
    );
  }

  Widget _link(String label, IconData icon, VoidCallback onTap, double size) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _gold, size: size * 1.28, shadows: _soft),
          SizedBox(width: size * .36),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  color: _paper,
                  fontSize: size,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .6,
                  shadows: _soft,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ticket extends CustomPainter {
  const _Ticket();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final corner = size.height * .22;
    final path = Path()
      ..moveTo(corner, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - corner)
      ..lineTo(size.width - corner, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, corner)
      ..close();
    canvas.drawShadow(path, const Color(0xaa190b15), 8, false);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [_paper, Color(0xffffd89c)],
      ).createShader(rect);
    canvas.drawPath(path, paint);
    canvas.save();
    canvas.translate(4, 4);
    canvas.scale(
      (size.width - 8) / size.width,
      (size.height - 8) / size.height,
    );
    paint
      ..shader = null
      ..color = const Color(0x8888563f)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Ticket old) => false;
}

class _GroundLight extends CustomPainter {
  const _GroundLight();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * .55, size.height * .98);
    final paint = Paint();
    for (final (radius, depth, tint) in const [
      (.58, .085, Color(0x99261928)),
      (.37, .035, Color(0xe5240c1c)),
    ]) {
      canvas.save();
      canvas.scale(size.width * radius, size.height * depth);
      paint.shader = ui.Gradient.radial(Offset.zero, 1, [
        tint,
        tint.withValues(alpha: 0),
      ]);
      canvas.drawCircle(Offset.zero, 1, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroundLight old) => false;
}

class _PostFlight extends CustomPainter {
  const _PostFlight(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * .82, h * .13)
      ..cubicTo(w * .72, h * .025, w * .54, h * .26, w * .687, h * .23)
      ..cubicTo(w * .75, h * .21, w * .655, h * .118, w * .576, h * .32);
    final metric = path.computeMetrics().first;
    final end = metric.length * (.22 + .78 * progress);
    final silk = metric.extractPath(0, end);
    final pen = Paint()..style = PaintingStyle.stroke;
    for (final (width, tint) in const [
      (6.0, Color(0x1effbc40)),
      (2.5, Color(0x4effc569)),
      (1.1, Color(0xeeffedba)),
    ]) {
      pen
        ..strokeWidth = width
        ..color = tint;
      canvas.drawPath(silk, pen);
    }
    pen.style = PaintingStyle.fill;
    for (var i = 1; i < 36; i++) {
      final point = metric.getTangentForOffset(metric.length * i / 36);
      if (point == null || i > end * 36 / metric.length) break;
      final p =
          point.position + Offset(3 * math.sin(i * 11), 9 * math.sin(i * 7));
      canvas.drawCircle(p, i % 4 == 1 ? 1.9 : .83, pen);
    }
    final pose = metric.getTangentForOffset(end)!;
    canvas.save();
    canvas.translate(pose.position.dx, pose.position.dy);
    final scale = math.min(w * .00078, h * .0015);
    canvas.scale(scale);
    canvas.rotate(-.1 + .15 * math.sin(progress * math.pi * 3));
    _bird(canvas);
    canvas.restore();
  }

  void _bird(Canvas c) {
    final glow = Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 75, const [
        Color(0xaaffd886),
        Color(0x00ffb344),
      ]);
    c.drawCircle(Offset.zero, 75, glow);
    void fold(Color color, List<Offset> points) {
      final path = Path()..addPolygon(points, true);
      c.drawPath(path, Paint()..color = color);
    }

    fold(_paper, const [
      Offset(-42, 14),
      Offset(2, -2),
      Offset(-18, -42),
      Offset(19, -15),
      Offset(47, -26),
      Offset(16, 8),
      Offset(-13, 19),
    ]);
    fold(_gold, const [Offset(-42, 14), Offset(2, -2), Offset(-13, 19)]);
    fold(const Color(0xffffc577), const [
      Offset(-18, -42),
      Offset(19, -15),
      Offset(2, -2),
    ]);
    fold(const Color(0xffbd7655), const [
      Offset(19, -15),
      Offset(16, 8),
      Offset(2, -2),
    ]);
    fold(const Color(0xfff9ae84), const [
      Offset(-13, 19),
      Offset(16, 8),
      Offset(2, -2),
    ]);
  }

  @override
  bool shouldRepaint(_PostFlight old) => progress != old.progress;
}
