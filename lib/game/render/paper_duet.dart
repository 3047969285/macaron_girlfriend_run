part of 'song_sky.dart';

/// 沿用《素颜》的纸鸟和樱花。领鸟锚定在路线提示点，翅膀和尾迹只跟随游戏时钟。
class PaperDuet {
  final _bird = _SkyArt(SongWorldTheme.firstLove);
  final _ribbon = Path();
  final _gold = _silk(const Color(0xffffb64b));
  final _rose = _silk(const Color(0xffed7388));
  final _glint = Paint()..color = SongSky._ivory;
  final _halo = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      29,
      const [Color(0xbafffbe3), Color(0x66ffbf62), Color(0x00ffbf62)],
      const [0, .34, 1],
    );
  bool _disposed = false;

  static Paint _silk(Color dye) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..shader = Gradient.linear(
      const Offset(-99, 0),
      const Offset(-13, 0),
      [dye.withAlpha(0), dye, dye],
      const [0, .35, 1],
    );

  void paint(
    Canvas c,
    Offset at,
    double seconds, {
    double scale = 1,
    bool rising = false,
    bool paired = true,
    bool rose = false,
  }) {
    if (_disposed ||
        !at.isFinite ||
        !seconds.isFinite ||
        !scale.isFinite ||
        scale <= 0) {
      return;
    }
    final time = seconds % 100000;
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(scale);
    if (rising) c.rotate(-.32);
    if (paired) {
      c.save();
      c.translate(
        -79 + 5 * math.cos(time * .76),
        (rising ? 18 : -30) + 4 * math.sin(time * 1.07),
      );
      c.scale(.83);
      _glide(c, time - .69, far: true);
      c.restore();
    }
    _glide(c, time, far: rose);
    c.restore();
  }

  void _glide(Canvas c, double time, {required bool far}) {
    final wave = math.sin(time * 1.67);
    final bend = math.cos(time * 1.23);
    final silk = far ? _rose : _gold;
    _ribbon.reset();
    for (final side in const [-1.0, 1.0]) {
      _ribbon
        ..moveTo(-13, 1)
        ..cubicTo(
          -51,
          4 + 11 * wave + 4 * side,
          -61,
          -16 * bend,
          -99,
          8 * bend + 3 * side,
        );
    }
    c.drawPath(
      _ribbon,
      silk
        ..strokeWidth = 5
        ..color = const Color(0x24ffffff),
    );
    c.drawPath(
      _ribbon,
      silk
        ..strokeWidth = .94
        ..color = const Color(0xc0ffffff),
    );
    final spin = time * 1.9;
    SongSky._sakura(c, Offset(-55 + 8 * bend, 10 + 5 * wave), spin, .85);
    c.save();
    c.translate(-78 - 7 * wave, -4 - 4 * bend);
    c.scale(1.85 + .68 * math.cos(spin));
    c.drawPath(SongSky._star, silk..strokeWidth = .58);
    c.drawPath(SongSky._star, _glint);
    c.restore();
    c.drawCircle(Offset.zero, 29, _halo);
    _bird.emblem(c, time * .61, far);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _gold.shader?.dispose();
    _rose.shader?.dispose();
    _halo.shader?.dispose();
    _bird.dispose();
  }
}
