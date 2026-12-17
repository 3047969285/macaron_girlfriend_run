import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';

/// 三套翅膀共用同一段展翅、滑翔、收拢动作，羽缘使用角色各自的笔触。
class LoveWings {
  LoveWings(this.role, this.silk) {
    _face.shader = Gradient.linear(
      const Offset(5, 4),
      const Offset(149, -44),
      [
        silk.shade.withAlpha(208),
        silk.color.withAlpha(230),
        LoveSilk.ivory,
        silk.color,
        LoveSilk.ivory,
      ],
      const [0, .24, .55, .78, 1],
    );
    _edge.shader = Gradient.linear(
      Offset.zero,
      const Offset(120, -26),
      [silk.shade.withAlpha(0), silk.shade, LoveSilk.ivory],
      const [0, .53, 1],
    );
  }

  final PlayerRole role;
  final LoveSilk silk;
  final _face = Paint();
  final _edge = Paint();
  final _fill = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  void dispose() {
    _face.shader?.dispose();
    _edge.shader?.dispose();
  }

  void paint(Canvas c, double time, double height, {required bool still}) {
    final t = still ? .44 : time;
    final spread = (t / .3).clamp(0.0, 1.0);
    final fold = ((t - 1.53) / .27).clamp(0.0, 1.0);
    final open = (.12 + .88 * spread * (2 - spread)) * (1 - fold * fold * .84);
    final wave = still ? .2 : math.sin(t * 5.8);
    c.save();
    final shoulder = role == PlayerRole.lumei ? .52 : .58;
    c.translate(0, -height * shoulder);
    c.scale(open, .54 + open * .40);
    for (final side in const [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(-.08 - .112 * wave - .24 * (1 - open));
      silk.halo(c, const Offset(80, -29), 112, .46, aspect: .69);
      switch (role) {
        case PlayerRole.lumei:
          _angel(c, wave);
        case PlayerRole.girlfriend:
          _butterfly(c, wave);
        case PlayerRole.boyfriend:
          _swift(c, wave);
      }
      if (!still) _slipstream(c, t, side);
      c.restore();
    }
    c.restore();
  }

  static final _plume = Path()
    ..moveTo(1, 1)
    ..cubicTo(25, -31, 95, -2, 156, -67)
    ..cubicTo(151, -40, 133, -18, 99, -8)
    ..quadraticBezierTo(106, -8, 112, -10)
    ..cubicTo(85, 10, 40, 15, 1, 1);
  static final _barb = Path()
    ..moveTo(10, 1)
    ..cubicTo(53, -9, 107, -1, 146, -50)
    ..cubicTo(128, -19, 90, -9, 75, -7)
    ..quadraticBezierTo(39, 8, 10, 1);
  static final _shaft = Path()
    ..moveTo(8, 0)
    ..cubicTo(43, -9, 119, -1, 155, -65);

  /// 噜妹的短绒覆在长羽根部，展开时羽梢缓一步，亮点沿羽轴分布。
  void _angel(Canvas c, double wave) {
    for (var i = 5; i >= 0; i--) {
      c.save();
      c.rotate(-.26 + i * (.215 + wave * .015));
      c.scale(1.03 - i * .102, 1.08 - i * .085);
      c.drawPath(_plume, _face..color = LoveSilk.ivory.withAlpha(232));
      c.drawPath(_barb, _edge..color = LoveSilk.ivory.withAlpha(123));
      _line
        ..strokeWidth = 1.25
        ..color = LoveSilk.ivory.withAlpha(212);
      c.drawPath(_shaft, _line);
      c.restore();
    }
    for (var i = 0; i < 4; i++) {
      c.save();
      c.rotate(-.21 + i * .31);
      c.scale(.59 - i * .066, .78);
      c.drawPath(_plume, _face..color = LoveSilk.ivory.withAlpha(211));
      c.drawPath(_barb, _edge..color = LoveSilk.ivory.withAlpha(74));
      c.restore();
    }
    silk.glint(c, const Offset(86, -42), 11, .9);
    silk.glint(c, const Offset(54, 7), 6, .88);
  }

  static final _bloom = Path()
    ..moveTo(8, 0)
    ..cubicTo(44, -3, 55, -92, 131, -97)
    ..cubicTo(150, -100, 154, -86, 143, -74)
    ..cubicTo(168, -76, 149, -45, 134, -42)
    ..cubicTo(139, -27, 110, -17, 92, -17)
    ..cubicTo(69, -4, 42, 7, 8, 0);
  static final _veins = Path()
    ..moveTo(14, 0)
    ..cubicTo(52, -1, 93, -39, 143, -74)
    ..moveTo(60, -16)
    ..quadraticBezierTo(79, -55, 131, -97)
    ..moveTo(92, -38)
    ..quadraticBezierTo(122, -53, 134, -42)
    ..moveTo(40, -6)
    ..quadraticBezierTo(87, -17, 112, -29);

  /// 女友的透明蝴蝶翼有两瓣，后翅从前翅下展开。
  void _butterfly(Canvas c, double wave) {
    for (final back in const [true, false]) {
      c.save();
      if (back) {
        c.rotate(.76 + wave * .055);
        c.scale(.76, .93);
      }
      c.drawPath(_bloom, _face..color = LoveSilk.ivory.withAlpha(193));
      _line
        ..strokeWidth = 1.6
        ..color = LoveSilk.ivory.withAlpha(219);
      c.drawPath(_veins, _line);
      _line.color = LoveSilk.ivory.withAlpha(163);
      c.drawPath(_bloom, _line);
      for (var i = 0; i < 7; i++) {
        final at = Offset(78 + 11 * i - i * i * .44, -35 - i * 8.0);
        c.drawCircle(at, 2 + .92 * math.sin(i), _fill..color = LoveSilk.ivory);
      }
      silk.glint(c, const Offset(132, -87), 9, .79);
      c.restore();
    }
    silk.bloom(c, const Offset(48, -11), 17, 1, 0);
  }

  static final _foil = Path()
    ..moveTo(4, 1)
    ..cubicTo(36, -55, 97, -21, 166, -79)
    ..quadraticBezierTo(126, -27, 72, -6)
    ..quadraticBezierTo(26, 5, 4, 1);
  static final _fold = Path()
    ..moveTo(12, -2)
    ..quadraticBezierTo(67, -31, 166, -79)
    ..quadraticBezierTo(126, -27, 72, -6)
    ..quadraticBezierTo(26, 5, 12, -2);
  static final _quill = Path()
    ..moveTo(33, -1)
    ..cubicTo(99, -12, 116, 29, 163, -3);

  /// 男友的翼尖向后掠，银蓝色折面像被风展开的信纸。
  void _swift(Canvas c, double wave) {
    for (var i = 3; i >= 0; i--) {
      c.save();
      c.rotate(-.12 + i * (.277 + wave * .018));
      c.scale(1.06 - i * .105, 1 - i * .065);
      c.drawPath(_foil, _face..color = LoveSilk.ivory.withAlpha(234));
      c.drawPath(_fold, _edge..color = LoveSilk.ivory.withAlpha(162));
      _line
        ..strokeWidth = 1.35
        ..color = LoveSilk.ivory.withAlpha(221);
      c.drawPath(_fold, _line);
      if (i == 0) silk.glint(c, const Offset(136, -55), 9, .96);
      c.restore();
    }
    _line.color = LoveSilk.ivory.withAlpha(168);
    c.drawPath(_quill, _line);
    silk.glint(c, const Offset(161, -2), 7.8, .86);
  }

  void _slipstream(Canvas c, double t, double side) {
    for (var i = 0; i < 12; i++) {
      final u = (t * .68 + i * .618 + side * .071) % 1;
      final alpha = math.sin(u * math.pi);
      final point = Offset(
        94 + 10 * math.cos(i * 6.38) + u * 93,
        -74 + (i * 47 % 97) - u * 24 + 12 * math.sin(t * 2 + i),
      );
      if (i % 4 == 0) {
        silk.petal(c, point, 9, i + u * 2, math.cos(i + t), alpha * .91);
      } else if (i % 3 == 0) {
        silk.glint(c, point, 7 * alpha, alpha);
      } else {
        _fill.color = LoveSilk.ivory.withValues(alpha: alpha);
        c.drawCircle(point, 2, _fill);
      }
    }
  }
}
