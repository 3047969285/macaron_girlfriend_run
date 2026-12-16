import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 序章由翻页动画驱动，纸片共用透明画幅，没有额外的时钟或图片请求。
class StoryVignette extends StatelessWidget {
  const StoryVignette({
    super.key,
    required this.world,
    required this.page,
    required this.progress,
  });

  final int world;
  final int page;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final t = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    return Center(
      child: AspectRatio(
        aspectRatio: 360 / 312,
        child: Transform.scale(
          scale: .86 + .14 * t,
          child: Transform.rotate(
            angle: (1 - t) * (page.isEven ? -.12 : .12),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _Vignette(SongWorldTheme.forWorld(world), page),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _cream = Color(0xfffff6dc);
const _gold = Color(0xffffd487);
const _rose = Color(0xffcb5060);
const _dark = Color(0xff512d40);
const _shade = Color(0x6e290f23);
const _edge = Color(0xffa66b53);
const _white = Color(0xfffffef2);

class _Vignette extends CustomPainter {
  const _Vignette(this.theme, this.page);
  final SongWorldTheme theme;
  final int page;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 312);
    // 限住纸片投影的外沿，避免小尺寸下阴影进入左侧正文。
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 360, 312),
        const Radius.circular(18),
      ),
    );
    final paper = _Paper(canvas, page);
    paper.dust(theme.light);
    switch (theme) {
      case SongWorldTheme.firstLove:
        switch (page) {
          case 0:
            paper.photograph();
          case 1:
            paper.pastries();
          default:
            paper.umbrella();
        }
      case SongWorldTheme.whiteHorse:
        paper.scarf();
      case SongWorldTheme.reflection:
        paper.window();
      case SongWorldTheme.quietLove:
        paper.arbour();
      case SongWorldTheme.dawn:
        paper.clock();
      case SongWorldTheme.lost:
        paper.tea();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Vignette old) => theme != old.theme || page != old.page;
}

class _Paper {
  _Paper(this.c, this.page);
  final Canvas c;
  final int page;
  final paint = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  // 各色纸面复用同一张颗粒分布。用局部裁剪让空白部分始终透明。
  static final _grain = Float32List.fromList([
    for (var i = 0; i < 4100; i++) ...[
      (i * 83.8347) % 360,
      (i * 54.2181 + i * i * .00013) % 312,
    ],
  ]);

  void paper(Path p, Color top, Color bottom, {bool lifted = false}) {
    final bounds = p.getBounds();
    if (lifted) c.drawShadow(p, _shade, 8, false);
    paint
      ..style = PaintingStyle.fill
      ..color = _white
      ..shader = ui.Gradient.linear(bounds.topLeft, bounds.bottomRight, [
        top,
        bottom,
      ]);
    c.drawPath(p, paint);
    paint.shader = null;
    c.save();
    c.clipPath(p);
    paint
      ..color = const Color(0x4dffeccf)
      ..strokeWidth = 1.1;
    c.drawRawPoints(ui.PointMode.points, _grain, paint);
    c.restore();
  }

  void fill(Path p, Color color) {
    c.drawPath(
      p,
      paint
        ..style = PaintingStyle.fill
        ..color = color,
    );
  }

