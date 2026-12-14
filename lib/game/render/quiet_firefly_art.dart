import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_firefly.dart';

abstract final class QuietFireflyArt {
  static const _tile = GameConstants.tileSize;
  static const _jade = Color(0xFF79BD9D);
  static const _gold = Color(0xFFE4B46C);
  static const _pale = Color(0xFFFFF0CD);
  static const _ink = Color(0xFF333052);
  static const _moss = Color(0xFF566771);

  static final _body = Paint();
  static final _seam = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  static void drawDeck(
    Canvas canvas,
    Size size,
    bool jade,
    bool lit,
    bool warning,
    double phase,
  ) {
    final fill = jade ? _jade : _gold;
    final w = size.width;
    final h = size.height;
    final canopy = Path()
      ..moveTo(0, 1)
      ..quadraticBezierTo(w * .5, -1, w, 1)
      ..cubicTo(w * .96, h, w * .19, h * 1.9, 0, 1)
      ..close();
    _body.color = lit
        ? (warning ? const Color(0xFFFF975D) : fill)
        : const Color(0x2A8297A2);
    canvas.drawPath(canopy, _body);
    _seam.color = lit ? _pale : const Color(0x706481A4);
    canvas.drawPath(canopy, _seam);
    if (lit) {
      _body.color = const Color(0xCAFFF6CF);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(3, 0, w - 6, 3),
          const Radius.circular(1.5),
        ),
        _body,
      );
    }
    var i = 0;
    for (var x = 22.0; x < w - 10; x += 46) {
      final y = -10 - 9 * math.sin(phase * 5 + i * 1.8);
      final halo = Offset(x, y);
      _body.color = lit
          ? (warning ? const Color(0x32FF9E60) : const Color(0x32FFF596))
          : const Color(0x10506B8C);
      canvas.drawCircle(halo, lit ? 12 : 6, _body);
      _body.color = lit
          ? (warning ? const Color(0xFFFF985E) : _pale)
          : const Color(0x68788CAA);
      canvas.drawOval(
        Rect.fromCenter(center: halo, width: lit ? 5 : 3, height: 3.5),
        _body,
      );
      i++;
    }
  }

  static void drawMarsh(Canvas canvas, double floor) {
    final paint = Paint();
    final glass = Path();
    for (final bank in [111, 124, 137, 151, 165]) {
      final x = (bank + .5) * _tile;
      for (var i = 0; i < 6; i++) {
        final root = x + 5 * i;
        final rise = 29.0 + 9 * (i * 7 % 5);
        final bend = (2.5 - i) * 12;
        glass
          ..moveTo(root, floor)
          ..quadraticBezierTo(
            root + bend * .35,
            floor - rise * .54,
            root + bend,
            floor - rise,
          )
          ..quadraticBezierTo(
            root + bend * .65,
            floor - rise * .62,
            root + 4,
            floor,
          )
          ..close();
      }
      paint.color = const Color(0x9451747D);
      canvas.drawPath(glass, paint);
      glass.reset();
      for (var i = 0; i < 3; i++) {
        final pebble = Offset(x - 25 + 41 * i, floor - 4 - (i % 2) * 4);
        paint.color = Color.lerp(_moss, _jade, .2 + i * .2)!;
        canvas.drawOval(
          Rect.fromCenter(center: pebble, width: 27, height: 8),
          paint,
        );
      }
    }

    final y = floor - QuietFirefly.shelter.rise * _tile;
    final x0 = QuietFirefly.shelter.left * _tile + 16;
    final x1 = QuietFirefly.shelter.right * _tile - 17;
    paint
      ..strokeWidth = 3
      ..color = const Color(0xAFAC8AAC);
    canvas.drawLine(Offset(x0, y), Offset(x0, y - 84), paint);
    canvas.drawLine(Offset(x1, y), Offset(x1, y - 84), paint);
    final garland = Path()
      ..moveTo(x0, y - 84)
      ..quadraticBezierTo((x0 + x1) / 2, y - 28, x1, y - 84);
    paint.style = PaintingStyle.stroke;
    canvas.drawPath(garland, paint);
    paint.style = PaintingStyle.fill;
    for (var i = 0; i <= 9; i++) {
      final t = i / 9;
      final center = Offset(x0 + (x1 - x0) * t, y - 84 + 112 * t * (1 - t));
      paint.color = i.isEven
          ? const Color(0xA7FFDF8C)
          : const Color(0xAB9DE2AD);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 11, height: 18),
          const Radius.circular(5.5),
        ),
        paint,
      );
    }
  }

  static bool isMarshVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 4 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double distance,
    bool warning,
  ) {
    final w = size.width;
    final h = size.height;
    final y = -h * .42 + math.sin(distance / 5) * h * .05;
    final frog = kind == EnemyKind.walker;
    final slug = kind == EnemyKind.roller;
    void oval(double cx, double cy, double sx, double sy, Color tint) {
      _body.color = tint;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * cx, cy),
          width: w * sx,
          height: h * sy,
        ),
        _body,
      );
    }

    oval(-.24, y + .20 * h, .18, .17, _moss);
    oval(.24, y + .20 * h, .18, .17, _moss);
    if (frog) {
      oval(-.18, y - .22 * h, .27, .23, _jade);
      oval(.18, y - .22 * h, .27, .23, _jade);
    } else if (slug) {
      oval(-.18, y - .19 * h, .32, .31, _gold);
      oval(-.18, y - .20 * h, .17, .16, const Color(0xFFAC767A));
    } else {
      oval(-.18, y - .15 * h, .29, .26, const Color(0xFFB99BCD));
      oval(.18, y - .15 * h, .29, .26, const Color(0xFFB99BCD));
    }
    oval(
      0,
      y + .025 * h,
      slug ? .88 : .73,
      .54,
      frog
          ? _jade
          : slug
          ? _gold
          : const Color(0xFF987AAD),
    );
    oval(.04, y + .12 * h, .5, .23, _pale);
    for (final eye in [-.12, .12]) {
      oval(eye, y - .075 * h, .067, warning ? .16 : .10, _ink);
    }
    if (warning) {
      oval(.35, y - .27 * h, .12, .20, _pale);
      oval(.35, y - .13 * h, .09, .07, _pale);
    }
  }
}
