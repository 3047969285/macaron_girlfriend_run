part of 'hero_sprites.dart';

/// 裁片按原画坐标保留关节点。首次使用时裁好，之后每帧仅旋转和平移。
class _Piece {
  _Piece(ui.Image image, ui.Path shape) {
    final rect = shape.getBounds().inflate(1);
    _origin = rect.topLeft;
    final recorder = ui.PictureRecorder();
    final c = ui.Canvas(recorder)..translate(-rect.left, -rect.top);
    c.clipPath(shape);
    c.drawImage(image, ui.Offset.zero, ui.Paint());
    final picture = recorder.endRecording();
    _layer = picture.toImageSync(rect.width.ceil(), rect.height.ceil());
    picture.dispose();
  }
  late final ui.Image _layer;
  late final ui.Offset _origin;
  static final _light = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  static final _shade = ui.Paint()
    ..filterQuality = ui.FilterQuality.medium
    ..colorFilter = const ui.ColorFilter.mode(
      ui.Color(0x34342339),
      ui.BlendMode.srcATop,
    );

  void draw(ui.Canvas canvas, {bool behind = false}) =>
      canvas.drawImage(_layer, _origin, behind ? _shade : _light);
}

/// 侧身跑的骨架。髋、膝和脚尖按移动距离走一圈，着地与收腿分别占半步。
class _DressStride {
  _DressStride(this.image);
  final ui.Image image;
  late final _head = _Piece(
    image,
    ui.Path()
      ..moveTo(71, 0)
      ..lineTo(165, 0)
      ..lineTo(164, 105)
      ..lineTo(151, 127)
      ..lineTo(139, 143)
      ..lineTo(139, 166)
      ..lineTo(94, 164)
      ..lineTo(106, 137)
      ..lineTo(103, 98)
      ..lineTo(114, 80)
      ..lineTo(103, 71)
      ..lineTo(77, 97)
      ..lineTo(55, 117)
      ..lineTo(55, 75)
      ..close(),
  );
  late final _skirt = _Piece(
    image,
    ui.Path()
      ..moveTo(107, 138)
      ..lineTo(139, 138)
      ..lineTo(139, 176)
      ..lineTo(188, 268)
      ..lineTo(187, 329)
      ..lineTo(159, 321)
      ..lineTo(140, 323)
      ..lineTo(131, 334)
      ..lineTo(79, 332)
      ..lineTo(62, 306)
      ..lineTo(48, 317)
      ..lineTo(20, 314)
      ..lineTo(20, 274)
      ..lineTo(85, 175)
      ..close(),
  );
  late final _arm = _Piece(
    image,
    ui.Path()
      ..moveTo(64, 107)
      ..lineTo(107, 70)
      ..quadraticBezierTo(121, 59, 126, 73)
      ..quadraticBezierTo(131, 84, 117, 90)
      ..lineTo(78, 116)
      ..lineTo(77, 121)
      ..lineTo(64, 121)
      ..close(),
  );
  late final _sleeve = _Piece(
    image,
    ui.Path()
      ..moveTo(64, 112)
      ..quadraticBezierTo(70, 105, 78, 113)
      ..lineTo(75, 158)
      ..lineTo(77, 179)
      ..lineTo(67, 191)
      ..lineTo(55, 184)
      ..lineTo(59, 161)
      ..lineTo(66, 155)
      ..close(),
  );
  late final _foot = _Piece(
    image,
    ui.Path()
      ..moveTo(140, 322)
      ..lineTo(162, 322)
      ..lineTo(160, 350)
      ..lineTo(189, 384)
      ..lineTo(189, 412)
      ..lineTo(133, 412)
      ..lineTo(133, 363)
      ..lineTo(143, 348)
      ..close(),
  );
  static final _locks = ui.Path()
    ..moveTo(116, 45)
    ..cubicTo(96, 76, 58, 101, 75, 161)
    ..quadraticBezierTo(73, 134, 78, 123)
    ..quadraticBezierTo(75, 151, 84, 174)
    ..quadraticBezierTo(89, 163, 96, 159)
    ..quadraticBezierTo(130, 111, 116, 45);
  static final _umber = ui.Paint()
    ..shader = ui.Gradient.linear(
      const ui.Offset(75, 120),
      const ui.Offset(117, 118),
      const [ui.Color(0xff6b3339), ui.Color(0xff351417), ui.Color(0xff481820)],
      const [0, .53, 1],
    );

  void draw(ui.Canvas c, HeroPoseAnimator animator, double height) {
    final angle = animator.stridePhase * 2 * math.pi;
    final offset = animator.runBob * 3.4;
    c.save();
    c.scale(height / HeroSprites.standImageHeight);
    c.translate(-113, -409);
    _leg(c, angle + math.pi, true);
    _leg(c, angle, false);
    c.translate(0, offset);
    _swing(c, angle + math.pi, true);
    c.drawPath(_locks, _umber);
    _head.draw(c);
    c.save();
    c.translate(120, 143);
    c.rotate(.026 * math.sin(2 * angle - 1.3));
    c.translate(-120, -143);
    _skirt.draw(c);
    c.restore();
    _swing(c, angle, false);
    c.restore();
  }

  static final _skin = ui.Paint()..color = const ui.Color(0xffc89991);
  static final _shadowSkin = ui.Paint()..color = const ui.Color(0xffa9807b);

  void _leg(ui.Canvas c, double angle, bool behind) {
    final reach = math.cos(angle);
    final recovery = math.max(0.0, -math.sin(angle));
    final roll = .37 * (1 - reach) + .7 * recovery;
    final knee = 116 + 34 * reach;
    final lift = 26 * recovery;
    final toe = math.max(0.0, 34 * math.sin(roll) + 86 * math.cos(roll) - 87);
    c.save();
    c.translate(knee, 322 - lift - toe);
    c.rotate(roll);
    // 小腿往上延至裙内，裙摆抬起时也看不到断开的膝部。
    c.drawRect(
      const ui.Rect.fromLTRB(-11, -19, 11, 3),
      behind ? _shadowSkin : _skin,
    );
    c.translate(-151, -322);
    _foot.draw(c, behind: behind);
    c.restore();
  }

  void _swing(ui.Canvas c, double angle, bool behind) {
    final drive = (1 - math.cos(angle)) * .5;
    final shoulder = -1.16 * drive + .04;
    final elbow = -1.95 * drive + .14 * math.sin(angle);
    c.save();
    c.translate(behind ? 120 : 116, 77);
    c.rotate(shoulder);
    c.translate(-116, -77);
    _arm.draw(c, behind: behind);
    c.translate(71, 114);
    c.rotate(elbow - shoulder);
    c.translate(-71, -114);
    _sleeve.draw(c, behind: behind);
    c.restore();
  }
}
