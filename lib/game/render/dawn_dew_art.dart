import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_dew_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnDewArt {
  static final _brush = Paint();
  static const _tile = GameConstants.tileSize;
  static const _stem = Color(0xff618c75);
  static const _ink = Color(0xff574057);
  static const _cream = Color(0xffffecd0);

  /// 贴着真实地形轮廓：看得到棚底的蹲行净空，也看得到台上的奖励。
  static void drawOrchard(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final random = math.Random(520);
    for (final column in [
      7,
      18,
      28,
      44,
      51,
      62,
      69,
      78,
      94,
      102,
      128,
      147,
      173,
      198,
      226,
      245,
      271,
    ]) {
      final x = column * _tile;
      for (var i = 0; i < 5; i++) {
        final root = x + i * 19 - 41;
        final h = 22 + random.nextDouble() * 31;
        final bloom = Offset(root + 13 - i * 2.0, -h);
        final stalk = Path()
          ..moveTo(root, -3)
          ..quadraticBezierTo(root - 5, -h * .52, bloom.dx, bloom.dy);
        canvas.drawPath(
          stalk,
          _brush
            ..color = const Color(0xbb6a9a81)
            ..strokeWidth = 2.7
            ..style = PaintingStyle.stroke,
        );
        _brush.style = PaintingStyle.fill;
        for (var petal = 0; petal < 5; petal++) {
          final a = petal * math.pi * .4;
          canvas.drawCircle(
            bloom.translate(5 * math.cos(a), 5 * math.sin(a)),
            4.2,
            _brush
              ..color = i.isEven
                  ? const Color(0xd5df819a)
                  : const Color(0xd5f3b36e),
          );
        }
        canvas.drawCircle(bloom, 3.0, _brush..color = _cream);
      }
    }
    for (
      var col = DawnDewCourse.canopy.start;
      col < DawnDewCourse.canopy.end;
      col++
    ) {
      final x = (col + .5) * _tile;
      final leaf = Path()
        ..moveTo(x - 31, -111)
        ..quadraticBezierTo(x - 2, -149, x + 35, -115)
        ..quadraticBezierTo(x + 14, -77, x - 31, -111)
        ..close();
      canvas.drawPath(
        leaf,
        _brush
          ..color = col.isEven
              ? const Color(0xffb9d9a1)
              : const Color(0xff80b799),
      );
      canvas.drawLine(
        Offset(x - 19, -111),
        Offset(x + 18, -113),
        _brush
          ..color = _stem
          ..strokeWidth = 1.8,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + 13, -99), width: 5.5, height: 8),
        _brush..color = const Color(0xffe3f9dc),
      );
    }
    canvas.restore();
  }

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
  ) {
    final w = size.width;
    final h = size.height;
    final tint = switch (kind) {
      EnemyKind.walker => const Color(0xffe7a187),
      EnemyKind.hopper => const Color(0xffe5ba69),
      EnemyKind.swooper => const Color(0xffc49ebd),
      EnemyKind.trapper => const Color(0xff8cbc9b),
      _ => const Color(0xffe5919b),
    };
    for (final side in [-1, 1]) {
      final limbX = side * w * .32;
      if (kind == EnemyKind.swooper) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(limbX, -h * .62 + 4 * math.sin(phase * 5)),
            width: w * .33,
            height: h * .55,
          ),
          _brush..color = _ink,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(limbX, -h * .63 + 4 * math.sin(phase * 5)),
            width: w * .26,
            height: h * .43,
          ),
          _brush..color = tint,
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(limbX * .8, -4 + math.sin(phase * 2 + side)),
            width: w * .24,
            height: 5.6,
          ),
          _brush..color = _ink,
        );
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .46),
        width: w * (kind == EnemyKind.swooper ? .50 : .88),
        height: h * .77,
      ),
      Radius.circular(w * .27),
    );
    canvas.drawRRect(body, _brush..color = _ink);
    canvas.drawRRect(body.deflate(2), _brush..color = tint);
    if (kind != EnemyKind.swooper) {
      final crown = Path()
        ..moveTo(-w * .27, -h * .70)
        ..quadraticBezierTo(-w * .12, -h * .99, 0, -h * .80)
        ..quadraticBezierTo(w * .03, -h * .99, w * .27, -h * .81)
        ..quadraticBezierTo(w * .13, -h * .55, -w * .27, -h * .70)
        ..close();
      canvas.drawPath(
        crown,
        _brush
          ..color = kind == EnemyKind.bruiser ? const Color(0xff934d6a) : _stem,
      );
    }
    for (final side in [-1, 1]) {
      final eye = Offset(side * w * .13, -h * .45);
      canvas.drawCircle(eye, 2.3, _brush..color = _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(side * 3, 4),
          width: 5,
          height: 2.6,
        ),
        _brush..color = _cream,
      );
    }
  }
}
