import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_nap.dart';

enum NapCloudState { sleeping, following, home }

/// The cloud moves in real steps, not a copy of the player's past positions.
/// Visiting the pillow alone does not deliver the optional reward.
class NapCloud extends PositionComponent {
  NapCloud(this.bed, this.nest) : super(position: bed.clone(), priority: 49);

  final Vector2 bed;
  final Vector2 nest;
  NapCloudState state = NapCloudState.sleeping;
  double _time = 0;

  bool guide(double dt, Vector2 feet, bool right, {required bool beckon}) {
    _time += dt;
    if (state == NapCloudState.sleeping) {
      if (!beckon ||
          (feet.x - bed.x).abs() > 58 ||
          (feet.y - bed.y - 28).abs() > 24) {
        return false;
      }
      state = NapCloudState.following;
    }
    if (state != NapCloudState.following) return false;
    final nearPillow =
        (feet.x - nest.x).abs() < 76 && (feet.y - nest.y - 34).abs() < 27;
    final target = nearPillow
        ? nest
        : Vector2(feet.x + (right ? -54 : 54), feet.y - 42);
    final dx = target.x - position.x;
    final dy = target.y - position.y;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance > 1) {
      final scale = math.min(1.0, 425 * dt / distance);
      position.x += dx * scale;
      position.y += dy * scale;
    }
    if (nearPillow &&
        (position.x - nest.x).abs() <= 12 &&
        (position.y - nest.y).abs() <= 12) {
      state = NapCloudState.home;
      position.setFrom(nest);
      return true;
    }
    return false;
  }

  void cancelEscort() {
    if (state != NapCloudState.following) return;
    state = NapCloudState.sleeping;
    position.setFrom(bed);
  }

  @override
  void render(Canvas canvas) {
    QuietNapArt.drawCloud(canvas, _time, state);
  }
}

abstract final class QuietNapArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xFF483353);
  static const _lavender = Color(0xFFC8B3DD);
  static const _cream = Color(0xFFFFE6BC);
  static const _peach = Color(0xFFDF9DB1);
  static const _aqua = Color(0xFF9FC6CD);
  static final _paint = Paint();
  static final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  static void drawOverlook(Canvas canvas, double floor) {
    final start = QuietNap.den.col * _tile;
    final finish = QuietNap.pillow.col * _tile;
    final a = floor - QuietNap.den.rise * _tile;
    final b = floor - QuietNap.pillow.rise * _tile;
    for (final (x, y, tint) in [(start, a, _lavender), (finish, b, _cream)]) {
      final nest = Path()
        ..moveTo(x - 48, y)
        ..quadraticBezierTo(x - 52, y - 32, x - 15, y - 24)
        ..quadraticBezierTo(x + 16, y - 37, x + 49, y - 15)
        ..quadraticBezierTo(x + 66, y - 5, x + 43, y)
        ..close();
      _paint.color = tint;
      canvas.drawPath(nest, _paint);
      _edge.color = const Color(0xAF69517C);
      canvas.drawPath(nest, _edge);
      for (var j = 0; j < 4; j++) {
        final cx = x - 28 + j * 19;
        _paint.color = const Color(0x8EF9EEF6);
        canvas.drawCircle(Offset(cx, y - 11 - (j % 2) * 7), 3.6, _paint);
      }
    }
    final canopy = Path()
      ..moveTo(finish - 120, b - 102)
      ..quadraticBezierTo(finish, b - 154, finish + 124, b - 102)
      ..cubicTo(finish + 76, b - 67, finish - 68, b - 66, finish - 120, b - 102)
      ..close();
    _paint.shader = Gradient.linear(
      Offset(finish - 110, b - 127),
      Offset(finish + 110, b - 67),
      const [Color(0xAF65688E), Color(0x996D547D), Color(0xA3D4A6BC)],
      const [0, .62, 1],
    );
    canvas.drawPath(canopy, _paint);
    _paint.shader = null;
    _edge.color = const Color(0x9AF6CBA6);
    canvas.drawPath(canopy, _edge);
    for (var i = -3; i <= 3; i++) {
      final x = finish + i * 29.0;
      final y = b - 78 - i.abs() * 4;
      _edge.color = const Color(0x8EDCB8C7);
      canvas.drawLine(Offset(x, y - 11), Offset(x, y + 10), _edge);
      _paint.color = i.isEven ? _cream : _lavender;
      canvas.drawCircle(Offset(x, y + 12), 4, _paint);
    }
  }

  static void drawCloud(Canvas canvas, double time, NapCloudState state) {
    final y = state == NapCloudState.home ? 0.0 : math.sin(time * 3) * 3;
    _paint.color = const Color(0x44FCF1D0);
    canvas.drawCircle(Offset(0, y), 35, _paint);
    _paint.color = _lavender;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, y + 4), width: 61, height: 31),
      _paint,
    );
    _paint.color = const Color(0xFFFBEBCF);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-13, y - 2), width: 29, height: 25),
      _paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(4, y - 7), width: 38, height: 31),
      _paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(20, y + 1), width: 24, height: 23),
      _paint,
    );
    _edge.color = _ink;
    _paint.color = _ink;
    for (final x in [-6.0, 10.0]) {
      if (state == NapCloudState.following) {
        canvas.drawCircle(Offset(x, y + 1), 2.3, _paint);
      } else {
        canvas.drawArc(
          Rect.fromLTWH(x - 3, y - 1, 6, 5),
          0,
          math.pi,
          false,
          _edge,
        );
      }
    }
    _paint.color = _peach;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(2, y + 10), width: 7, height: 4),
      _paint,
    );
  }

  static bool isNapVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 7 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool alert,
  ) {
    final w = size.width;
    final h = size.height;
    final y = -h * .42 + math.sin(phase * .18) * h * .051;
    final yak = kind == EnemyKind.walker;
    final moonball = kind == EnemyKind.roller;
    void oval(double cx, double cy, double sx, double sy, Color color) {
      _paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: sx * w,
          height: sy * h,
        ),
        _paint,
      );
    }

    if (yak) {
      oval(-.26, y - .18 * h, .22, .23, _cream);
      oval(.26, y - .18 * h, .22, .23, _cream);
    } else if (!moonball) {
      oval(-.25, y - .18 * h, .25, .27, _aqua);
      oval(.25, y - .18 * h, .25, .27, _aqua);
    }
    oval(-.22, y + .23 * h, .15, .14, _ink);
    oval(.22, y + .23 * h, .15, .14, _ink);
    oval(
      0,
      y,
      moonball ? .85 : .69,
      .62,
      yak
          ? _lavender
          : moonball
          ? _cream
          : _aqua,
    );
    if (moonball) {
      oval(-.23, y - .08 * h, .28, .37, _lavender);
    } else {
      oval(0, y + .10 * h, .48, .30, _cream);
    }
    for (final eye in [-.10, .12]) {
      oval(eye, y - .07 * h, .066, alert ? .16 : .085, _ink);
    }
    oval(.035, y + .086 * h, .09, .063, _peach);
    if (alert) {
      oval(.35, y - .28 * h, .10, .18, _cream);
      oval(.35, y - .13 * h, .076, .07, _cream);
    }
  }
}
