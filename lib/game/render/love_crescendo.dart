import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';
import 'package:macaron_girlfriend_run/game/render/winter_lights.dart';

typedef _Stitch = ({Offset p, Offset normal});

/// 起舞时的丝带沿螺旋上升，施放时在镜头内会合成心。
class LoveCrescendo {
  LoveCrescendo(PlayerRole role) : silk = LoveSilk(role);

  final LoveSilk silk;
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final _arc = Path();
  final _thread = Path();
  final _edge = <Offset>[];
  static const _cream = LoveSilk.ivory;
  static const _gold = LoveSilk.champagne;
  static const _sides = [-1.0, 1.0];

  void dispose() {
    silk.dispose();
  }

  /// 脚下的光带随舞步明暗起伏，花瓣沿同一条轨道旋起。
  void dance(Canvas c, double phase) {
    final pulse = .5 + .5 * math.sin(phase * math.pi * 6);
    final open = _ease(phase * 4);
    c.save();
    c.translate(0, -10);
    c.scale(.43 + .57 * open);
    silk.halo(c, Offset.zero, 140, .64, aspect: .16);
    _arc.reset();
    _arc.addOval(const Rect.fromLTRB(-103, -13, 103, 13));
    _stroke.color = silk.color.withValues(alpha: .33 + .17 * pulse);
    c.drawPath(_arc, _stroke..strokeWidth = 8);
    _stroke.color = _cream;
    c.drawPath(_arc, _stroke..strokeWidth = 1.6);
    for (final side in _sides) {
      c.save();
      c.scale(side, 1);
      _spiral(c, phase);
      c.restore();
    }
    c.restore();
  }

  void _spiral(Canvas c, double phase) {
    _arc.reset();
    final spin = phase * math.pi * 2.3;
    for (var i = 0; i <= 38; i++) {
      final t = i / 38;
      final angle = spin + t * 5;
      final x = math.sin(angle) * (105 - 44 * t);
      final y = 15 * math.cos(angle) - 98 * t;
      if (i == 0) {
        _arc.moveTo(x, y);
      } else {
        _arc.lineTo(x, y);
      }
      if (i == 38) {
        silk.glint(c, Offset(x, y), 5 + 5 * t, .85);
        WinterLights.snowflake(c, Offset(x, y), 12, spin, .91);
      }
      final drift = (phase * .91 + i * .37) % 1;
      final at = Offset(x + 14 * math.cos(i * 7), y - 32 * drift);
      if (i % 16 == 0) {
        silk.petal(c, at, 9, angle, math.sin(i + phase), .95);
      } else {
        c.drawCircle(
          at,
          1.85 * math.sin(drift * math.pi),
          _fill..color = _gold,
        );
      }
    }
    _stroke.color = silk.color.withValues(alpha: .32);
    c.drawPath(_arc, _stroke..strokeWidth = 7.5);
    _stroke.color = _cream;
    c.drawPath(_arc, _stroke..strokeWidth = 1.66);
  }

  // 左右两笔走不同的弧线。尾梢交叠后渐隐，顶端的交点留给最后一束光。
  static const _steps = 96;
  static final _left = _sample(
    Path()
      ..moveTo(91, 206)
      ..cubicTo(19, 208, -24, 153, -86, 128)
      ..cubicTo(-207, 76, -299, 43, -306, -61)
      ..cubicTo(-315, -216, -113, -225, 6, -94),
  );
  static final _right = _sample(
    Path()
      ..moveTo(-39, 213)
      ..cubicTo(43, 122, 271, 85, 306, -62)
      ..cubicTo(342, -218, 151, -247, 6, -94),
  );

  static List<_Stitch> _sample(Path path) {
    final curve = path.computeMetrics().first;
    return List.generate(_steps + 1, (i) {
      final t = curve.getTangentForOffset(curve.length * i / _steps)!;
      return (p: t.position, normal: Offset(-t.vector.dy, t.vector.dx));
    });
  }

  static double _ease(double t) {
    final f = t.clamp(0.0, 1.0);
    return f * f * (3 - 2 * f);
  }

