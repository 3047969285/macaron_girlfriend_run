import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

enum Landing { roof, passage, open, fragile, moving, trim }

/// 原点始终对齐脚底。立柱和橱窗属于后景，不向左右扩张可站立的范围。
class SongLanding {
  SongLanding(
    this.c,
    this.theme,
    this.width,
    this.kind, {
    this.drop = 0,
    this.variant = 0,
  });
  final Canvas c;
  final SongWorldTheme theme;
  final double width;
  final Landing kind;
  final double drop;
  final int variant;

  static const _gold = 0xffffd39a;
  static const _cream = 0xfffff3cd;
  final _paint = Paint();
  double get mid => width / 2;
  bool get solid => kind == Landing.roof || kind == Landing.passage;
  double get h => solid
      ? 48
      : kind == Landing.open
      ? 34
      : 27;

  void draw() {
    c.save();
    if (kind == Landing.trim) {
      _edge(0xff5d4051, _gold);
    } else {
      if (drop > 0) _supports();
      switch (theme) {
        case SongWorldTheme.firstLove:
          _cafe();
        case SongWorldTheme.whiteHorse:
          _mountain();
        case SongWorldTheme.reflection:
          _station();
        case SongWorldTheme.quietLove:
          _garden();
        case SongWorldTheme.dawn:
          _pier();
        case SongWorldTheme.lost:
          _alley();
      }
      if (kind == Landing.fragile) _splinters();
      if (kind == Landing.passage) _warning();
    }
    c.restore();
  }

  void _rect(double x, double y, double w, double height, int color) {
    c.drawRect(Rect.fromLTWH(x, y, w, height), _paint..color = Color(color));
  }

  void _dot(double x, double y, double r, int color) {
    c.drawCircle(Offset(x, y), r, _paint..color = Color(color));
  }

  void _shade(Rect r, List<int> colors, {bool across = false}) {
    final gradient = Gradient.linear(
      across ? r.centerLeft : r.topCenter,
      across ? r.centerRight : r.bottomCenter,
      colors.map(Color.new).toList(),
      List.generate(colors.length, (i) => i / (colors.length - 1)),
    );
    c.drawRect(r, _paint..shader = gradient);
    _paint.shader = null;
    gradient.dispose();
  }

  void _stroke(Path path, int color, double weight) {
    c.drawPath(
      path,
      Paint()
        ..color = Color(color)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = weight,
    );
  }

  void _line(
    double x,
    double y,
    double endX,
    double endY,
    int color,
    double weight,
  ) {
    c.drawLine(
      Offset(x, y),
      Offset(endX, endY),
      _paint
        ..color = Color(color)
        ..strokeWidth = weight,
    );
  }

  void _edge(int base, int light) {
    _rect(0, 0, width, 6, base);
    _rect(1, .8, width - 2, 2, light);
    _rect(3, 3, width - 6, 1, 0x99ffd693);
    for (final x in [3.0, width - 3]) {
      _dot(x, 3, 2.2, 0xffca8851);
      _dot(x, 2.4, 1.3, _cream);
    }
  }

  void _supports() {
    final inset = math.min(14.0, width * .14);
    final end = drop;
    if (theme == SongWorldTheme.firstLove) _shopFront(inset, end);
    for (final x in [inset, width - inset]) {
      final dir = x < mid ? 1.0 : -1.0;
      final brace = math.min(42.0, (mid - inset) * .83);
      final arch = Path()
        ..moveTo(x, h + 49)
        ..quadraticBezierTo(x + dir * 2, h + 2, x + dir * brace, h - 3);
      _stroke(arch, 0xb4322735, 5);
      _stroke(arch, 0xc9ffd7a2, 1);
      _shade(Rect.fromLTRB(x - 4, h * .58, x + 4, end), [
        0xd6342739,
        0xb6644e4b,
        0x98ffe2a1,
        0xbe463440,
        0xd3272431,
      ], across: true);
      for (final y in [h + 7, end - 15]) {
        _rect(x - 6, y, 12, 4, 0xcf3a2531);
        _rect(x - 5, y, 10, 1.4, 0xd6e7b879);
      }
      _rect(x - 6, end - 10, 12, 10, 0xbf362335);
    }
  }

