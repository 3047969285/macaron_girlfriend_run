import 'dart:ui';

/// 立绘与动作帧保留原始像素尺寸。只在解码后合成一次，缩放前先排除白底。
abstract final class HeroMatte {
  static const portrait = 'assets/character/hero.webp';

  static Image apply(Image original, String asset) {
    final frame = asset.split('/').last;
    final size = Size(original.width.toDouble(), original.height.toDouble());
    final still = asset == portrait;
    if (still && size != const Size(341, 1100)) return original;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final cut = still ? _shoes() : _floor(frame);
    if (cut != null) canvas.clipPath(cut);
    canvas.drawImage(original, Offset.zero, Paint());
    if (still) {
      _hair(canvas, original);
    } else {
      _fringe(canvas, original, frame);
    }
    final picture = recorder.endRecording();
    try {
      return picture.toImageSync(original.width, original.height);
    } finally {
      picture.dispose();
      original.dispose();
    }
  }

  // 白底在发丝间透出的颜色接近中性，红棕色发丝本身的绿色通道较暗。
  static final _paper = Paint()
    ..blendMode = BlendMode.dstOut
    ..colorFilter = const ColorFilter.matrix([
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      -8,
      24,
      -8,
      0,
      -1656,
    ]);
  static final _edge = Paint()
    ..blendMode = BlendMode.dstOut
    ..colorFilter = const ColorFilter.matrix([
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      2.5,
      0,
      0,
      -265,
    ]);

  static void _hair(Canvas canvas, Image original) {
    final flyaways = Path()
      ..moveTo(55, 0)
      ..lineTo(315, 0)
      ..lineTo(315, 452)
      ..lineTo(279, 443)
      ..lineTo(281, 226)
      ..lineTo(275, 191)
      ..lineTo(248, 181)
      ..lineTo(231, 74)
      ..lineTo(197, 36)
      ..lineTo(150, 50)
      ..lineTo(135, 133)
      ..lineTo(121, 187)
      ..lineTo(93, 202)
      ..lineTo(95, 247)
      ..lineTo(100, 247)
      ..lineTo(96, 362)
      ..lineTo(85, 388)
      ..lineTo(55, 388)
      ..close();
    canvas.clipPath(flyaways);
    canvas.drawImage(original, Offset.zero, _edge);
  }

  // 各动作的左右发梢、身前空隙都不同。遮罩绕开手臂、脸和会反光的裙子。
  static void _fringe(Canvas canvas, Image image, String frame) {
    final (left, right, temple, top, end) = switch (frame) {
      'stand.webp' => (31, 111, 52, 68, 156),
      'run1.webp' => (64, 139, 93, 72, 175),
      'run2.webp' => (48, 115, 74, 68, 168),
      'run3.webp' => (80, 154, 112, 69, 169),
      'run4.webp' => (52, 116, 62, 69, 182),
      'jump.webp' => (50, 106, 66, 74, 173),
      'fall.webp' => (50, 122, 88, 65, 166),
      'duck.webp' => (41, 107, 96, 68, 126),
      _ => (0, image.width, 0, 0, 0),
    };
    final w = image.width.toDouble();
    final boundary = Path()
      ..lineTo(w, 0)
      ..lineTo(w, end.toDouble())
      ..lineTo(right.toDouble(), end.toDouble())
      ..lineTo(right.toDouble(), top.toDouble())
      ..lineTo(temple + 36, 22)
      ..lineTo(temple.toDouble(), 20)
      ..lineTo(temple - 12, top.toDouble())
      ..lineTo(left.toDouble(), 109)
      ..lineTo(left.toDouble(), end.toDouble())
      ..lineTo(0, end.toDouble())
      ..close();
    canvas.clipPath(boundary);
    canvas.drawImage(image, Offset.zero, _paper);
  }

  /// 沿银鞋鞋底留出细跟的空隙。腿间和后跟前的两小块白底与外沿不相连。
  static Path _shoes() => Path()
    ..fillType = PathFillType.evenOdd
    ..moveTo(0, 0)
    ..lineTo(341, 0)
    ..lineTo(341, 1044)
    ..lineTo(221, 1044)
    ..lineTo(219, 1078)
    ..lineTo(214, 1078)
    ..lineTo(213, 1048)
    ..quadraticBezierTo(207, 1060, 201, 1084)
    ..cubicTo(199, 1094, 166, 1096, 150, 1097)
    ..quadraticBezierTo(141, 1096, 149, 1076)
    ..quadraticBezierTo(125, 1082, 95, 1079)
    ..cubicTo(89, 1074, 104, 1062, 119, 1051)
    ..lineTo(122, 1044)
    ..lineTo(0, 1044)
    ..close()
    ..moveTo(171, 900)
    ..lineTo(185, 897)
    ..lineTo(185, 908)
    ..lineTo(188, 911)
    ..quadraticBezierTo(189, 952, 180, 982)
    ..cubicTo(167, 966, 168, 933, 171, 900)
    ..close()
    ..moveTo(166, 1033)
    ..quadraticBezierTo(167, 1049, 160, 1065)
    ..lineTo(149, 1070)
    ..close();

  // 每双鞋的接地线和鞋跟位置不同，使用对应帧的原画坐标。
  static const _contact = <String, List<(int, int)>>{
    'stand.webp': [
      (0, 410),
      (52, 410),
      (52, 419),
      (61, 422),
      (71, 419),
      (81, 422),
      (88, 419),
      (87, 415),
      (85, 414),
      (86, 408),
      (131, 408),
    ],
    'run1.webp': [
      (0, 421),
      (46, 421),
      (46, 408),
      (106, 408),
      (106, 417),
      (110, 417),
      (110, 404),
      (123, 415),
      (128, 418),
      (152, 417),
      (157, 409),
      (166, 409),
    ],
    'run4.webp': [
      (0, 403),
      (40, 403),
      (40, 412),
      (43, 412),
      (44, 397),
      (57, 415),
      (61, 418),
      (83, 418),
      (84, 414),
      (69, 408),
      (69, 404),
      (82, 404),
      (82, 413),
      (85, 413),
      (85, 395),
      (100, 411),
      (104, 413),
      (126, 412),
      (135, 403),
      (146, 403),
    ],
    'duck.webp': [
      (0, 268),
      (49, 268),
      (49, 281),
      (52, 281),
      (52, 269),
      (56, 271),
      (56, 283),
      (60, 283),
      (60, 266),
      (75, 282),
      (101, 283),
      (102, 278),
      (109, 276),
      (110, 268),
      (146, 268),
    ],
  };

  static Path? _floor(String name) {
    final bottom = _contact[name];
    if (bottom == null) return null;
    final path = Path();
    for (final (x, y) in bottom) {
      path.lineTo(x.toDouble(), y.toDouble());
    }
    return path
      ..lineTo(bottom.last.$1.toDouble(), 0)
      ..close();
  }
}
