import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_river_course.dart';

abstract final class WhiteRiverArt {
  static const _tile = GameConstants.tileSize;
  static const _indigo = Color(0xff52677e);
  static const _jade = Color(0xff84afa4);
  static const _ivory = Color(0xffffecd6);
  static const _gold = Color(0xffe7b88a);
  static final _paint = Paint()..strokeCap = StrokeCap.round;
  static final _boat = _recordBoat();

  static void drawBoat(Canvas canvas, Size size) => canvas.drawPicture(_boat);

  static Picture _recordBoat() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final w = (WhiteRiverCourse.boat.end - WhiteRiverCourse.boat.start) * _tile;
    final hull = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..quadraticBezierTo(w - 13, 31, w - 38, 35)
      ..quadraticBezierTo(w * .44, 45, 37, 34)
      ..quadraticBezierTo(10, 29, 0, 0)
      ..close();
    canvas.drawPath(hull, _paint..color = _indigo);
    canvas.drawLine(
      const Offset(4, 2),
      Offset(w - 4, 2),
      _paint
        ..strokeWidth = 4
        ..color = _gold,
    );
    canvas.drawLine(
      Offset(w * .36, 12),
      Offset(w * .64, 12),
      _paint
        ..strokeWidth = 2
        ..color = _ivory,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * .5, 20), width: 19, height: 10),
      _paint..color = _jade,
    );
    for (final dir in [-1, 1]) {
      final x = w * .5 + dir * w * .30;
      final arrow = Path()
        ..moveTo(x - dir * 8, 11)
        ..lineTo(x + dir * 6, 16)
        ..lineTo(x - dir * 8, 21)
        ..close();
      canvas.drawPath(arrow, _paint..color = _gold);
      canvas.drawLine(
        Offset(x + dir * 13, 8),
        Offset(x + dir * 35, 37),
        _paint
          ..strokeWidth = 3.5
          ..color = _jade,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + dir * 39, 41), width: 13, height: 6),
        _paint..color = _ivory,
      );
    }
    return recorder.endRecording();
  }

  static void drawFord(Canvas canvas, double floor) {
    final x = (WhiteRiverCourse.boat.start - 7) * _tile;
    final end = (WhiteRiverCourse.boat.dock + 11) * _tile;
    final water = Path()
      ..moveTo(x, floor - 7)
      ..quadraticBezierTo(x + 74, floor - 112, x + 390, floor - 119)
      ..quadraticBezierTo(end - 176, floor - 111, end, floor - 36)
      ..lineTo(end + 38, floor)
      ..lineTo(x, floor)
      ..close();
    final range = Rect.fromLTRB(x, floor - 122, end, floor);
    canvas.drawPath(
      water,
      _paint
        ..shader = Gradient.linear(
          range.topLeft,
          range.bottomRight,
          const [Color(0x5588a9b5), Color(0x8c8fc7be), Color(0x9a689a98)],
          const [0, .48, 1],
        ),
    );
    _paint.shader = null;
    for (var i = 0; i < 30; i++) {
      final p = x + 147 + i * 50;
      final h = 9.0 + (i * 7 % 51);
      canvas.drawLine(
        Offset(p, floor - h),
        Offset(p + 24 + (i % 4) * 12, floor - h),
        _paint
          ..strokeWidth = 1.8
          ..color = const Color(0x9cf5f3db),
      );
    }
    for (final col in [49, 54, 65, 70, 78, 90, 99, 118, 145, 164, 186, 215]) {
      final root = col * _tile;
      for (var i = 0; i < 4; i++) {
        final h = 11.0 + (i * col % 32);
        final at = root + i * 10;
        canvas.drawLine(
          Offset(at, floor - 4),
          Offset(at + 4, floor - h),
          _paint
            ..strokeWidth = 2
            ..color = _jade,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(at + 5, floor - h),
            width: 4,
            height: 7,
          ),
          _paint..color = _gold,
        );
      }
    }
  }

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
  ) {
    final w = size.width;
    final h = size.height;
    final hue = switch (kind) {
      EnemyKind.walker => const Color(0xffdb9fa7),
      EnemyKind.hopper => _gold,
      EnemyKind.swooper => const Color(0xffbdaccd),
      EnemyKind.roller => const Color(0xffdeb581),
      _ => _jade,
    };
    for (final dir in [-1, 1]) {
      final pulse = math.sin(phase * 3.1 + dir) * 2.3;
      final at = Offset(
        dir * w * (kind == EnemyKind.swooper ? .33 : .21),
        kind == EnemyKind.swooper ? -h * .59 + pulse : -h * .80 + pulse,
      );
      canvas.drawOval(
        Rect.fromCenter(center: at, width: w * .32, height: h * .25),
        _paint..color = _indigo,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: at.translate(0, -1),
          width: w * .23,
          height: h * .15,
        ),
        _paint..color = hue,
      );
    }
    final petal = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .46),
        width: w * .80,
        height: h * .70,
      ),
      Radius.circular(kind == EnemyKind.roller ? w * .44 : w * .23),
    );
    canvas.drawRRect(petal, _paint..color = _indigo);
    canvas.drawRRect(petal.deflate(2), _paint..color = hue);
    if (kind == EnemyKind.trapper) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * .30, -h * .44),
          width: w * .26,
          height: h * .18,
        ),
        _paint..color = _ivory,
      );
    }
    for (final dir in [-1, 1]) {
      final eye = Offset(dir * w * .14, -h * .47);
      canvas.drawCircle(eye, 2.2, _paint..color = _indigo);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(dir * 3, 4),
          width: 4.7,
          height: 2.5,
        ),
        _paint..color = _ivory,
      );
    }
  }
}