  void line(Path p, Color color, double width) {
    c.drawPath(
      p,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  void thread(
    double x,
    double y,
    double u,
    double v,
    Color color,
    double width,
  ) {
    c.drawLine(
      Offset(x, y),
      Offset(u, v),
      paint
        ..color = color
        ..strokeWidth = width,
    );
  }

  void dot(double x, double y, double r, Color color) {
    c.drawCircle(
      Offset(x, y),
      r,
      paint
        ..style = PaintingStyle.fill
        ..color = color,
    );
  }

  Path box(double x, double y, double w, double h, [double r = 0]) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
    );

  Path circle(double x, double y, double r) =>
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  void dust(Color tint) {
    c.save();
    c.translate(180, 155);
    c.scale(174, 149);
    final haze = Paint()
      ..shader = ui.Gradient.radial(Offset.zero, 1, [
        tint.withValues(alpha: .32),
        tint.withValues(alpha: 0),
      ]);
    c.drawCircle(Offset.zero, 1, haze);
    c.restore();
    for (var i = 0; i < 36; i++) {
      final angle = i * 2.4 + .3 * page;
      final x = 180 + math.cos(angle) * (142 + 6 * (i % 4));
      final y = 155 + math.sin(angle) * (116 + 6 * (i % 5));
      dot(x, y, i % 3 * .65 + .7, _gold);
      if (i % 5 == 0) star(x, y, 8);
    }
  }

  void star(double x, double y, double r) {
    final s = Path()
      ..moveTo(x, y - r)
      ..quadraticBezierTo(x + 1, y - 1, x + r * .7, y)
      ..quadraticBezierTo(x + 1, y + 1, x, y + r)
      ..quadraticBezierTo(x - 1, y + 1, x - r * .7, y)
      ..quadraticBezierTo(x - 1, y - 1, x, y - r);
    fill(s, _cream);
  }

  void heart(double x, double y, double r, Color color) {
    c.save();
    c.translate(x, y);
    c.scale(r);
    fill(
      Path()
        ..moveTo(0, .94)
        ..cubicTo(-1.94, -.48, -.5, -1.39, 0, -.5)
        ..cubicTo(.5, -1.39, 1.94, -.48, 0, .94),
      color,
    );
    c.restore();
  }

  void letter(double x, double y, double angle) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    final base = box(-51, -31, 102, 62, 2);
    c.drawShadow(base, _shade, 6, false);
    fill(base, const Color(0xffffe6b9));
    final fold = Path()
      ..moveTo(-51, 31)
      ..lineTo(0, -11)
      ..lineTo(51, 31);
    fill(fold, _cream);
    line(fold, _edge, 1);
    final flap = Path()
      ..moveTo(-51, -31)
      ..lineTo(0, 7)
      ..lineTo(51, -31);
    fill(flap, _white);
    line(flap, _edge, 1.3);
    dot(0, 5, 11, _dark);
    dot(0, 4, 10, _rose);
    line(circle(0, 4, 8), const Color(0xffff9c85), 1);
    heart(0, 4, 5, _gold);
    c.restore();
  }
}

extension _Rain on _Paper {
  void photograph() {
    c.save();
    c.translate(180, 154);
    c.rotate(-.126);
    c.translate(-180, -154);
    paper(
      box(57, 44, 246, 226, 3),
      _white,
      const Color(0xfff2d4ae),
      lifted: true,
    );
    final scene = box(69, 56, 222, 172);
    paper(scene, const Color(0xff627794), const Color(0xffffac8b));
    c.save();
    c.clipPath(scene);
    city();
    silhouettes();
    c.restore();
    line(scene, const Color(0x8c715267), 1.2);
    for (var i = 0; i < 3; i++) {
      thread(
        81,
        241 + i * 6,
        141 - i * 12,
        241 + i * 6,
        const Color(0xffccab92),
        1.6,
      );
    }
    heart(268, 249, 10, _rose);
    tape();
    c.restore();
  }

  void silhouettes() {
    for (final absent in [false, true]) {
      c.save();
      c.translate(absent ? 212 : 151, absent ? 143 : 154);
      c.rotate(absent ? -.09 : .095);
      final body = Path()
        ..moveTo(-12, 19)
        ..lineTo(-13, 30)
        ..quadraticBezierTo(-42, 32, -46, 47)
        ..lineTo(-55, 112)
        ..lineTo(41, 112)
        ..lineTo(37, 49)
        ..quadraticBezierTo(33, 34, 12, 31)
        ..lineTo(11, 18)
        ..cubicTo(29, 4, 22, -25, 0, -25)
        ..cubicTo(-26, -24, -27, 5, -12, 19);
      if (absent) {
        fill(body, const Color(0x75fff4dc));
        final outline = (body..close()).computeMetrics().first;
        for (var t = 0.0; t < outline.length; t += 9) {
          line(outline.extractPath(t, t + 4.5), _cream, 1.6);
        }
      } else {
        fill(body, _dark);
        dot(-11, -24, 12, _dark);
        fill(
          Path()
            ..moveTo(-15, 4)
            ..quadraticBezierTo(-33, 42, -24, 71)
            ..quadraticBezierTo(7, 53, 13, 12),
          _dark,
        );
        line(
          Path()
            ..moveTo(-23, 28)
            ..quadraticBezierTo(-5, 41, 21, 29),
          _rose,
          10,
        );
        line(
          Path()
            ..moveTo(-12, 34)
            ..quadraticBezierTo(-28, 42, -21, 82),
          _rose,
          10,
        );
        heart(-15, -18, 6, _gold);
      }
      c.restore();
    }
  }