  void _shopFront(double left, double bottom) {
    final window = Rect.fromLTRB(left, 14, width - left, bottom);
    _shade(window, [
      0xda342132,
      0xab99543c,
      0x89ffc788,
      0x982d2531,
      0xc42d2333,
    ]);
    final panes = (window.width / 54).ceil();
    final gap = window.width / panes;
    for (var i = 0; i < panes; i++) {
      final x = left + i * gap;
      _rect(x, h, 3, bottom - h, 0xb5332636);
      _rect(x + 3, h, 1, bottom - h, 0x99ffe2b9);
      final shine = Path()
        ..moveTo(x + 6, h + 55)
        ..relativeLineTo(gap * .56, -46)
        ..relativeLineTo(gap * .25, 0)
        ..relativeLineTo(-gap * .56, 46)
        ..close();
      c.drawPath(shine, _paint..color = const Color(0x21fff7dd));
      if (i.isEven) _bulb(x + gap * .55, h + 23);
    }
    _rect(left, h + 7, window.width, 4, 0xcb48313c);
    _rect(left, bottom - 17, window.width, 17, 0xc6442d35);
    _rect(left, bottom - 17, window.width, 1.5, 0x90ffce88);
  }

  void _bulb(double x, double y) {
    _line(x, h * .75, x, y, 0xc8403036, 1.6);
    final glow = Gradient.radial(Offset(x, y), 24, const [
      Color(0xe3ffce6d),
      Color(0x00ff9c53),
    ]);
    c.drawCircle(Offset(x, y), 24, _paint..shader = glow);
    _paint.shader = null;
    glow.dispose();
    _dot(x, y, 4.6, _cream);
    c.drawArc(
      Rect.fromCenter(center: Offset(x, y - 1), width: 19, height: 12),
      math.pi,
      math.pi,
      true,
      _paint..color = const Color(0xff9f654a),
    );
    _rect(x - 9, y - 2, 18, 1.6, _gold);
  }

  // 布面的透视线向上收。最上一根铜边与可落脚宽度一致。
  void _cafe() {
    final wall = solid || kind == Landing.moving;
    final striped = kind != Landing.fragile && kind != Landing.moving;
    if (solid && variant.isEven && kind != Landing.passage) {
      _glass(0xff453442, 0xffa26059, 0xffffd498);
      if (width >= 96) _flowers(width - 28, 9, 0xfff2a2aa);
      return;
    }
    if (!striped) {
      _glass(0xff733544, 0xffbc6e5d, 0xfff8c38b);
      return;
    }
    final hem = h - 8;
    final n = math.max(3, (width / 25).round() | 1);
    final stride = width / n;
    if (wall) _rect(0, 3, width, h - 3, 0xff533344);
    final dark = variant.isOdd ? 0xffa14250 : 0xff824356;
    for (var i = 0; i < n; i++) {
      final x = i * stride;
      final k = x + stride / 2;
      final piece = Path()
        ..moveTo(x, 3)
        ..lineTo(x + stride + .4, 3)
        ..lineTo(x + stride + .4, hem)
        ..quadraticBezierTo(k, h + 6, x, hem)
        ..close();
      c.drawPath(piece, _paint..color = Color(i.isEven ? dark : 0xffffd4ac));
      _stroke(
        Path()
          ..moveTo(x + 1, hem - 1)
          ..quadraticBezierTo(k, h + 3, x + stride - 1, hem - 1),
        _gold,
        1.3,
      );
    }
    _shade(Rect.fromLTRB(0, 3, width, hem), [
      0x923e2035,
      0x11ffb18e,
      0x55fff8c9,
      0x11ffc0b5,
      0xc1351d2b,
    ]);
    _rect(0, hem - 3, width, 1.3, _cream);
    _edge(0xff4f3443, _cream);
    if (kind == Landing.open && width >= 96) _flowers(3, 7, 0xffdf8d9b);
  }

  void _flowers(double left, double top, int bloom) {
    for (var j = 0; j < 3; j++) {
      for (var i = 0; i < 5 - j; i++) {
        final x = left + 5 + j * 7 + math.sin(i * 2.8 + j) * 3;
        final y = top + i * 6.8;
        _dot(x + 1, y + 2, 5, 0xff31493f);
        _dot(x - 1, y, 3.6, (i + j).isEven ? 0xff8d9e65 : 0xff66825c);
        if ((i + j) % 3 != 0) continue;
        _dot(x, y + 2, 4, 0xff935069);
        _dot(x - 1, y, 3.6, bloom);
        _dot(x - 2, y - 1, 1.7, _cream);
      }
    }
  }

