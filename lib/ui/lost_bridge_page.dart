import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// In Lost, the player rebuilds a route rather than racing an exit timer.
class LostBridgePage extends StatefulWidget {
  const LostBridgePage({super.key});

  @override
  State<LostBridgePage> createState() => _LostBridgePageState();
}

enum _Island {
  lantern('灯下', '灯还亮着。原来绕一段路，也可以回到觉得安心的地方。'),
  shore('湖边', '没走回原处。湖边安静下来，今晚多了一个想记住的地方。');

  const _Island(this.label, this.story);

  final String label;
  final String story;
}

class _LostBridgePageState extends State<LostBridgePage> {
  static const _land = ['..##..A', '..#...#', 'S.#....', '..#...#', '..##..B'];
  static const _start = (0, 2);
  static const _budget = 3;
  static const _world = 5;
  final _bridges = <(int, int)>{};

  Timer? _walkTimer;
  List<(int, int)> _walk = const [];
  int _step = 0;
  _Island? _ending;
  String? _message;
  Duration get _beat =>
      Duration(milliseconds: (60000 / SongProfile.of(_world).bpm).round());

  @override
  void initState() {
    super.initState();
    unawaited(
      AudioService.instance.startBgm(
        worldIndex: _world,
        owner: this,
        rememberPosition: false,
      ),
    );
  }

  @override
  void dispose() {
    _walkTimer?.cancel();
    unawaited(AudioService.instance.stopBgm(owner: this));
    super.dispose();
  }

  void _place((int, int) at) {
    if (_walkTimer != null || _ending != null) return;
    setState(() {
      if (_bridges.remove(at)) {
        _message = null;
      } else if (_bridges.length < _budget) {
        _bridges.add(at);
        _message = null;
      } else {
        _message = '桥板用完了，点已放的桥板可以收回。';
        return;
      }
      unawaited(AudioService.instance.click());
    });
  }

