import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

/// 糖盒按世界通关进度点亮，点开合照可以翻看各章找回的画面。
class MemoryAlbum extends StatelessWidget {
  const MemoryAlbum({super.key, required this.completed, required this.child});

  final int completed;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final photos = SaveService.instance.snapshotIndices;
      final width = math.min(
        332.0,
        math.min(box.maxWidth * .92, box.maxHeight * .88),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: width * .095),
            child: child,
          ),
          Positioned(
            width: width,
            height: width * .29,
            left: (box.maxWidth - width) / 2,
            bottom: box.maxHeight * .045,
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: '查看合照，已找回 $completed 首歌',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openAlbum(context, photos),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _PastryBox(completed)),
                    _photo(width),
                    _albumTab(width, photos.length),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _albumTab(double width, int photoCount) {
    return Positioned(
      right: width * .026,
      top: 0,
      height: width * .075,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xffffe1ac),
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * .027),
          child: FittedBox(
            child: Row(
              children: [
                const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xff633044),
                  size: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  '翻开相册  $photoCount / ${LyricWorld.snapshots.length}',
                  style: const TextStyle(
                    color: Color(0xff633044),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openAlbum(BuildContext context, List<int> photos) {
    AudioService.instance.click();
    showDialog<void>(
      context: context,
      builder: (_) => _AlbumViewer(photos: photos, completed: completed),
    );
  }

  Widget _photo(double width) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.rotate(
        angle: -.135,
        child: Container(
          width: width * .263,
          height: width * .28,
          padding: EdgeInsets.fromLTRB(
            width * .012,
            width * .012,
            width * .012,
            width * .047,
          ),
          decoration: const BoxDecoration(
            color: Color(0xfffffbeb),
            boxShadow: [
              BoxShadow(
                color: Color(0x66421c35),
                blurRadius: 6,
                offset: Offset(1, 3),
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: _Reunion(completed),
            child: Image(
              image: songLandscape(0),
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Color(0xffffcebb)),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlbumViewer extends StatefulWidget {
  const _AlbumViewer({required this.photos, required this.completed});

  final List<int> photos;
  final int completed;

  @override
  State<_AlbumViewer> createState() => _AlbumViewerState();
}

class _AlbumViewerState extends State<_AlbumViewer> {
  late int world = widget.photos.isEmpty
      ? 0
      : widget.photos.last ~/ LyricWorld.targets.length;

  void _flip(int direction) {
    final next = world + direction;
    if (next < 0 || next >= SongProfile.songs.length) return;
    AudioService.instance.click();
    setState(() => world = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SongWorldTheme.forWorld(world);
    final story = LyricWorld.memories[world];
    return Dialog(
      backgroundColor: const Color(0xfffffaf0),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onHorizontalDragEnd: (d) {
          final speed = d.primaryVelocity ?? 0;
          if (speed.abs() > 110) _flip(speed.isNegative ? 1 : -1);
        },
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 624,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(theme),
                  _photographs(theme),
                  const SizedBox(height: 14),
                  Text(
                    world < widget.completed ? story.ending : story.clue,
                    style: TextStyle(
                      color: theme.dark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '相册  ${widget.photos.length} / ${LyricWorld.snapshots.length}  ·  同一章任选一关，按目标收集并过关。',
                    style: TextStyle(color: theme.dark, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(SongWorldTheme theme) => Row(
    children: [
      IconButton(
        onPressed: world == 0 ? null : () => _flip(-1),
        icon: const Icon(Icons.chevron_left),
      ),
      Text(
        '0${world + 1}   《${SongProfile.of(world).title}》',
        style: TextStyle(
          fontSize: 18,
          color: theme.dark,
          fontWeight: FontWeight.w800,
        ),
      ),
      IconButton(
        onPressed: world == SongProfile.songs.length - 1
            ? null
            : () => _flip(1),
        icon: const Icon(Icons.chevron_right),
      ),
      const Spacer(),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('收好合照'),
      ),
    ],
  );

  Widget _photographs(SongWorldTheme theme) {
    final count = LyricWorld.targets.length;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: _Snapshot(
              world: world,
              chapter: i,
              found: widget.photos.contains(world * count + i),
              theme: theme,
            ),
          ),
      ],
    );
  }
}

class _Snapshot extends StatelessWidget {
  const _Snapshot({
    required this.world,
    required this.chapter,
    required this.found,
    required this.theme,
  });

  final int world;
  final int chapter;
  final bool found;
  final SongWorldTheme theme;

  @override
  Widget build(BuildContext context) {
    final caption = found
        ? LyricWorld.snapshots[world * LyricWorld.targets.length + chapter]
        : '${LyricWorld.chaptersFor(world)[chapter].name} · 收集 ${LyricWorld.targets[chapter]} 个';
    return Transform.rotate(
      angle: (chapter - 1) * .035,
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x250f1229),
              blurRadius: 7,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 136, width: double.infinity, child: _image()),
            const SizedBox(height: 8),
            SizedBox(
              height: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  caption,
                  style: TextStyle(
                    color: theme.dark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image() {
    if (!found) {
      return ColoredBox(
        color: theme.light.withValues(alpha: .25),
        child: Icon(Icons.photo_camera_outlined, color: theme.dark, size: 36),
      );
    }
    // 每一章取同一幅全景的不同叙事焦点。
    return Image(
      image: songLandscape(world),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      alignment: Alignment((chapter - 1) * .98, 0),
      errorBuilder: (_, _, _) => ColoredBox(color: theme.light),
    );
  }
}

class _Reunion extends CustomPainter {
  const _Reunion(this.completed);
  final int completed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80, size.height / 76);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 80, 76));
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 80, 76),
      Paint()..color = const Color(0x27ffcf9c),
    );
    final ink = Paint()..color = const Color(0xff54354a);
    for (final other in [false, true]) {
      canvas.save();
      canvas.translate(other ? 52 : 31, other ? 42 : 47);
      if (other && completed < SongProfile.songs.length) {
        ink.color = Color.lerp(
          const Color(0xdffffaf0),
          const Color(0xff54354a),
          completed / SongProfile.songs.length,
        )!;
      }
      canvas.drawCircle(Offset.zero, 10, ink);
      if (!other) canvas.drawCircle(const Offset(-8, -6), 5.2, ink);
      canvas.drawPath(
        Path()
          ..moveTo(-14, 37)
          ..quadraticBezierTo(-15, 7, 0, 7)
          ..quadraticBezierTo(14, 7, 15, 37)
          ..close(),
        ink,
      );
      canvas.restore();
    }
    final scarf = Paint()
      ..color = const Color(0xffffead2)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (completed > 0) {
      canvas.drawPath(
        Path()
          ..moveTo(22, 55)
          ..quadraticBezierTo(35, 62, 42, 52),
        scarf,
      );
      if (completed == SongProfile.songs.length) {
        canvas.drawPath(
          Path()
            ..moveTo(42, 52)
            ..quadraticBezierTo(56, 57, 62, 49)
            ..quadraticBezierTo(71, 52, 75, 65),
          scarf,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Reunion old) => completed != old.completed;
}

class _PastryBox extends CustomPainter {
  const _PastryBox(this.completed);
  final int completed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340);
    const tray = Rect.fromLTWH(64, 20, 271, 64);
    final frame = RRect.fromRectAndRadius(tray, const Radius.circular(11));
    final paint = Paint();
    canvas.drawRRect(
      frame.shift(const Offset(0, 6)),
      paint..color = const Color(0x78462539),
    );
    canvas.drawRRect(frame, paint..color = const Color(0xff612f45));
    canvas.drawRRect(frame.deflate(2), paint..color = const Color(0xffffda9e));
    canvas.drawRRect(frame.deflate(4), paint..color = const Color(0xff8e4f59));
    canvas.drawRRect(frame.deflate(7), paint..color = const Color(0xff48283a));
    for (final theme in SongWorldTheme.values) {
      final i = theme.index;
      final found = i < completed;
      canvas.save();
      canvas.translate(108 + i * 40, 52);
      canvas.rotate(-.24);
      _macaron(canvas, paint, theme, found);
      if (found) {
        canvas.drawCircle(
          Offset.zero,
          8,
          paint..color = const Color(0xff99501a),
        );
        canvas.drawCircle(
          Offset.zero,
          6.7,
          paint..color = const Color(0xffffd472),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-3, 0)
            ..lineTo(-1, 2.8)
            ..lineTo(4, -2.4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xff74394b),
        );
      }
      canvas.restore();
    }
  }

  void _macaron(Canvas canvas, Paint paint, SongWorldTheme theme, bool found) {
    final shell = Color.lerp(theme.light, Colors.white, found ? .05 : .24)!;
    canvas.drawOval(
      const Rect.fromLTWH(-18, -16, 36, 37),
      paint..color = const Color(0xff331e2d),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-17, -6, 34, 12),
        const Radius.circular(5),
      ),
      paint..color = const Color(0xfffff7dc),
    );
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.scale(1, side.toDouble());
      final shape = Path()
        ..moveTo(-17, -3)
        ..cubicTo(-18, -22, 18, -22, 17, -3)
        ..close();
      final shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, shell, theme.dark],
        stops: const [0, .38, 1],
      ).createShader(const Rect.fromLTWH(-17, -17, 34, 15));
      canvas.drawPath(shape, paint..shader = shader);
      paint.shader = null;
      shader.dispose();
      for (var j = -14; j <= 14; j += 4) {
        canvas.drawCircle(Offset(j.toDouble(), -4), 2.4, paint..color = shell);
      }
      canvas.restore();
    }
    canvas.drawOval(
      const Rect.fromLTWH(-10, -12, 9, 3),
      paint..color = Colors.white70,
    );
  }

  @override
  bool shouldRepaint(_PastryBox old) => completed != old.completed;
}