  void _glass(int frame, int sash, int light) {
    _rect(0, 3, width, h - 3, frame);
    final n = math.max(2, (width / 34).round());
    final stride = (width - 8) / n;
    _shade(Rect.fromLTRB(4, 6, width - 4, h - 5), [frame, sash, light]);
    for (var i = 0; i < n; i++) {
      final x = 4 + i * stride;
      _line(x + stride * .34, h - 5, x + stride * .72, 6, 0x68fffcdd, 4);
      _rect(x, 6, 3, h - 10, frame);
      _rect(x + 3, 6, 1, h - 10, light);
    }
    _rect(3, h - 4, width - 6, 1.5, sash);
    _edge(frame, light);
  }

  void _span(double y, double depth, int color, {double stroke = 2}) {
    final rope = Path()
      ..moveTo(6, y)
      ..quadraticBezierTo(mid, y + depth * 2, width - 6, y);
    _stroke(rope, color, stroke);
  }

  void _tassel(double x, double y) {
    _line(x, y, x, y + 26, 0xff8f3431, 2);
    _dot(x, y + 4, 4.6, 0xff581e25);
    _dot(x, y + 4, 3, 0xffffab52);
    final tassel = Path()
      ..moveTo(x - 2, y + 9)
      ..lineTo(x + 2, y + 9)
      ..lineTo(x + 6, y + 24)
      ..lineTo(x - 4, y + 24)
      ..close();
    c.drawPath(tassel, _paint..color = const Color(0xffae3331));
    _line(x, y + 10, x + 1, y + 24, 0xffff9661, 1.4);
    _rect(x - 3, y + 10, 6, 2, _gold);
  }

  // 山道的栈桥用交叉木榫承重，朱缨只挂在固定驿台。
  void _mountain() {
    final fixed = kind == Landing.open || solid;
    if (fixed) {
      if (drop > 0) _ropeBridge();
      _span(h - 12, 17, 0xff493037, stroke: 4);
      _span(h - 12, 16, 0xffd8a265, stroke: 1.4);
      final offset = math.min(width * .23, 32.0);
      _tassel(offset, h - 6);
      if (width >= 130) _tassel(width - offset, h - 6);
    }
    _rect(0, 2, width, 13, 0xff462638);
    final count = (width / 21).ceil();
    for (var i = 0; i < count; i++) {
      final stride = width / count;
      final x = i * stride;
      _shade(Rect.fromLTWH(x + 1, 4, stride - 1, 9), [
        0xffe8af66,
        0xff9e4b30,
        0xff673135,
      ]);
      _dot(x + stride * .5, 8, 1.6, _gold);
    }
    _truss(13, 0xff512c2b, 0xffd99856);
    for (final x in [7.0, width - 13]) {
      _rect(x, 3, 6, h - 5, 0xff79312b);
      for (var y = 6.0; y < h - 2; y += 5) {
        _line(x - 1, y, x + 7, y + 2, 0xfff6c884, 2);
      }
    }
    _edge(0xff4d2a31, _gold);
  }

  void _ropeBridge() {
    final inset = math.min(14.0, width * .14);
    final w = width - inset * 2;
    final cable = Path()
      ..moveTo(inset, -47)
      ..quadraticBezierTo(mid, 15, width - inset, -47);
    _stroke(cable, 0xbb42242b, 4.2);
    _stroke(cable, 0xfdeeb675, 1.75);
    for (int i = 0; i <= 6; i++) {
      final x = inset + w * i / 6;
      final y = -47 + 124 * (i / 6) * (1 - i / 6);
      final post = i == 0 || i == 6;
      _line(x, y, x, 0, 0xdb492c29, post ? 6 : 3);
      _line(x, y, x, 0, 0xdfffbd75, post ? 2 : 1);
      if (post) {
        _dot(x, y - 2, 5.3, 0xff56242b);
        _dot(x, y - 3, 3.7, _gold);
        _rect(x - 5, y + 5, 10, 4, 0xffb74226);
      }
    }
  }

