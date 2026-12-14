import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

class WhiteHorseRidePage extends StatefulWidget {
  const WhiteHorseRidePage({super.key, this.audio});

  final AudioService? audio;

  @override
  State<WhiteHorseRidePage> createState() => _WhiteHorseRidePageState();
}

enum _Route {
  road('驿道', '稳稳骑过河边，错拍也能到站。', [4, 8, 12, 16, 20, 24], 170, 4),
  mountain('山路', '弯道要连拍，错三拍就停在山口。', [4, 7, 8, 11, 12, 15, 19, 20], 108, 6);

  const _Route(
    this.label,
    this.description,
    this.gates,
    this.windowMs,
    this.goal,
  );

  final String label;
  final String description;
  final List<int> gates;
  final int windowMs;
  final int goal;
}

enum _Ride { select, riding, paused, result }

class _WhiteHorseRidePageState extends State<WhiteHorseRidePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _world = 1;
  static final _bpm = SongProfile.of(_world).bpm;
  static final _beatUs = (60 * Duration.microsecondsPerSecond / _bpm).round();
  static final _tone = SongWorldTheme.whiteHorse.dark;
  static const _paper = MacaronColors.softWhite;
  late final Ticker _clock = createTicker(_tick);
  final _elapsed = ValueNotifier<int>(0);
  final _audioOwner = Object();

  _Route _route = _Route.road;
  _Ride _ride = _Ride.select;
  int _anchor = 0;
  int _lastTick = -1;
  int _nextGate = 0;
  int _hits = 0;
  bool _clickTrack = false;
  bool _song = false;
  bool _retrySong = false;
  String _feedback = '';

  AudioService get _audio => widget.audio ?? AudioService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    if (_ride == _Ride.riding) {
      _clock.stop();
      _anchor = _elapsed.value;
      setState(() => _ride = _Ride.paused);
    }
    if (_song) {
      setState(() => _song = _retrySong = false);
      unawaited(_audio.stopBgm(owner: _audioOwner).catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    _elapsed.dispose();
    if (_song) {
      unawaited(_audio.stopBgm(owner: _audioOwner).catchError((Object _) {}));
    }
    super.dispose();
  }

  Future<void> _toggleSong() async {
    if (_song && !_retrySong) {
      setState(() => _song = false);
      await _audio.stopBgm(owner: _audioOwner).catchError((Object _) {});
      return;
    }
    if (!_audio.musicOn) {
      setState(() => _feedback = '音乐已关闭，仍可以看拍点。');
      return;
    }
    final starting = !_song;
    setState(() => _song = true);
    try {
      final play = starting
          ? _audio.startBgm(
              worldIndex: _world,
              owner: _audioOwner,
              rememberPosition: false,
            )
          : Future<void>.value();
      await Future.wait([play, _audio.unlockAudio(force: true)]);
      if (mounted && _song) setState(() => _retrySong = _audio.musicNeedsTap);
    } catch (_) {
      if (mounted && _song) setState(() => _retrySong = true);
    }
  }

  void _begin() {
    _clock.stop();
    _anchor = 0;
    _elapsed.value = 0;
    _lastTick = -1;
    setState(() {
      _nextGate = _hits = 0;
      _ride = _Ride.riding;
      _feedback = '白点到中线时，按下马蹄。';
    });
    _clock.start();
  }

  void _tick(Duration delta) {
    final now = _anchor + delta.inMicroseconds;
    _elapsed.value = now;
    final tick = now ~/ _beatUs;
    if (_clickTrack && tick > _lastTick) {
      unawaited(_audio.click().catchError((Object _) {}));
    }
    _lastTick = tick;
    while (_ride == _Ride.riding &&
        now > _route.gates[_nextGate] * _beatUs + _route.windowMs * 1000) {
      _record(false);
    }
  }

  void _stride() {
    final offset = _elapsed.value - _route.gates[_nextGate] * _beatUs;
    if (offset.abs() <= _route.windowMs * 1000) {
      _record(true);
    } else if (offset >= -_beatUs ~/ 2) {
      _record(false);
    } else {
      setState(() => _feedback = '还早一点，等白点靠近中线。');
    }
  }

  void _record(bool hit) {
    setState(() {
      _nextGate++;
      if (hit) _hits++;
      _feedback = hit ? '这一拍跟上了。' : '这一拍错过了。';
      final stopped = _route == _Route.mountain && _nextGate - _hits >= 3;
      if (stopped || _nextGate == _route.gates.length) {
        _clock.stop();
        _ride = _Ride.result;
        _feedback = stopped
            ? '停在山口'
            : _route == _Route.mountain
            ? '越过山口'
            : '到达驿站';
      }
    });
  }

  Widget _landscape() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox(
        height: 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/worlds/whiteHorse.webp',
              fit: BoxFit.cover,
              alignment: const Alignment(-0.38, 0),
              cacheWidth: 1050,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x150B0811), Color(0xC51B1419)],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 16,
              child: Text(
                '01  /  骑行手记',
                style: TextStyle(
                  color: _paper.withValues(alpha: .95),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Positioned(
              right: 4,
              top: 10,
              width: 96,
              height: 88,
              child: Image.asset(
                _ride == _Ride.riding
                    ? 'assets/character/white_horse_run.webp'
                    : 'assets/character/white_horse_idle.webp',
                fit: BoxFit.contain,
                cacheWidth: 210,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 20,
              height: 78,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _CourseSketch(_route, _elapsed, _beatUs),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 10,
              child: Text(
                '${_route.label} · ${_route.gates.length} 处拍点',
                style: const TextStyle(
                  color: _paper,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rideControls() {
    final theme = Theme.of(context).textTheme;
    if (_ride == _Ride.select) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('挑一条路', style: theme.titleLarge),
          const SizedBox(height: 4),
          const Text('没有跳台。同一首歌，两条走法。'),
          const SizedBox(height: 10),
          for (final route in _Route.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Semantics(
                selected: _route == route,
                child: OutlinedButton(
                  key: ValueKey('white-horse-${route.name}'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _route == route
                        ? SongWorldTheme.whiteHorse.light.withValues(alpha: .17)
                        : _paper,
                    foregroundColor: _tone,
                    side: BorderSide(
                      color: _route == route ? _tone : const Color(0xFFDBD1CA),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                  ),
                  onPressed: () => setState(() {
                    _route = route;
                    _feedback = '';
                  }),
                  child: Row(
                    children: [
                      Icon(
                        route == _Route.road
                            ? Icons.flag_outlined
                            : Icons.terrain_outlined,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              route.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              route.description,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          FilledButton.icon(
            key: const Key('white-horse-start'),
            icon: const Icon(Icons.play_arrow),
            onPressed: _begin,
            label: Text('出发 · ${_route.label}'),
          ),
          if (_feedback.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_feedback),
            ),
        ],
      );
    }

    if (_ride == _Ride.result) {
      final metGoal = _hits >= _route.goal && _nextGate == _route.gates.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_feedback, style: theme.headlineSmall),
          const SizedBox(height: 8),
          Text('跟上 $_hits / ${_route.gates.length} 拍'),
          const SizedBox(height: 4),
          Text(
            metGoal
                ? (_route == _Route.road ? '获得驿站印记' : '获得山顶印记')
                : '再试一次，把下一拍留给自己。',
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _begin, child: const Text('再骑一程')),
          OutlinedButton(
            onPressed: () => setState(() {
              _elapsed.value = 0;
              _ride = _Ride.select;
              _feedback = '';
            }),
            child: const Text('换条路'),
          ),
        ],
      );
    }

    final gate = _route.gates[_nextGate];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_route.label} · 第 ${_nextGate + 1} / ${_route.gates.length} 拍',
          style: theme.titleLarge,
        ),
        if (_route == _Route.mountain) Text('还能错 ${2 - (_nextGate - _hits)} 拍'),
        const SizedBox(height: 7),
        Semantics(
          label: '白点到中线时按马蹄',
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BeatGuide(
                elapsed: _elapsed,
                moment: gate * _beatUs,
                radius: _route.windowMs * 1000,
                beat: _beatUs,
              ),
              child: const SizedBox(height: 48),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(_ride == _Ride.paused ? '骑行已暂停' : _feedback),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('white-horse-stride'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          icon: Icon(
            _ride == _Ride.paused ? Icons.play_arrow : Icons.touch_app_outlined,
          ),
          label: Text(_ride == _Ride.paused ? '继续骑行' : '按马蹄'),
          onPressed: _ride == _Ride.paused
              ? () {
                  setState(() => _ride = _Ride.riding);
                  _clock.start();
                }
              : _stride,
        ),
        if (_ride == _Ride.riding)
          TextButton(
            onPressed: () {
              _clock.stop();
              _anchor = _elapsed.value;
              setState(() => _ride = _Ride.paused);
            },
            child: const Text('暂停'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controls = _rideControls();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MacaronColors.cream,
        title: const Text('身骑白马'),
        actions: [
          IconButton(
            tooltip: _clickTrack ? '关闭节拍声' : '开启节拍声',
            icon: Icon(
              _clickTrack
                  ? Icons.volume_up_outlined
                  : Icons.volume_off_outlined,
            ),
            onPressed: () {
              setState(() => _clickTrack = !_clickTrack);
              if (_clickTrack) {
                unawaited(_audio.click().catchError((Object _) {}));
              }
            },
          ),
          IconButton(
            tooltip: _retrySong ? '再点一下播放歌曲' : (_song ? '关闭歌曲' : '播放歌曲'),
            icon: Icon(
              _song && !_retrySong
                  ? Icons.music_note
                  : Icons.music_note_outlined,
            ),
            onPressed: _toggleSong,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: LayoutBuilder(
              builder: (context, size) {
                final map = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _landscape(),
                    const SizedBox(height: 6),
                    Text(
                      '${_bpm.toStringAsFixed(1)} BPM · 按这个速度练习，歌曲可单独播放。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
                if (size.maxWidth >= 670) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: map),
                        const SizedBox(width: 20),
                        Expanded(child: controls),
                      ],
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  children: [map, const SizedBox(height: 16), controls],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseSketch extends CustomPainter {
  _CourseSketch(this.route, this.elapsed, this.beat) : super(repaint: elapsed);
  final _Route route;
  final ValueNotifier<int> elapsed;
  final int beat;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(size.width * .035, size.height * .82);
    if (route == _Route.road) {
      path.cubicTo(
        size.width * .38,
        size.height * .88,
        size.width * .64,
        size.height * .24,
        size.width * .965,
        size.height * .54,
      );
    } else {
      path
        ..lineTo(size.width * .26, size.height * .57)
        ..lineTo(size.width * .37, size.height * .69)
        ..lineTo(size.width * .59, size.height * .25)
        ..lineTo(size.width * .69, size.height * .44)
        ..lineTo(size.width * .965, size.height * .12);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xDDF6D9AD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final line = path.computeMetrics().single;
    final end = route.gates.last * beat;
    final progress = (elapsed.value / end).clamp(0.0, 1.0);
    final ink = Paint()..color = const Color(0xFFFFE6BE);
    for (final gate in route.gates) {
      final point = line.getTangentForOffset(line.length * gate * beat / end);
      if (point != null) canvas.drawCircle(point.position, 3.2, ink);
    }
    final rider = line.getTangentForOffset(line.length * progress);
    if (rider != null) {
      canvas.drawCircle(
        rider.position,
        7,
        Paint()..color = MacaronColors.cocoa,
      );
      canvas.drawCircle(rider.position, 4.7, ink);
    }
  }

  @override
  bool shouldRepaint(_CourseSketch oldDelegate) => route != oldDelegate.route;
}

class _BeatGuide extends CustomPainter {
  _BeatGuide({
    required this.elapsed,
    required this.moment,
    required this.radius,
    required this.beat,
  }) : super(repaint: elapsed);
  final ValueNotifier<int> elapsed;
  final int moment;
  final int radius;
  final int beat;

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 12.0;
    final y = size.height / 2;
    final center = size.width / 2;
    final span = (size.width - margin * 2) / 2;
    final delta = elapsed.value - moment;
    final x = center + span * (delta / (beat * 1.6)).clamp(-1, 1);
    final active = delta.abs() <= radius;
    canvas.drawRRect(
      RRect.fromLTRBR(
        margin,
        y - 4,
        size.width - margin,
        y + 4,
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE0D1C5),
    );
    canvas.drawCircle(
      Offset(center, y),
      15,
      Paint()..color = const Color(0xFFEAD1A8),
    );
    canvas.drawLine(
      Offset(center, 5),
      Offset(center, size.height - 5),
      Paint()
        ..color = SongWorldTheme.whiteHorse.dark
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset(x, y),
      10,
      Paint()
        ..color = active ? MacaronColors.rose : SongWorldTheme.whiteHorse.dark,
    );
    canvas.drawCircle(
      Offset(x, y),
      5,
      Paint()..color = MacaronColors.softWhite,
    );
  }

  @override
  bool shouldRepaint(_BeatGuide oldDelegate) =>
      moment != oldDelegate.moment || radius != oldDelegate.radius;
}
