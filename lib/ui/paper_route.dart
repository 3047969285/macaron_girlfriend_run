import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

enum MarkKind { leftHeart, rightHeart, star, ink }

class FlightMark {
  FlightMark(this.kind, double x, double y) : home = Offset(x, y);
  final MarkKind kind;
  final Offset home;
  late Offset at = home;
  bool taken = false;
}

/// 坐标相对可飞行区域归一化，横竖屏切换保留航线。落笔前后都能手动接管。
class PaperRoute extends ChangeNotifier {
  PaperRoute(this.world, this.level) {
    reset();
  }

  final int world, level;
  late final _song = SongWorldTheme.forWorld(world);

  String get trick => switch (_song) {
    SongWorldTheme.firstLove => '翻过水面，接住另一半心',
    SongWorldTheme.whiteHorse => '中段会加速，提前转弯',
    SongWorldTheme.reflection => '水中的倒影也能摘星',
    SongWorldTheme.quietLove => '贴着水面飞，吸引附近的星',
    SongWorldTheme.dawn => '翻面让时间短暂放慢',
    SongWorldTheme.lost => '撞墨时可用一颗星护住半心',
  };

  final marks = <FlightMark>[];
  final path = <Offset>[];
  final trail = <Offset>[];
  late Offset bird;
  double clock = 0;
  double flash = 0;
  bool hurt = false;
  bool flying = false;
  bool finished = false;
  int hearts = 0;
  int stars = 0;
  bool get paired => hearts == 2;
  bool get perfect => paired && stars == 3;
  bool _inverted = false;
  int _segment = 1;
  int _steer = 0;
  double? _manual;
  double _lastSample = 0;
  double _travel = 0;
  double _slowLeft = 0;
  double get duration => 7.2 - world * .32 - level * .07;

  void reset() {
    path.clear();
    trail.clear();
    marks.clear();
    _placeMarks();
    bird = Offset(.07, marks.first.at.dy);
    path.add(bird);
    _lastSample = _travel = _slowLeft = clock = flash = 0;
    hurt = flying = finished = _inverted = false;
    hearts = stars = _steer = 0;
    _manual = null;
    _segment = 1;
    notifyListeners();
  }

  void _placeMarks() {
    final swap = (world + level).isOdd;
    final h = .30 + ((level * 3 + world) % 5) * .027;
    final v = .70 - ((level * 2 + world) % 4) * .034;
    double band(double y) => swap ? 1 - y : y;
    marks.addAll([
      FlightMark(MarkKind.leftHeart, .29, band(h)),
      FlightMark(MarkKind.rightHeart, .74, band(v)),
      FlightMark(MarkKind.star, .17, band(.38)),
      FlightMark(MarkKind.star, .50, band(level.isEven ? .66 : .31)),
      FlightMark(MarkKind.star, .88, band(.34)),
      FlightMark(MarkKind.ink, .42, band(.26)),
      if (level > 0 || world > 0) FlightMark(MarkKind.ink, .61, band(.76)),
      if (level > 5) FlightMark(MarkKind.ink, .82, band(.49)),
    ]);
  }

  /// 往回画可以擦除未起飞的后半段，采样距离限制了路径大小。
  void draw(Offset point) {
    if (finished) return;
    final y = point.dy.clamp(.10, .90);
    if (flying) {
      _manual = y;
      return;
    }
    final x = point.dx.clamp(bird.dx, .96);
    while (path.length > 1 && x - path.last.dx < .004) {
      path.removeLast();
    }
    if (x - path.last.dx >= .004) path.add(Offset(x, y));
    notifyListeners();
  }

  void launch() {
    if (finished || flying) return;
    flying = true;
    notifyListeners();
  }

  void steer(int direction) {
    _steer = direction;
    if (direction != 0) launch();
  }

  void flip() {
    if (finished) return;
    launch();
    if (_manual != null) {
      _manual = 1 - _manual!;
    } else {
      _inverted = !_inverted;
    }
    _steer = 0;
    if (_song == SongWorldTheme.dawn) _slowLeft = .8;
    notifyListeners();
  }

