import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/love_effects.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';

/// 人物不占对白的滚动区域，横屏刘海和底部手势条只约束按钮。
class PartnerArt extends StatelessWidget {
  const PartnerArt({
    super.key,
    required this.frame,
    required this.world,
    required this.turn,
  });
  final PartnerFrame frame;
  final int world;
  final Animation<double> turn;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final mascot = frame.who == Partner.otter;
    final together = frame.pose == PartnerPose.together && mascot;
    return IgnorePointer(
      child: FractionallySizedBox(
        widthFactor: .46,
        alignment: const Alignment(.92, 0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Color(0x8ffff2c1),
                    Color(0x40ffb494),
                    Colors.transparent,
                  ],
                  radius: .58,
                ),
              ),
            ),
            if (mascot) _pair(together, still) else _portrait(still),
            if (!still && (frame.pose == PartnerPose.revealed || together))
              CustomPaint(painter: _Reunion(world, turn)),
          ],
        ),
      ),
    );
  }

  Widget _pair(bool together, bool still) => Align(
    alignment: Alignment(0, frame.pose == PartnerPose.unveil ? -.22 : .04),
    child: FractionallySizedBox(
      widthFactor: together ? .94 : .82,
      heightFactor: .69,
      child: Center(
        child: AspectRatio(
          aspectRatio: together ? 1.52 : .78,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _Ground(together)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (together)
                    Expanded(
                      child: FractionalTranslation(
                        translation: const Offset(.037, 0),
                        child: _image(
                          LumeiArt.asset,
                          align: Alignment.centerRight,
                        ),
                      ),
                    ),
                  Expanded(
                    child: FractionalTranslation(
                      translation: Offset(together ? -.037 : 0, 0),
                      child: _partner(still, Alignment.center),
                    ),
                  ),
                ],
              ),
              if (together)
                const Align(
                  alignment: Alignment(.045, -.95),
                  child: FractionallySizedBox(
                    widthFactor: .08,
                    heightFactor: .12,
                    child: FittedBox(
                      child: Icon(
                        Icons.favorite_rounded,
                        color: Color(0xffff94ac),
                        shadows: [
                          Shadow(blurRadius: 9, color: Color(0xffffecd3)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _portrait(bool still) => FractionallySizedBox(
    heightFactor: .96,
    alignment: Alignment.bottomCenter,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: AspectRatio(
        aspectRatio: frame.who == Partner.lady ? 2 / 3 : 3 / 4,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white,
              Colors.white,
              Colors.transparent,
            ],
            stops: [0, .09, .91, 1],
          ).createShader(bounds),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              stops: [0, .05, .65, .98],
            ).createShader(bounds),
            child: _partner(still, Alignment.bottomCenter),
          ),
        ),
      ),
    ),
  );

  Widget _partner(bool still, Alignment alignment) {
    final show = frame.pose == PartnerPose.revealed && !still;
    return _image(
      frame.who.asset(frame.hidden),
      align: alignment,
      frameBuilder: !show
          ? null
          : (context, child, index, _) {
              // 笑脸解码前继续保留蒙面图，慢网下也不闪空帧。
              final masked = _image(frame.who.asset(true), align: alignment);
              if (index == null) return masked;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 480),
                curve: Curves.easeInOut,
                builder: (_, t, _) => Stack(
                  fit: StackFit.expand,
                  children: [
                    if (t < 1) Opacity(opacity: 1 - t, child: masked),
                    Opacity(opacity: t, child: child),
                  ],
                ),
              );
            },
    );
  }

  Image _image(
    String asset, {
    required Alignment align,
    ImageFrameBuilder? frameBuilder,
  }) => Image.asset(
    asset,
    frameBuilder: frameBuilder,
    fit: BoxFit.contain,
    alignment: align,
    filterQuality: FilterQuality.high,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const Center(
      child: Icon(Icons.favorite_rounded, color: Color(0xffffb7c5), size: 52),
    ),
  );
}

class _Ground extends CustomPainter {
  const _Ground(this.together);
  final bool together;

  @override
  void paint(Canvas canvas, Size size) {
    final centers = together ? const [.29, .69] : const [.46];
    for (final x in centers) {
      final shadow = Rect.fromCenter(
        center: Offset(size.width * x, size.height * .975),
        width: size.height * .68,
        height: size.height * .085,
      );
      canvas.drawOval(
        shadow,
        Paint()
          ..color = const Color(0xad180f21)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * .024),
      );
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.together != together;
}

class _Reunion extends CustomPainter {
  _Reunion(int world, this.turn)
    : fx = LoveEffects(world),
      super(repaint: turn);
  final Animation<double> turn;
  final LoveEffects fx;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height * .64);
    canvas.scale(math.min(size.width / 320, size.height / 410));
    fx.reunion(canvas, Offset.zero, turn.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Reunion old) => old.turn != turn || old.fx != fx;
}

/// 只有在相认那一页才能解开。轻点、下滑、无障碍激活都触发同一个动作。
class UnveilTarget extends StatefulWidget {
  const UnveilTarget({
    super.key,
    required this.action,
    required this.onInspect,
    required this.small,
  });
  final String action;
  final VoidCallback onInspect;
  final bool small;

  @override
  State<UnveilTarget> createState() => _UnveilTargetState();
}

class _UnveilTargetState extends State<UnveilTarget> {
  double _distance = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('memory.relic'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onInspect,
      onVerticalDragStart: (_) => _distance = 0,
      onVerticalDragUpdate: (e) => _distance += e.delta.dy,
      onVerticalDragEnd: (_) {
        if (_distance >= 24) widget.onInspect();
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xf3382034),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xffffd9a6)),
              boxShadow: const [
                BoxShadow(blurRadius: 22, color: Color(0x80ffbb7b)),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: widget.small ? 8 : 13,
                horizontal: 20,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.keyboard_double_arrow_down_rounded,
                    color: Color(0xffffde9e),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.action,
                    style: TextStyle(
                      fontSize: widget.small ? 15 : 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
