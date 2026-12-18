import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

enum _Clue {
  photo,
  umbrella,
  wheel,
  envelope,
  lantern,
  scarf,
  bell,
  boat,
  shoe,
  glass,
  tickets,
  flower,
  moon,
  watch,
  beacon,
  cups,
  camera,
  reunion,
}

/// 回忆卡片里的物件对应当时的场景。额外挑战没有这条故事线。
_Clue? _clue(int world, int level) {
  if (level < 0 || level >= GameConstants.levelsPerWorld) return null;
  return switch ((world, level)) {
    (0, 1) || (5, 7) => _Clue.umbrella,
    (0, 2 || 3) => _Clue.wheel,
    (0, 4) || (4, 3 || 10) => _Clue.envelope,
    (0, 5 || 6) => _Clue.lantern,
    (0, 7) || (3, 0 || 1 || 2 || 8 || 9) || (4, 4) || (5, 2) => _Clue.flower,
    (0, 10) || (1, 0 || 5 || 8 || 9) || (5, 3) => _Clue.scarf,
    (1, 1 || 2) || (2, 9) || (5, 4) => _Clue.bell,
    (1, 3 || 4) => _Clue.boat,
    (1, 6 || 7) => _Clue.shoe,
    (1, 10) || (2, 0 || 3 || 4 || 5 || 10) => _Clue.glass,
    (2, _) => _Clue.tickets,
    (3, 3 || 4 || 5 || 6 || 7) => _Clue.moon,
    (4, 1 || 9) => _Clue.watch,
    (4, 2 || 7) => _Clue.beacon,
    (4, 8) || (5, 0 || 1 || 9) => _Clue.cups,
    (5, 5 || 6) => _Clue.camera,
    (5, 10) => _Clue.reunion,
    (0 || 3 || 4 || 5, _) => _Clue.photo,
    _ => null,
  };
}

const _white = Color(0xfffffdf0);
const _paper = Color(0xffffe6b4);
const _gold = Color(0xffffbc3f);
const _copper = Color(0xffa05434);
const _dark = Color(0xff50263d);
const _rose = Color(0xffd63759);
const _peach = Color(0xffff928f);
const _blue = Color(0xff315674);
const _teal = Color(0xff379998);

/// 相册和剧情卡片共用物件的画稿。以物件中心为原点，画幅宽高 100:90。
/// seconds 只控制环境风，reveal 可随关卡重置，不保留上一帧的粒子。
class StoryRelic {
  StoryRelic(int world, int level)
    : _kind = _clue(world, level),
      _phase = level * .68 + world,
      _ink = _Ink(SongWorldTheme.forWorld(world).light);

  final _Clue? _kind;
  final double _phase;
  final _Ink _ink;

  void paint(
    Canvas canvas, {
    required double width,
    required double seconds,
    required double reveal,
  }) {
    final kind = _kind;
    if (kind == null || width <= 0 || !width.isFinite) return;
    final time = (seconds.isFinite ? seconds : 0.0) + _phase;
    final t = reveal.isFinite ? reveal.clamp(0.0, 1.0) : 0.0;
    final burst = math.sin(t * math.pi);
    final scene = _Drawing(canvas, _ink, time, t);
    canvas.save();
    canvas.scale(width / 100);
    scene.halo();
    canvas.save();
    canvas.rotate(.046 * math.sin(time * 2) * (1 - t));
    canvas.scale(.872 + t * .116 + burst * .051);
    scene.object(kind);
    canvas.restore();
    scene.sparkles();
    canvas.restore();
  }
}

class _Ink {
  _Ink(Color tint) {
    glow.shader = Gradient.radial(
      Offset.zero,
      45,
      [_white, _paper, tint.withValues(alpha: .62), tint.withValues(alpha: 0)],
      const [0, .42, .7, 1],
    );
  }

  final glow = Paint();
  final flat = Paint();
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  final sky = Paint()
    ..shader = Gradient.linear(
      const Offset(-5, -26),
      const Offset(6, 20),
      const [_blue, Color(0xff8da6b9), Color(0xffffac82)],
      const [0, .51, 1],
    );
  final brass = Paint()
    ..shader = Gradient.linear(
      const Offset(-25, -28),
      const Offset(28, 29),
      const [_white, _gold, Color(0xffffe399), Color(0xffd97619)],
      const [0, .33, .53, 1],
    );
  final silk = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -30),
      const Offset(19, 26),
      const [_white, Color(0xffd3bdd0), _white, Color(0xffedbe9d)],
      const [0, .33, .67, 1],
    );
}

