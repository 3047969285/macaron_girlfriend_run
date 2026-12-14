import 'dart:async';

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

enum _Plant {
  empty('留白', Icons.grass_outlined),
  jasmine('夜茉莉', Icons.local_florist_outlined),
  moss('露水苔', Icons.eco_outlined),
  star('星灯', Icons.auto_awesome);

  const _Plant(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 《静悄悄》的布置玩法。这里的资源和访客不改动经典模式存档。
class QuietGardenPage extends StatefulWidget {
  const QuietGardenPage({super.key});

  @override
  State<QuietGardenPage> createState() => _QuietGardenPageState();
}

class _QuietGardenPageState extends State<QuietGardenPage> {
  final _plots = List.filled(4, _Plant.empty);
  int _selected = 0;
  bool _music = false;
  String? _story;

  void _toggleMusic() {
    if (_music) {
      unawaited(AudioService.instance.stopBgm(owner: this));
    } else {
      unawaited(AudioService.instance.unlockAudio());
      unawaited(
        AudioService.instance.startBgm(
          worldIndex: 3,
          owner: this,
          rememberPosition: false,
        ),
      );
    }
    setState(() => _music = !_music);
  }

  @override
  void dispose() {
    if (_music) unawaited(AudioService.instance.stopBgm(owner: this));
    super.dispose();
  }

  bool _available(_Plant plant) =>
      plant == _Plant.empty ||
      !_plots.contains(plant) ||
      _plots[_selected] == plant;

  void _place(_Plant plant) {
    if (!_available(plant)) return;
    setState(() {
      _plots[_selected] = plant;
      _story = null;
    });
  }

  void _observe() {
    final star = _plots.indexOf(_Plant.star);
    final jasmine = _plots.indexOf(_Plant.jasmine);
    final moss = _plots.indexOf(_Plant.moss);
    setState(() {
      if (star >= 0 && jasmine >= 0 && (star - jasmine).abs() == 1) {
        _story = '银翅蛾来了。茉莉贴着星灯，翅上的银线一明一暗。它绕花一圈，把一粒花粉留给了夜色。';
      } else if (moss >= 0 &&
          moss + 1 < _plots.length &&
          _plots[moss + 1] == _Plant.empty &&
          (star < 0 || (star - moss).abs() >= 2)) {
        _story = '露珠蜗牛来了。苔边没有灯，右边还有空地。它拖着一道湿痕从叶尖爬出来，在空地上停了一会儿。';
      } else {
        _story = '还没有访客。飞蛾喜欢挨着灯的花；蜗牛喜欢离灯远、右边有留白的湿苔。';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const theme = SongWorldTheme.quietLove;
    return Scaffold(
      backgroundColor: const Color(0xFFF9F1FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F1FC),
        foregroundColor: theme.dark,
        title: const Text('静悄悄 · 夜庭'),
        actions: [
          IconButton(
            tooltip: _music ? '停止播放《静悄悄》' : '播放《静悄悄》',
            onPressed: _toggleMusic,
            icon: Icon(_music ? Icons.music_off : Icons.music_note),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 132),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.dark,
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                          image: songLandscape(3),
                          fit: BoxFit.cover,
                          colorFilter: const ColorFilter.mode(
                            Color(0x660E122C),
                            BlendMode.darken,
                          ),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '88 BPM  ·  夜色入庭',
                            style: TextStyle(color: Colors.white70),
                          ),
                          SizedBox(height: 12),
                          Text(
                            '留一格空地，也是一种布置。',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('从左到右四块花床。种子和星灯各一份；换回留白就能取回材料。'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(_plots.length, (i) {
                        final plant = _plots[i];
                        return ChoiceChip(
                          selected: i == _selected,
                          avatar: Icon(plant.icon, size: 17),
                          label: Text('${i + 1}号：${plant.label}'),
                          onSelected: (_) => setState(() => _selected = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Text('布置 ${_selected + 1} 号花床'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final plant in _Plant.values)
                          OutlinedButton.icon(
                            onPressed: _available(plant)
                                ? () => _place(plant)
                                : null,
                            icon: Icon(plant.icon, size: 18),
                            label: Text(plant.label),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.dark,
                      ),
                      onPressed: _observe,
                      icon: const Icon(Icons.nights_stay_outlined),
                      label: const Text('坐一会儿，看看谁来'),
                    ),
                    if (_story case final story?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            story,
                            style: const TextStyle(height: 1.55),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
