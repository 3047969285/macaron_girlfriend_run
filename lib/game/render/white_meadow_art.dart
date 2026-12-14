import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_meadow_course.dart';

abstract final class WhiteMeadowArt {
  static const _tile = GameConstants.tileSize;
  static const _moss = Color(0xff87a574);
  static const _reed = Color(0xffb0c297);
  static const _white = Color(0xffffefcf);
  static const _lilac = Color(0xffbc9ca9);
  static const _ink = Color(0xff60605d);
  static final _paint = Paint()..strokeCap = StrokeCap.round;

  /// 草甸、石桩和矮篱首先出现在出生镜头。都在游戏地形之后。
  static void drawValley(Canvas canvas, double floor) {
    final rng = math.Random(81);
    for (final (from, width, rise) in [
      (0.0, 14.0, 108.0),
      (8.0, 17.0, 83.0),
      (20.0, 19.0, 118.0),
    ]) {
      final x = from * _tile;
      final w = width * _tile;
      final hill = Path()
        ..moveTo(x, floor)
        ..quadraticBezierTo(
          x + w * .31,
          floor - rise,
          x + w * .58,
          floor - rise * .60,
        )
        ..quadraticBezierTo(x + w * .82, floor - rise * .18, x + w, floor)
        ..close();
      canvas.drawPath(
        hill,
        _paint
          ..shader = Gradient.linear(
            Offset(x + w * .3, floor - rise),
            Offset(x + w * .63, floor),
            const [Color(0xc5c5cd91), Color(0xd188a675)],
          ),
      );
      _paint.shader = null;
    }
    for (final col in [
      2,
      6,
      11,
      16,
      24,
      31,
      49,
      56,
      72,
      78,
      97,
      123,
      151,
      175,
      216,
      269,
    ]) {
      final x = col * _tile;
      for (var i = 0; i < 5; i++) {
        final blade = x + i * 19.0 - 8;
        final h = 15.0 + rng.nextDouble() * 49;
        final grass = Path()
          ..moveTo(blade - 4, floor)
          ..quadraticBezierTo(
            blade - 7,
            floor - h * .6,
            blade + i * 1.8,
            floor - h,
          )
          ..quadraticBezierTo(blade + 9, floor - h * .5, blade + 4, floor)
          ..close();
        canvas.drawPath(grass, _paint..color = i.isEven ? _moss : _reed);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(blade + i * 1.8, floor - h),
            width: 5.7,
            height: 9,
          ),
          _paint..color = i.isEven ? _white : _lilac,
        );
      }
    }
    for (final (col, h) in [(5, 83.0), (12, 66.0), (22, 91.0)]) {
      final x = col * _tile;
      final stone = Path()
        ..moveTo(x - 31, floor)
        ..lineTo(x - 23, floor - h + 9)
        ..quadraticBezierTo(x - 1, floor - h - 7, x + 20, floor - h)
        ..lineTo(x + 31, floor)
        ..close();
      canvas.drawPath(stone, _paint..color = const Color(0xe0b7bbb0));
      final glint = Path()
        ..moveTo(x - 28, floor - 2)
        ..lineTo(x - 14, floor - h + 12)
        ..lineTo(x + 6, floor - h + 1)
        ..lineTo(x - 2, floor - 6)
        ..close();
      canvas.drawPath(glint, _paint..color = const Color(0xc3f6edd8));
      canvas.drawLine(
        Offset(x - 14, floor - h * .53),
        Offset(x + 14, floor - h * .55),
        _paint
          ..color = _moss
          ..strokeWidth = 3.5,
      );
    }
  }

  static void drawGrassTrim(Canvas canvas, double floor) {
    final r = RRect.fromLTRBR(
      0,
      floor + 1,
      29 * _tile,
      floor + 43,
      const Radius.circular(6),
    );
    canvas.drawRRect(r, _paint..color = const Color(0xd099ad82));
    canvas.drawLine(
      Offset(0, floor + 1),
      Offset(29 * _tile, floor + 1),
      _paint
        ..color = _white
        ..strokeWidth = 2.4,
    );
    for (var x = 15.0; x < 29 * _tile - 8; x += 18) {
      final stem = Path()
        ..moveTo(x, floor + 30)
        ..quadraticBezierTo(x - 7, floor + 24, x - 3, floor + 13);
      canvas.drawPath(
        stem,
        _paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = _moss,
      );
      _paint.style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(x - 3, floor + 13),
        2.2,
        _paint..color = x % 3 == 0 ? _lilac : _white,
      );
    }
  }

  /// 两条色带直接使用实测的入风高度，不会把谷底画成风道。
  static void drawCrosswind(Canvas canvas, double floor) {
    final left = WhiteMeadowCourse.entry * _tile;
    final right = WhiteMeadowCourse.exit * _tile;
    for (final (a, b, dir, hue) in [
      (
        WhiteMeadowCourse.low,
        WhiteMeadowCourse.divide,
        1,
        const Color(0x47a2c7a8),
      ),
      (
        WhiteMeadowCourse.divide,
        WhiteMeadowCourse.high,
        -1,
        const Color(0x59d49ca1),
      ),
    ]) {
      final rect = Rect.fromLTRB(left, floor - b, right, floor - a);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
        _paint..color = hue,
      );
      final rails = [rect.top + 30, rect.bottom - 33];
      for (final y in rails) {
        for (var x = left + 27; x < right - 35; x += 68) {
          final stream = Path()
            ..moveTo(x - dir * 12, y + 3)
            ..quadraticBezierTo(x, y - 1, x + dir * 17, y)
            ..lineTo(x + dir * 9, y - 3)
            ..moveTo(x + dir * 17, y)
            ..lineTo(x + dir * 9, y + 5);
          canvas.drawPath(
            stream,
            _paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4.1
              ..color = dir > 0
                  ? const Color(0x7565774f)
                  : const Color(0x9a765970),
          );
          canvas.drawPath(
            stream,
            _paint
              ..strokeWidth = 2.15
              ..color = dir > 0
                  ? const Color(0xcaf2f3c7)
                  : const Color(0xf5f8d5d6),
          );
        }
      }
      _paint.style = PaintingStyle.fill;
    }
  }

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double clock,
  ) {
    final w = size.width;
    final h = size.height;
    final dye = switch (kind) {
      EnemyKind.walker => const Color(0xffd8a8a4),
      EnemyKind.hopper => const Color(0xffe7be7f),
      EnemyKind.swooper => const Color(0xffbba3c7),
      EnemyKind.roller => const Color(0xffd6a386),
      _ => _reed,
    };
    for (final side in [-1, 1]) {
      final step = 1.5 * math.sin(clock * 4.6 + side);
      final limb = Rect.fromCenter(
        center: Offset(
          side * w * .29,
          kind == EnemyKind.swooper ? -h * .63 + step * 2 : -4 + step,
        ),
        width: w * .26,
        height: kind == EnemyKind.swooper ? h * .40 : 6,
      );
      canvas.drawOval(limb, _paint..color = _ink);
      if (kind == EnemyKind.swooper) {
        canvas.drawOval(limb.deflate(1.6), _paint..color = _white);
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .44),
        width: w * (kind == EnemyKind.swooper ? .54 : .83),
        height: h * .75,
      ),
      Radius.circular(w * (kind == EnemyKind.roller ? .42 : .23)),
    );
    canvas.drawRRect(body, _paint..color = _ink);
    canvas.drawRRect(body.deflate(1.7), _paint..color = dye);
    for (final d in [-1, 0, 1]) {
      final x = d * w * .10;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -h * .76 + d.abs()),
          width: 5.7,
          height: 7,
        ),
        _paint..color = kind == EnemyKind.trapper ? _moss : _white,
      );
    }
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .12, -h * .46);
      canvas.drawCircle(eye, 2.2, _paint..color = _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(d * 3, 4.2),
          width: 4.5,
          height: 2.5,
        ),
        _paint..color = _white,
      );
    }
  }
}
