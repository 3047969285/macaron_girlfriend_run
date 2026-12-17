import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:macaron_girlfriend_run/game/render/light_ink.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';

/// 暗场在场景上、平台下。题字在前景，始终给角色、字幕和触控键留出位置。
class LoveFinale extends Component {
  LoveFinale(this.power) : super(priority: 98);

  final LovePower power;
  bool reduceMotion = false;
  static const _words = '恋语花散';
  // 三段配音都在钢琴前奏后开口，第二个字和第三个字之间有短暂停顿。
  static const _beats = [.23, .58, 1.04, 1.35];
  final _letters = <TextPainter>[];
  final _line = Path();
  final _rays = Path();
  final _wash = Paint();
  final _fade = Paint();
  final _dust = Paint();
  final _type = Paint();
  late final _ink = LightInk(power.game.role);

  bool get active =>
      power.stage == LoveStage.longing &&
      !power.game.player.dead &&
      !power.game.player.reachedGoal;

  // 轻柔模式直接呈现题字完成后的构图，保持原有技能和配音时长。
  double get _time => reduceMotion ? 1.61 : power.age;

  double _ease(double value) {
    final t = value.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  double get _light => _ease(_time * 4) * _ease((2.57 - _time) * 2);

  void paintBackdrop(Canvas c, Rect view) {
    if (!active || view.isEmpty || !view.isFinite) return;
    _wash.shader ??= Gradient.radial(
      const Offset(0, -.12),
      1.45,
      const [
        Color(0xaa2b173f),
        Color(0x92351d4e),
        Color(0x5e292049),
        Color(0x0a2d1738),
      ],
      const [0, .45, .72, 1],
    );
    c.save();
    c.translate(view.center.dx, view.center.dy);
    c.scale(view.width * .5, view.height * .5);
    c.drawRect(
      const Rect.fromLTRB(-1, -1, 1, 1),
      _wash..color = LightInk.ivory.withValues(alpha: _light),
    );
    c.restore();
    if (reduceMotion) return;
    _sunburst(c, view);
    if (_time < .86) _summon(c, view);
  }

  void _sunburst(Canvas c, Rect view) {
    final t = _time;
    final flash = math.exp(-math.pow((t - 1.58) * 4, 2));
    final unit = math.min(view.height, view.width * .75);
    c.save();
    c.translate(view.center.dx, view.top + view.height * .44);
    c.rotate(.15 * t);
    _rays.reset();
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18;
      final u = Offset(math.cos(a), math.sin(a));
      final r = unit * (.33 + .19 * math.cos(i * 39.4 + t) + .18 * flash);
      final p = u * r;
      final d = Offset(-u.dy, u.dx) * (r * .028);
      _rays.moveTo(u.dx * r * .19, u.dy * r * .19);
      _rays.lineTo(p.dx + d.dx, p.dy + d.dy);
      _rays.lineTo(p.dx - d.dx, p.dy - d.dy);
      _rays.close();
      _ink.spark(c, p, unit * (.006 + .009 * flash), _light * .85, a);
    }
    c.drawPath(
      _rays,
      _dust
        ..color = _ink.bright.withValues(alpha: _light * (.055 + flash * .15)),
    );
    c.restore();
  }

  void _summon(Canvas c, Rect view) {
    final p = power.game.player;
    final start = p.position.toOffset().translate(0, -p.hitHeight * .68);
    final end = Offset(view.center.dx, view.top + view.height * .34);
    final t = _time;
    final fade = _ease((.86 - t) * 4);
    for (final sign in const [-1.0, 1.0]) {
      final control = Offset(
        view.center.dx + view.width * sign * .55,
        view.top + view.height * .08,
      );
      Offset along(double f) =>
          start * ((1 - f) * (1 - f)) +
          control * (2 * f * (1 - f)) +
          end * (f * f);
      final head = _ease(t / .8);
      _line.reset();
      for (var i = 0; i <= 24; i++) {
        final point = along(math.max(0, head - .56 * (1 - i / 24)));
        if (i == 0) {
          _line.moveTo(point.dx, point.dy);
        } else {
          _line.lineTo(point.dx, point.dy);
        }
        if (i % 4 == 0) _ink.glow(c, point, i * .85, i / 24 * fade);
      }
      _ink.thread(c, _line, sign < 0 ? _ink.second : _ink.color, 3.8, fade);
      _ink.spark(c, along(head), 27, fade, t * 3);
    }
  }

