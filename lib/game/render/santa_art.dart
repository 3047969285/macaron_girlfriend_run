import 'dart:math' as math;
import 'dart:ui';

part 'santa_sleigh.dart';

/// 三个关节分层录制，红呢帽、金丝眼镜和白胡子随点头一起运动。
class SantaArt {
  final _coat = _Drawing.record((d) => d.coat());
  final _sleeve = _Drawing.record((d) => d.sleeve());
  final _head = _Drawing.record((d) => d.portrait());
  final _eyes = Paint()..color = const Color(0xff382133);

  void paint(Canvas c, double time, double greeting) {
    final t = greeting.clamp(0.0, 1.0);
    final wave = math.min(1.0, 5.0 * math.min(t, 1 - t));
    final lift = wave * wave * (3 - 2 * wave);
    final breath = math.sin(time * 2.4);
    c.save();
    c.translate(-37, -57);
    c.rotate(-2.45 + lift * (2.04 + .30 * math.sin(t * math.pi * 6)));
    c.scale(.98, .88);
    c.drawPicture(_sleeve);
    c.restore();
    c.drawPicture(_coat);
    c.save();
    c.translate(-3 - 2 * lift, -83 + 1.15 * breath);
    c.rotate(-.055 + .025 * breath - .08 * lift * math.sin(10 * t));
    c.drawPicture(_head);
    final blink = ((time % 3.7 - 3.5).abs() * 12).clamp(.18, 1.0);
    for (final x in const [-12.0, 5.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, -2), width: 3.7, height: 5 * blink),
        _eyes,
      );
    }
    c.restore();
  }

  void dispose() {
    _head.dispose();
    _coat.dispose();
    _sleeve.dispose();
  }
}

class _Drawing {
  _Drawing(this.c);
  final Canvas c;
  final ink = Paint();
  final pen = Paint()
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static const wine = 0xff712235;
  static const red = 0xffc72f34;
  static const gold = 0xffffc367;
  static const ivory = 0xfffff5dc;
  static const shade = 0xffcfb7ab;
  static const leather = 0xff382536;

  static Picture record(void Function(_Drawing) paint) {
    final recorder = PictureRecorder();
    paint(_Drawing(Canvas(recorder)));
    return recorder.endRecording();
  }

  void oval(double x, double y, double w, double h, int color) {
    final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
    c.drawOval(rect, ink..color = Color(color));
  }

