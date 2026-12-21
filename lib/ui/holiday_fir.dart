part of 'holiday_cover.dart';

/// 松枝与玻璃球只画在静态层。每次尺寸变化沿用同一棵树的挂饰位置。
class _Fir {
  final _random = math.Random(2412);
  final _color = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static const crown = Offset(0, 26);

  void paint(Canvas c) {
    final shadow = Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 1, const [
        Color(0xd00b161e),
        Color(0x000b161e),
      ]);
    c.save();
    c.translate(2, 386);
    c.scale(193, 26);
    c.drawCircle(Offset.zero, 1, shadow);
    c.restore();
    shadow.shader!.dispose();

    c.drawRRect(
      RRect.fromLTRBR(-22, 310, 22, 380, const Radius.circular(5)),
      _color..color = const Color(0xff532f28),
    );
    for (var i = 13; i >= 0; i--) {
      final height = 27.0 + i * 21;
      final width = 11.0 + i * 8.4;
      final depth = 34.0 + i * 3.05;
      _fronds(c, height, width, depth);
    }
    for (var i = 0; i < 5; i++) {
      final y = 77.0 + i * 55;
      final x = 19.0 + i * 20;
      final side = i.isEven ? 1.0 : -1.0;
      WinterLights.garland(
        c,
        Offset(-x * side, y + 14),
        Offset(x * side, y - 3),
        12.0 + i * 2,
        6 + 4 * i,
        1.55,
      );
    }
    _baubles(c);
    _footlights(c);
    _gift(c, const Offset(25, 345), const Size(64, 40), false);
    _gift(c, const Offset(71, 359), const Size(33, 31), true);
    _gift(c, const Offset(-65, 349), const Size(45, 43), true);
    _gift(c, const Offset(-30, 367), const Size(36, 28), false);
    WinterLights.star(c, crown, 20);
  }

  void _fronds(Canvas c, double y, double width, double drop) {
    const green = [0xff0a2829, 0xff104038, 0xff1b5646, 0xff346956, 0xff55816b];
    final shade = Path()
      ..moveTo(0, y)
      ..lineTo(-width * .86, y + drop * .75)
      ..quadraticBezierTo(0, y + drop * 1.2, width * .86, y + drop * .75)
      ..close();
    c.drawPath(shade, _color..color = const Color(0xff0a2829));
    for (var n = 0; n < 13; n++) {
      final v = (n.isEven ? -1 : 1) * (1 - n / 13);
      final x = v * width * (.85 + .21 * _random.nextDouble());
      final foot = drop * (.97 - .31 * v.abs() + _random.nextDouble() * .21);
      final root = Offset(x * .12, y + 6 * _random.nextDouble());
      final tip = Offset(x, y + foot);
      final mid = Offset(x * .59, y + foot * .8);
      final branch = Path()
        ..moveTo(root.dx, root.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, tip.dx, tip.dy);
      _line.strokeWidth = (9 + width * .042) * (1 - .37 * v.abs());
      c.drawPath(branch, _line..color = Color(green[n % 2]));
      final needles = Path();
      for (var j = 1; j <= 16; j++) {
        final t = j / 16;
        final a = Offset.lerp(root, mid, t)!;
        final b = Offset.lerp(mid, tip, t)!;
        final p = Offset.lerp(a, b, t)!;
        final length = (4 + _random.nextDouble() * 8) * (1.24 - .55 * t);
        for (final side in const [-1, 1]) {
          final q =
              p +
              Offset.fromDirection(
                (b - a).direction + side * (.62 + .5 * _random.nextDouble()),
                length,
              );
          needles
            ..moveTo(p.dx, p.dy)
            ..lineTo(q.dx, q.dy);
        }
      }
      _line.strokeWidth = 1.15 + _random.nextDouble() * 1.15;
      c.drawPath(needles, _line..color = Color(green[1 + _random.nextInt(4)]));
      if (n.isEven) {
        c.save();
        c.translate(-.4, -1.6);
        c.drawPath(
          needles,
          _line
            ..color = const Color(0x629cd0be)
            ..strokeWidth = .97,
        );
        c.restore();
      }
    }
  }

  void _baubles(Canvas c) {
    for (var i = 0; i < 32; i++) {
      final y = 85 + i * 8.03;
      final span = (y - 30) * .32;
      final x = ((i * .38197 + .72) % 1 * 2 - 1) * span;
      final bronze = i % 3 == 1;
      final r = 3.3 + _random.nextDouble() * 3 + y * .008;
      c.save();
      c.translate(x, y);
      c.scale(r);
      c.drawCircle(
        const Offset(0, .3),
        1.1,
        _color..color = const Color(0x66090c15),
      );
      c.drawRect(
        const Rect.fromLTWH(-.25, -1.24, .5, .38),
        _color..color = WinterLights.gold,
      );
      final ball = Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-.4, -.5),
          1.63,
          bronze
              ? const [
                  Color(0xfffff8d7),
                  Color(0xffeac070),
                  Color(0xff824522),
                  Color(0xffffdba3),
                ]
              : const [
                  Color(0xffffa08b),
                  Color(0xffc3373c),
                  Color(0xff601429),
                  Color(0xffef6852),
                ],
          const [0, .39, .82, 1],
        );
      c.drawCircle(Offset.zero, 1, ball);
      ball.shader!.dispose();
      c.drawCircle(
        const Offset(-.42, -.46),
        .18,
        _color..color = WinterLights.ivory,
      );
      c.restore();
      if (i % 3 == 0) WinterLights.glow(c, Offset(-x, y + 5), r * 1.65, .82);
    }
  }

  void _footlights(Canvas c) {
    final pool = Paint()
      ..shader = ui.Gradient.radial(
        Offset.zero,
        1,
        const [Color(0x9affd999), Color(0x55ffae5c), Color(0x00ff9c52)],
        const [0, .28, 1],
      );
    c.save();
    c.translate(0, 389);
    c.scale(189, 35);
    c.drawCircle(Offset.zero, 1, pool);
    c.restore();
    pool.shader!.dispose();
    for (var i = 0; i < 48; i++) {
      final x = _random.nextDouble() * 245 - 118;
      final y = 390 + math.sin(i) * 6 + _random.nextDouble() * 13;
      final extent = _random.nextDouble() * 16 + 1.0;
      _line
        ..color = const Color(0x47ffd9a0)
        ..strokeWidth = .88;
      c.drawLine(Offset(x, y), Offset(x + extent, y), _line);
    }
  }

  void _gift(Canvas c, Offset p, Size size, bool wine) {
    c.save();
    c.translate(p.dx, p.dy);
    final w = size.width, h = size.height;
    final ribbon = wine ? WinterLights.gold : const Color(0xff9f3344);
    final paper = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w * .75, h * .6),
        wine
            ? const [Color(0xff842338), Color(0xffcb4452), Color(0xff891831)]
            : const [Color(0xffb46c43), Color(0xffffdfa2), Color(0xffce884f)],
        const [0, .43, 1],
      );
    c.drawOval(
      Rect.fromLTWH(-7, h - 5, w + 17, 11),
      _color..color = const Color(0x66220e14),
    );
    c.drawRect(Offset.zero & size, paper);
    c.drawRect(
      Rect.fromLTWH(w * .78, 0, w * .22, h),
      _color..color = const Color(0x65240716),
    );
    c.drawRect(
      Rect.fromLTWH(0, 4, w, 4),
      _color..color = const Color(0x53200813),
    );
    c.drawRRect(
      RRect.fromLTRBR(-1, -2, w + 1, 5, const Radius.circular(1)),
      paper,
    );
    paper.shader!.dispose();
    _line
      ..strokeWidth = 1
      ..color = const Color(0xbfffeaab);
    c.drawLine(const Offset(0, -1), Offset(w, -1), _line);
    c.drawLine(
      Offset(w * .78, 6),
      Offset(w * .78, h),
      _line..color = const Color(0x75ffcc91),
    );
    _bow(c, w * .39, h, ribbon);
    c.restore();
  }

  void _bow(Canvas c, double x, double h, Color ribbon) {
    c.translate(x, -1);
    c.drawRect(Rect.fromLTWH(-3.5, 0, 7, h + 1), _color..color = ribbon);
    c.drawLine(
      const Offset(-2.3, 0),
      Offset(-2.3, h),
      _line..color = const Color(0x89ffedd1),
    );
    for (var i = 0; i < 2; i++) {
      c.scale(-1, 1);
      final bow = Path()
        ..moveTo(0, 0)
        ..cubicTo(13, -17, 18, -1, 0, 0);
      c.drawPath(
        bow,
        _line
          ..color = const Color(0x50361013)
          ..strokeWidth = 4.6,
      );
      c.drawPath(
        bow,
        _line
          ..color = ribbon
          ..strokeWidth = 3.2,
      );
      c.drawPath(
        bow,
        _line
          ..color = const Color(0x9cffd18f)
          ..strokeWidth = .82,
      );
    }
    c.drawCircle(Offset.zero, 3.4, _color..color = ribbon);
    WinterLights.glint(c, const Offset(-.6, -1), 3.5, .9);
  }
}
