import 'dart:ui';

import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';

/// 抱心原画的临时画法只用在首帧或断网期间。与关卡共用同一个解码任务。
abstract final class LumeiLook {
  static bool _ready = false;
  static bool get ready => _ready;
  static Future<void>? _pending;

  static Future<void> prepare() => _pending ??= _prepare();

  static Future<void> _prepare() async {
    // 原图加载器在失败时清除缓存而不抛出异常。此时再请求一次能重试，
    // 只有完成的任务确实留在缓存中，才可以切回带动作的原图。
    final first = LumeiArt.preload();
    await first;
    final retry = LumeiArt.preload();
    if (!identical(first, retry)) await retry;
    _ready = identical(retry, LumeiArt.preload());
    if (!ready) _pending = null;
  }

  static const _pink = Color(0xffff9196);
  static const _berry = Color(0xffda5269);
  static const _lip = Color(0xff841a36);
  static const _eye = Color(0xff351224);
  static const _white = Color(0xfffff2ef);
  static final _round = Paint()
    ..shader = Gradient.radial(
      const Offset(-.3, -.5),
      1.45,
      const [Color(0xffffc6bb), _pink, _berry],
      const [0, .54, 1],
    );
  static final _sweet = Paint()
    ..shader = Gradient.linear(
      const Offset(6, -46),
      const Offset(6, -7),
      const [Color(0xffffb8d6), Color(0xffff5791), Color(0xffdf195c)],
      const [0, .54, 1],
    );
  static final _solid = Paint();
  static final _heart = Path()
    ..moveTo(8, -11)
    ..cubicTo(-28, -30, -7, -58, 8, -42)
    ..cubicTo(21, -62, 51, -38, 8, -11);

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

  /// 原点和原图相同，朝右，脚底贴合角色锚点。
  static void paint(Canvas c) {
    _oval(c, -24, -29, 16, 28);
    for (final side in [-1.0, 1.0]) {
      _oval(c, side * 12, -5, 13, 10);
    }
    _oval(c, -2, -23, 40, 41);
    _oval(c, 0, -19, 26, 28, _white);
    _face(c);
    c.drawPath(_heart, _sweet);
    _oval(c, 18, -43, 6, 3, _white);
    for (final x in [-10.0, 27.0]) {
      _oval(c, x, -31, 10, 13);
      for (var i = 0; i < 3; i++) {
        _oval(c, x + (x < 0 ? 3 : -3), -34 + i * 3, 2.4, 2.5, _lip);
      }
    }
  }

  static void _face(Canvas c) {
    c.save();
    c.translate(-3, -61);
    c.rotate(-.21);
    final line = Paint()
      ..color = _berry
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    c.drawPath(
      Path()
        ..moveTo(-5, -18)
        ..quadraticBezierTo(-6, -26, -14, -28)
        ..moveTo(-5, -19)
        ..quadraticBezierTo(-5, -26, -8, -29),
      line,
    );
    for (final x in [-22.0, 22.0]) {
      _oval(c, x, -13, 11, 11);
      _oval(c, x, -13, 6, 6, _berry);
    }
    _oval(c, 0, 0, 54, 48);
    for (final x in [-18.0, 18.0]) {
      _oval(c, x, 6, 10, 6, const Color(0xaaff5267));
    }
    _oval(c, 10, -5, 5, 5, _eye);
    _oval(c, 11, -6, 1.4, 1.4, _white);
    c.drawPath(
      Path()
        ..moveTo(-12, -4)
        ..quadraticBezierTo(-9, -8, -6, -4),
      line
        ..color = _eye
        ..strokeWidth = 1.8,
    );
    _oval(c, 2, 2, 11, 8, const Color(0xff631039));
    _oval(c, 3, 1, 3, 1.7, const Color(0xccff93cc));
    _oval(c, 2, 10, 12, 7, _lip);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-1, 6, 6, 4),
        const Radius.circular(1),
      ),
      _solid..color = _white,
    );
    c.restore();
  }
}
