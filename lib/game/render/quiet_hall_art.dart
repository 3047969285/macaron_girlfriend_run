import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_hall.dart';

/// A sleeping paper moth under a beam; only actual sustained footfalls wake it.
class QuietHallRoost extends PositionComponent {
  QuietHallRoost(Vector2 floor)
    : super(position: floor, anchor: Anchor.bottomCenter, priority: 13);

  double _footfalls = 0;
  double _echo = 0;
  bool _awake = false;

  bool hear(double dt, {required bool runningOnBoards}) {
    if (_awake) return false;
    _footfalls = runningOnBoards ? _footfalls + dt : 0;
    if (_footfalls < .16) return false;
    _awake = true;
    _echo = .75;
    return true;
  }

  @override
  void update(double dt) {
    _echo = math.max(0, _echo - dt);
  }

  @override
  void render(Canvas canvas) {
    if (!_awake) {
      canvas.save();
      canvas.translate(0, -79);
      QuietHallArt.drawVisitor(
        canvas,
        EnemyKind.swooper,
        const Size(46, 40),
        0,
        false,
        sleeping: true,
      );
      canvas.restore();
    } else if (_echo > 0) {
      final pulse = (1 - _echo / .75) * 40;
      QuietHallArt.drawEcho(canvas, pulse, _echo / .75);
    }
  }
}

abstract final class QuietHallArt {
  static const _tile = GameConstants.tileSize;
  static const _rim = Color(0xFF9CA6CC);
  static const _lace = Color(0xFFE4C59D);
  static const _ink = Color(0xFF3A3054);
  static const _shade = Color(0xFF5E527D);
  static const _jade = Color(0xFFA4CFB4);
  static const _plum = Color(0xFFB997CE);

  static final _paint = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  static void drawHall(Canvas canvas, double floor) {
    final left = QuietHall.boards.left * _tile;
    final right = QuietHall.boards.right * _tile;
    final strip = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, floor - 7, right, floor - 1),
      const Radius.circular(2),
    );
    _paint.color = const Color(0xDAB4908F);
    canvas.drawRRect(strip, _paint);
    _stroke.color = const Color(0xE5FFE1A6);
    canvas.drawLine(Offset(left, floor - 8), Offset(right, floor - 8), _stroke);
    for (var c = QuietHall.boards.left; c < QuietHall.boards.right; c++) {
      final x = (c + .4) * _tile;
      final grain = Path()
        ..moveTo(x - 8, floor - 8)
        ..quadraticBezierTo(x, floor - 13, x + 8, floor - 8);
      _stroke.color = const Color(0xF06F526D);
      canvas.drawPath(grain, _stroke);
    }
    for (final (col, rise, wide) in const [
      (89, 2, 4),
      (105, 5, 7),
      (119, 6, 10),
      (128, 6, 3),
    ]) {
      final x = col * _tile;
      final w = (wide * _tile - 22).toDouble();
      final y = floor - rise * _tile - 94;
      final frame = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, 94),
        const Radius.circular(19),
      );
      _paint.shader = Gradient.linear(
        Offset(x, y),
        Offset(x + w, y + 90),
        const [Color(0x5548547C), Color(0x6A836998), Color(0x7FBA937D)],
        const [0, .59, 1],
      );
      canvas.drawRRect(frame, _paint);
      _paint.shader = null;
      _stroke.color = const Color(0xCFB895AE);
      canvas.drawRRect(frame, _stroke);
      for (var p = 21.0; p < w - 16; p += 47) {
        final m = x + p;
        _stroke.color = const Color(0xABF4C8AA);
        canvas.drawPath(
          Path()
            ..moveTo(m, y + 10)
            ..lineTo(m + 13, y + 35)
            ..lineTo(m, y + 73)
            ..lineTo(m - 13, y + 35)
            ..close(),
          _stroke,
        );
        _paint.color = const Color(0xA5FED29A);
        canvas.drawCircle(Offset(m, y + 35), 3, _paint);
      }
    }
    final perch = (QuietHall.roost + .5) * _tile;
    _stroke.color = const Color(0xE7B69BB6);
    canvas.drawPath(
      Path()
        ..moveTo(perch - 32, floor - 164)
        ..quadraticBezierTo(perch, floor - 148, perch + 32, floor - 164)
        ..moveTo(perch, floor - 156)
        ..lineTo(perch, floor - 117),
      _stroke,
    );
  }

  static void drawEcho(Canvas canvas, double pulse, double alpha) {
    _stroke.color = _lace.withValues(alpha: alpha * .7);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, -82),
        width: 14 + pulse,
        height: 8 + pulse * .8,
      ),
      _stroke,
    );
  }

  static bool isHallVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 5 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.popper ||
          kind == EnemyKind.swooper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool warning, {
    bool sleeping = false,
  }) {
    final w = size.width;
    final h = size.height;
    final y = -h * .45 + (sleeping ? 0 : math.sin(phase * .17) * h * .055);
    final moth = kind == EnemyKind.swooper;
    final cat = kind == EnemyKind.walker;
    void oval(double cx, double cy, double wi, double he, Color tint) {
      _paint.color = tint;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: wi * w,
          height: he * h,
        ),
        _paint,
      );
    }

    if (moth) {
      for (final direction in [-1, 1]) {
        final dx = direction * w;
        _paint.color = sleeping ? _shade : _plum;
        canvas.drawPath(
          Path()
            ..moveTo(0, y + h * .17)
            ..quadraticBezierTo(dx * .36, y + h * .30, dx * .43, y - h * .19)
            ..quadraticBezierTo(dx * .19, y - h * .39, 0, y - h * .12)
            ..close(),
          _paint,
        );
        oval(direction * .23, y - h * .07, .12, .08, sleeping ? _rim : _lace);
      }
    } else {
      oval(-.21, y + .24 * h, .14, .15, _shade);
      oval(.22, y + .24 * h, .14, .15, _shade);
      oval(-.2, y - .20 * h, .20, .24, cat ? _plum : _jade);
      oval(.2, y - .20 * h, .20, .24, cat ? _plum : _jade);
    }
    oval(
      0,
      y,
      moth ? .49 : .71,
      .58,
      moth
          ? _rim
          : cat
          ? _plum
          : _jade,
    );
    oval(.025, y + .13 * h, .39, .20, _lace);
    for (final eye in [-.11, .11]) {
      oval(
        eye,
        y - .075 * h,
        sleeping ? .11 : .065,
        sleeping
            ? .035
            : warning
            ? .15
            : .10,
        _ink,
      );
    }
    if (warning) {
      oval(.35, y - .27 * h, .12, .19, _lace);
      oval(.35, y - .13 * h, .08, .07, _lace);
    }
  }
}
