import 'dart:ui';

/// 资源缺失时也保留粉色绒帽、花结和门牙，下一次进关可以重试。
abstract final class LumeiLook {
  static const _plush = Color(0xffffc6d5);
  static const _cuff = Color(0xffe38eab);
  static const _cream = Color(0xfffff1ef);
  static const _ink = Color(0xff411c30);
  static final _round = Paint()
    ..shader = Gradient.radial(
      const Offset(-.3, -.5),
      1.45,
      const [Color(0xffffc6bb), Color(0xffff9196), Color(0xffda5269)],
      const [0, .54, 1],
    );
  static final _solid = Paint();

  static void _oval(
    Canvas c,
    double x,
    double y,
    double w,
    double h, [
    Color? tone,
  ]) {
    c.save();
    c.translate(x, y);
    c.scale(w * .5, h * .5);
    c.drawCircle(
      Offset.zero,
      1,
      tone == null ? _round : (_solid..color = tone),
    );
    c.restore();
  }

  static void paint(Canvas c, {double clearance = double.infinity}) {
    c.save();
    c.scale((clearance / 91).clamp(0.0, 1.0));
    for (final side in [-1.0, 1.0]) {
      _oval(c, side * 10, -4, 14, 8);
      _oval(c, side * 10, -14, 17, 20, _plush);
      _oval(c, side * 28, -29, 10, 10);
      _oval(c, side * 21, -30, 17, 14, _plush);
      _oval(c, side * 14, -80, 13, 21, _plush);
      _oval(c, side * 14, -81, 7, 13, _cream);
    }
    _oval(c, 0, -27, 39, 33, _plush);
    _oval(c, 0, -55, 54, 54, _cuff);
    _oval(c, 0, -57, 54, 52, _plush);
    _oval(c, 2, -54, 45, 42);
    for (final x in [-17.0, -8.0]) {
      _oval(c, x, -78, 11, 7, const Color(0xffed4080));
    }
    _oval(c, -12, -78, 7, 7, _cream);
    for (final x in [-4.0, 12.0]) {
      _oval(c, x, -58, 4, 4, _ink);
      _oval(c, x + 1, -59, 1.2, 1.2, _cream);
    }
    _oval(c, 5, -54, 9, 6, _ink);
    _oval(c, 5, -46, 13, 8, _ink);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, -50, 6, 4),
        const Radius.circular(1),
      ),
      _solid..color = _cream,
    );
    c.restore();
  }
}