  TextPainter _letter(String word) {
    _type.shader ??= Gradient.linear(
      Offset.zero,
      const Offset(0, 96),
      const [
        Color(0xffffcf73),
        Color(0xffffffff),
        Color(0xfffff4d3),
        Color(0xffffc465),
      ],
      const [0, .39, .62, 1],
    );
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: word,
        style: TextStyle(
          fontFamily: 'LetterSerif',
          fontWeight: FontWeight.w800,
          fontSize: 86,
          height: 1.1,
          foreground: _type,
          shadows: const [
            Shadow(
              color: Color(0xee521845),
              offset: Offset(0, 3),
              blurRadius: 3,
            ),
            Shadow(color: Color(0xcc401639), blurRadius: 14),
            Shadow(color: Color(0xffff7e93), blurRadius: 24),
          ],
        ),
      ),
    )..layout();
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    final view = power.game.camera.visibleWorldRect;
    if (!view.isFinite || view.isEmpty) return;
    if (_letters.isEmpty) {
      for (final word in _words.split('')) {
        _letters.add(_letter(word));
      }
    }
    final size = math.min(view.width / 1120, view.height / 590);
    canvas.save();
    canvas.translate(view.center.dx, view.top + view.height * .435);
    canvas.scale(size);
    for (var i = 0; i < 4; i++) {
      _reveal(canvas, i);
    }
    _underline(canvas);
    canvas.restore();
  }

  void _reveal(Canvas c, int i) {
    final t = _time - _beats[i];
    if (t < 0) return;
    final appear = _ease(t * 5);
    final alpha = appear * _ease((2.55 - _time) * 2.5);
    if (alpha < .005) return;
    final letter = _letters[i];
    c.save();
    c.translate((i - 1.5) * 100, (1 - appear) * 18 - 4);
    c.scale(1 + .26 * (1 - appear));
    if (alpha < 1) {
      // 只在字刚出现和淡去时为单字合成，避开整屏离屏缓冲。
      c.saveLayer(
        const Rect.fromLTWH(-80, -84, 160, 168),
        _fade..color = LightInk.ivory.withValues(alpha: alpha),
      );
    }
    letter.paint(c, Offset(-letter.width * .5, -letter.height * .5));
    if (alpha < 1) c.restore();
    if (t < .51) {
      _ink.spark(c, Offset(26, -30 - t * 34), 26 * (1 - t / .51), alpha, t * 3);
    }
    c.restore();
  }

  void _underline(Canvas c) {
    final f = _ease((_time - .28) * .71);
    if (f <= 0) return;
    final tip = -185 + 370 * f;
    _line.reset();
    _line.moveTo(-185, 54);
    _line.quadraticBezierTo(
      -185 + 185 * f,
      54 + 15 * f,
      tip,
      54 + 30 * f * (1 - f),
    );
    _ink.thread(c, _line, LightInk.amber, 2, _light);
    _ink.spark(c, Offset(tip, 54 + 30 * f * (1 - f)), 13, _light, _time * 4);
    _ink.spark(c, const Offset(-185, 54), 8, _light, 0);
  }

  @override
  void onRemove() {
    for (final letter in _letters) {
      letter.dispose();
    }
    _letters.clear();
    _type.shader?.dispose();
    _wash.shader?.dispose();
    _ink.dispose();
    super.onRemove();
  }
}
