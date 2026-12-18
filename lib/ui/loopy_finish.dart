import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';

/// 冲线后接管画面。故事进度由本局决定，镜头、粒子都不改动游戏坐标。
class LoopyFinish extends StatelessWidget {
  const LoopyFinish({
    super.key,
    required this.world,
    required this.level,
    required this.masked,
    required this.progress,
  });

  final int world, level;
  final bool masked;
  final Animation<double> progress;

  static const contact = .46;
  static final _sheet = GameSheet.character('loopy_hug');
  static Future<void> preload() => _sheet.load();

  @override
  Widget build(BuildContext context) {
    final partner = masked ? Partner.otter.alias : Partner.otter.nickname;
    return Semantics(
      label: 'loopy 跑向$partner，抱在一起',
      child: AbsorbPointer(
        child: FadeTransition(
          opacity: progress.drive(CurveTween(curve: const Interval(0, .09))),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xff47384a)),
              Image(
                image: playLandscape(
                  world,
                  level,
                  View.of(context).physicalSize,
                ),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -.12),
                    radius: .83,
                    colors: [
                      Color(0x30ffdbab),
                      Color(0x7039273a),
                      Color(0xb119192a),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _Embrace(world, progress, masked),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 上排是等候和扑向对方，下排是接住、收腿的双人姿势。
enum _Frame { scarf, open, leap, hiddenHug, catchHug, rest }

class _Embrace extends CustomPainter {
  _Embrace(int world, this.progress, this.masked)
    : effects = LoveEffects(world),
      super(repaint: progress);

  final Animation<double> progress;
  final bool masked;
  final LoveEffects effects;
  final _ink = Paint()..filterQuality = FilterQuality.medium;
  final _light = Paint()
    ..shader = ui.Gradient.radial(Offset.zero, 1, const [
      Color(0x68ffe2a2),
      Color(0x00ffceab),
    ]);
  final _ground = Paint()
    ..shader = ui.Gradient.radial(Offset.zero, 1, const [
      Color(0x85241a38),
      Color(0x00241a38),
    ]);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress.value;
    final close = const Interval(
      .25,
      .73,
      curve: Curves.easeInOut,
    ).transform(t);
    final extent = math.min(
      size.height * (.39 + close * .19),
      size.width * .29,
    );
    final feet = size.height * (.81 + close * .05);
    final center = size.width * .5 + (1 - close) * size.width * .17;
    canvas.save();
    canvas.translate(center, feet);
    canvas.scale(extent / LumeiArt.height);
    final after = (t - LoopyFinish.contact) / (1 - LoopyFinish.contact);
    canvas.save();
    canvas.scale(198, 14);
    canvas.drawCircle(Offset.zero, 1, _light);
    canvas.restore();
    _lights(canvas, t, after);
    if (after < 0) {
      _approach(canvas, t / LoopyFinish.contact);
    } else {
      _hug(canvas, after);
    }
    canvas.restore();
  }

  void _lights(Canvas c, double t, double after) {
    // 光点和蝴蝶从身后绕过，给相拥的脸留出空间。
    c.save();
    c.scale(.62);
    effects.letter(c, const Offset(0, -79), .06 + .93 * t);
    effects.landing(c, Offset.zero, after * 1.6);
    c.restore();
    c.save();
    c.translate(0, -89);
    c.scale(.54);
    effects.reunion(c, Offset.zero, t);
    c.restore();
  }

  void _approach(Canvas c, double u) {
    const blue = 21.0;
    const takeoff = .75;
    final run = math.min(1.0, u / takeoff);
    final jump = ((u - takeoff) / (1 - takeoff)).clamp(0.0, 1.0);
    final arc = 4 * jump * (1 - jump);
    final x = -244 + 159 * run + 63 * jump;
    final lean = math.sin(u * math.pi);
    _shadow(c, blue, 42);
    _shadow(c, x, 36 - arc * 11);
    _sprite(c, masked ? _Frame.scarf : _Frame.open, blue, 0, 85, -.05 * lean);
    if (u >= takeoff) {
      _sprite(c, _Frame.leap, x, -18 * arc, 88, .06 * arc);
      return;
    }
    c.save();
    c.translate(x, 0);
    LumeiArt.draw(
      c,
      pose: LumeiPose(LumeiAction.stride, (run * 1.83) % 1),
      blink: false,
    );
    c.restore();
  }

  void _hug(Canvas c, double u) {
    final hop = u < .42 ? math.sin(math.pi * u / .42) : 0.0;
    final lean = math.sin(3 * math.pi * u) * (1 - u);
    final frame = masked
        ? _Frame.hiddenHug
        : u < .46
        ? _Frame.catchHug
        : _Frame.rest;
    _shadow(c, 0, 57 - hop * 8);
    _sprite(c, frame, 0, -hop * 6, 91, .095 * lean);
  }

  void _shadow(Canvas c, double x, double radius) {
    c.save();
    c.translate(x, 0);
    c.scale(radius, 6);
    c.drawCircle(Offset.zero, 1, _ground);
    c.restore();
  }

  void _sprite(
    Canvas c,
    _Frame frame,
    double x,
    double y,
    double h,
    double tilt,
  ) {
    final image = LoopyFinish._sheet.image;
    c.save();
    c.translate(x, y);
    c.rotate(tilt);
    if (image != null) {
      final edge = image.width / 3;
      final source = Rect.fromLTWH(
        frame.index % 3 * edge,
        frame.index ~/ 3 * edge,
        edge,
        edge,
      );
      final side = h * edge / (edge - 8);
      final dest = Rect.fromLTWH(-side / 2, -(h + side) / 2, side, side);
      c.drawImageRect(image, source, dest, _ink);
    } else {
      _fallback(c, frame);
    }
    c.restore();
  }

  // 弱网下不等图集。小蓝的围巾和环抱的手臂仍可辨认。
  void _fallback(Canvas c, _Frame frame) {
    final together = frame.index >= _Frame.hiddenHug.index;
    if (together || frame == _Frame.leap) {
      c.save();
      if (together) c.translate(-19, 0);
      LumeiArt.draw(
        c,
        pose: const LumeiPose(LumeiAction.jump),
        frame: together ? LumeiFrame.smile : LumeiFrame.soar,
        blink: true,
      );
      c.restore();
    }
    if (frame == _Frame.leap) return;
    if (together) c.translate(20, 0);
    final fill = Paint()..color = const Color(0xff93c5ea);
    for (final x in [-14.0, 14.0]) {
      c.drawCircle(Offset(x, -77), 7, fill);
      c.drawCircle(Offset(x * .65, -6), 6, fill);
    }
    c.drawCircle(const Offset(0, -24), 21, fill);
    c.drawCircle(const Offset(0, -58), 24, fill);
    fill.color = const Color(0xff382140);
    for (final x in [-12.0, 6.0]) {
      c.drawCircle(Offset(x, -61), 2.4, fill);
    }
    c.drawCircle(const Offset(-4, -56), 4, fill);
    fill.strokeCap = StrokeCap.round;
    fill.strokeWidth = masked ? 22 : 11;
    fill.color = const Color(0xff286881);
    final y = masked ? -46.0 : -39.0;
    c.drawLine(Offset(-16, y), Offset(16, y), fill);
    fill.color = const Color(0xff7aafdb);
    fill.strokeWidth = 12;
    c.drawLine(const Offset(10, -29), Offset(together ? -32 : -29, -32), fill);
    if (together) {
      fill.color = const Color(0xffffbace);
      c.drawLine(const Offset(-37, -41), const Offset(-6, -36), fill);
    }
  }

  @override
  bool shouldRepaint(_Embrace old) =>
      progress != old.progress ||
      masked != old.masked ||
      effects != old.effects;
}

/// 用通关时真实的拥抱姿势洗出合照。加载失败仍可看到两人的合影。
class LoopyPrint extends StatelessWidget {
  const LoopyPrint({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.contain,
    alignment: Alignment.bottomCenter,
    child: ClipRect(
      child: Align(
        alignment: Alignment.bottomRight,
        widthFactor: 1 / 3,
        heightFactor: .5,
        child: Image.asset(
          'assets/character/loopy_hug.webp',
          width: 1344, height: 896,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => Align(
            alignment: Alignment.bottomRight,
            child: _together(),
          ),
        ),
      ),
    ),
  );

  Widget _together() => SizedBox.square(
    dimension: 448,
    child: Row(children: [
      for (final asset in [LumeiArt.asset, Partner.otter.asset(false)])
        Expanded(child: Image.asset(asset, errorBuilder: (_, _, _) => const SizedBox.shrink())),
    ]),
  );
}
