import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/loopy_finish.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/ticket_print.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/runner_portrait.dart';

/// 开场一张照片翻三次，给末章重拍留出同一个空位。
class AnniversaryPrint extends StatelessWidget {
  const AnniversaryPrint({super.key, required this.page, required this.runner});
  final PlayerRole runner;
  final int page;

  @override
  Widget build(BuildContext context) {
    final print = _RainPrint(runner: runner);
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
        boxShadow: [
          BoxShadow(
            color: Color(0x39271e17),
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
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
            style: Keepsake.serif.copyWith(
              color: Keepsake.ink,
              letterSpacing: 4,
              fontSize: 24,
            ),
          ),
        ),
        if (page > 2)
          Positioned(
            bottom: 57,
            right: 29,
            child: Transform.rotate(
              angle: -.07,
              child: Text(
                '六首歌，我都找齐了。',
                style: Keepsake.serif.copyWith(
                  color: Keepsake.rose,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        const Positioned(
          right: 24,
          left: 24,
          bottom: 48,
          child: Divider(color: Keepsake.line),
        ),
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
    c.scale(s.width / 90, 1);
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

/// 同一机位。旧的连拍里，迎风退到画外的那个人在新合照里留了下来。
class _RainPrint extends StatelessWidget {
  const _RainPrint({
    required this.runner,
    this.progress = 0,
    this.tonight = false,
  });
  final PlayerRole runner;
  final double progress;
  final bool tonight;

  @override
  Widget build(BuildContext context) => Container(
    width: 312,
    height: 256,
    padding: const EdgeInsets.fromLTRB(11, 11, 11, 32),
    decoration: const BoxDecoration(color: Keepsake.paper, boxShadow: _shadows),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: playLandscape(
            tonight ? 5 : 0,
            tonight ? 10 : 0,
            View.of(context).physicalSize,
          ),
          fit: BoxFit.cover,
          alignment: const Alignment(-.35, 0),
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xffa5b5b8)),
        ),
        if (tonight && runner == PlayerRole.lumei)
          const Positioned.fill(child: LoopyPrint())
        else ...[
          if (progress > 0 || tonight)
            _person(
              AssetImage(Partner.of(runner).asset(false)),
              tonight ? 118 : 301 - 170 * progress,
            ),
          _person(runner.portraitImage, tonight ? 42 : 19, runnerPhoto: true),
        ],
        if (!tonight)
          Positioned(
            right: -26,
            top: 0,
            width: 174 - 75 * progress,
            height: 48,
            child: const CustomPaint(painter: _UmbrellaCorner()),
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

  Widget _person(ImageProvider asset, double left, {bool runnerPhoto = false}) {
    final human = runner != PlayerRole.lumei;
    final halfLength = runnerPhoto && human;
    final closer = !runnerPhoto && runner == PlayerRole.girlfriend;
    return Positioned(
      width: halfLength
          ? 159
          : closer
          ? 157
          : 132,
      height: closer
          ? 203
          : human
          ? 191
          : 172,
      bottom: human ? -4 : -19,
      left:
          left -
          (halfLength
              ? 16
              : closer
              ? 5
              : 0),
      child: Image(
        image: asset,
        fit: halfLength ? BoxFit.cover : BoxFit.contain,
        alignment: halfLength ? Alignment.topCenter : Alignment.bottomCenter,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// 手指往回拖看到最早的一张。点按、键盘及减少动态效果下也会看见完整两端。
class StreetPrints extends StatefulWidget {
  const StreetPrints({
    super.key,
    required this.runner,
    required this.image,
    this.onInspect,
  });

  final PlayerRole runner;
  final MemoryPrint image;
  final VoidCallback? onInspect;

  @override
  State<StreetPrints> createState() => _StreetPrintsState();
}

class _StreetPrintsState extends State<StreetPrints> {
  double? _drag;
  double _width = 1;
  double _origin = 0;
  bool get _burst =>
      widget.image == MemoryPrint.burst ||
      widget.image == MemoryPrint.departure;
  bool get _closing => widget.image == MemoryPrint.stepCloser;
  bool get _swipe => _burst || _closing;
  bool get _printOnly =>
      _swipe ||
      widget.image == MemoryPrint.umbrella ||
      widget.image == MemoryPrint.firstFrame ||
      widget.image == MemoryPrint.portrait;

  @override
  Widget build(BuildContext context) {
    final photo = FittedBox(
      child: SizedBox(
        width: 400,
        height: 343,
        child: _printOnly ? _photos(context) : _ticket(),
      ),
    );
    if (widget.onInspect == null) return photo;
    return GestureDetector(
      key: const ValueKey('memory.relic'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onInspect,
      onHorizontalDragStart: (d) {
        _width = context.size?.width ?? 1;
        _origin = d.localPosition.dx;
        _drag = 0;
      },
      onHorizontalDragUpdate: (d) => setState(() {
        _drag = ((d.localPosition.dx - _origin).abs() / (_width * .54)).clamp(
          0.0,
          1.0,
        );
      }),
      onHorizontalDragCancel: () => setState(() => _drag = null),
      onHorizontalDragEnd: (d) {
        final past = (_drag ?? 0) >= .86;
        setState(() => _drag = null);
        if (past) widget.onInspect!();
      },
      child: photo,
    );
  }

  Widget _ticket() {
    final image = widget.image;
    final schedule = image == MemoryPrint.timetable;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 15,
          left: 55,
          child: Transform.rotate(
            angle: -.108,
            child: _RainPrint(runner: widget.runner),
          ),
        ),
        Positioned(bottom: 24, child: TicketPrint(image: image)),
        if (schedule || image == MemoryPrint.watch)
          Positioned(left: 20, top: 66, child: TimeSlip(schedule: schedule)),
      ],
    );
  }

  Widget _photos(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final end = widget.image == MemoryPrint.portrait;
    final first = widget.image == MemoryPrint.firstFrame;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still || !_swipe ? 1 : 0, end: 1),
      duration: Keepsake.motion(context, _closing ? 1050 : 1750),
      curve: Curves.easeInOut,
      builder: (context, time, _) {
        final progress = _drag ?? time;
        final winding = widget.image == MemoryPrint.departure
            ? 1 - progress
            : progress;
        final frame = first
            ? 1.0
            : _burst
            ? (winding * 2).round() / 2
            : 0.0;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: _swipe ? 0 : -.059,
              child: _RainPrint(
                runner: widget.runner,
                progress: _closing ? progress : frame,
                tonight: end || (_closing && progress >= .99),
              ),
            ),
            if (_burst) Positioned(bottom: 6, child: _contacts(frame)),
          ],
        );
      },
    );
  }

  Widget _contacts(double frame) => Row(
    children: [
      for (final value in [0.0, .5, 1.0])
        Container(
          width: 80,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          color: frame == value
              ? const Color(0xffffce89)
              : const Color(0x70fffaf1),
        ),
    ],
  );
}
