part of 'hero_sprites.dart';

/// 同一套三拍动作，原地可等下一拍，跑动时连续跳完。每个关节的角度独立。
class _DressDance {
  _DressDance(this.image);
  final ui.Image image;
  late final _bodice = _Piece(
    image,
    ui.Path()
      ..moveTo(25, 0)
      ..lineTo(114, 0)
      ..lineTo(114, 65)
      ..lineTo(97, 73)
      ..lineTo(99, 113)
      ..lineTo(93, 144)
      ..lineTo(90, 154)
      ..lineTo(48, 154)
      ..lineTo(45, 143)
      ..lineTo(40, 98)
      ..lineTo(43, 74)
      ..lineTo(25, 70)
      ..close(),
  );
  late final _skirt = _Piece(
    image,
    ui.Path()
      ..moveTo(51, 140)
      ..lineTo(89, 140)
      ..cubicTo(99, 163, 108, 194, 106, 228)
      ..quadraticBezierTo(112, 298, 131, 340)
      ..lineTo(129, 355)
      ..lineTo(85, 354)
      ..lineTo(75, 348)
      ..lineTo(52, 349)
      ..lineTo(39, 356)
      ..lineTo(0, 353)
      ..lineTo(0, 328)
      ..quadraticBezierTo(20, 279, 28, 222)
      ..quadraticBezierTo(31, 173, 51, 140)
      ..close(),
  );

  late final _upper = _Piece(
    image,
    ui.Path()
      ..moveTo(45, 74)
      ..quadraticBezierTo(34, 72, 32, 86)
      ..lineTo(29, 148)
      ..quadraticBezierTo(35, 159, 42, 149)
      ..lineTo(40, 101)
      ..close(),
  );
  late final _forearm = _Piece(
    image,
    ui.Path()
      ..moveTo(29, 145)
      ..quadraticBezierTo(35, 136, 42, 145)
      ..quadraticBezierTo(41, 160, 28, 191)
      ..lineTo(26, 207)
      ..lineTo(20, 207)
      ..close(),
  );
  late final _hand = _Piece(
    image,
    ui.Path()
      ..moveTo(20, 201)
      ..lineTo(26, 202)
      ..lineTo(28, 219)
      ..lineTo(25, 234)
      ..lineTo(15, 231)
      ..lineTo(14, 216)
      ..close(),
  );
  late final _leg = _Piece(
    image,
    ui.Path()
      ..moveTo(51, 350)
      ..lineTo(66, 350)
      ..lineTo(70, 423)
      ..lineTo(46, 423)
      ..close(),
  );

  static final _hair = ui.Path()
    ..moveTo(49, 49)
    ..cubicTo(42, 77, 16, 124, 30, 154)
    ..quadraticBezierTo(29, 147, 30, 134)
    ..quadraticBezierTo(31, 155, 38, 165)
    ..quadraticBezierTo(44, 146, 55, 155)
    ..lineTo(91, 154)
    ..quadraticBezierTo(99, 158, 99, 163)
    ..quadraticBezierTo(105, 158, 105, 131)
    ..quadraticBezierTo(107, 145, 106, 154)
    ..quadraticBezierTo(119, 120, 91, 51)
    ..close();
  static final _chestnut = ui.Paint()
    ..shader = ui.Gradient.linear(
      const ui.Offset(28, 119),
      const ui.Offset(110, 119),
      const [
        ui.Color(0xff7d4446),
        ui.Color(0xff35171b),
        ui.Color(0xff4b2124),
        ui.Color(0xff813f48),
      ],
      const [0, .21, .8, 1],
    );

  // 每半拍一个关键姿势。整拍可以停下来等玩家，半拍处保留经过的速度。
  static double _arc(double beat, List<double> points) {
    final t = (beat * 2).clamp(0.0, 5.999999);
    final k = t.floor();
    final u = t - k;
    final f = u * u * (3 - 2 * u);
    final start = k.isEven ? 0 : (points[k + 1] - points[k - 1]) * .5;
    final end = k.isOdd ? 0 : (points[k + 2] - points[k]) * .5;
    return points[k] +
        (points[k + 1] - points[k]) * f +
        u * (1 - u) * (start * (1 - u) - end * u);
  }