  void city() {
    dot(245, 93, 24, const Color(0x54fff1ab));
    dot(245, 93, 16, const Color(0xffffebba));
    for (var i = 0; i < 14; i++) {
      final x = 65.0 + i * 17;
      final h = 130.0 + (i * 47) % 36;
      fill(
        box(x, h, 18, 98),
        i.isEven ? const Color(0xb354455d) : const Color(0x915f5871),
      );
      for (var j = 0; j < 4; j++) {
        dot(x + 6 + (j % 2) * 6, h + 8 + j * 11, 1.7, _gold);
      }
    }
    for (var i = 0; i < 19; i++) {
      final x = 85.0 + (i * 73) % 194;
      final y = 63.0 + (i * 37) % 63;
      dot(x, y, 1.1, _cream);
    }
  }

  void tape() {
    c.save();
    c.translate(180, 44);
    c.rotate(.08);
    final strip = Path()
      ..moveTo(-50, -12)
      ..lineTo(50, -12);
    for (var i = 0; i < 8; i++) {
      strip.lineTo(50 - i % 2 * 3, -9 + i * 3);
    }
    strip.lineTo(-50, 12);
    for (var i = 0; i < 8; i++) {
      strip.lineTo(-50 + i % 2 * 3, 9 - i * 3);
    }
    fill(strip, const Color(0xcbedc687));
    for (var i = 0; i < 9; i++) {
      thread(-43 + i * 10, 8, -40 + i * 10, -9, const Color(0x59fff5c9), 1);
    }
    c.restore();
  }

  void pastries() {
    c.save();
    c.translate(180, 163);
    c.rotate(-.13);
    c.translate(-180, -163);
    paper(box(40, 79, 280, 184, 9), _rose, _dark, lifted: true);
    paper(box(40, 70, 280, 180, 8), _cream, const Color(0xffdfa474));
    fill(box(49, 79, 262, 162, 5), const Color(0xff783847));
    line(box(46, 76, 268, 168, 7), _edge, 1);
    for (final theme in SongWorldTheme.values) {
      final i = theme.index;
      c.save();
      c.translate(94 + (i % 3) * 86, 120 + (i ~/ 3) * 79);
      c.rotate(i.isEven ? .13 : -.16);
      macaron(theme.light);
      c.restore();
    }
    c.restore();
    letter(243, 65, .21);
  }

  void macaron(Color tint) {
    final light = Color.lerp(tint, _white, .5)!;
    final deep = Color.lerp(tint, _dark, .38)!;
    dot(2, 4, 34, const Color(0x73221021));
    fill(box(-35, -10, 70, 37, 18), deep);
    fill(box(-35, -10, 70, 16, 8), _cream);
    for (final y in [-9.0, 8.0]) {
      for (var i = 0; i < 22; i++) {
        dot(
          -31 + i * 3,
          y,
          2.4 + math.sin(i * 11) * .9,
          i.isEven ? deep : tint,
        );
      }
    }
    final shell = Path()
      ..moveTo(-35, -10)
      ..cubicTo(-32, -39, 32, -39, 35, -10)
      ..quadraticBezierTo(0, -2, -35, -10);
    fill(shell, tint);
    line(
      Path()
        ..moveTo(-26, -19)
        ..quadraticBezierTo(-16, -29, 7, -26),
      light,
      3,
    );
    line(
      Path()
        ..moveTo(-26, 16)
        ..quadraticBezierTo(2, 26, 25, 16),
      tint,
      6,
    );
    for (var i = 0; i < 12; i++) {
      dot(-23 + (i * 17) % 46, -12 - (i * 7) % 12, .85, light);
    }
    star(-17, -22, 5);
  }

