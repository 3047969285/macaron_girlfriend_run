import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/suyan_light_bridge.dart';

abstract final class SuyanLightBridgeArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xFF633C54);
  static const _clay = Color(0xFFB08285);
  static const _cream = Color(0xFFFFE8BD);
  static const _linen = Color(0xFFF5DCCF);
  static const _rose = Color(0xFFE2A2AD);
  static const _mint = Color(0xFFABC9B3);
  static final _paint = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2;

  static void drawBridge(Canvas canvas, double floor) {
    final rail = SuyanLightBridge.rail;
    final left = rail.left * _tile;
    final right = rail.right * _tile;
    final y = floor - rail.rise * _tile;
    final leftPillar = Path()
      ..moveTo(left - 8, y + 10)
      ..quadraticBezierTo(left - 110, y + 65, left - 129, floor - 7)
      ..lineTo(left - 72, floor - 7)
      ..quadraticBezierTo(left - 54, y + 74, left + 14, y + 11)
      ..close();
    final rightPillar = Path()
      ..moveTo(right - 9, y + 10)
      ..quadraticBezierTo(right + 88, y + 79, right + 129, floor - 7)
      ..lineTo(right + 73, floor - 7)
      ..quadraticBezierTo(right + 57, y + 74, right - 28, y + 11)
      ..close();
    _paint.shader = Gradient.linear(
      Offset(left, y),
      Offset(right + 12, floor),
      const [Color(0xBAFFD4AF), Color(0x76C1989B), Color(0x7DBF9BA3)],
      const [0, .60, 1],
    );
    canvas.drawPath(leftPillar, _paint);
    canvas.drawPath(rightPillar, _paint);
    _paint.shader = null;
    _paint.color = const Color(0xCDF7D9B9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(left - 17, y - 18, right + 17, y - 1),
        const Radius.circular(7),
      ),
      _paint,
    );
    _stroke.color = const Color(0xD276586D);
    canvas.drawLine(Offset(left, y), Offset(right, y), _stroke);
    _stroke.color = _cream;
    canvas.drawLine(Offset(left, y - 3), Offset(right, y - 3), _stroke);
    for (var c = rail.left; c <= rail.right; c += 2) {
      final x = c * _tile + 2;
      _paint.color = const Color(0xAAB9878A);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 2, y - 41, 4, 31),
          const Radius.circular(2),
        ),
        _paint,
      );
      if ((c - rail.left) % 4 == 0) {
        _paint.color = const Color(0x43FFC983);
        canvas.drawCircle(Offset(x, y - 34), 13, _paint);
        _paint.color = _cream;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y - 33), width: 10, height: 14),
          _paint,
        );
      }
    }
    final balcony = SuyanLightBridge.balcony;
    final deckY = floor - balcony.rise * _tile;
    for (var i = balcony.left; i < balcony.right; i += 3) {
      final x = (i + .42) * _tile;
      _stroke.color = _clay;
      canvas.drawLine(Offset(x, deckY - 30), Offset(x, deckY), _stroke);
      _paint.color = _cream;
      canvas.drawCircle(Offset(x, deckY - 30), 5, _paint);
    }
  }

  static bool isBridgeVisitor(int? world, int? level, EnemyKind kind) =>
      world == 0 &&
      level == 6 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool warning,
  ) {
    final w = size.width;
    final h = size.height;
    final bird = kind == EnemyKind.walker;
    final spool = kind == EnemyKind.roller;
    final y = -h * .43 + math.sin(phase * .15) * h * .049;
    void oval(double cx, double cy, double width, double height, Color color) {
      _paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * cx, cy),
          width: width * w,
          height: height * h,
        ),
        _paint,
      );
    }

    if (bird) {
      oval(.17, y - .18 * h, .38, .39, _linen);
      oval(.35, y - .19 * h, .18, .11, _clay);
      oval(-.25, y - .11 * h, .22, .22, _mint);
    } else if (spool) {
      oval(0, y - .19 * h, .70, .21, _clay);
      oval(0, y + .19 * h, .70, .21, _clay);
    } else {
      oval(-.16, y - .22 * h, .17, .24, _rose);
      oval(.16, y - .22 * h, .17, .24, _rose);
    }
    oval(-.19, y + .23 * h, .15, .13, _ink);
    oval(.18, y + .23 * h, .15, .13, _ink);
    oval(
      0,
      y + .02 * h,
      bird
          ? .73
          : spool
          ? .57
          : .69,
      .56,
      bird
          ? _linen
          : spool
          ? _mint
          : _rose,
    );
    oval(.025, y + .12 * h, .39, .20, _cream);
    if (spool) {
      _stroke.color = _cream;
      canvas.drawPath(
        Path()
          ..moveTo(-.25 * w, y + .11 * h)
          ..quadraticBezierTo(0, y - .09 * h, .25 * w, y + .09 * h),
        _stroke,
      );
    }
    for (final eye in [-.11, .11]) {
      oval(eye, y - .065 * h, .064, warning ? .15 : .094, _ink);
    }
    if (warning) {
      oval(.36, y - .29 * h, .10, .18, _cream);
      oval(.36, y - .16 * h, .08, .065, _cream);
    }
  }
}
