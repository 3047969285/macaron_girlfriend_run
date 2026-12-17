import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/runner_portrait.dart';

/// 开场一张照片翻三次，给末章重拍留出同一个空位。
class AnniversaryPrint extends StatelessWidget {
  const AnniversaryPrint({super.key, required this.page});
  final int page;

  @override
  Widget build(BuildContext context) {
    final print = _photo(context);
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        duration: Keepsake.motion(context, 490),
        curve: Curves.easeOutCubic,
        tween: Tween(begin: 0, end: 1),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 400,
            height: 343,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (page == 0) _pocketBack(),
                Transform.translate(
                  offset: page == 0 ? const Offset(0, -22) : Offset.zero,
                  child: Transform.rotate(
                    angle: page == 0 ? -.085 : .065,
                    child: page >= 2 ? _reverse() : print,
                  ),
                ),
                if (page == 0) _pocketFront(),
              ],
            ),
          ),
        ),
        builder: (_, t, child) => Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: Opacity(opacity: t, child: child),
        ),
      ),
    );
  }

  Widget _photo(BuildContext context) => Container(
    width: 312,
    height: 256,
    padding: const EdgeInsets.fromLTRB(11, 11, 11, 32),
    decoration: const BoxDecoration(color: Keepsake.paper, boxShadow: _shadows),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: playLandscape(0, 0, View.of(context).physicalSize),
          fit: BoxFit.cover,
          alignment: const Alignment(-.35, 0),
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xffa5b5b8)),
        ),
        Positioned(
          width: 131,
          height: 170,
          bottom: -19,
          left: 19,
          child: Image.asset(
            SaveService.instance.playerRole.portraitAsset,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
        const Positioned(
          right: 0,
          top: 0,
          width: 88,
          height: 48,
          child: CustomPaint(painter: _UmbrellaCorner()),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x17e5b28b), Color(0x12efc393), Color(0x35183539)],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pocketBack() => Positioned(
    bottom: 23,
    child: Container(
      width: 356,
      height: 234,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: const Color(0xffbe9472),
        boxShadow: _shadows,
      ),
    ),
  );

  Widget _pocketFront() => Positioned(
    bottom: 23,
    child: Container(
      width: 356,
      height: 160,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffedd8b9), Color(0xffe5c9a4), Color(0xffd7b38e)],
        ),
        boxShadow: [BoxShadow(color: Color(0x39271e17), blurRadius: 6, offset: Offset(0, -2))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const BlossomSeal(size: 34, color: Color(0xff985543)),
          const SizedBox(height: 12),
          Text(
            '旧街照相馆',
            style: Keepsake.serif.copyWith(
              letterSpacing: 6,
              fontSize: 23,
              color: const Color(0xff724636),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _reverse() => Container(
    width: 312,
    height: 246,
    decoration: const BoxDecoration(color: Keepsake.paper, boxShadow: _shadows),
    child: Stack(
      children: [
        const Positioned(top: 22, right: 21, child: BlossomSeal(size: 25)),
        Center(
          child: Text(
            '我们的一周年',
            style: Keepsake.serif.copyWith(color: Keepsake.ink, letterSpacing: 4, fontSize: 24),
          ),
        ),
        if (page > 2)
          Positioned(
            bottom: 57,
            right: 29,
            child: Transform.rotate(
              angle: -.07,
              child: Text(
                '那句唱错的，别剪掉。',
                style: Keepsake.serif.copyWith(color: Keepsake.rose, fontSize: 14),
              ),
            ),
          ),
        const Positioned(right: 24, left: 24, bottom: 48, child: Divider(color: Keepsake.line)),
      ],
    ),
  );
}

const _shadows = [
  BoxShadow(color: Color(0x34211c14), offset: Offset(2, 8), blurRadius: 15),
  BoxShadow(color: Color(0x34211c14), offset: Offset(0, 2), blurRadius: 3),
];

class _UmbrellaCorner extends CustomPainter {
  const _UmbrellaCorner();

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.clipRect(Offset.zero & s);
    final hem = Path()
      ..moveTo(4, 37)
      ..quadraticBezierTo(22, 9, 55, -1)
      ..lineTo(90, -1)
      ..lineTo(90, 29)
      ..quadraticBezierTo(67, 12, 41, 25)
      ..quadraticBezierTo(18, 23, 4, 37);
    c.drawPath(
      hem,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xffc1873b), Color(0xffffdd86), Color(0xffda9338)],
        ).createShader(Offset.zero & s),
    );
    c.drawPath(
      Path()
        ..moveTo(41, 25)
        ..quadraticBezierTo(52, 9, 72, -1),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x996e502e),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_UmbrellaCorner oldDelegate) => false;
}