  void umbrella() {
    for (var i = 0; i < 44; i++) {
      final x = 48.0 + (i * 79) % 267;
      final y = 36.0 + (i * 83) % 213;
      thread(x, y, x - 6, y + 14 + i % 4, const Color(0x91c5e5fc), 1.4);
      if (i % 5 == 0) dot(x - 6, y + 15, 2, _white);
    }
    c.save();
    c.translate(177, 150);
    c.rotate(-.2);
    c.translate(-177, -150);
    final pole = Path()
      ..moveTo(177, 30)
      ..lineTo(177, 243)
      ..cubicTo(177, 281, 132, 274, 138, 245);
    line(pole, _dark, 9);
    line(pole, _gold, 4.2);
    for (var i = 0; i < 4; i++) {
      final x = 39.0 + 69 * i;
      const control = [47.0, 116.0, 177.0, 238.0, 307.0];
      final canopy = Path()
        ..moveTo(177, 47)
        ..quadraticBezierTo(control[i], i == 0 ? 54 : 48, x, 158)
        ..quadraticBezierTo(x + 34, 132, x + 69, 158)
        ..quadraticBezierTo(control[i + 1], i == 3 ? 54 : 48, 177, 47);

      paper(
        canopy,
        _cream,
        i.isEven ? const Color(0xffffb52c) : const Color(0xffef8c26),
      );
      line(canopy, const Color(0xffc77935), 1.6);
      dot(x, 158, 3, _cream);
    }
    dot(315, 158, 3, _cream);
    dot(177, 46, 6, _gold);
    line(
      Path()
        ..moveTo(63, 112)
        ..quadraticBezierTo(75, 78, 124, 64),
      _white,
      3,
    );
    heart(208, 115, 12, _rose);
    c.restore();
  }
}

extension _Keepsakes on _Paper {
  void scarf() {
    c.save();
    c.translate(178, 154);
    c.rotate((page - 1) * .12);
    c.translate(-178, -154);
    for (final y in [64.0, 79.0, 204.0]) {
      line(
        Path()
          ..moveTo(31, y)
          ..cubicTo(130, y + 37, 212, y - 64, 304, y + 14),
        const Color(0xa5ffe8bc),
        1.4,
      );
    }
    final lower = Path()
      ..moveTo(143, 88)
      ..cubicTo(249, 36, 193, 188, 313, 154)
      ..lineTo(323, 210)
      ..cubicTo(198, 262, 211, 119, 181, 149)
      ..lineTo(148, 186)
      ..close();
    paper(lower, const Color(0xffab93a1), _white, lifted: true);
    for (var i = 0; i < 11; i++) {
      thread(311, 158 + i * 5, 327 + 5 * math.sin(i), 147 + i * 6, _cream, 3);
    }
    fringe();
    c.restore();
    if (page == 2) letter(223, 229, -.18);
    bell(160.0 + page * 14, 184.0 - page * 4);
  }

  void fringe() {
    final upper = Path()
      ..moveTo(42, 120)
      ..cubicTo(122, 153, 146, 24, 215, 57)
      ..cubicTo(268, 60, 268, 132, 214, 159)
      ..cubicTo(144, 180, 146, 229, 87, 254)
      ..lineTo(55, 206)
      ..cubicTo(106, 187, 111, 143, 160, 128)
      ..cubicTo(127, 139, 118, 193, 52, 179)
      ..close();
    paper(upper, _white, const Color(0xffd9c3b9), lifted: true);
    line(upper, const Color(0xffefcea3), 1.9);
    line(
      Path()
        ..moveTo(53, 129)
        ..cubicTo(133, 143, 166, 35, 224, 73),
      _white,
      4.7,
    );
    line(
      Path()
        ..moveTo(143, 135)
        ..cubicTo(221, 100, 252, 96, 207, 65),
      const Color(0x6b9c7686),
      7,
    );
    for (var i = 0; i < 11; i++) {
      thread(59 + i * 2.7, 211 + i * 4, 47 + i * 2.4, 222 + i * 4, _cream, 3);
      thread(45, 123 + i * 5, 25 + 4 * math.cos(i), 116 + i * 5, _cream, 3);
    }
    for (final off in [0.0, 7.0]) {
      thread(75 + off, 196, 105 + off, 240, _rose, 2);
      thread(60 + off, 124, 68 + off, 179, _rose, 2);
    }
  }

