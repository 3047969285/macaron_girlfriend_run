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
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/memory_album.dart';

const _paper = Keepsake.paper;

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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Keepsake.ink,
    body: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.26,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _street(context),
          SafeArea(child: LayoutBuilder(builder: _layout)),
        ],
      ),
    ),
  );

  Widget _street(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: playLandscape(world, level, View.of(context).physicalSize),
          fit: BoxFit.cover,
          alignment: const Alignment(.13, 0),
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.expand(),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xe513232a), Color(0xa222292e), Color(0x08192a32)],
              stops: [0, .34, .745],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x88232a30),
                Colors.transparent,
                Colors.transparent,
                Color(0xc3112229),
              ],
              stops: [0, .23, .6, 1],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _layout(BuildContext context, BoxConstraints box) {
    final w = box.maxWidth, h = box.maxHeight;
    final u = math.min(h / 390, w / 792).clamp(.8, 1.74);
    final margin = w * (w < 740 ? .05 : .068);
    final top = (h * .052 - 4).clamp(2.0, 64.0);
    final bottom = (h * .061 - 11).clamp(0.0, 72.0);
    final tall = h / w > .78;
    final foot = h - bottom - math.max(47.0, 43 * u) - (tall ? h * .065 : 0);
    final figure = math.min(h * .52, w * .47);
    final center = w * .764;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: portrait ? w * .53 : center - figure * .39,
          width: portrait ? w * .47 : figure * .78,
          top: portrait ? top + 45 * u : foot - figure,
          bottom: portrait ? 0 : h - foot,
          child: _runner(context),
        ),
        Positioned(top: top, left: margin, right: margin, child: _masthead(u)),
        Positioned(
          left: margin,
          width: math.min(w * .5, 388 * u),
          top: top + math.max(44.0, 42 * u),
          bottom: bottom + math.max(46.0, 45 * u),
          child: _caption(u),
        ),
        Positioned(
          left: margin,
          bottom: bottom,
          width: math.min(w * .51, 370 * u),
          child: _navigation(u),
        ),
        Positioned(
          bottom: bottom,
          left: center - w * .173,
          width: w * .346,
          child: Center(child: _switcher(u)),
        ),
      ],
    );
  }

  Widget _runner(BuildContext context) => AnimatedSwitcher(
    duration: Keepsake.motion(context, 210),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeIn,
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.expand, children: [...previous, ?current]),
    child: CustomPaint(
      key: ValueKey(role),
      painter: portrait ? null : const _GroundLight(),
      child: hero,
    ),
  );

  Widget _masthead(double u) => Row(
    children: [
      BlossomSeal(size: 20 * u, color: Keepsake.blush),
      SizedBox(width: 10 * u),
      Expanded(
        child: Text(
          '遗失的六首歌',
          style: TextStyle(color: _paper, fontSize: 13.5 * u, letterSpacing: 3 * u),
        ),
      ),
      SizedBox(
        width: u > 1.22 ? 231 : 163,
        child: MemoryAlbum(
          completed: cleared ~/ GameConstants.levelsPerWorld,
          compact: u <= 1.22,
        ),
      ),
    ],
  );

  Widget _caption(double u) {
    final clue = SaveService.instance.isAllLevelsCleared
        ? LyricWorld.memories.last.ending
        : LetterStory.forStage(world, level)?.opening ?? LyricWorld.memories[world].clue;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: 366 * u,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              GameTitle.chinese,
              style: Keepsake.serif.copyWith(
                fontSize: 48 * u,
                letterSpacing: 4 * u,
                color: _paper,
              ),
            ),
            Text(
              GameTitle.english,
              style: TextStyle(
                color: _paper,
                letterSpacing: 3 * u,
                fontSize: 15 * u,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 13 * u),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                clue,
                style: TextStyle(
                  color: _paper,
                  fontSize: 16 * u,
                  height: 1.55,
                  letterSpacing: .62 * u,
                ),
              ),
            ),
            SizedBox(height: 34 * u),
            _actions(u),
            SizedBox(height: 15 * u),
            _progress(u),
          ],
        ),
      ),
    );
  }

  Widget _actions(double u) => Row(
    children: [
      CupertinoButton(
        padding: EdgeInsets.zero,
        color: _paper,
        borderRadius: BorderRadius.circular(9 * u),
        onPressed: onContinue,
        child: SizedBox(
          height: 50 * u,
          width: 159 * u,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '经典跑酷',
                style: TextStyle(
                  fontSize: 17 * u,
                  letterSpacing: 1.1 * u,
                  fontWeight: FontWeight.w700,
                  color: Keepsake.ink,
                ),
              ),
              SizedBox(width: 16 * u),
              Icon(Icons.east_rounded, size: 21 * u, color: Keepsake.rose),
            ],
          ),
        ),
      ),
      SizedBox(width: 25 * u),
      Flexible(child: _link('选关地图', Icons.map_outlined, onMap, 15 * u)),
    ],
  );

  Widget _progress(double u) {
    final stage = (level + 1).toString().padLeft(2, '0');
    final song = SongProfile.of(world).title;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: _paper, fontSize: 13 * u, letterSpacing: .36 * u),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$song   ·   $stage  ${LevelNames.of(world, level)}'),
            Container(
              width: 1,
              height: 10 * u,
              color: Colors.white54,
              margin: EdgeInsets.symmetric(horizontal: 14 * u),
            ),
            Text(
              '已通关 $cleared / ${SongProfile.storyLevels}',
              style: const TextStyle(color: Color(0xffe8d9d3)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switcher(double u) => Semantics(
    label: '切换跑者，当前${role.runnerName}，${role.moveName}',
    button: true,
    onTap: onSwitch,
    excludeSemantics: true,
    child: CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onSwitch,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x70202b34),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white30, width: .8),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14 * u, vertical: 7 * u),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${role.runnerName} · ${role.moveName}',
                  style: TextStyle(color: _paper, fontSize: 13.5 * u, letterSpacing: .35 * u),
                ),
                SizedBox(width: 10 * u),
                Icon(Icons.swap_horiz_rounded, color: _paper, size: 18 * u),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _navigation(double u) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(flex: 3, child: _link('糖果商店', Icons.shopping_bag_outlined, onShop, 13.5 * u)),
      Flexible(flex: 2, child: _link('玩法', Icons.sports_esports_outlined, onHow, 13.5 * u)),
      Flexible(flex: 2, child: _link('任务', Icons.emoji_events_outlined, onTasks, 13.5 * u)),
      Flexible(flex: 2, child: _link('设置', Icons.settings_outlined, onSettings, 13.5 * u)),
    ],
  );

  Widget _link(String label, IconData icon, VoidCallback onTap, double size) => CupertinoButton(
    padding: EdgeInsets.zero,
    minimumSize: const Size(44, 44),
    onPressed: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _paper, size: size * 1.22),
        SizedBox(width: size * .48),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(color: _paper, fontSize: size, letterSpacing: .4),
            ),
          ),
        ),
      ],
    ),
  );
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
      paint.shader = ui.Gradient.radial(Offset.zero, 1, [tint, tint.withValues(alpha: 0)]);
      canvas.drawCircle(Offset.zero, 1, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroundLight old) => false;
}