  void paintFinale(Canvas c, Rect view, double seconds) {
    if (view.isEmpty ||
        !view.isFinite ||
        !seconds.isFinite ||
        seconds <= 0 ||
        seconds >= 2.55) {
      return;
    }
    final width = math.min(view.width * .702, view.height * 1.44);
    final height = math.min(view.height * .64, width * .84);
    final sx = width / 618;
    final sy = height / 386;
    final frame = Size(view.width / sx, view.height / sy);
    c.save();
    c.translate(view.left, view.top);
    c.clipRect(Offset.zero & view.size);
    c.translate(view.width * .5, view.height * .428);
    c.scale(sx, sy);
    _weave(c, _left, seconds, -1, frame);
    _weave(c, _right, seconds, 1, frame);
    final after = seconds - LovePower.bloomTime;
    final open = _ease((after + .4) * 2.5);
    final drift = _ease((after - .2) * 2.1);
    if (open > 0) _crystal(c, after);
    silk.bloom(c, _left.last.p, 23, open, drift);
    if (open > 0) {
      silk.bloom(c, _left[54].p, 15, open, drift);
      silk.bloom(c, _right[64].p, 13, open, drift);
      final shine = _ease((after + .22) * 4.6) * _ease((.36 - after) * 2.8);
      silk.glint(c, _left.last.p, 31 * shine, .78 * shine);
    }
    c.restore();
  }

  // 纸心缝合时结晶。花开的一拍，六束星光沿着冰晶的分枝分离。
  void _crystal(Canvas c, double after) {
    final form = _ease((after + .4) * 2.5);
    final scatter = _ease(after / .81);
    final alpha = form * (1 - scatter);
    if (alpha < .01) return;
    final knot = _left.last.p;
    final r = 50 * form + 42 * scatter;
    final angle = .52 + .48 * after;
    WinterLights.glow(c, knot, 1.6 * r, .56 * alpha);
    WinterLights.snowflake(c, knot, r, angle, alpha);
    for (var i = 0; i < 6; i++) {
      final a = angle + math.pi * i / 3;
      final point = knot + Offset.fromDirection(a, r + 26 * scatter);
      WinterLights.glint(c, point, 9 * form, alpha);
      WinterLights.snowflake(c, point, 13 * scatter, a + scatter * 3, alpha);
      final glimmer = knot + Offset.fromDirection(a + math.pi / 6, .77 * r);
      silk.glint(c, glimmer, 5 * form, .89 * alpha);
    }
  }

  /// 前两拍引出丝线，第三拍在花心会合。最后一个字响起后从尾梢开始松散。
  void _weave(Canvas c, List<_Stitch> line, double t, double side, Size frame) {
    final delay = side < 0 ? .02 : .13;
    final head = _ease((t - delay) / .97);
    if (head <= 0) return;
    final tail = _ease((t - LovePower.bloomTime - .18 + .06 * side) / .74);
    final first = _steps * tail;
    final end = _steps * head;
    final alpha = _ease(t * 5) * _ease((2.14 - t) * 2.5);
    if (end - first >= 1 && alpha > .01) {
      _veil(c, line, first, end, t, alpha);
      if (t < 1.2) {
        final tip = _tipAt(line, end);
        silk.glint(c, tip, 16, alpha * _ease((1.2 - t) * 4));
      }
    }
    _dust(c, line, t, side, head);
    _blossoms(c, line, t, side, frame);
  }

  // 高刷屏上光点可走半个采样间隔，避免按整段移动造成顿挫。
  Offset _tipAt(List<_Stitch> line, double position) {
    final nearest = position.floor();
    if (nearest == _steps) return line.last.p;
    return Offset.lerp(
      line[nearest].p,
      line[nearest + 1].p,
      position - nearest,
    )!;
  }

