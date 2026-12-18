import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

const _blue = Color(0xff305b61);
const _pen = Color(0xff253953);
const _red = Color(0xffa54634);

/// 一张折了两次的车票。左边是当年画下的路线，右边是对方添的时间。
class TicketPrint extends StatelessWidget {
  const TicketPrint({super.key, required this.image});

  final MemoryPrint image;

  @override
  Widget build(BuildContext context) {
    final open = image == MemoryPrint.openTicket;
    final focused = image == MemoryPrint.pharmacy;
    return TweenAnimationBuilder<double>(
      duration: Keepsake.motion(context, open ? 790 : 460),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOut,
      child: _stub(),
      builder: (context, t, child) => Transform.rotate(
        angle: (focused ? -.08 : .057) - .09 * (1 - t),
        child: ClipRect(
          child: Align(
            alignment: Alignment.centerRight,
            widthFactor: open ? .53 + .47 * t : 1,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _stub() => Container(
    width: 352,
    height: 157,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      gradient: const LinearGradient(
        colors: [Color(0xffe0cfad), Color(0xfffaf0d7), Color(0xffefe1c3)],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x60263636),
          blurRadius: 12,
          offset: Offset(1, 7),
        ),
      ],
    ),
    child: CustomPaint(
      painter: _RouteMap(image),
      child: Stack(
        children: [
          _label(14, 5, '清水湾　回程票', 16, _blue),
          _label(247, 6, 'No. 0617', 15, _red),
          _label(17, 103, '家', 16, _pen),
          _label(77, 42, '药店', 16, _pen),
          _label(126, 105, '车站', 16, _pen),
          Positioned(
            left: 192,
            top: 47,
            child: Transform.rotate(
              angle: -.09,
              child: Text(
                '22:18',
                style: Keepsake.serif.copyWith(
                  fontFamily: MacaronColors.fontFamily,
                  fontFamilyFallback: MacaronColors.fontFallback,
                  color: _pen,
                  fontSize: 43,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _label(double x, double y, String text, double size, Color ink) =>
      Positioned(
        left: x,
        top: y,
        child: Text(
          text,
          style: Keepsake.serif.copyWith(
            color: ink,
            fontSize: size,
            letterSpacing: 1.1,
          ),
        ),
      );
}

class _RouteMap extends CustomPainter {
  const _RouteMap(this.image);
  final MemoryPrint image;

  @override
  void paint(Canvas c, Size size) {
    final ink = Paint()
      ..color = _blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    c.drawRect(const Rect.fromLTWH(6, 4, 340, 148), ink);
    c.drawLine(const Offset(6, 29), const Offset(346, 29), ink);
    for (var x = 10.0; x < 343; x += 6) {
      c.drawLine(Offset(x, 137), Offset(x + 1, 137), ink);
    }
    final road = Path()
      ..moveTo(26, 96)
      ..quadraticBezierTo(46, 99, 62, 96)
      ..lineTo(63, 76)
      ..quadraticBezierTo(99, 73, 128, 76)
      ..lineTo(129, 98)
      ..lineTo(158, 97);
    ink
      ..color = _pen
      ..strokeWidth = 2.2;
    c.drawPath(road, ink);
    for (final stop in const [
      Offset(26, 96),
      Offset(92, 75),
      Offset(158, 97),
    ]) {
      c.drawCircle(stop, 4, ink..style = PaintingStyle.fill);
    }
    if (image == MemoryPrint.pharmacy || image == MemoryPrint.openTicket) {
      ink
        ..color = _red
        ..style = PaintingStyle.stroke;
      c.drawOval(const Rect.fromLTWH(66, 38, 57, 49), ink);
    }
    for (final x in [87.0, 175.0]) {
      ink
        ..color = const Color(0x21282a37)
        ..strokeWidth = 3;
      c.drawLine(Offset(x, 0), Offset(x - 2, 157), ink);
      ink
        ..color = const Color(0x9cffffee)
        ..strokeWidth = 1.7;
      c.drawLine(Offset(x + 2, 0), Offset(x, 157), ink);
    }
  }

  @override
  bool shouldRepaint(_RouteMap old) => old.image != image;
}

/// 只在看到站牌、独自计时之后给出各自的读数。
class TimeSlip extends StatelessWidget {
  const TimeSlip({super.key, required this.schedule});
  final bool schedule;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.11,
    child: Container(
      alignment: Alignment.center,
      width: 194,
      height: 93,
      decoration: BoxDecoration(
        color: _blue,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffe2e2c9), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x7030403c),
            blurRadius: 10,
            offset: Offset(-1, 5),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              schedule ? '南门站 · 末班' : '步行用时',
              style: Keepsake.serif.copyWith(
                color: Keepsake.paper,
                fontSize: 18,
                letterSpacing: 2,
              ),
            ),
            Text(
              schedule ? '22:40' : '12 分钟',
              style: const TextStyle(
                fontFamily: MacaronColors.fontFamily,
                fontFamilyFallback: MacaronColors.fontFallback,
                fontSize: 38,
                height: 1.25,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
                color: Color(0xffffdaa2),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
