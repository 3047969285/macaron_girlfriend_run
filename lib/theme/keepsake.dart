import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 封面、信笺和菜单使用同一种纸色和墨色。只在标题与署名用宋体。
abstract final class Keepsake {
  static const paper = Color(0xfffffaf1);
  static const page = Color(0xfffaf8f3);
  static const ink = Color(0xff273536);
  static const muted = Color(0xff626c69);
  static const line = Color(0x242c3838);
  static const rose = Color(0xffa84958);
  static const blush = Color(0xffffc6bd);
  static const serif = TextStyle(
    fontFamily: 'LetterSerif',
    fontFamilyFallback: [MacaronColors.fontFamily, ...MacaronColors.fontFallback],
    fontWeight: FontWeight.w800,
    height: 1.24,
    color: ink,
  );

  static Duration motion(BuildContext context, int ms) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: ms);
}

/// 信纸上的小花和封面题签使用相同的五瓣印记。
class BlossomSeal extends StatelessWidget {
  const BlossomSeal({super.key, required this.size, this.color = Keepsake.rose});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Flower(color), size: Size.square(size));
}

class _Flower extends CustomPainter {
  const _Flower(this.color);
  final Color color;

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(s.width / 2, s.height / 2);
    c.scale(s.width / 40);
    final petal = Path()
      ..moveTo(0, -4)
      ..cubicTo(-3, -5, -11, -14, -3.4, -19.4)
      ..lineTo(0, -16.6)
      ..lineTo(2.4, -19.2)
      ..cubicTo(10, -16.6, 5.1, -7.2, 0, -4);
    final brush = Paint()..color = color;
    c.rotate(.19);
    for (var i = 0; i < 5; i++) {
      c.drawPath(petal, brush);
      c.rotate(1.2566370614);
    }
    c.drawCircle(Offset.zero, 1.8, brush);
    c.restore();
  }

  @override
  bool shouldRepaint(_Flower old) => old.color != color;
}