  /// 以弧长的法线控制丝带的宽窄。光沿折面流动，核心亮线不做等距描边。
  void _veil(
    Canvas c,
    List<_Stitch> line,
    double start,
    double end,
    double t,
    double alpha,
  ) {
    _arc.reset();
    _thread.reset();
    _edge.clear();
    final first = start.floor(), last = end.ceil();
    for (var i = first; i <= last; i++) {
      final u = i / _steps;
      final fade = math.min(i - start, end - i).clamp(0.0, 9.0) / 9;
      final fold = math.sin(u * 11 + t * 2.65);
      final knot = line[i];
      final p = i == first
          ? _tipAt(line, start)
          : i == last
          ? _tipAt(line, end)
          : knot.p + knot.normal * (4.2 * fold * fade);
      final width = (.8 + 11.7 * fold.abs()) * fade;
      final outer = p + knot.normal * width;
      if (i == first) {
        _arc.moveTo(outer.dx, outer.dy);
        _thread.moveTo(p.dx, p.dy);
      } else {
        _arc.lineTo(outer.dx, outer.dy);
        _thread.lineTo(p.dx, p.dy);
      }
      _edge.add(p - knot.normal * (width * .55));
    }
    for (final p in _edge.reversed) {
      _arc.lineTo(p.dx, p.dy);
    }
    _arc.close();
    silk.ribbon(c, _arc, .49 * alpha);
    _stroke.color = silk.color.withValues(alpha: alpha * .13);
    c.drawPath(_thread, _stroke..strokeWidth = 12);
    _stroke.color = _gold.withValues(alpha: alpha * .52);
    c.drawPath(_thread, _stroke..strokeWidth = 3.4);
    _stroke.color = _cream.withValues(alpha: alpha);
    c.drawPath(_thread, _stroke..strokeWidth = 1.25);
  }

  void _dust(Canvas c, List<_Stitch> line, double t, double side, double head) {
    final fade = _ease((2.46 - t) * 2.1);
    for (var i = 0; i < 44; i++) {
      final u = (i * .618 + .26 * side) % 1;
      if (u > head) continue;
      final seed = i * 3.976 + side * 3.3;
      final pulse = .5 + .5 * math.sin(t * 5 + seed);
      final release = math.max(0.0, t - LovePower.bloomTime - u * .42);
      final across = 6 + 20 * math.pow(math.sin(seed), 6);
      final anchor = line[(u * _steps).floor()];
      final point =
          anchor.p +
          anchor.normal * (across * math.sin(seed * 3 + t * .65)) +
          Offset(
            -57 * release + 27 * release * math.cos(seed),
            -90 * release * math.sin(seed),
          );
      final a = (.36 + .64 * pulse) * fade;
      if (i % 11 == 1) {
        WinterLights.snowflake(c, point, 5 + 5 * pulse, t + seed, a);
      } else if (i % 13 == 0) {
        silk.glint(c, point, 3 + 6 * pulse, a);
      } else if (i % 8 == 0) {
        silk.halo(c, point, 11 + 19 * pulse, a * .72);
      } else {
        _fill.color = (i.isEven ? _cream : _gold).withValues(alpha: a);
        c.drawCircle(point, .65 + 1.3 * pulse, _fill);
      }
    }
  }

  void _blossoms(
    Canvas c,
    List<_Stitch> line,
    double t,
    double side,
    Size frame,
  ) {
    final fade = _ease((2.55 - t) * 2.1);
    for (var i = 0; i < 14; i++) {
      final u = (.113 + i * .382 + side * .047) % 1;
      final born = .22 + .83 * u - .04 * side;
      if (t <= born) continue;
      final seed = 17.75 * i + side;
      final depth = .5 + .5 * math.cos(i * 4.23);
      final drift = math.max(0.0, t - LovePower.bloomTime - .21 * u);
      final age = t - born;
      final origin = line[(u * _steps).floor()];
      final wind = side * frame.width * (.14 + .24 * depth);
      final lift = (105 + 190 * depth) * math.cos(seed * 3);
      final dx = (wind - frame.width * .057) * drift + 9 * math.sin(seed + age);
      final dy = lift * drift + frame.height * .46 * drift * drift;
      final start =
          origin.p +
          origin.normal * ((11 + depth * 24) * math.sin(seed * 3.7 + age * .8));
      final point = start.translate(dx, dy);
      // 宽屏的题字更接近下方花枝，掠过字面的花瓣在接近时逐渐虚化。
      final dxText = (point.dx.abs() / frame.width - .15) / .052;
      final dyText = ((point.dy / frame.height - .092).abs() - .056) / .045;
      final alpha = _ease(age * 4) * fade * _ease(math.max(dxText, dyText));
      final size = (4.1 + 9.8 * depth) * (1 + drift * .53);
      final turn = seed + .56 * age + 1.3 * drift * side;
      if (i % 7 == 1) {
        final glimmer = _ease(drift * 4) * alpha;
        silk.halo(c, point, 51, .6 * glimmer);
      }
      if (i % 5 == 0) silk.halo(c, point, size * 2.3, alpha * .46);
      silk.petal(c, point, size, turn, math.sin(seed + 2 * age), alpha);
    }
  }
}
