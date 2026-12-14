import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_spiral_course.dart';

abstract final class WhiteSpiralArt {
  static const _tile = GameConstants.tileSize;
  static const _red = Color(0xffb86677);
  static const _gold = Color(0xffecca95);
  static const _cream = Color(0xffffeed9);
  static const _ink = Color(0xff604553);
  static const _mint = Color(0xff8bb3a1);
  static final _paint = Paint()..strokeCap = StrokeCap.round;
  static final _platforms = {
    for (final width
        in WhiteSpiralCourse.treads.map((t) => t.$2 - t.$1).toSet())
      width: _platform(width),
  };

  static void drawTread(Canvas canvas, Size size) {
    if (_platforms[(size.width / _tile).round()] case final picture?) {
      canvas.drawPicture(picture);
    }
  }

  static Picture _platform(int width) {
    final r = PictureRecorder();
    final canvas = Canvas(r);
    final w = _tile * width;
    final shape = RRect.fromLTRBR(0, 0, w, 17, const Radius.circular(5));
    canvas.drawRRect(shape, _paint..color = _ink);
    canvas.drawRRect(shape.deflate(1.6), _paint..color = _red);
    canvas.drawLine(
      const Offset(6, 1),
      Offset(w - 6, 1),
      _paint
        ..strokeWidth = 2.1
        ..color = _gold,
    );
    for (var x = 14.0; x < w - 11; x += 24) {
      canvas.drawCircle(Offset(x, 9), 1.6, _paint..color = _cream);
    }
    return r.endRecording();
  }

  /// 鞭杆、布带及箭头仅作手绘路标，所有能站住的位置由地图自身规定。
  static void drawSpiral(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(60 * _tile, floor);
    final post = RRect.fromLTRBR(-17, -525, 17, 0, const Radius.circular(11));
    canvas.drawRRect(post, _paint..color = const Color(0x99613f51));
    canvas.drawLine(
      const Offset(-8, -518),
      const Offset(-8, -9),
      _paint
        ..strokeWidth = 4
        ..color = const Color(0xa9f4cc9b),
    );
    canvas.drawCircle(const Offset(0, -518), 11.5, _paint..color = _gold);
    canvas.drawOval(const Rect.fromLTRB(-43, -11, 43, 0), _paint..color = _ink);
    final ribbon = Path()
      ..moveTo(-195, -78)
      ..cubicTo(-162, -134, 249, -96, 222, -230)
      ..cubicTo(200, -292, -249, -267, -238, -364)
      ..cubicTo(-213, -446, 212, -407, 258, -479);
    canvas.drawPath(
      ribbon,
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..color = const Color(0xa3b96c82),
    );
    canvas.drawPath(
      ribbon.shift(const Offset(0, -3)),
      _paint
        ..strokeWidth = 2.3
        ..color = const Color(0xacf7cca1),
    );
    _paint.style = PaintingStyle.fill;
    final arrows = [
      (const Offset(23, -153), 1),
      (const Offset(-10, -301), -1),
      (const Offset(33, -427), 1),
    ];
    for (final (at, dir) in arrows) {
      canvas.drawCircle(at, 13, _paint..color = const Color(0xbe6b5265));
      final tip = Path()
        ..moveTo(at.dx - dir * 5, at.dy - 4)
        ..lineTo(at.dx + dir * 5, at.dy)
        ..lineTo(at.dx - dir * 5, at.dy + 4)
        ..close();
      canvas.drawPath(tip, _paint..color = _cream);
    }
    canvas.restore();
  }

  /// 花结、翎羽、绒球的轮廓分辨原来的巡逻、跃起和俯冲。
  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double clock,
  ) {
    final w = size.width;
    final h = size.height;
    final color = switch (kind) {
      EnemyKind.swooper => const Color(0xffa89abe),
      EnemyKind.hopper => _gold,
      EnemyKind.roller => const Color(0xffd59d8b),
      EnemyKind.trapper => _mint,
      _ => _red,
    };
    canvas.save();
    if (kind == EnemyKind.roller) {
      canvas.translate(0, -h * .47);
      canvas.rotate(clock * 2.1);
      canvas.translate(0, h * .47);
    }
    final round = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .46),
        width: w * .85,
        height: h * .76,
      ),
      Radius.circular(w * (kind == EnemyKind.roller ? .40 : .22)),
    );
    canvas.drawRRect(round, _paint..color = _ink);
    canvas.drawRRect(round.deflate(1.7), _paint..color = color);
    final flower = Offset(0, -h * .73);
    for (var j = 0; j < 5; j++) {
      final a = j * math.pi * .4;
      canvas.drawCircle(
        flower.translate(4 * math.cos(a), 3 * math.sin(a)),
        2.4,
        _paint..color = _cream,
      );
    }
    canvas.drawCircle(flower, 2.3, _paint..color = _red);
    for (final dir in [-1, 1]) {
      final pulse = math.sin(clock * 4 + dir);
      if (kind == EnemyKind.swooper || kind == EnemyKind.hopper) {
        final item = Offset(
          dir * w * (kind == EnemyKind.swooper ? .31 : .19),
          kind == EnemyKind.swooper ? -h * .59 + pulse * 3.4 : -h * .85,
        );
        canvas.drawOval(
          Rect.fromCenter(center: item, width: w * .27, height: h * .25),
          _paint..color = _ink,
        );
        canvas.drawOval(
          Rect.fromCenter(center: item, width: w * .20, height: h * .16),
          _paint..color = color,
        );
      } else if (kind != EnemyKind.roller) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(dir * w * .24, -4 + pulse),
            width: w * .23,
            height: 6,
          ),
          _paint..color = _ink,
        );
      }
      final eye = Offset(dir * w * .12, -h * .45);
      canvas.drawCircle(eye, 2.2, _paint..color = _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(dir * 3, 4),
          width: 4.6,
          height: 2.5,
        ),
        _paint..color = _cream,
      );
    }
    canvas.restore();
  }
}