  void _truss(double y, int ink, int light) {
    final count = math.max(1, (width / 46).round());
    final stride = width / count;
    if (solid) _shade(Rect.fromLTRB(0, y, width, h), [ink, 0xff3e343a, ink]);
    for (var i = 0; i < count; i++) {
      final x = i * stride;
      for (final reverse in [true, false]) {
        final left = reverse ? y : h - 4;
        final right = reverse ? h - 4 : y;
        _line(x + 3, left, x + stride - 3, right, ink, 5);
        _line(x + 3, left - 1, x + stride - 3, right - 1, light, 1.5);
      }
      _dot(x + stride / 2, (y + h - 4) / 2, 2.4, light);
    }
    _rect(0, h - 6, width, 6, ink);
    _rect(0, h - 5, width, 1.5, light);
  }

  // 雪车站。薄雪压在玻璃边缘，灯在站棚下，车厢滑过时窗格显出来。
  void _station() {
    if (kind == Landing.moving) {
      _glass(0xff273655, 0xff497e91, 0xffffe3a8);
      _rect(4, h - 7, width - 8, 2, 0xffd6644a);
      return;
    }
    _glass(0xff233949, 0xff4c93a5, 0xffc5f4ff);
    final count = math.max(1, (width / 64).round());
    final stride = width / count;
    for (var i = 0; i < count; i++) {
      final x = i * stride;
      final rib = Path()
        ..moveTo(x, h - 3)
        ..quadraticBezierTo(x + stride * .5, 6, x + stride, h - 3);
      _stroke(rib, 0xff274451, 3.5);
      _stroke(rib, 0xffbbe3de, 1);
      _dot(x + stride * .5, h - 5, 2.7, _cream);
      if (drop > 0 && i.isEven) _bulb(x + stride * .5, h + 17);
    }
    final snow = Path()
      ..moveTo(0, 1)
      ..lineTo(width, 1)
      ..lineTo(width, 6);
    for (var x = width; x > 0; x -= 17) {
      snow.quadraticBezierTo(
        math.max(0, x - 6),
        5 + (x % 9),
        math.max(0, x - 17),
        5,
      );
    }
    c.drawPath(snow..close(), _paint..color = const Color(0xffecf9ff));
    _rect(1, 0, width - 2, 1.2, 0xff7aafc2);
  }

  // 月洞从桥身中掏空。落花垂到桥外，保持桥面的亮边干净。
  void _garden() {
    final n = math.max(1, (width / 91).round());
    final stride = width / n;
    final body = Path()
      ..moveTo(0, 1)
      ..lineTo(0, h);
    for (var i = 0; i < n; i++) {
      final left = i * stride;
      body.lineTo(left + 6, h);
      body.cubicTo(left + 9, 9, left + stride - 9, 9, left + stride - 6, h);
      body.lineTo(left + stride, h);
    }
    body.lineTo(width, 1);
    body.close();
    if (solid) {
      _shade(Rect.fromLTWH(0, 2, width, h - 2), [
        0xff352143,
        0xff71445d,
        0xfff8b17b,
      ]);
    }
    c.save();
    c.clipPath(body);
    _shade(Rect.fromLTWH(0, 0, width, h), [
      0xffded2f3,
      0xff6a5a82,
      0xff352b4c,
      0xffad93a2,
    ]);
    for (var x = 12.0; x < width; x += 23) {
      _line(x, 5, x - 5, h, 0x7b342b4a, 1.7);
    }
    c.restore();
    _stroke(body, 0xff352945, 2);
    _rect(1, 9, width - 2, 1.5, 0xfff8d6c4);
    if (width >= 88) {
      _flowers(width - 27, 8, 0xffc7acef);
      if (width >= 140) _flowers(3, 8, 0xffffaca9);
    }
    for (var i = 0; i < n; i++) {
      final x = stride * (i + .5);
      _dot(x, 11, 4.7, 0xff724056);
      _dot(x, 11, 3.3, _gold);
      _dot(x, 10, 2, _cream);
    }
    _edge(0xff443354, 0xffffe9db);
  }

