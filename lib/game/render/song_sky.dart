import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/santa_art.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

part 'paper_duet.dart';
part 'song_sky_art.dart';

/// 整片天空跟随镜头，飞行轨迹只由游戏时钟决定。沿用街景天气的 540 高度坐标。
class SongSky {
  SongSky(int worldIndex, {int? levelIndex})
    : _theme = SongWorldTheme.forWorld(worldIndex),
      _winterVisit = worldIndex == 1 && (levelIndex == 4 || levelIndex == 9);

  final SongWorldTheme _theme;
  final bool _winterVisit;
  SantaSleigh? _sleigh;
  static const _crossing = 6.4;
  late final _art = _SkyArt(_theme);
  PaperDuet? _birds;
  final _ribbon = Path();
  final _ink = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  bool _disposed = false;
  bool _painted = false;
  double _time = 0;
  double _energy = 0;

  static const _ivory = Color(0xfffff9db);
  static const _amber = Color(0xffffc153);
  static const _inkBlue = Color(0xff28476c);
  static const _rose = Color(0xffd3456d);
  static const _styles = [
    (_rose, _amber),
    (Color(0xffc83840), Color(0xffffbe38)),
    (Color(0xff127d9f), Color(0xff98fafa)),
    (Color(0xffb567ed), Color(0xffffcefb)),
    (Color(0xffed8246), _amber),
    (_inkBlue, Color(0xff8fdafa)),
  ];