  void bell(double x, double y) {
    c.save();
    c.translate(x, y);
    line(
      Path()
        ..moveTo(-3, -12)
        ..quadraticBezierTo(-36, -66, -1, -66)
        ..quadraticBezierTo(31, -65, 2, -12),
      _rose,
      3,
    );
    line(circle(0, -19, 7), _gold, 4);
    paper(circle(0, 0, 20), _cream, const Color(0xffd3801c), lifted: true);
    dot(-7, -10, 3, _white);
    thread(-21, -1, 21, -1, _edge, 3);
    thread(-21, -3, 21, -3, _gold, 3);
    dot(0, 8, 4, _dark);
    thread(0, 8, 0, 20, _dark, 2);
    c.restore();
  }

  void window() {
    final frame = box(46, 45, 268, 207, 30);
    paper(frame, _cream, const Color(0xff8ca5aa), lifted: true);
    line(box(52, 51, 256, 195, 26), _white, 1.3);
    final glass = box(62, 61, 236, 173, 21);
    paper(glass, const Color(0xff39647f), const Color(0xff83c1c7));
    c.save();
    c.clipPath(glass);
    city();
    fill(glass, const Color(0x5582b7ca));
    for (var i = 0; i < 38; i++) {
      final x = 67.0 + (91 * i) % 229;
      final y = 69.0 + (13 * i) % 164;
      dot(x, y, i % 3 + 1, const Color(0x8ec8edf4));
      dot(x - .7, y - 1.2, .9, _white);
      if (i % 4 == 0) thread(x, y, x + 1, y - 15, const Color(0x47f3ffff), 1);
    }
    for (final x in [86.0, 266.0]) {
      thread(x, 53, x - 42, 218, const Color(0x1bffffff), 22);
      thread(x + 19, 52, x - 23, 218, const Color(0x38ffffff), 4);
    }
    c.restore();
    line(glass, const Color(0xff395367), 4);
    thread(192, 57, 192, 236, const Color(0xffb3b5a8), 6);
    thread(195, 60, 195, 235, _cream, 2);
    final half = Path()
      ..moveTo(172, 121)
      ..cubicTo(151, 75, 90, 114, 125, 154)
      ..quadraticBezierTo(149, 177, 172, 192);
    line(half, const Color(0x66653846), 13);
    line(half, const Color(0xd9fff8e5), 9);
    line(half, _rose, 3);
    star(125, 109, 8);
    if (page > 0) ticket(211, 238, -.22);
    if (page == 2) ticket(122, 244, .11);
  }

  void ticket(double x, double y, double tilt) {
    c.save();
    c.translate(x, y);
    c.rotate(tilt);
    final stub = box(-54, -23, 108, 46, 5);
    c.drawShadow(stub, _shade, 6, false);
    fill(stub, _cream);
    fill(box(-54, -22, 108, 8, 2), _rose);
    for (var i = 0; i < 7; i++) {
      dot(24, -13 + i * 5, 1.2, _edge);
    }
    for (var i = 0; i < 8; i++) {
      thread(31 + i * 2, -6, 31 + i * 2, 15, _dark, i % 3 == 0 ? 1.8 : .9);
    }
    heart(-33, 4, 10, _rose);
    thread(-17, 0, 14, 0, _edge, 2);
    thread(-17, 9, 7, 9, _edge, 2);
    c.restore();
  }