class _Drawing {
  _Drawing(this.c, this.ink, this.time, this.t);
  final Canvas c;
  final _Ink ink;
  final double time;
  final double t;

  void object(_Clue kind) {
    switch (kind) {
      case _Clue.photo || _Clue.reunion:
        photo(kind == _Clue.reunion);
      case _Clue.umbrella:
        umbrella();
      case _Clue.wheel:
        wheel();
      case _Clue.envelope:
        envelope();
      case _Clue.lantern:
        lantern();
      case _Clue.scarf:
        scarf();
      case _Clue.bell:
        bell();
      case _Clue.boat:
        boat();
      case _Clue.shoe:
        shoe();
      case _Clue.glass:
        glass();
      case _Clue.tickets:
        tickets();
      case _Clue.flower:
        flower();
      case _Clue.moon:
        moon();
      case _Clue.watch:
        watch();
      case _Clue.beacon:
        beacon();
      case _Clue.cups:
        cups();
      case _Clue.camera:
        camera();
    }
  }

  Path rect(double x, double y, double w, double h, [double r = 0]) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
    );

  Path round(double x, double y, double radius) =>
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: radius));

  void fill(Path path, Color color) =>
      c.drawPath(path, ink.flat..color = color);

  void dot(double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), r, ink.flat..color = color);

  void stroke(Path path, Color color, double width) => c.drawPath(
    path,
    ink.pen
      ..strokeWidth = width
      ..color = color,
  );

  void line(Offset from, Offset to, Color color, double width) => c.drawLine(
    from,
    to,
    ink.pen
      ..color = color
      ..strokeWidth = width,
  );

  // 深色外边在亮街上仍可见，暖白内边则分离暗夜背景。
  void cut(Path path, Paint paint) {
    stroke(path, const Color(0xb3321231), 5.2);
    stroke(path, _white, 3.1);
    c.drawPath(path, paint);
  }

  static final _heart = Path()
    ..moveTo(0, .95)
    ..cubicTo(-2, -.45, -.56, -1.42, 0, -.5)
    ..cubicTo(.56, -1.42, 2, -.45, 0, .95);
  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.09, -.1, .7, 0)
    ..quadraticBezierTo(.09, .1, 0, 1)
    ..quadraticBezierTo(-.09, .1, -.7, 0)
    ..quadraticBezierTo(-.09, -.1, 0, -1);

  void mark(Path path, Offset at, double r, Color color) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(r);
    fill(path, color);
    c.restore();
  }

  void halo() {
    final light = .6 + .1 * math.cos(time * 3) + t * .2;
    c.drawCircle(
      Offset.zero,
      45,
      ink.glow..color = _white.withValues(alpha: light),
    );
  }

  void sparkles() {
    for (var i = 0; i < 5; i++) {
      final a = i * 2.4 + time * .35;
      final p = Offset(39 * math.cos(a), 34 * math.sin(a));
      final radius = 4.5 + 2.2 * math.sin(time * 5 + i * 11);
      mark(_spark, p, radius + 1.2, _gold);
      mark(_spark, p, radius, _white);
    }
    if (t <= 0 || t >= 1) return;
    final burst = math.sin(t * math.pi);
    for (var i = 0; i < 14; i++) {
      final a = i * 2.4 + t * .6;
      final radius = 23 + (22 + i % 3 * 2) * (1 - (1 - t) * (1 - t));
      final p = Offset(
        radius * math.cos(a),
        radius * .78 * math.sin(a) - 3 * burst,
      );
      mark(
        i % 3 == 0 ? _heart : _spark,
        p,
        burst * (3 + i % 4),
        i % 3 == 0 ? _peach : _white,
      );
    }
  }
}

extension _Rain on _Drawing {
  void photo(bool reunion) {
    c.rotate(-.14 + .11 * t);
    cut(rect(-33, -32, 66, 64, 1.6), ink.silk);
    final shot = rect(-29, -28, 58, 48);
    c.drawPath(shot, ink.sky);
    c.save();
    c.clipPath(shot);
    dot(13, -17, 6, _paper);
    for (var i = 0; i < 10; i++) {
      final top = -7.0 + (i * 7) % 11;
      final x = -30.0 + i * 6;
      fill(rect(x, top, 7, 27), const Color(0xff836075));
      dot(x + 3, top + 3, 1, _gold);
      dot(x + 3, top + 8, 1, _paper);
    }
    figures(reunion ? t : 0.0);
    c.restore();
    line(const Offset(-24, 26), const Offset(-5, 26), _copper, 1.1);
    mark(_Drawing._heart, const Offset(22, 26), 4, _rose);
    fill(rect(-13, -36, 26, 9), const Color(0xe6f1c979));
  }