  void draw(ui.Canvas c, double beat, double height) {
    final sway = _arc(beat, const [0, -.07, -.14, .02, .115, .04, 0]);
    final turn = _arc(beat, const [0, .15, .18, .02, -.17, -.08, 0]);
    final lift = _arc(beat, const [0, .38, .52, .9, .82, 1, 0]);
    c.save();
    c.scale(height / HeroSprites.standImageHeight);
    c.translate(-70, -422);
    for (final sign in [-1.0, 1.0]) {
      final point = sign > 0
          ? _arc(beat, const [0, .28, .88, .15, 0, 0, 0])
          : _arc(beat, const [0, 0, 0, .15, .93, .82, 0]);
      c.save();
      c.translate(70, 351);
      c.scale(sign, 1);
      c.rotate(.74 * point);
      c.translate(-70, -351);
      _leg.draw(c, behind: sign > 0);
      c.restore();
    }
    c.save();
    c.translate(70, 145);
    c.rotate(sway);
    c.translate(-70, -145);
    c.save();
    c.translate(70, 55);
    c.rotate(turn * .27);
    c.translate(-70, -55);
    c.drawPath(_hair, _chestnut);
    c.restore();
    _arms(c, beat, upper: true);
    _bodice.draw(c);
    c.restore();
    c.save();
    c.translate(70, 145);
    c.rotate(turn * .48);
    c.scale(1 + .33 * lift, 1);
    c.translate(-70, -145);
    _skirt.draw(c);
    c.restore();
    c.translate(70, 145);
    c.rotate(sway);
    c.translate(-70, -145);
    _arms(c, beat, upper: false);
    c.restore();
  }

  static (double, double, double) _joints(double t, bool left) {
    final arm = left
        ? _arc(t, const [0, .68, 1.28, .94, .60, 2.36, 0])
        : _arc(t, const [0, .22, .28, 1.28, 2.36, 2.36, 0]);
    final elbow = left
        ? _arc(t, const [0, .44, -.12, -.08, -.39, 1.18, 0])
        : _arc(t, const [0, -1.32, -2.12, .39, 1.16, 1.18, 0]);
    final wrist = .21 * math.sin(t * math.pi * 2) + elbow * .14;
    return (arm, elbow, wrist);
  }

  void _arms(ui.Canvas c, double t, {required bool upper}) {
    for (final near in [true, false]) {
      final (shoulder, elbow, wrist) = _joints(t, near);
      c.save();
      if (!near) {
        c.translate(142, 0);
        c.scale(-1, 1);
      }
      if (upper) _silk(c, t, near);
      c.translate(42, 83);
      c.rotate(shoulder);
      c.translate(-39, -83);
      if (upper) {
        _upper.draw(c);
      } else {
        c.translate(35, 147);
        c.rotate(elbow);
        c.translate(-35, -147);
        _forearm.draw(c);
        c.translate(23, 204);
        c.rotate(wrist);
        c.translate(-23, -204);
        _hand.draw(c);
      }
      c.restore();
    }
  }

  // 按舞步反算一小段指尖轨迹。没有逐帧累积的粒子，等拍和暂停时不会继续飘。
  static final _thread = ui.Paint()..strokeCap = ui.StrokeCap.round;
  static void _silk(ui.Canvas c, double t, bool near) {
    final light = math.sin(t * math.pi).abs();
    if (light < .08) return;
    ui.Offset? last;
    for (var i = 0; i < 9; i++) {
      final age = t - i * .027;
      if (age < 0) break;
      final (arm, elbow, wrist) = _joints(age, near);
      final finger =
          const ui.Offset(42, 83) +
          ui.Offset.fromDirection(arm + 1.633, 64.1) +
          ui.Offset.fromDirection(arm + elbow + 1.778, 58.2) +
          ui.Offset.fromDirection(arm + elbow + wrist + 1.641, 31);
      final a = light * (1 - i / 9);
      if (last == null) {
        WinterLights.glint(c, finger, 10 * light, .97 * a);
      } else {
        c.drawLine(
          last,
          finger,
          _thread
            ..strokeWidth = 1.1 + 2.9 * a
            ..color = const ui.Color(0xffffd9ad).withValues(alpha: a * .88),
        );
        if (i % 3 == 2) {
          WinterLights.glint(
            c,
            finger.translate(i * 1.5, 5 + i * 1.4),
            6 * a,
            a,
          );
        }
      }
      last = finger;
    }
  }
}
