import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/dawn_director_page.dart';
import 'package:macaron_girlfriend_run/ui/lost_bridge_page.dart';
import 'package:macaron_girlfriend_run/ui/melody_postcard_page.dart';
import 'package:macaron_girlfriend_run/ui/quiet_garden_page.dart';
import 'package:macaron_girlfriend_run/ui/white_horse_ride_page.dart';

/// 歌曲玩法独立于经典地图。无页面的曲目只展示，不做占位入口。
class SongWorldPage extends StatefulWidget {
  const SongWorldPage({super.key});

  @override
  State<SongWorldPage> createState() => _SongWorldPageState();
}

class _SongWorldPageState extends State<SongWorldPage> {
  static const _chapters =
      <({String title, String hint, IconData icon, Widget? page})>[
        (
          title: '旋律明信片',
          hint: '选四个音符，写一段只属于你的旋律。',
          icon: Icons.piano_rounded,
          page: MelodyPostcardPage(),
        ),
        (
          title: '白马节拍场',
          hint: '按节拍骑行，走驿道或上山。',
          icon: Icons.graphic_eq_rounded,
          page: WhiteHorseRidePage(),
        ),
        (
          title: '镜片配对',
          hint: '翻看倒影，找回成对的片段。',
          icon: Icons.filter_none_rounded,
          page: null,
        ),
        (
          title: '夜庭',
          hint: '布置夜里的小庭院，等不同的访客。',
          icon: Icons.local_florist_outlined,
          page: QuietGardenPage(),
        ),
        (
          title: '清晨导演',
          hint: '排列四个镜头，再播放自己的清晨。',
          icon: Icons.movie_outlined,
          page: DawnDirectorPage(),
        ),
        (
          title: '夜路搭桥',
          hint: '用三块桥板，找到灯下或湖边。',
          icon: Icons.explore_outlined,
          page: LostBridgePage(),
        ),
      ];

  bool _opening = false;

  Future<void> _openChapter(Widget page) async {
    if (_opening) return;
    _opening = true;
    // 保留浏览器的真实手势，让后续点击音符无需等待音轨。
    await AudioService.instance.click();
    if (!mounted) return;
    await Navigator.push(
      context,
      CupertinoPageRoute<void>(builder: (_) => page),
    );
    if (mounted) setState(() => _opening = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: MacaronColors.cream,
    appBar: AppBar(
      backgroundColor: MacaronColors.cream,
      title: const Text('歌曲世界'),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: LayoutBuilder(
            builder: (context, box) {
              final tileWidth = box.maxWidth >= 650
                  ? (box.maxWidth - 44) / 2
                  : box.maxWidth - 32;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '从《素颜》开始',
                      style: TextStyle(
                        color: MacaronColors.cocoa,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text('每首歌有自己的玩法，不用先打经典跑酷。'),
                    const SizedBox(height: 13),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        for (var song = 0; song < _chapters.length; song++)
                          SizedBox(width: tileWidth, child: _chapterCard(song)),
                      ],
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

  Widget _chapterCard(int song) {
    final chapter = _chapters[song];
    final theme = SongWorldTheme.values[song];
    final page = chapter.page;
    final available = page != null;
    final sent = song == 0 && SaveService.instance.songWorldPostcard != null;
    final ink = available ? theme.dark : MacaronColors.cocoa;
    final colors = available
        ? [theme.light.withValues(alpha: .21), MacaronColors.softWhite]
        : [MacaronColors.softWhite, MacaronColors.softWhite];
    return Material(
      borderRadius: BorderRadius.circular(15),
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          border: Border.all(color: theme.dark.withValues(alpha: .22)),
          borderRadius: BorderRadius.circular(15),
        ),
        child: InkWell(
          key: ValueKey('song-world-chapter-$song'),
          borderRadius: BorderRadius.circular(15),
          onTap: available ? () => _openChapter(page) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.light.withValues(alpha: .28),
                  foregroundColor: theme.dark,
                  radius: 19,
                  child: Icon(chapter.icon, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${SongProfile.songs[song].title} · ${chapter.title}',
                        style: TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        sent ? '已存一段旋律，随时可以改写。' : chapter.hint,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (available)
                  Icon(Icons.arrow_forward_rounded, color: ink, size: 19)
                else
                  const Text(
                    '准备中',
                    style: TextStyle(color: MacaronColors.cocoa, fontSize: 11),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