  void figures(double joined) {
    final x = 10 - 4 * joined;
    final figure = Color.lerp(const Color(0x9bfff4e4), _blue, joined)!;
    final ghost = Path()
      ..moveTo(x - 9, 21)
      ..lineTo(x - 8, 10)
      ..cubicTo(x - 7, 2, x + 8, 1, x + 11, 12)
      ..lineTo(x + 14, 21)
      ..close();
    fill(ghost, figure);
    dot(x, -3, 8.6, figure);
    if (joined < .8) {
      stroke(round(x, -3, 8.6), _white, 1.2);
      stroke(ghost, _white, 1.2);
    }
    fill(
      Path()
        ..moveTo(-22, 21)
        ..quadraticBezierTo(-19, -8, -2, 8)
        ..lineTo(2, 21)
        ..close(),
      _dark,
    );
    dot(-8, -1, 8.8, _dark);
    dot(-14, -9, 4.3, _dark);
    stroke(
      Path()
        ..moveTo(-16, 6)
        ..quadraticBezierTo(-9, 10, 0, 6),
      _rose,
      3.7,
    );
    if (joined > 0) {
      stroke(
        Path()
          ..moveTo(-2, 7)
          ..quadraticBezierTo(6, 10, 16, 4),
        _rose.withValues(alpha: joined),
        3.6,
      );
    }
  }

  void umbrella() {
    c.rotate(-.26 + .18 * t);
    final handle = Path()
      ..moveTo(0, -37)
      ..lineTo(0, 27)
      ..cubicTo(0, 40, -16, 39, -16, 28);
    stroke(handle, _dark, 6);
    stroke(handle, _paper, 3);
    c.scale(.78 + .22 * t, 1);
    final dome = Path()
      ..moveTo(-40, 3)
      ..quadraticBezierTo(-36, -30, 0, -32)
      ..quadraticBezierTo(36, -30, 40, 3);
    for (var i = 40.0; i > -40; i -= 20) {
      dome.quadraticBezierTo(i - 10, -6, i - 20, 3);
    }
    cut(dome..close(), ink.brass);
    for (final side in [-1.0, 1.0]) {
      stroke(
        Path()
          ..moveTo(0, -32)
          ..quadraticBezierTo(side * 20, -29, side * 20, 2),
        _copper,
        1.3,
      );
    }
    stroke(
      Path()
        ..moveTo(-31, -10)
        ..quadraticBezierTo(-26, -22, -14, -24),
      _white,
      3,
    );
    mark(_Drawing._heart, const Offset(7, -13), 5, _rose);
    dot(0, -32, 3.2, _gold);
    for (var i = 0; i < 5; i++) {
      dot(-40 + i * 20, 3, 2, _paper);
    }
  }

  void wheel() {
    line(const Offset(-3, -4), const Offset(-9, 38), _dark, 5);
    line(const Offset(-3, -4), const Offset(-9, 38), _gold, 3);
    c.translate(0, -5);
    c.rotate(time * .46 + t * 3);
    for (final tint in const [_rose, _gold, _teal, _peach]) {
      final blade = Path()
        ..moveTo(0, 0)
        ..lineTo(-22, -26)
        ..lineTo(7, -26)
        ..quadraticBezierTo(16, -10, 0, 0)
        ..close();
      cut(blade, ink.flat..color = tint);
      fill(
        Path()
          ..moveTo(0, 0)
          ..lineTo(7, -26)
          ..quadraticBezierTo(16, -10, 0, 0),
        const Color(0x70ffffff),
      );
      c.rotate(math.pi * .5);
    }
    dot(0, 0, 6, _dark);
    dot(0, 0, 4, _gold);
    dot(-1, -1, 1.6, _white);
  }

  void envelope() {
    c.rotate(-.15);
    final letter = rect(-34, -18, 68, 42, 3);
    cut(letter, ink.silk);
    final fold = Path()
      ..moveTo(-33, 23)
      ..lineTo(0, -4)
      ..lineTo(33, 23);
    fill(fold, _paper);
    stroke(fold, _copper, 1.4);
    final flap = Path()
      ..moveTo(-33, -17)
      ..lineTo(0, 8 - t * 43)
      ..lineTo(33, -17);
    fill(flap, _white);
    stroke(flap, _copper, 1.5);
    dot(0, 6, 9, _rose);
    mark(_Drawing._heart, const Offset(0, 6), 5, _white);
  }