  late final _shade = _styles[_theme.index].$1;
  late final _light = _styles[_theme.index].$2;
  late final _glow = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [_ivory, _light, _light.withValues(alpha: 0)],
      const [0, .16, 1],
    );

  late final _streamers = [
    for (final color in [_light, _shade, _ivory])
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..shader = Gradient.linear(
          const Offset(-179, 0),
          const Offset(-11, 0),
          [color.withValues(alpha: 0), color, color],
          const [0, .39, 1],
        ),
  ];

  static final _star = Path()
    ..moveTo(0, -1.45)
    ..quadraticBezierTo(.09, -.07, 1, 0)
    ..quadraticBezierTo(.09, .07, 0, 1.45)
    ..quadraticBezierTo(-.09, .07, -1, 0)
    ..quadraticBezierTo(-.09, -.07, 0, -1.45);
  static final _petal = Path()
    ..moveTo(-6, 0)
    ..cubicTo(-3, -5, 7, -5, 5, -1)
    ..cubicTo(9, 4, -2, 5, -6, 0);

  void paint(Canvas canvas, Rect view, double seconds, double energy) {
    if (_disposed ||
        view.isEmpty ||
        !view.isFinite ||
        !seconds.isFinite ||
        !energy.isFinite) {
      return;
    }
    final scale = view.height / 540;
    final width = view.width / scale;
    if (scale <= 0 || !width.isFinite) return;
    _painted = true;
    _time = seconds % 100000;
    _energy = energy.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(view.left, view.top);
    canvas.scale(scale);
    // 留出歌词、状态栏和下半屏操作区。构图按短边缩放，转屏时不改变相位。
    canvas.clipRect(Rect.fromLTWH(0, 70, width, 196));
    // 平安夜的车窗和雪峰各经过一趟雪橇。驶离后灯笼才接着升起。
    if (_winterVisit && seconds >= 0 && seconds < _crossing) {
      _winterSky(canvas, width, seconds / _crossing);
      canvas.restore();
      return;
    }
    final pan = math.sin(view.left * .0015);
    final x = width * (.61 + .16 * math.sin(_time * .38) - .04 * pan);
    canvas.translate(x, 131 + 7 * math.sin(_time * .61));
    final fit = math.min(1.0, width / 530);
    canvas.scale(fit);
    if (_winterVisit && seconds >= _crossing && seconds < _crossing + .8) {
      canvas.scale(((seconds - _crossing) / .8).clamp(.001, 1.0));
    }
    switch (_theme) {
      case SongWorldTheme.dawn:
        _sunrise(canvas);
        _passingBirds(canvas, together: true);
      case SongWorldTheme.lost:
        _constellation(canvas);
        _passingBirds(canvas, together: false);
      default:
        _duet(canvas);
    }
    canvas.restore();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (!_painted) return;
    _glow.shader?.dispose();
    if (_theme != SongWorldTheme.dawn && _theme != SongWorldTheme.lost) {
      for (final paint in _streamers) {
        paint.shader?.dispose();
      }
    }
    _art.dispose();
    _birds?.dispose();
    _sleigh?.dispose();
  }

  void _winterSky(Canvas c, double width, double t) {
    final arch = math.sin(math.pi * t);
    final size = math.min(1.0, width / 540) * (.56 + .44 * arch);
    final x = -166 + (width + 348) * t;
    // 离开时压低一点，让鹿角从手机右上角的操作键下方经过。
    final descent = 23 * ((t - .52) / .20).clamp(0.0, 1.0);
    c.translate(x, 201 - 31 * arch + descent + 3 * math.sin(_time * 3));
    c.scale(size);
    c.rotate(-.10 * math.cos(t * math.pi));
    _halo(c, const Offset(0, 12), 94, .23);
    final wind = math.sin(_time * 3);
    final tip = Offset(-283, 70 + 14 * wind);
    const runner = Offset(-48, 56);
    for (final side in const [-1.0, 1.0]) {
      final tail = tip.translate(5, 16 * side);
      final bow = (15 + 7 * wind) * side;
      final mid = (runner + tail) * .5;
      _ribbon
        ..reset()
        ..moveTo(runner.dx, runner.dy)
        ..quadraticBezierTo(mid.dx, mid.dy + 2 * bow, tail.dx, tail.dy);
      _line
        ..color = (side < 0 ? _amber : _ivory).withValues(alpha: .5)
        ..strokeWidth = 1.35;
      c.drawPath(_ribbon, _line);
      for (var i = 0; i < 8; i++) {
        final drift = (i / 8 + _time * .54) % 1;
        final p = WinterLights.cable(runner, tail, bow, drift);
        final light = math.sin(drift * math.pi);
        if (i % 3 == 0) {
          WinterLights.snowflake(c, p, 8 * light, drift * 4, light);
        } else {
          WinterLights.glint(c, p, 6 * light, light);
        }
      }
    }
    (_sleigh ??= SantaSleigh()).paint(c, _time, t);
  }

  // 晨钟下双鸟结伴出发，夜里只留一只寻灯。每次飞越后给原来的天幕留一段空白。
  void _passingBirds(Canvas c, {required bool together}) {
    final progress = (_time % (together ? 18 : 21)) / 9;
    if (progress <= 0 || progress >= 1) return;
    final size = math.min(1.0, 6 * math.min(progress, 1 - progress));
    final x = together ? -280 + 473 * progress : -298 + 285 * progress;
    final y = together
        ? 92 - 8 * math.sin(progress * math.pi)
        : 105 - 61 * progress * progress;
    (_birds ??= PaperDuet()).paint(
      c,
      Offset(x, y),
      _time,
      scale: size * (.76 + .06 * _energy),
      paired: together,
      rising: !together,
    );
  }

  void _halo(Canvas c, Offset at, double size, double opacity) {
    if (size < .01) return;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(size);
    c.drawCircle(
      Offset.zero,
      1,
      _glow..color = _ivory.withValues(alpha: opacity),
    );
    c.restore();
  }

  void _glint(Canvas c, Offset at, double radius) {
    if (radius < .01) return;
    _halo(c, at, radius * 2.6, .55);
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(radius);
    c.drawPath(
      _star,
      _line
        ..strokeWidth = .32
        ..color = _shade.withValues(alpha: .74),
    );
    c.drawPath(_star, _ink..color = _ivory);
    c.restore();
  }

  void _duet(Canvas c) {
    final mirrored = _theme == SongWorldTheme.reflection;
    final lantern = _theme == SongWorldTheme.whiteHorse;
    for (final side in const [-1.0, 1.0]) {
      final phase = _time * 1.12 + side * 1.3;
      final drift = 11 * math.cos(phase * .72);
      final x = side * (55 + drift);
      final y = side * (lantern ? 15 : 10) + 15 * math.sin(phase);
      c.save();
      c.translate(x, y);
      if (mirrored && side < 0) c.scale(-1, 1);
      c.scale((side < 0 ? .79 : 1) + _energy * .13);
      if (mirrored) _ripples(c, phase);

      _wind(c, phase, side);
      _halo(c, Offset.zero, 29 + _energy * 14, .33 + .17 * _energy);
      c.scale(1.2);
      _art.emblem(c, _time + side, side < 0);
      c.restore();
    }
  }

  void _ripples(Canvas c, double phase) {
    for (var i = 0; i < 3; i++) {
      final u = (_time * .68 + i / 3 + phase * .05) % 1;
      final oval = Rect.fromCenter(
        center: const Offset(0, 17),
        width: 35 + 136 * u,
        height: 7 + 18 * u,
      );
      _line
        ..color = _light.withValues(alpha: .84 * math.sin(u * math.pi))
        ..strokeWidth = 2 - u;
      c.drawArc(oval, .1, 3, false, _line);
    }
  }

  /// 用同一条曲线同时给丝带和花瓣取位置。两束飞光相互交错，尾端逐渐消散。
  Offset _wake(double u, double phase, double side) {
    final wave = math.sin(phase + 7 * u);
    final rise = _theme == SongWorldTheme.whiteHorse ? 11 * u : 0;
    return Offset(
      -11 - 168 * u,
      rise + u * (13 * wave + 6 * side * math.cos(phase - 4 * u)),
    );
  }

  void _wind(Canvas c, double phase, double side) {
    _ribbon.reset();
    final start = _wake(0, phase, side);
    _ribbon.moveTo(start.dx, start.dy);
    for (var i = 1; i <= 28; i++) {
      final p = _wake(i / 28, phase, side);
      _ribbon.lineTo(p.dx, p.dy);
    }
    final lantern = _theme == SongWorldTheme.whiteHorse;
    final tint = _streamers[lantern || side < 0 ? 1 : 0];
    final strength = .72 + _energy * .27;
    c.save();
    c.scale(.77 + _energy * .23, 1);
    c.drawPath(
      _ribbon,
      tint
        ..strokeWidth = 12 * strength
        ..color = const Color(0x32ffffff),
    );
    c.drawPath(
      _ribbon,
      tint
        ..strokeWidth = (lantern ? 6 : 3.2) * strength
        ..color = const Color(0x83ffffff),
    );
    c.drawPath(_ribbon, _streamers.last..strokeWidth = 1.26 * strength);
    _dust(c, phase, side);
    c.restore();
  }

  void _dust(Canvas c, double phase, double side) {
    for (var i = 0; i < 6; i++) {
      final u = (i / 6 + _time * .24) % 1;
      final p = _wake(u, phase, side);
      final spin = phase * 2 + i * 7.43;
      final drift = math.sin(math.pi * u);
      final center = p.translate(0, math.cos(spin) * drift * 16);
      final size = drift * (.86 + _energy * .35);
      if (size < .01) continue;
      if (i % 5 == 0) {
        _glint(c, center, 3.4 * size);
      } else if (_theme == SongWorldTheme.firstLove && i.isOdd) {
        _sakura(c, center, spin, size);
      } else {
        c.drawCircle(center, size * (1 + i % 3 * .56), _ink..color = _ivory);
      }
    }
  }

  static final _petalPink = Paint()..color = const Color(0xffff9db1);
  static final _petalEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = .8;

  static void _sakura(Canvas c, Offset at, double spin, double size) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(spin);
    c.scale(size, size * (.75 + .25 * math.cos(spin)));
    c.drawPath(_petal, _petalPink);
    c.drawPath(_petal, _petalEdge..color = _rose);
    c.drawLine(
      const Offset(-5, 0),
      const Offset(3, -1),
      _petalEdge..color = _ivory,
    );
    c.restore();
  }

  void _sunrise(Canvas c) {
    _halo(c, Offset.zero, 78 + 11 * _energy, .57);
    _art.sun(c, _time);
    for (var i = 0; i < 24; i++) {
      final angle = _time * .23 + i * math.pi / 12;
      final length = 9 + 7 * math.cos(_time * 3 + i * 1.3) + _energy * 15;
      final at = Offset.fromDirection(angle, 45);
      final tip = Offset.fromDirection(angle, 45 + length);
      c.drawLine(
        at,
        tip,
        _line
          ..color = _shade
          ..strokeWidth = 2.7,
      );
      c.drawLine(
        at,
        tip,
        _line
          ..color = _ivory
          ..strokeWidth = 1.28,
      );
      if (i % 4 == 0) _glint(c, tip, 4 + 2 * _energy);
    }
    for (final side in const [-1.0, 1.0]) {
      for (var i = 0; i < 14; i++) {
        final u = (_time * .24 + i * .357) % 1;
        final p = Offset(side * (49 + 169 * u), (i * 17 % 54) - 27.0);
        final glow = math.sin(math.pi * u);
        final end = p.translate(side * (16 + 19 * _energy) * glow, 0);
        c.drawLine(
          p,
          end,
          _line
            ..strokeWidth = i.isEven ? 1.65 : 2
            ..color = (i.isEven ? _ivory : _shade).withValues(alpha: glow),
        );
      }
    }
  }

  void _constellation(Canvas c) {
    Offset? last;
    for (var i = 0; i < 11; i++) {
      final phase = _time + i * 1.25;
      final point = Offset(
        (i - 6) * 43.0 + math.cos(phase * .47) * 7,
        29 * math.sin(i * 1.25) + 11 * math.cos(phase),
      );
      if (last != null) {
        _line
          ..color = const Color(0x918fdafa)
          ..strokeWidth = 1;
        c.drawLine(last, point, _line);
      }
      final pulse = (math.cos(phase * 2) + 1) / 2;
      if (i == 6) {
        _halo(c, point, 47 + 18 * _energy, .48);
        c.save();
        c.translate(point.dx, point.dy);
        c.scale(1.26);
        _art.beacon(c, _time);
        c.restore();
      } else {
        _glint(c, point, 3 + pulse * 4 + _energy * 3);
        final f = (_time * .29 + i * .28) % 1;
        final a = point.translate(17 * f, -41 * f);
        _halo(c, a, math.sin(f * math.pi) * 6, .66);
      }
      last = point;
    }
  }
}