  void _followBridge() {
    if (_walkTimer != null || _ending != null) return;
    final queue = Queue<(int, int)>()..add(_start);
    final from = <(int, int), (int, int)?>{_start: null};
    (int, int)? end;
    while (queue.isNotEmpty) {
      final cell = queue.removeFirst();
      final (x, y) = cell;
      final tile = _land[y][x];
      if (tile == 'A' || tile == 'B') {
        end = cell;
        break;
      }
      for (final at in [(x + 1, y), (x, y - 1), (x, y + 1), (x - 1, y)]) {
        final (nx, ny) = at;
        if (ny >= 0 &&
            ny < _land.length &&
            nx >= 0 &&
            nx < _land[ny].length &&
            !from.containsKey(at) &&
            (_land[ny][nx] != '.' || _bridges.contains(at))) {
          from[at] = cell;
          queue.add(at);
        }
      }
    }
    if (end == null) {
      setState(() => _message = '还没接到灯下或湖边。桥板只能连接上下左右。');
      return;
    }

    final reversed = <(int, int)>[];
    for ((int, int)? at = end; at != null; at = from[at]) {
      reversed.add(at);
    }
    final destination = _land[end.$2][end.$1] == 'A'
        ? _Island.lantern
        : _Island.shore;
    unawaited(AudioService.instance.click());
    setState(() {
      _walk = reversed.reversed.toList(growable: false);
      _step = 0;
      _message = '跟着歌的节拍，去看看桥的那一头。';
      _walkTimer = Timer.periodic(_beat, (timer) {
        setState(() {
          _step++;
          if (_step == _walk.length - 1) {
            timer.cancel();
            _walkTimer = null;
            _ending = destination;
            _message = null;
            unawaited(AudioService.instance.win());
          }
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme;
    final current = _walk.isEmpty ? _start : _walk[_step];
    final travelled = _walk.take(_step + 1).toSet();
    final locked = _walkTimer != null || _ending != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Lost · 夜路搭桥')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final compact = size.maxWidth < 610;
            final pitch = compact
                ? ((size.maxWidth - 32) / 7).clamp(38.0, 54.0)
                : ((size.maxHeight - 24) / 5).clamp(38.0, 56.0);
            final tiles = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var y = 0; y < _land.length; y++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var x = 0; x < _land[y].length; x++)
                        _cell(
                          at: (x, y),
                          edge: pitch,
                          travelled: travelled.contains((x, y)),
                          locked: locked,
                        ),
                    ],
                  ),
              ],
            );
            final board = SizedBox(
              width: _land.first.length * pitch,
              height: _land.length * pitch,
              child: Stack(
                children: [
                  tiles,
                  AnimatedPositioned(
                    key: const ValueKey('lost-traveller'),
                    duration: _walk.isEmpty
                        ? Duration.zero
                        : Duration(
                            milliseconds: (_beat.inMilliseconds * .82).round(),
                          ),
                    curve: Curves.easeInOutSine,
                    left: current.$1 * pitch,
                    top: current.$2 * pitch,
                    width: pitch,
                    height: pitch,
                    child: IgnorePointer(
                      child: Center(
                        child: Image.asset(
                          LumeiArt.asset,
                          height: pitch * .84,
                          excludeFromSemantics: true,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.favorite,
                            color: MacaronColors.rose,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
            final controls = ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: compact
                    ? 282
                    : (size.maxWidth - 48 - 7 * pitch).clamp(0.0, 282.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('回家的路，不只一条', style: title.titleLarge),
                  const SizedBox(height: 8),
                  const Text('点水面放桥板，再点收回。用三块桥板连到灯下或湖边。'),
                  const SizedBox(height: 10),
                  Text(
                    '桥板剩 ${_budget - _bridges.length} / $_budget',
                    style: title.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_ending case final ending?)
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CustomPaint(
                              key: ValueKey('lost-vignette-${ending.name}'),
                              painter: _EndLandscape(ending),
                              child: const SizedBox(
                                width: double.infinity,
                                height: 66,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${ending.label} · ${ending.story}',
                            key: const ValueKey('lost-ending'),
                          ),
                        ],
                      ),
                    )
                  else
                    Semantics(
                      liveRegion: true,
                      child: Text(_message ?? '没有倒计时，可以慢慢搭。'),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (_ending == null)
                        FilledButton(
                          onPressed: locked ? null : _followBridge,
                          child: const Text('走这条路'),
                        ),
                      TextButton(
                        onPressed:
                            _walkTimer != null ||
                                (_bridges.isEmpty && _message == null)
                            ? null
                            : () => setState(() {
                                _bridges.clear();
                                _walk = const [];
                                _step = 0;
                                _ending = null;
                                _message = null;
                              }),
                        child: Text(_ending == null ? '重搭' : '试试另一条路'),
                      ),
                    ],
                  ),
                ],
              ),
            );
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: compact
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [board, const SizedBox(height: 16), controls],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [board, const SizedBox(width: 24), controls],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _cell({
    required (int, int) at,
    required double edge,
    required bool travelled,
    required bool locked,
  }) {
    final (x, y) = at;
    final tile = _land[y][x];
    final water = tile == '.';
    final bridged = _bridges.contains(at);
    final label = switch (tile) {
      'A' => '灯下',
      'B' => '湖边',
      'S' => '起点',
      '#' => '落脚石',
      _ => bridged ? '收回桥板' : '铺桥',
    };
    final color = switch (tile) {
      'A' => MacaronColors.lemon,
      'B' => MacaronColors.mint,
      'S' || '#' => MacaronColors.lilac,
      _ => bridged ? const Color(0xFFDEA994) : const Color(0xFFDBE3F3),
    };
    final icon = switch (tile) {
      'A' => Icons.light_outlined,
      'B' => Icons.nights_stay_outlined,
      'S' => Icons.home_outlined,
      '#' => Icons.circle,
      _ => bridged ? Icons.drag_handle_rounded : Icons.waves_rounded,
    };
    return Semantics(
      label: '$label，第 ${y + 1} 行第 ${x + 1} 列',
      button: water,
      child: SizedBox.square(
        dimension: edge,
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: travelled ? MacaronColors.rose : Colors.transparent,
                width: 2,
              ),
            ),
            child: InkWell(
              key: ValueKey('lost-$x-$y'),
              borderRadius: BorderRadius.circular(10),
              onTap: water && !locked ? () => _place(at) : null,
              child: Center(
                child: Icon(
                  icon,
                  size: edge * (tile == '#' ? .18 : .38),
                  color: MacaronColors.cocoa.withValues(
                    alpha: water && !bridged ? .37 : .85,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EndLandscape extends CustomPainter {
  const _EndLandscape(this.ending);

  final _Island ending;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shore = ending == _Island.shore;
    final rect = Offset.zero & size;
    final sky = shore
        ? const [Color(0xff263452), Color(0xff7995a3)]
        : const [Color(0xff503b55), Color(0xffc77b70)];
    final light = shore ? const Color(0xffedebd7) : const Color(0xffffd495);
    final fill = Paint();
    canvas.drawRect(
      rect,
      fill
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(rect),
    );
    fill.shader = null;
    final hill = Path()
      ..moveTo(0, h * .69)
      ..quadraticBezierTo(w * .19, h * .20, w * .45, h * .68)
      ..quadraticBezierTo(w * .72, h * .42, w, h * .63)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      hill,
      fill..color = shore ? const Color(0xff334b65) : const Color(0xff574152),
    );
    if (shore) {
      canvas.drawCircle(Offset(w * .70, h * .25), h * .11, fill..color = light);
      for (var n = 0; n < 5; n++) {
        final y = h * (.66 + n * .065);
        final mid = w * (.70 + (n.isEven ? .018 : -.019));
        final span = w * (.036 + n * .011);
        canvas.drawLine(
          Offset(mid - span, y),
          Offset(mid + span, y),
          fill
            ..color = light.withValues(alpha: .62 - n * .08)
            ..strokeWidth = 1.1,
        );
      }
    } else {
      final x = w * .64;
      final y = h * .52;
      final glow = Rect.fromCircle(center: Offset(x, y), radius: h * .44);
      canvas.drawOval(
        glow,
        fill
          ..shader = RadialGradient(
            colors: [light.withValues(alpha: .64), light.withValues(alpha: 0)],
          ).createShader(glow),
      );
      fill.shader = null;
      canvas.drawLine(
        Offset(x + h * .12, y - h * .2),
        Offset(x + h * .12, h * .94),
        fill
          ..color = const Color(0xff3b2b3b)
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        Offset(x + h * .12, y - h * .2),
        Offset(x, y - h * .2),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y),
            width: h * .16,
            height: h * .25,
          ),
          const Radius.circular(2),
        ),
        fill..color = light,
      );
    }
  }

  @override
  bool shouldRepaint(_EndLandscape oldDelegate) => ending != oldDelegate.ending;
}