  void lantern() {
    final hook = Path()
      ..moveTo(-13, -22)
      ..cubicTo(-14, -43, 13, -43, 13, -22);
    stroke(hook, _dark, 5);
    stroke(hook, _gold, 2);
    cut(rect(-21, -24, 42, 48, 10), ink.brass);
    for (final y in [-23.0, 23.0]) {
      fill(rect(-20, y - 4, 40, 8, 2), _copper);
      line(Offset(-17, y), Offset(17, y), _gold, 1.8);
    }
    for (final x in [-13.0, 13.0]) {
      line(Offset(x, -18), Offset(x, 18), _copper, 2);
    }
    dot(0, 0, 11, _white);
    mark(_Drawing._heart, Offset.zero, 7 + t * 2, _rose);
    line(const Offset(0, 27), const Offset(0, 37), _rose, 4);
  }
}

extension _Wind on _Drawing {
  void scarf() {
    final wind = math.sin(time * 2) * 4 - 7 * t;
    c.rotate(-.22);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.translate(0, side * 6);
      final cloth = Path()
        ..moveTo(-5, -12)
        ..cubicTo(10, -20, 20, wind, 38, wind - 11)
        ..lineTo(38, wind + 10)
        ..cubicTo(17, 22 + wind, 12, 3, -5, 12)
        ..close();
      cut(cloth, ink.silk);
      for (final x in [28.0, 32.0]) {
        line(Offset(x, wind - 7), Offset(x, wind + 12), _rose, 1.8);
      }
      for (var j = 0; j < 5; j++) {
        final y = wind - 9 + j * 4;
        line(Offset(38, y), Offset(44, y - 1), _paper, 2);
      }
      c.restore();
    }
    cut(rect(-10, -19, 20, 32, 9), ink.silk);
    c.translate(0, 17);
    c.scale(.49);
    bell();
  }

  void bell() {
    c.rotate(math.sin(time * 3) * (.11 + .22 * t));
    stroke(round(0, -26, 9), _dark, 8);
    stroke(round(0, -26, 9), _gold, 5);
    dot(0, 23, 9, _dark);
    dot(0, 24, 7, _gold);
    final dome = Path()
      ..moveTo(-27, 16)
      ..cubicTo(-14, 6, -26, -23, 0, -23)
      ..cubicTo(26, -23, 14, 6, 27, 16)
      ..quadraticBezierTo(0, 26, -27, 16);
    cut(dome, ink.brass);
    stroke(
      Path()
        ..moveTo(-25, 12)
        ..quadraticBezierTo(0, 21, 25, 12),
      _copper,
      2,
    );
    stroke(
      Path()
        ..moveTo(-12, 0)
        ..quadraticBezierTo(-12, -11, -7, -12),
      _white,
      3,
    );
    for (final side in [-1.0, 1.0]) {
      final ribbon = Path()
        ..moveTo(0, -18)
        ..cubicTo(29 * side, -45, 29 * side, -5, 0, -18);
      fill(ribbon, _rose);
      stroke(ribbon, _dark, 1);
    }
    dot(0, -19, 5, _rose);
    dot(-1, -20, 2, _peach);
    mark(_Drawing._spark, const Offset(7, 4), 8, _white);
  }

  void boat() {
    c.rotate(.09 * math.sin(time * 3));
    final folds = Path()
      ..moveTo(-39, -6)
      ..lineTo(-16, -4)
      ..lineTo(2, -26)
      ..lineTo(18, -4)
      ..lineTo(39, -6)
      ..lineTo(18, 20)
      ..lineTo(-20, 20)
      ..close();
    cut(folds, ink.silk);
    fill(
      Path()
        ..moveTo(2, -26)
        ..lineTo(18, -4)
        ..lineTo(3, 14),
      _teal,
    );
    fill(
      Path()
        ..moveTo(-38, -5)
        ..lineTo(17, 20)
        ..lineTo(-20, 20),
      _peach,
    );
    fill(
      Path()
        ..moveTo(39, -6)
        ..lineTo(18, 20)
        ..lineTo(-19, 20),
      _rose,
    );
    mark(_Drawing._heart, const Offset(12, 10), 5, _white);
    for (final i in [-1.0, 1.0]) {
      final x = 17 * i + 4 * math.sin(time * 3);
      line(Offset(x - 11, 28 + i * 2), Offset(x + 11, 28 + i * 2), _paper, 2);
    }
  }

  void shoe() {
    c.rotate(.23);
    final hoof = Path()
      ..moveTo(-23, -25)
      ..cubicTo(-45, 56, 45, 56, 23, -25);
    stroke(hoof, _dark, 21);
    stroke(hoof, _white, 19);
    c.drawPath(
      hoof,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = StrokeCap.round
        ..shader = ink.brass.shader,
    );
    for (final side in [-1.0, 1.0]) {
      for (final p in const [
        Offset(25, -13),
        Offset(26, 0),
        Offset(21, 14),
        Offset(11, 23),
      ]) {
        dot(p.dx * side, p.dy, 2.5, _copper);
      }
    }
    mark(_Drawing._heart, Offset.zero, 8 + 3 * t, _rose);
  }
}