  void arbour() {
    final arch = Path()
      ..moveTo(68, 257)
      ..lineTo(68, 152)
      ..cubicTo(68, 12, 292, 12, 292, 152)
      ..lineTo(292, 257);
    line(arch, _dark, 24);
    line(arch, _edge, 18);
    line(arch, _gold, 3);
    for (final x in [68.0, 292.0]) {
      fill(box(x - 18, 248, 36, 15, 3), _edge);
      thread(x - 18, 250, x + 18, 250, _gold, 3);
    }
    final metric = arch.computeMetrics().first;
    for (var i = 0; i < 42; i++) {
      final p = metric.getTangentForOffset(metric.length * i / 42)!;
      c.save();
      c.translate(p.position.dx, p.position.dy);
      c.rotate(p.angle);
      c.scale(1, i.isEven ? 1 : -1);
      fill(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(0, 23, -19, 27)
          ..quadraticBezierTo(-21, 4, 0, 0),
        i % 3 == 0 ? const Color(0xff84b7a0) : const Color(0xff497570),
      );
      thread(-1, 1, -14, 20, const Color(0xffb6d3a6), 1.2);
      c.restore();
    }
    for (var i = 0; i < 15; i++) {
      final t = metric.getTangentForOffset(metric.length * (i + .5) / 15)!;
      flower(
        t.position.translate(8 * math.sin(i * 11), 8 * math.cos(i * 7)),
        13 + (i % 3) * 3.0,
        i,
      );
    }
    for (var i = 0; i < 5; i++) {
      final x = 110.0 + i * 35;
      final y = 105.0 + 23 * (i % 3) + 7 * math.sin(page + i);
      thread(x, 70, x, y, _cream, .9);
      star(x, y, 10);
      dot(x, y, 12, const Color(0x33fff1be));
    }
    if (page == 0) heart(180, 191, 29, _gold);
    if (page == 1) letter(180, 201, -.14);
    if (page == 2) {
      heart(159, 193, 30, _rose);
      heart(198, 202, 27, _gold);
    }
  }

  void flower(Offset point, double r, int index) {
    c.save();
    c.translate(point.dx, point.dy);
    c.rotate(index * .8);
    final petals = const [
      Color(0xfff8a6bb),
      Color(0xffed849f),
      Color(0xffd6b2ee),
    ];
    for (var i = 0; i < 5; i++) {
      c.rotate(math.pi * .4);
      dot(0, -r * .56, r * .54, const Color(0xff854560));
      dot(0, -r * .59, r * .49, petals[(index + page) % 3]);
      thread(0, -r * .11, 0, -r * .7, const Color(0xb6fff2d2), 1.2);
    }
    dot(0, 0, r * .34, _rose);
    dot(-1, -1, r * .23, _gold);
    dot(-2, -2, 1.2, _white);
    c.restore();
  }
}

extension _Reunion on _Paper {
  void clock() {
    c.save();
    c.translate(180, 166);
    c.rotate((page - 1) * .075);
    final spring = Path()
      ..moveTo(-107, -75)
      ..quadraticBezierTo(0, -184, 107, -75);
    line(spring, _edge, 7);
    line(spring, _gold, 3);
    thread(0, -123, 0, -92, _gold, 5);
    fill(box(-19, -129, 38, 11, 4), _gold);
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      thread(52, 71, 74, 108, _edge, 13);
      thread(52, 71, 74, 108, _gold, 5);
      c.translate(82, -78);
      c.rotate(.68);
      dot(0, -39, 6, _gold);
      final dome = Path()
        ..moveTo(-48, 0)
        ..cubicTo(-46, -56, 46, -56, 48, 0)
        ..close();
      fill(dome, _rose);
      line(dome, _gold, 3);
      line(
        Path()
          ..moveTo(-32, -20)
          ..quadraticBezierTo(-27, -33, -5, -36),
        _cream,
        4,
      );
      thread(-51, 0, 51, 0, _edge, 8);
      thread(-51, -2, 51, -2, _gold, 4);
      c.restore();
    }
    dot(0, 3, 103, _edge);
    dot(0, 0, 101, _rose);
    dot(0, 0, 92, _gold);
    dot(0, 0, 88, _edge);
    dot(0, 0, 83, _cream);
    dial();
    c.restore();
    if (page == 1) star(89, 91, 29);
    if (page == 2) letter(251, 246, .18);
  }

