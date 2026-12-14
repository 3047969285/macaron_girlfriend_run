import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 碰撞面就是画出的斜坡：世界 X 对应真实高度，不是倾斜皮肤盖住平面。
class MirrorBalanceDeck extends StagePlatform {
  MirrorBalanceDeck({
    required super.position,
    required super.tiles,
    required this.east,
  }) : super(kind: StagePlatformKind.oneWay);

  final bool east;
  double grade = 0;

  double topAt(double x) =>
      y + (x.clamp(rect.left, rect.right) - rect.center.dx) * grade;

  static final _edge = Paint()
    ..color = const Color(0xFF40617E)
    ..strokeWidth = 2.7
    ..style = PaintingStyle.stroke;
  static final _gloss = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 20),
      const [Color(0xFFFAFFFC), Color(0xFFAFE1DB), Color(0xFF7FA9C7)],
      const [0, .48, 1],
    );
  static final _bright = Paint()..color = const Color(0xE9FFF3DA);

  @override
  void render(Canvas canvas) {
    final center = size.x * .5;
    canvas.save();
    canvas.translate(center, 0);
    canvas.rotate(math.atan(grade));
    canvas.scale(math.sqrt(1 + grade * grade), 1);
    final pane = RRect.fromRectAndRadius(
      Rect.fromLTWH(-center, 0, size.x, 18),
      const Radius.circular(9),
    );
    canvas.drawRRect(pane, _gloss);
    canvas.drawRRect(pane, _edge);
    for (var x = 11.0 - center; x < center - 5; x += 38) {
      canvas.drawCircle(Offset(x, 7), 2.2, _bright);
    }
    canvas.rotate(-math.atan(grade));
    canvas.drawCircle(const Offset(0, 18), 7.3, _bright);
    canvas.drawCircle(const Offset(0, 18), 5.9, _edge);
    canvas.restore();
  }
}

/// 同负荷两桥方向始终相反；只向既在其上站立的人传递踏面高度。
class MirrorBalancePair {
  const MirrorBalancePair(this.west, this.east);
  final MirrorBalanceDeck west;
  final MirrorBalanceDeck east;

  double advance(double dt, double x, double feet, bool grounded) {
    MirrorBalanceDeck? loaded;
    if (grounded) {
      for (final deck in [west, east]) {
        if (x > deck.rect.left - 5 &&
            x < deck.rect.right + 5 &&
            (feet - deck.topAt(x)).abs() <= 3.5) {
          loaded = deck;
          break;
        }
      }
    }
    final double before = loaded?.topAt(x) ?? feet;
    final target = loaded == null
        ? 0.0
        : ((x - loaded.rect.center.dx) / loaded.rect.width * .69).clamp(
                -.325,
                .325,
              ) *
              (loaded.east ? -1 : 1);
    final weight = (1 - math.exp(-dt * (loaded == null ? 2.1 : 9.0)));
    west.grade += (target - west.grade) * weight;
    east.grade = -west.grade;
    return loaded == null ? 0 : loaded.topAt(x) - before;
  }
}