  // 潮水线上的旧渡口，深色焦油木、油漆刻度和缆绳。
  void _pier() {
    final fixed = solid || kind == Landing.open;
    if (fixed) _span(h - 7, 15, 0xffedbd7a, stroke: 2.4);
    _shade(Rect.fromLTWH(0, 1, width, 15), [
      0xffedcc9b,
      0xffad7450,
      0xff593337,
      0xff302836,
    ]);
    _shade(Rect.fromLTRB(0, 15, width, h - 3), [
      0xff433238,
      0xff794b3f,
      0xff412c34,
    ]);
    _rect(1, h - 4, width - 2, 4, 0xff272837);
    _rect(1, h - 4, width - 2, 1.4, 0xffd79258);
    for (var x = 25.0; x < width - 16; x += 42) {
      _rect(x, 15, 4, h - 17, 0xff402d2d);
      _rect(x + 1, 16, 1.4, h - 18, 0xffba7e53);
      _dot(x + 12, 20, 2, 0xffffc881);
      _line(x + 17, 19, math.min(x + 34, width - 5), 18, 0xffa26846, 1.3);
    }
    if (drop > 0) _moorings();
    for (var x = 8.0; x < width; x += 16) {
      _rect(x, 5, 1.4, 8, 0xaa3a2b2e);
      _dot(x + 3, 9, 1.2, _gold);
    }
    for (final x in [4.0, width - 15]) {
      _rect(x, 3, 11, h - 3, 0xff244053);
      _rect(x + 1, 5, 9, 4, 0xffebf4e1);
      _rect(x + 1, 11, 9, 4, 0xffdf593f);
      _dot(x + 5.5, h - 6, 2.3, _gold);
    }
    if (fixed && width >= 90) {
      final pivot = Offset(variant.isOdd ? width * .78 : width * .22, h - 2);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..color = const Color(0xffe85d3c);
      c.drawCircle(pivot, 10.5, ring);
      final r = Rect.fromCircle(center: pivot, radius: 10.5);
      for (int i = 0; i < 4; i++) {
        c.drawArc(
          r,
          i * math.pi / 2 - .27,
          .54,
          false,
          ring..color = const Color(_cream),
        );
      }
    }
    _edge(0xff49333d, _cream);
  }

  void _moorings() {
    final w = width - 32;
    final parts = (w / 115).ceil();
    final pitch = w / parts;
    for (var i = 0; i <= parts; i++) {
      final x = 16 + pitch * i;
      if (i != parts) {
        final rope = Path()
          ..moveTo(x, -16)
          ..relativeQuadraticBezierTo(pitch / 2, 19, pitch, 0);
        _stroke(rope, 0xbb302936, 3.3);
        _stroke(rope, 0xffffd48f, 1.6);
      }
      _rect(x - 4, -20, 8, 20, 0xff273246);
      _rect(x - 6, -22, 12, 4, 0xfffac277);
      _rect(x - 4, -16, 8, 6, 0xff94503a);
      _rect(x - 4, -10, 8, 3, 0xfff1ddbd);
    }
  }

  void _alley() {
    const frame = 0xff241f37;
    final light = variant.isOdd ? 0xff85e0df : 0xffff9974;
    _rect(0, 2, width, h - 2, frame);
    _shade(Rect.fromLTRB(3, 5, width - 3, h - 6), [
      0xff33253e,
      0xff834352,
      0xffffa469,
    ]);
    final bays = (width / 29).ceil();
    final stride = width / bays;
    for (int i = 0; i < bays; i++) {
      final x = i * stride;
      if ((i + variant) % 5 == 1) {
        _rect(x + 2, 5, stride - 2, h - 10, 0xb826203c);
      }
      _rect(x, 5, 3, h - 8, frame);
      _rect(x + stride * .55, 6, 1.4, h - 12, 0xdf371939);
      _rect(x + 2, h * .5, stride - 2, 1.5, frame);
      _rect(x + 4, 8, stride * .38, 1.8, _gold);
    }
    _rect(3, h - 4, width - 6, 1.5, light);
    if (drop > 0 || (solid && width > 112 && kind != Landing.passage)) {
      _span(h - 2, 10, 0xff211d35, stroke: 2.5);
      for (var i = 0; i < 3; i++) {
        final x = width * (.19 + i * .31);
        _bulb(x, h + (i == 1 ? 20 : 13));
      }
    }
    _edge(frame, light);
  }

  void _splinters() {
    for (final x in [mid - 11, mid + 11]) {
      _line(x - 4, 3, x + 3, h - 2, 0xff44222a, 4);
      _line(x - 4, 3, x + 3, h - 2, 0xffffb358, 2);
    }
    _rect(0, 1, width, 2.5, 0xffffae54);
  }

  void _warning() {
    _rect(0, h - 10, width, 10, 0xff4c2c36);
    for (var x = 5.0; x < width - 7; x += 16) {
      _line(x, h - 2, x + 6, h - 8, 0xffffb75f, 3.5);
    }
  }
}