  void dial() {
    c.save();
    for (var i = 0; i < 60; i++) {
      final hour = i % 5 == 0;
      thread(
        0,
        -77,
        0,
        hour ? -67 : -74,
        hour ? _dark : _edge,
        hour ? 3.6 : 1.4,
      );
      c.rotate(math.pi / 30);
    }
    c.restore();
    line(circle(0, 0, 62), const Color(0xffdaaa7a), 1);
    // 手写数字与两根指针都停在 5:20，无需字体加载。
    final five = Path()
      ..moveTo(-17, -44)
      ..lineTo(-28, -44)
      ..lineTo(-29, -35)
      ..cubicTo(-10, -41, -15, -19, -29, -26);
    final two = Path()
      ..moveTo(-1, -40)
      ..cubicTo(1, -50, 18, -43, 7, -34)
      ..lineTo(-1, -25)
      ..lineTo(12, -25);
    line(five, _dark, 3.1);
    dot(-9, -38, 1.9, _dark);
    dot(-9, -29, 1.9, _dark);
    line(two, _dark, 3.1);
    line(Path()..addOval(const Rect.fromLTWH(17, -44, 12, 19)), _dark, 3.1);
    for (final (angle, length, width) in const [
      (160, 44.0, 7.0),
      (120, 60.0, 4.0),
    ]) {
      c.save();
      c.rotate(angle * math.pi / 180);
      thread(0, 9, 0, -length, _dark, width);
      c.restore();
    }
    dot(0, 0, 8, _rose);
    dot(0, 0, 3, _gold);
    heart(-31, 24, 10, _rose);
  }

  void tea() {
    final shop = box(59, 62, 242, 169, 8);
    paper(shop, const Color(0xff53576e), const Color(0xff2c253d), lifted: true);
    for (var i = 0; i < 4; i++) {
      final x = 67.0 + i * 58;
      paper(
        box(x, 91, 52, 119),
        const Color(0xffffec9c),
        const Color(0xffec9366),
      );
      for (var j = 0; j < 5; j++) {
        fill(
          box(x + 3 + j * 9, 138 + j % 2 * 4, 6, 18, 2),
          j.isEven ? _edge : _rose,
        );
      }
      thread(x, 155, x + 51, 155, _edge, 3);
      thread(x + 6, 135, x + 32, 100, const Color(0x50fffcda), 5);
    }
    for (var i = 0; i < 10; i++) {
      final x = 46.0 + i * 26.8;
      final stripe = Path()
        ..moveTo(58 + i * 24.4, 47)
        ..lineTo(82.4 + i * 24.4, 47)
        ..lineTo(x + 26.8, 78)
        ..quadraticBezierTo(x + 13, 109, x, 78)
        ..close();
      fill(stripe, i.isEven ? _rose : _cream);
      line(stripe, _edge, .9);
    }
    thread(59, 46, 301, 46, _gold, 4);
    cup(117 + page * 4.0, 198, -.12, _rose);
    cup(238 - page * 4.0, 208, .12, const Color(0xff669c99));
    if (page == 2) heart(180, 122, 13, _rose);
  }

  void cup(double x, double y, double tilt, Color band) {
    c.save();
    c.translate(x, y);
    c.rotate(tilt);
    final shell = Path()
      ..moveTo(-51, -61)
      ..lineTo(51, -61)
      ..lineTo(38, 61)
      ..quadraticBezierTo(0, 76, -38, 61)
      ..close();
    c.drawShadow(shell, _shade, 7, false);
    fill(shell, const Color(0xffdda467));
    c.save();
    c.clipPath(shell);
    thread(-29, -62, -18, 68, const Color(0x66fff8ba), 15);
    for (var i = 0; i < 13; i++) {
      final x = -31.0 + (i % 7) * 10 + i ~/ 7 * 4;
      final y = 54.0 - (i ~/ 7) * 10 + 3 * math.sin(i * 2);
      dot(x, y, 5.4, _dark);
      dot(x - 1, y - 2, 1.2, const Color(0xffcc8e87));
    }
    fill(box(-50, -30, 100, 58), band);
    for (final y in [-25.0, 23.0]) {
      thread(-48, y, 48, y, _gold, 1.3);
    }
    heart(0, 0, 19, _cream);
    c.restore();
    line(shell, _cream, 2.2);
    fill(box(-49, -72, 98, 17, 5), _gold);
    fill(box(-57, -63, 114, 12, 5), _cream);
    thread(-50, -60, 48, -60, _white, 3);
    for (var i = 0; i < 2; i++) {
      final x = -10.0 + i * 22;
      final steam = Path()
        ..moveTo(x, -79)
        ..cubicTo(x - 20, -99, x + 15, -106, x, -128 + i * 13);
      line(steam, const Color(0x43fff9dc), 8);
      line(steam, const Color(0xdefff9dc), 2.2);
    }
    c.restore();
  }
}