extension _Train on _Drawing {
  void glass() {
    cut(rect(-32, -30, 64, 60, 11), ink.silk);
    c.drawPath(rect(-27, -25, 54, 50, 7), ink.sky);
    for (var i = 0; i < 6; i++) {
      final x = -21.0 + 9 * i;
      final y = -20 + (time * 9 + i * 11) % 34;
      line(Offset(x, y), Offset(x - 2, y + 5), const Color(0x8fffffff), 1.6);
    }
    line(const Offset(7, -24), const Offset(7, 24), _paper, 2);
    final heart = Path()
      ..moveTo(2, -9)
      ..cubicTo(-4, -27, -31, -15, -13, 3)
      ..quadraticBezierTo(-8, 10, 2, 16);
    stroke(heart, _white, 7);
    stroke(heart, _rose, 3.5);
    dot(2, 17, 2, _rose);
    mark(_Drawing._spark, const Offset(16, -13), 6 + 3 * t, _white);
  }

  void tickets() {
    c.rotate(-.28 - t * .11);
    cut(rect(-32, -24, 64, 37, 3), ink.brass);
    c.rotate(.42 + t * .18);
    c.translate(0, 7);
    cut(rect(-34, -19, 68, 38, 3), ink.silk);
    fill(rect(-33, -18, 47, 9, 2), _teal);
    for (var y = -17.0; y < 18; y += 6) {
      line(Offset(15, y), Offset(15, y + 2), _dark, 1);
    }
    for (var i = 0; i < 9; i++) {
      final x = -27.0 + i * 4.2;
      line(Offset(x, 5), Offset(x, 13), _blue, i.isEven ? 2.5 : 1);
    }
    line(const Offset(-27, -3), const Offset(-6, -3), _copper, 2);
    mark(_Drawing._heart, const Offset(24, 0), 6.5, _rose);
  }

  void flower() {
    c.rotate(.17 * t + .1 * math.sin(time * 2));
    final petal = Path()
      ..moveTo(0, 0)
      ..cubicTo(-17, -16, -10, -41, 0, -30)
      ..cubicTo(10, -41, 17, -16, 0, 0);
    c.scale(.85 + .15 * t);
    for (var i = 0; i < 7; i++) {
      cut(petal, ink.flat..color = _peach);
      stroke(
        Path()
          ..moveTo(0, -8)
          ..lineTo(0, -27),
        _rose,
        1.4,
      );
      c.rotate(2 * math.pi / 7);
    }
    c.scale(.67);
    c.rotate(.45);
    for (var i = 0; i < 7; i++) {
      c.drawPath(petal, ink.silk);
      line(const Offset(0, -10), const Offset(0, -23), _peach, 2);
      c.rotate(2 * math.pi / 7);
    }
    dot(0, 0, 16, _rose);
    dot(0, 0, 9, _gold);
    for (var i = 0; i < 9; i++) {
      dot(0, -12, 2, _white);
      c.rotate(2 * math.pi / 9);
    }
  }

  void moon() {
    c.rotate(-.21);
    final crescent = Path()
      ..moveTo(6, -34)
      ..cubicTo(-50, -32, -40, 51, 14, 29)
      ..quadraticBezierTo(27, 23, 31, 8)
      ..cubicTo(-2, 27, -27, -14, 6, -34);
    cut(crescent, ink.brass);
    stroke(
      Path()
        ..moveTo(-26, 2)
        ..quadraticBezierTo(-26, -14, -15, -20),
      _white,
      2,
    );
    mark(_Drawing._spark, const Offset(13, -10), 13 + 3 * t, _gold);
    mark(_Drawing._spark, const Offset(13, -10), 9 + 2 * t, _white);
    mark(_Drawing._spark, const Offset(29, -21), 5, _white);
    mark(_Drawing._heart, const Offset(-7, 24), 4, _rose);
  }
}

