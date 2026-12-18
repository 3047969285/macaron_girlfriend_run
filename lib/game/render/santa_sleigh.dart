part of 'santa_art.dart';

/// 雪橇前沿遮住靴子。驯鹿的起伏和缰绳共用一个高度，四蹄前后错相。
class SantaSleigh {
  final _driver = SantaArt();
  final _hull = _Drawing.record((d) => d.carriage());
  final _deer = _Drawing.record((d) => d.reindeer());
  final _leg = _Drawing.record((d) => d.leg());
  final _leash = Path();
  final _cord = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..color = const Color(0xffffce78);

  void paint(Canvas c, double time, double progress) {
    final stride = time * 6.8;
    final rise = 5 * math.sin(stride - .6);
    c.save();
    c.clipRect(const Rect.fromLTRB(-70, -92, 70, 36));
    c.translate(0, 54);
    c.scale(-.91, .91);
    _driver.paint(c, time, (progress - .14) * 1.6);
    c.restore();
    _leash.reset();
    for (final dip in const [24.0, 40.0]) {
      _leash
        ..moveTo(59, 11)
        ..quadraticBezierTo(108, dip, 182, -18 + rise);
    }
    c.drawPath(_leash, _cord);
    c.drawPicture(_hull);
    c.save();
    c.translate(156, -8 + rise);
    for (final side in const [-1.0, 1.0]) {
      final swing = stride + .48 * side;
      _hoof(c, -22, .67 + .42 * math.cos(swing), back: true);
      _hoof(c, 22, -.68 - .48 * math.cos(swing - .62), back: false);
      if (side < 0) c.drawPicture(_deer);
    }
    c.restore();
  }

  void _hoof(Canvas c, double hip, double angle, {required bool back}) {
    c.save();
    c.translate(hip, 5);
    c.rotate(angle);
    if (back) c.scale(-1, 1);
    c.drawPicture(_leg);
    c.restore();
  }

  void dispose() {
    _driver.dispose();
    _deer.dispose();
    _leg.dispose();
    _hull.dispose();
  }
}

extension _Workshop on _Drawing {
  void carriage() {
    final runner = Path()
      ..moveTo(-72, 59)
      ..lineTo(39, 59)
      ..cubicTo(99, 59, 96, 11, 76, 22)
      ..quadraticBezierTo(66, 30, 79, 33)
      ..moveTo(-43, 39)
      ..lineTo(-51, 58)
      ..moveTo(43, 39)
      ..lineTo(51, 58);
    line(runner, 0xff733321, 7);
    line(runner, _Drawing.gold, 4);
    line(runner.shift(const Offset(0, -1)), _Drawing.ivory, 1.5);
    final body = Path()
      ..moveTo(-76, -6)
      ..cubicTo(-37, 4, -52, 25, 18, 22)
      ..quadraticBezierTo(40, 22, 61, 4)
      ..quadraticBezierTo(68, 34, 47, 45)
      ..lineTo(-53, 45)
      ..quadraticBezierTo(-56, 18, -76, -6);
    line(body, _Drawing.gold, 6);
    velvet(body, const Offset(-9, 17), const Offset(-9, 46), const [
      Color(0xfffd6242),
      Color(0xffb7232e),
      Color(0xff711730),
    ]);
    for (final x in const [-76.0, 61.0]) {
      oval(x, x < 0 ? -6 : 4, 11, 11, _Drawing.gold);
      oval(x - 1, x < 0 ? -8 : 2, 5, 5, _Drawing.ivory);
    }
    final trim = Path()
      ..moveTo(-48, 35)
      ..quadraticBezierTo(-24, 32, -12, 37)
      ..quadraticBezierTo(13, 43, 43, 33);
    line(trim, _Drawing.gold, 2);
    for (final x in const [-20.0, 0.0, 20.0]) {
      oval(x, 32, x == 0 ? 7 : 4, x == 0 ? 12 : 5, _Drawing.gold);
    }
  }

  void leg() {
    final leg = Path()
      ..moveTo(-7, -3)
      ..cubicTo(-9, 9, -2, 14, 5, 19)
      ..lineTo(1, 39)
      ..lineTo(6, 39)
      ..quadraticBezierTo(13, 20, 12, 17)
      ..lineTo(7, -4)
      ..close();
    velvet(leg, const Offset(0, 4), const Offset(0, 38), const [
      Color(0xffac562d),
      Color(0xffe49956),
      Color(0xff6b3225),
    ]);
    hem(0, 35, 8, 8, _Drawing.leather, 2);
  }

  void reindeer() {
    oval(-35, -5, 22, 13, _Drawing.ivory);
    final fawn = Path()
      ..moveTo(-35, -1)
      ..cubicTo(-33, -33, 14, 8, 23, -32)
      ..lineTo(37, -31)
      ..quadraticBezierTo(38, 12, 22, 13)
      ..quadraticBezierTo(-7, 18, -31, 8)
      ..close();
    line(fawn, 0xff683728, 2);
    velvet(fawn, const Offset(-7, -19), const Offset(0, 16), const [
      Color(0xffffcd79),
      Color(0xffdb8644),
      Color(0xff813420),
    ]);
    final bib = Path()
      ..moveTo(27, -25)
      ..lineTo(38, -28)
      ..quadraticBezierTo(41, 0, 27, 12)
      ..quadraticBezierTo(16, 0, 27, -25);
    c.drawPath(bib, ink..color = const Color(_Drawing.ivory));
    for (final x in const [-22.0, -14.0, -6.0]) {
      oval(x, -4 + 2 * math.sin(x), 4, 3, _Drawing.ivory);
    }
    final collar = Path()
      ..moveTo(18, -23)
      ..quadraticBezierTo(27, -15, 39, -16);
    line(collar, _Drawing.wine, 9);
    line(collar, _Drawing.red, 6);
    oval(35, -11, 10, 10, _Drawing.gold);
    oval(36, -9, 4, 3, 0xff75401d);
    _antlers();
    oval(19, -39, 22, 11, 0xffb45825);
    oval(34, -36, 34, 29, 0xffe3904b);
    oval(46, -30, 24, 15, _Drawing.ivory);
    oval(57, -33, 12, 11, _Drawing.red);
    oval(55, -35, 5, 4, _Drawing.ivory);
    oval(36, -38, 5, 7, _Drawing.leather);
    oval(37, -40, 2, 2, _Drawing.ivory);
  }

  void _antlers() {
    final rack = Path()
      ..moveTo(28, -47)
      ..quadraticBezierTo(6, -57, -1, -73)
      ..moveTo(10, -60)
      ..quadraticBezierTo(-6, -61, -11, -67)
      ..moveTo(17, -55)
      ..quadraticBezierTo(13, -66, 16, -70)
      ..moveTo(36, -47)
      ..quadraticBezierTo(29, -64, 38, -73)
      ..moveTo(34, -58)
      ..lineTo(46, -64);
    line(rack, 0xff6d3926, 6);
    line(rack, _Drawing.gold, 4);
    line(rack, _Drawing.ivory, 1.5);
  }
}
