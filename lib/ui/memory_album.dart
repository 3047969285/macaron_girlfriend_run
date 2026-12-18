import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoButton;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 合照在每完成一首歌时显影一部分。封面按照片数量显示相册进度。
class MemoryAlbum extends StatelessWidget {
  const MemoryAlbum({
    super.key,
    required this.completed,
    required this.compact,
  });

  final int completed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final photos = SaveService.instance.snapshotIndices;
    final edge = compact ? 35.0 : 56.0;
    void open() => _openAlbum(context, photos);
    return Semantics(
      label: '查看合照，已找回 $completed 首歌',
      button: true,
      excludeSemantics: true,
      onTap: open,
      child: CupertinoButton(
        onPressed: open,
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _photo(edge),
            SizedBox(width: compact ? 10 : 16),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '翻开相册  ${photos.length} / ${LyricWorld.snapshots.length}',
                  style: TextStyle(
                    color: const Color(0xfffff4d9),
                    shadows: const [
                      Shadow(color: Color(0xdd200d1a), blurRadius: 5),
                    ],
                    letterSpacing: compact ? .3 : 1.2,
                    fontSize: compact ? 13 : 16,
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

  Widget _photo(double edge) {
    return Transform.rotate(
      angle: -.14,
      child: Container(
        width: edge,
        height: edge * 1.08,
        padding: EdgeInsets.fromLTRB(
          edge * .06,
          edge * .06,
          edge * .06,
          edge * .17,
        ),
        decoration: const BoxDecoration(
          color: Color(0xfffff5db),
          boxShadow: [
            BoxShadow(
              color: Color(0x77310e1a),
              blurRadius: 5,
              offset: Offset(1, 3),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: _Reunion(completed),
          child: Image(
            // WebKit 上不同的解码尺寸会再次请求同一张图，封面与相册直接复用。
            image: kIsWeb
                ? songLandscape(0, compact: true)
                : ResizeImage(songLandscape(0), width: 384),
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xffffcebb)),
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
}

class _AlbumViewer extends StatefulWidget {
  const _AlbumViewer({required this.photos, required this.completed});

  final List<int> photos;
  final int completed;

  @override
  State<_AlbumViewer> createState() => _AlbumViewerState();
}

class _AlbumViewerState extends State<_AlbumViewer>
    with WidgetsBindingObserver {
  late final _voice = AudioService.instance.createStoryVoice();
  late int world = widget.photos.isEmpty
      ? 0
      : widget.photos.last ~/ LyricWorld.targets.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _voice.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _voice.dispose();
    super.dispose();
  }

  void _flip(int direction) {
    final next = world + direction;
    if (next < 0 || next >= SongProfile.songs.length) return;
    _voice.stop();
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
    final save = SaveService.instance;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: _Snapshot(
              world: world,
              chapter: i,
              found: widget.photos.contains(world * count + i),
              listen: !save.soundEnabled || save.soundVolume <= 0
                  ? null
                  : () {
                      final line = LyricWorld.snapshots[world * count + i];
                      final clip = lineRecording(
                        'road',
                        save.playerRole.name,
                        line,
                      );
                      unawaited(AudioService.instance.unlockAudio());
                      unawaited(_voice.play(clip, save.soundVolume));
                    },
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
    required this.listen,
    required this.theme,
  });

  final int world;
  final int chapter;
  final bool found;
  final VoidCallback? listen;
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
              height: 40,
              child: Center(
                child: Text(
                  caption,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    color: theme.dark,
                    fontSize: 15,
                    height: 1.28,
                    fontWeight: FontWeight.w600,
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
    final image = Image(
      image: ResizeImage(songLandscape(world, compact: kIsWeb), width: 960),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      alignment: Alignment((chapter - 1) * .98, 0),
      errorBuilder: (_, _, _) => ColoredBox(color: theme.light),
    );
    if (listen == null) return image;
    return Semantics(
      label: '朗读相片题字',
      button: true,
      child: GestureDetector(
        key: ValueKey(
          'album.voice.${world * LyricWorld.targets.length + chapter}',
        ),
        onTap: listen,
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            const Positioned(
              right: 6,
              bottom: 6,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Colors.black45,
                child: Icon(
                  Icons.volume_up_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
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
