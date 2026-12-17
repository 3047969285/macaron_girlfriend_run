part of 'song_sky.dart';

/// 只绘制飞物本身。翅根、鳍根等关节均在局部坐标原点，镜头缩放不改变转轴。
class _SkyArt {
  _SkyArt(this.theme);

  final SongWorldTheme theme;
  final _fill = Paint();
  final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  static const _ivory = Color(0xfffff9db);
  static const _gold = Color(0xffffc153);
  static const _apricot = Color(0xffef9653);
  static const _ink = Color(0xff592c51);
  static const _ice = Color(0xffd8feff);
  static const _azure = Color(0xff197897);
  static const _orchid = Color(0xff9b5fdf);

  late final _silk = Paint()
    ..shader = Gradient.radial(
      const Offset(-3, 3),
      20,
      const [_ivory, _gold, Color(0xffed4e38), Color(0xff8a1d40)],
      const [0, .44, .84, 1],
    );
  late final _opal = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(19, -13),
      const [_ice, Color(0xff4fdacb), Color(0xff298bea), _orchid],
      const [0, .28, .65, 1],
    );
  final _facet = Path();

  void dispose() {
    if (theme == SongWorldTheme.whiteHorse || theme == SongWorldTheme.lost) {
      _silk.shader?.dispose();
    }
    if (theme == SongWorldTheme.quietLove) _opal.shader?.dispose();
  }

  void emblem(Canvas c, double time, bool far) {
    switch (theme) {
      case SongWorldTheme.firstLove:
        _swallow(c, time, far);
      case SongWorldTheme.whiteHorse:
        _lantern(c, time);
      case SongWorldTheme.reflection:
        _koi(c, time, far);
      case SongWorldTheme.quietLove:
        _butterfly(c, time);
      case SongWorldTheme.dawn:
      case SongWorldTheme.lost:
        break;
    }
  }

  void _triangle(Canvas c, Color color, Offset a, Offset b, Offset d) {
    _facet
      ..reset()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(d.dx, d.dy)
      ..close();
    c.drawPath(_facet, _fill..color = color);
    c.drawPath(
      _facet,
      _edge
        ..color = const Color(0xc18e4947)
        ..strokeWidth = .7,
    );
  }

  void _swallow(Canvas c, double time, bool far) {
    const neck = Offset(11, -4);
    const rump = Offset(-10, 4);
    const chest = Offset(5, 7);
    const crown = Offset(18, -11);
    final color = far ? const Color(0xffed7388) : _apricot;
    final beat = math.sin(time * 4.9);
    final tip = Offset(-16 + beat * 7, -24 - beat * 8);
    final bend = Offset(-12, -7 - beat * 5);
    c.rotate(math.sin(time * 1.93) * .14);
    _triangle(c, color, rump, neck, Offset(1, -21 - beat * 5));
    _triangle(c, _ivory, rump, const Offset(-31, -6), chest);
    _triangle(c, color, const Offset(-25, 12), neck, chest);
    _triangle(c, _ivory, rump, neck, chest);
    _triangle(c, _gold, rump, tip, neck);
    _triangle(c, _ivory, bend, tip, neck);
    _triangle(c, _ivory, Offset.zero, crown, chest);
    _triangle(c, color, crown, const Offset(25, -3), const Offset(16, -6));
    c.drawCircle(const Offset(14, -5), 1.1, _fill..color = _ink);
  }

  void _lantern(Canvas c, double time) {
    final sway = math.sin(time * 2.3);
    c.rotate(sway * .09 + .14);
    const body = Rect.fromLTRB(-17, -16, 17, 16);
    c.drawOval(body, _silk);
    c.drawOval(
      body,
      _edge
        ..color = _ink
        ..strokeWidth = 1.05,
    );
    for (final width in [12.0, 25.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: width, height: 31),
        _edge
          ..color = const Color(0xe1ffd767)
          ..strokeWidth = .96,
      );
    }
    for (final side in const [-1.0, 1.0]) {
      final end = Offset(0, 15.5 * side);
      c.drawLine(
        end.translate(-6, 0),
        end.translate(6, 0),
        _edge
          ..color = _ink
          ..strokeWidth = 4,
      );
      c.drawLine(
        end.translate(-6, -1),
        end.translate(6, -1),
        _edge
          ..color = _gold
          ..strokeWidth = 1.6,
      );
    }
    c.translate(0, 17);
    c.rotate(.2 + .19 * sway);
    c.drawLine(Offset.zero, const Offset(0, 12), _edge..color = _gold);
    c.drawCircle(const Offset(0, 5), 2.8, _fill..color = _apricot);
    _triangle(
      c,
      const Color(0xffdb4351),
      const Offset(0, 8),
      Offset(-2 - sway * 3, 22),
      Offset(3 - sway * 3, 21),
    );
  }

  static final _fish = Path()
    ..moveTo(-14, 0)
    ..cubicTo(-5, -5, 7, -14, 18, -4)
    ..quadraticBezierTo(23, 2, 14, 5)
    ..quadraticBezierTo(3, 9, -14, 0);
  static final _fin = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-8, -1, -15, -13)
    ..quadraticBezierTo(-1, -12, 0, 0);
  static final _scale = Path()
    ..moveTo(3, -7)
    ..quadraticBezierTo(-6, -4, -6, 0)
    ..quadraticBezierTo(2, -3, 6, 0)
    ..close();

  void _koi(Canvas c, double time, bool far) {
    final wave = math.sin(time * 5);
    final scales = far ? _apricot : _azure;
    c.rotate(.19 * math.cos(time * 2));
    c.save();
    c.translate(-11, 0);
    c.rotate(.52 * wave);
    for (var i = 0; i < 2; i++) {
      c.scale(1, -1);
      c.drawPath(_fin, _fill..color = i == 0 ? scales : _ice);
      c.drawPath(
        _fin,
        _edge
          ..color = _azure
          ..strokeWidth = .79,
      );
    }
    c.restore();
    c.drawPath(_fish, _fill..color = _ice);
    c.drawPath(
      _fish,
      _edge
        ..color = _azure
        ..strokeWidth = 1.15,
    );
    c.drawPath(_scale, _fill..color = scales);
    c.drawCircle(const Offset(9, -4), 3.2, _fill);
    c.drawCircle(const Offset(15, -1), 1.65, _fill..color = _ink);
    c.translate(4, 2);
    c.rotate(.26 * wave);
    c.scale(.57, -.62);
    c.drawPath(_fin, _fill..color = scales);
    c.drawPath(_fin, _edge..color = _ivory);
  }

  static final _wing = Path()
    ..moveTo(0, 0)
    ..cubicTo(-2, -16, 24, -27, 27, -22)
    ..quadraticBezierTo(28, -7, 16, 0)
    ..cubicTo(27, 6, 10, 17, 9, 21)
    ..quadraticBezierTo(0, 13, 0, 0);
  static final _vein = Path()
    ..moveTo(23, -18)
    ..quadraticBezierTo(8, -13, 1, 1)
    ..lineTo(16, 0)
    ..moveTo(1, 2)
    ..quadraticBezierTo(10, 3, 10, 14);

  void _butterfly(Canvas c, double time) {
    c.rotate(.28 + math.cos(time * 2.8) * .29);
    final flap = .72 + .28 * math.cos(time * 7.7);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side * flap, 1);
      c.drawPath(_wing, _opal);
      c.drawPath(
        _wing,
        _edge
          ..color = _ice
          ..strokeWidth = 1.22,
      );
      c.drawPath(
        _vein,
        _edge
          ..color = const Color(0xc8f7ffff)
          ..strokeWidth = .75,
      );
      for (var i = 0; i < 3; i++) {
        c.drawCircle(
          Offset(22 - i * 2.0, -14 + i * 5.0),
          1.5,
          _fill..color = _ice,
        );
      }
      c.drawLine(const Offset(0, -6), const Offset(6, -16), _edge);
      c.restore();
    }
    c.drawLine(
      const Offset(0, -7),
      const Offset(0, 9),
      _edge
        ..color = _ivory
        ..strokeWidth = 2.25,
    );
  }

  void sun(Canvas c, double time) {
    const face = Rect.fromLTRB(-37, -37, 37, 37);
    c.drawCircle(Offset.zero, 34, _fill..color = const Color(0x96ffdb79));
    c.drawCircle(
      Offset.zero,
      31,
      _edge
        ..color = _ivory
        ..strokeWidth = 1.3,
    );
    c.drawArc(
      face,
      time * .45,
      4.7,
      false,
      _edge
        ..color = _apricot
        ..strokeWidth = 2,
    );
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      c.drawLine(
        Offset.fromDirection(angle, i % 3 == 0 ? 24 : 27),
        Offset.fromDirection(angle, 31),
        _edge
          ..color = _ink
          ..strokeWidth = 1.7,
      );
    }
    // 旧表停在 5:20，转动的只有外层晨光。
    for (final (minute, length) in const [(20.0, 24.0), (80 / 3, 17.0)]) {
      final tip = Offset.fromDirection(
        minute * math.pi / 30 - math.pi / 2,
        length,
      );
      c.drawLine(
        Offset.zero,
        tip,
        _edge
          ..color = _ink
          ..strokeWidth = 2.4,
      );
    }
    c.drawCircle(Offset.zero, 2.7, _fill..color = _ink);
    c.drawCircle(Offset.zero, 1.4, _fill..color = _ivory);
  }

  static final _lamp = Path()
    ..moveTo(-12, -12)
    ..lineTo(0, -18)
    ..lineTo(12, -12)
    ..lineTo(8, 13)
    ..lineTo(0, 17)
    ..lineTo(-8, 13)
    ..close();

  void beacon(Canvas c, double time) {
    c.rotate(math.cos(time * 1.8) * .16);
    c.drawPath(_lamp, _silk);
    c.drawPath(
      _lamp,
      _edge
        ..color = _ice
        ..strokeWidth = 1.4,
    );
    c.drawCircle(const Offset(0, -20), 3, _edge);
    for (final side in const [-1.0, 1.0]) {
      c.drawLine(
        Offset(6 * side, -12),
        Offset(4 * side, 15),
        _edge..color = const Color(0xcbffe5aa),
      );
      c.drawLine(
        Offset(15 * side, -11),
        const Offset(0, -19),
        _edge
          ..color = _ice
          ..strokeWidth = 2,
      );
    }
    c.drawLine(const Offset(-8, 14), const Offset(8, 14), _edge);
    c.drawCircle(const Offset(0, 2), 3.5, _fill..color = _ivory);
  }
}
