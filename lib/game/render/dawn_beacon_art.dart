import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_beacon_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnBeaconArt {
  static const _tile = GameConstants.tileSize;
  static const _bronze = Color(0xff7f636a);
  static const _pink = Color(0xffd1869a);
  static const _gold = Color(0xffeab26c);
  static const _cream = Color(0xffffefcf);
  static final _pen = Paint()..strokeCap = StrokeCap.round;

  /// 几何与真实梁同步。正中灯束不画横梁，提示上方真有缺口。
  static void drawTower(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(DawnBeaconCourse.beam * _tile, floor);
    final room = DawnBeaconCourse.room;
    final slotHalf = (room.next - room.slot) * _tile / 2;
    final light = Path()
      ..moveTo(-25, -335)
      ..lineTo(25, -335)
      ..lineTo(slotHalf - 3, -3)
      ..lineTo(-slotHalf + 3, -3)
      ..close();
    canvas.drawPath(
      light,
      _pen
        ..shader = Gradient.linear(
          const Offset(0, -335),
          const Offset(0, 0),
          const [Color(0x8fffd17c), Color(0x42ffec9d), Color(0x2695d1ba)],
          const [0, .62, 1],
        ),
    );
    _pen.shader = null;
    final chamber = RRect.fromLTRBR(
      -58,
      -394,
      58,
      -332,
      const Radius.circular(17),
    );
    canvas.drawRRect(chamber, _pen..color = const Color(0xe0835665));
    canvas.drawRRect(chamber.deflate(4), _pen..color = _gold);
    canvas.drawRRect(chamber.deflate(8), _pen..color = _cream);
    for (final x in [-37.0, 0.0, 37.0]) {
      canvas.drawLine(
        Offset(x, -381),
        Offset(x, -342),
        _pen
          ..color = _bronze
          ..strokeWidth = 2,
      );
    }
    canvas.drawCircle(const Offset(0, -359), 9.6, _pen..color = _pink);
    final roof = Path()
      ..moveTo(-68, -396)
      ..quadraticBezierTo(0, -443, 68, -396)
      ..lineTo(58, -391)
      ..lineTo(-58, -391)
      ..close();
    canvas.drawPath(roof, _pen..color = _bronze);
    canvas.drawCircle(const Offset(0, -421), 7.2, _pen..color = _gold);
    for (final edge in [room.left, room.slot, room.next, room.right]) {
      final x = (edge - DawnBeaconCourse.beam) * _tile;
      canvas.drawCircle(Offset(x, -196), 5.4, _pen..color = _cream);
    }
    final halo = Rect.fromCenter(
      center: const Offset(0, -2),
      width: 87,
      height: 6,
    );
    canvas.drawOval(halo, _pen..color = _gold);
    for (final h in [-19.0, -33.0, -47.0]) {
      final caret = Path()
        ..moveTo(-7, h + 3)
        ..lineTo(0, h - 3)
        ..lineTo(7, h + 3);
      canvas.drawPath(
        caret,
        _pen
          ..color = _cream
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      _pen.style = PaintingStyle.fill;
    }
    canvas.restore();
  }

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double clock,
  ) {
    final w = size.width;
    final h = size.height;
    final tint = switch (kind) {
      EnemyKind.walker => _pink,
      EnemyKind.hopper => _gold,
      EnemyKind.trapper => const Color(0xff95bcaa),
      EnemyKind.swooper => const Color(0xffc1adc6),
      _ => const Color(0xffc59c8f),
    };
    for (final d in [-1, 1]) {
      final swing = math.sin(clock * 4.1 + d);
      final x = d * w * .30;
      if (kind == EnemyKind.swooper) {
        final wing = Path()
          ..moveTo(0, -h * .41)
          ..quadraticBezierTo(x * 1.46, -h * .59 + 3 * swing, x * .96, -h * .92)
          ..quadraticBezierTo(x * .34, -h * .88, 0, -h * .41)
          ..close();
        canvas.drawPath(wing, _pen..color = _bronze);
        canvas.drawCircle(
          Offset(x, -h * .70 + swing),
          2.8,
          _pen..color = _cream,
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x * .83, -4 + swing),
            width: w * .23,
            height: 6,
          ),
          _pen..color = _bronze,
        );
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .43),
        width: w * (kind == EnemyKind.swooper ? .52 : .85),
        height: h * .77,
      ),
      Radius.circular(w * (kind == EnemyKind.bruiser ? .16 : .24)),
    );
    canvas.drawRRect(body, _pen..color = _bronze);
    canvas.drawRRect(body.deflate(1.6), _pen..color = tint);
    final lantern = Rect.fromCenter(
      center: Offset(kind == EnemyKind.trapper ? w * .24 : 0, -h * .77),
      width: w * (kind == EnemyKind.bruiser ? .50 : .28),
      height: h * .19,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lantern, const Radius.circular(4)),
      _pen..color = _bronze,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lantern.deflate(1.9), const Radius.circular(3)),
      _pen..color = _gold,
    );
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .12, -h * .46);
      canvas.drawCircle(eye, 2.15, _pen..color = _bronze);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(d * 3, 4),
          width: 4.8,
          height: 2.6,
        ),
        _pen..color = _cream,
      );
    }
  }
}