extension _Return on _Drawing {
  void watch() {
    c.rotate(.012 * t * math.sin(time * 37));
    for (final side in [-1.0, 1.0]) {
      line(Offset(12 * side, 22), Offset(19 * side, 34), _dark, 6);
      line(Offset(12 * side, 22), Offset(19 * side, 34), _gold, 3);
      cut(round(side * 20, -21, 11), ink.flat..color = _rose);
      dot(21 * side, -26, 2, _white);
    }
    cut(round(0, 3, 28), ink.brass);
    dot(0, 3, 24, _copper);
    dot(0, 3, 22, _white);
    c.translate(0, 3);
    for (var i = 0; i < 12; i++) {
      line(
        const Offset(0, -17),
        const Offset(0, -20),
        _dark,
        i % 3 == 0 ? 2.5 : 1.3,
      );
      c.rotate(math.pi / 6);
    }
    line(Offset.zero, const Offset(4, 11), _dark, 3.6);
    line(Offset.zero, const Offset(14, 8), _dark, 2.7);
    line(Offset.zero, const Offset(-10, -12), _rose, 1.4);
    dot(0, 0, 3, _rose);
  }

  void beacon() {
    final tower = Path()
      ..moveTo(-10, -20)
      ..lineTo(10, -20)
      ..lineTo(18, 31)
      ..lineTo(-18, 31)
      ..close();
    cut(tower, ink.silk);
    c.save();
    c.clipPath(tower);
    for (final y in [-4.0, 18.0]) {
      line(Offset(-20, y + 6), Offset(20, y - 6), _rose, 10);
    }
    c.restore();
    cut(rect(-13, -24, 26, 14), ink.brass);
    final roof = Path()
      ..moveTo(-16, -25)
      ..lineTo(0, -36)
      ..lineTo(16, -25)
      ..close();
    cut(roof, ink.flat..color = _blue);
    fill(rect(-17, -11, 34, 5, 1), _blue);
    fill(rect(-4, 20, 8, 11, 3), _dark);
    mark(_Drawing._spark, const Offset(0, -17), 8 + 7 * t, _white);
    for (final x in [-1.0, 1.0]) {
      line(Offset(20 * x, -17), Offset((29 + 9 * t) * x, -17), _paper, 2.5);
    }
  }

  void cups() {
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(side * (20 - 4 * t), 5 - side * 2);
      c.rotate(-side * .14 * (1 - t));
      final x = math.sin(time * 3 + side) * 6;
      final steam = Path()
        ..moveTo(0, -23)
        ..cubicTo(-11, -29, x + 6, -31, x, -39);
      stroke(steam, _white, 2);
      final cup = Path()
        ..moveTo(-15, -16)
        ..lineTo(15, -16)
        ..lineTo(11, 25)
        ..quadraticBezierTo(0, 29, -11, 25)
        ..close();
      cut(cup, ink.brass);
      fill(rect(-14, -9, 28, 23, 3), side < 0 ? _rose : _teal);
      mark(_Drawing._heart, const Offset(0, 2), 7, _white);
      for (var i = 0; i < 4; i++) {
        dot(-7.5 + i * 5, 20 + (i % 2) * 2, 2.3, _dark);
      }
      cut(rect(-16, -21, 32, 6, 2), ink.silk);
      line(const Offset(-13, -14), const Offset(13, -14), _copper, 1.3);
      c.restore();
    }
  }

  void camera() {
    c.rotate(-.12);
    cut(rect(-14, -29, 29, 12, 4), ink.flat..color = _blue);
    cut(rect(-35, -22, 70, 49, 7), ink.silk);
    fill(rect(-35, -11, 70, 30), _dark);
    fill(rect(-29, -19, 12, 5, 1), _rose);
    fill(rect(18, -19, 12, 5, 1), _blue);
    cut(round(0, 3, 20), ink.brass);
    dot(0, 3, 16, _dark);
    dot(0, 3, 13, _blue);
    dot(0, 3, 9, _dark);
    dot(-5, -2, 4, _white);
    dot(6, 6, 2, _teal);
    mark(_Drawing._spark, const Offset(24, -17), 4 + t * 10, _white);
  }
}