  double _target(double x, double dt) {
    if (_steer != 0) {
      _manual = ((_manual ?? bird.dy) + _steer * .72 * dt).clamp(.1, .9);
    }
    if (_manual != null) return _manual!;
    while (_segment < path.length && path[_segment].dx < x) {
      _segment++;
    }
    final start = path[_segment - 1];
    var y = start.dy;
    if (_segment < path.length) {
      final end = path[_segment];
      y += (end.dy - start.dy) * (x - start.dx) / (end.dx - start.dx);
    }
    return _inverted ? 1 - y : y;
  }

  void advance(double seconds) {
    if (finished || seconds <= 0) return;
    final dt = seconds.clamp(0.0, .05);
    // 翻面时让前进和墨团一起慢下来，保留上下操控速度，方便临时修正。
    final slowed = math.min(dt, _slowLeft);
    _slowLeft -= slowed;
    final elapsed = dt - slowed * .6;
    clock += elapsed;
    flash = math.max(0, flash - dt * 2.8);
    if (flying) {
      _travel += elapsed;
      final step = (_travel / duration).clamp(0.0, 1.0);
      final x = .07 + _distance(step) * .89;
      final dy = (_target(x, dt) - bird.dy).clamp(-dt * 2.3, dt * 2.3);
      bird = Offset(x, bird.dy + dy);
      if (clock - _lastSample >= .02) {
        _lastSample = clock;
        if (trail.length == 36) trail.removeAt(0);
        trail.add(bird);
      }
      if (step >= 1) {
        finished = true;
        flying = false;
      }
    }
    for (final mark in marks) {
      if (mark.taken) continue;
      _drift(mark);
      if (flying) _touch(mark);
    }
    notifyListeners();
  }

  // 白马起跑与收缰稍缓，中段疾驰。同一时刻的位置不随帧率变化。
  double _distance(double progress) {
    if (_song != SongWorldTheme.whiteHorse) return progress;
    return progress - .075 * math.sin(2 * math.pi * progress);
  }

  // 关卡越深，风、列车和时间都会改变拦截点。收齐两半心仍可放弃星光直接飞回。
  void _drift(FlightMark mark) {
    if (mark.kind == MarkKind.ink) {
      final wave = math.sin(clock * 2.3 + mark.home.dx * 22);
      mark.at = mark.home.translate(0, wave * (.022 + .009 * world));
    } else if (mark.kind == MarkKind.star && world > 0) {
      final wave = math.sin(clock * 1.8 + mark.home.dx * 16);
      final star = mark.home.translate(.015 * wave, .055 * wave);
      mark.at = flying && _song == SongWorldTheme.quietLove
          ? _drawStarCloser(star)
          : star;
    }
  }

  Offset _drawStarCloser(Offset star) {
    final gap = (bird.dy - .5).abs();
    final dx = (bird.dx - star.dx).abs();
    if (gap >= .08 || dx >= .14 || (star.dy - bird.dy).abs() > .27) {
      return star;
    }
    final pull = (1 - gap / .08) * (1 - dx / .14);
    return Offset.lerp(star, bird, pull)!;
  }

  void _touch(FlightMark mark) {
    final delta = mark.at - bird;
    final radius = mark.kind == MarkKind.ink ? .052 : .079;
    if (delta.dx.abs() > radius * .50) return;
    final mirror =
        mark.kind == MarkKind.star && _song == SongWorldTheme.reflection;
    final dy = mirror
        ? math.min(delta.dy.abs(), (mark.at.dy + bird.dy - 1).abs())
        : delta.dy.abs();
    if (dy > radius) return;
    flash = 1;
    mark.taken = true;
    hurt = false;
    switch (mark.kind) {
      case MarkKind.leftHeart || MarkKind.rightHeart:
        hearts++;
      case MarkKind.star:
        stars++;
      case MarkKind.ink:
        if (_song == SongWorldTheme.lost && stars > 0 && hearts > 0) {
          stars--;
          return;
        }
        hurt = true;
        hearts = math.max(0, hearts - 1);
    }
  }
}