  void hem(double x, double y, double w, double h, int color, double r) {
    final rect = Rect.fromLTWH(x, y, w, h);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      ink..color = Color(color),
    );
  }

  void line(Path path, int color, double width) {
    c.drawPath(
      path,
      pen
        ..color = Color(color)
        ..strokeWidth = width,
    );
  }

  void velvet(Path path, Offset start, Offset end, List<Color> colors) {
    final shader = Gradient.linear(start, end, colors, const [0, .5, 1]);
    c.drawPath(path, Paint()..shader = shader);
    shader.dispose();
  }

  void coat() {
    oval(0, -3, 76, 7, 0x6435243b);
    _parcel();
    oval(-30, -57, 33, 19, wine);
    oval(-30, -60, 30, 14, red);
    oval(0, -34, 66, 13, leather);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      hem(3, -37, 21, 29, wine, 9);
      hem(4, -20, 19, 16, leather, 4);
      oval(17, -8, 29, 14, leather);
      oval(22, -11, 12, 3.7, 0xff785044);
      hem(4, -5, 28, 4, 0xff211b2b, 2);
      hem(1, -23, 25, 8, shade, 4);
      hem(1, -23, 24, 5, ivory, 3);
      c.restore();
    }
    final cloak = Path()
      ..moveTo(-15, -69)
      ..cubicTo(-29, -69, -35, -44, -31, -33)
      ..quadraticBezierTo(-9, -23, 28, -32)
      ..quadraticBezierTo(36, -35, 28, -57)
      ..quadraticBezierTo(24, -74, -15, -69);
    line(cloak, wine, 3);
    velvet(cloak, const Offset(-27, -55), const Offset(31, -30), const [
      Color(0xff95132c),
      Color(0xffe84137),
      Color(0xff931227),
    ]);
    final trim = Path()
      ..moveTo(-29, -33)
      ..quadraticBezierTo(-6, -26, 28, -32);
    line(trim, shade, 7);
    line(trim, ivory, 4);
    line(
      Path()
        ..moveTo(-31, -44)
        ..quadraticBezierTo(-2, -37, 30, -45),
      leather,
      9,
    );
    hem(-10, -46, 16, 12, gold, 2.5);
    hem(-7, -43, 10, 6, leather, 1);
    hem(-2, -41, 6, 2, gold, 1);
    oval(29, -56, 22, 30, wine);
    oval(30, -57, 19, 24, red);
    oval(30, -45, 20, 12, shade);
    oval(30, -47, 20, 11, ivory);
    oval(26, -38, 18, 15, 0xff17423f);
    oval(20, -40, 8, 7, 0xff286054);
  }

  void _parcel() {
    final sack = Path()
      ..moveTo(40, -70)
      ..quadraticBezierTo(69, -60, 64, -37)
      ..cubicTo(64, -23, 33, -28, 25, -33)
      ..quadraticBezierTo(11, -51, 40, -70);
    line(sack, 0xff183134, 2);
    velvet(sack, const Offset(56, -65), const Offset(32, -28), const [
      Color(0xff528564),
      Color(0xff1c5647),
      Color(0xff0c3034),
    ]);
    c.save();
    c.translate(40, -65);
    c.rotate(.22);
    hem(-9, -18, 22, 17, wine, 2);
    hem(-10, -19, 24, 6, red, 1);
    hem(-2, -19, 5, 18, gold, 1);
    for (final x in [-5.0, 5.0]) {
      oval(x, -21, 13, 8, gold);
      oval(x, -21, 7, 3, wine);
    }
    c.restore();
    final string = Path()
      ..moveTo(25, -59)
      ..quadraticBezierTo(45, -68, 56, -58)
      ..quadraticBezierTo(70, -54, 50, -57)
      ..quadraticBezierTo(41, -65, 51, -50);
    line(string, gold, 2);
    oval(51, -49, 5, 6, gold);
    oval(55, -46, 4, 4, ivory);
  }

  // 袖口跟手套一起绕肩膀转，收手后自然搁回椅背。
  void sleeve() {
    hem(-10, -26, 20, 36, wine, 10);
    hem(-9, -23, 16, 29, red, 8);
    hem(-8, -41, 16, 21, 0xff133634, 8);
    hem(-6, -40, 12, 15, 0xff2e6755, 7);
    oval(7, -30, 8, 11, 0xff133634);
    oval(7, -31, 6, 9, 0xff316450);
    hem(-11, -27, 22, 11, shade, 5);
    hem(-11, -27, 21, 8, ivory, 4);
    oval(-2, -31, 3, 3, gold);
    oval(0, -11, 4, 4, gold);
  }

  void portrait() {
    final beard = Path()
      ..moveTo(-26, -16)
      ..quadraticBezierTo(-34, -8, -27, 0)
      ..cubicTo(-34, 5, -31, 16, -24, 18)
      ..quadraticBezierTo(-26, 26, -15, 27)
      ..quadraticBezierTo(-12, 36, -3, 34)
      ..quadraticBezierTo(7, 39, 14, 28)
      ..quadraticBezierTo(22, 29, 23, 20)
      ..quadraticBezierTo(34, 16, 28, 4)
      ..quadraticBezierTo(34, -7, 24, -17)
      ..close();
    line(beard, 0xff895344, 2);
    velvet(beard, const Offset(-9, 7), const Offset(3, 37), const [
      Color(0xffdfbfae),
      Color(0xfffff9e4),
      Color(0xffd6bbad),
    ]);
    oval(-3, -4, 47, 37, 0xffd67859);
    oval(-4, -3, 44, 32, 0xffffbd87);
    oval(-18, 2, 13, 10, 0xffee8064);
    oval(12, 2, 14, 11, 0xffee8064);
    oval(-3, 13, 14, 12, wine);
    oval(-3, 16, 8, 4, 0xffed8e76);
    _spectacles();
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.translate(-3, 4);
      c.scale(side, 1);
      final moustache = Path()
        ..moveTo(0, 0)
        ..cubicTo(11, -4, 12, 9, 22, 3)
        ..cubicTo(18, 15, 4, 12, 0, 4);
      line(moustache, shade, 2);
      c.drawPath(moustache, ink..color = const Color(ivory));
      c.restore();
    }
    oval(-4, 4, 14, 10, 0xffcd5945);
    oval(-4, 3, 13, 8.5, 0xfff58969);
    oval(-6, 1, 5, 2.5, 0xffffc897);
    _cap();
  }

  void _spectacles() {
    final glasses = Path()
      ..moveTo(-6, 0)
      ..quadraticBezierTo(-3, -4, 0, 0);
    for (final x in const [-11.5, 5.5]) {
      final arch = Path()
        ..moveTo(x - 5, -8)
        ..quadraticBezierTo(x, -13, x + 4, -9);
      line(arch, ivory, 3.7);
      final lens = Rect.fromCenter(center: Offset(x, 1), width: 14, height: 10);
      c.drawOval(lens, ink..color = const Color(0x62fff6df));
      glasses.addOval(lens);
    }
    line(glasses, 0xff90512c, 2.1);
    line(glasses, 0xffffd476, 1.1);
  }

  void _cap() {
    final cap = Path()
      ..moveTo(-26, -17)
      ..cubicTo(-22, -50, 21, -65, 37, -30)
      ..quadraticBezierTo(42, -21, 36, -9)
      ..lineTo(20, -18)
      ..lineTo(-26, -16);
    line(cap, wine, 2.4);
    velvet(cap, const Offset(-17, -49), const Offset(15, -16), const [
      Color(0xffff7050),
      Color(0xffd6202c),
      Color(0xff780f2b),
    ]);
    final fold = Path()
      ..moveTo(12, -38)
      ..quadraticBezierTo(23, -36, 25, -20);
    line(fold, 0xff97112b, 3);
    oval(36, -8, 18, 18, shade);
    oval(36, -10, 16, 15, ivory);
    final band = Path()
      ..moveTo(-24, -16)
      ..quadraticBezierTo(-7, -24, 23, -16);
    line(band, 0xff9e5447, 15);
    line(band, shade, 13);
    line(band.shift(const Offset(0, -2)), ivory, 10);
    for (final x in const [-23.0, -16.0, 13.0, 20.0]) {
      oval(x, -18 + x.abs() * .13, 13, 8, ivory);
    }
  }
}
