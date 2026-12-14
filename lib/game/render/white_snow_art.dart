import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_snow_course.dart';

abstract final class WhiteSnowArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xff456378);
  static const _ice = Color(0xffc9ecf1);
  static const _snow = Color(0xfffbf7ee);
  static const _lavender = Color(0xffacaec8);
  static final _p = Paint()..strokeCap = StrokeCap.round;

  static void drawAscent(Canvas canvas, double floor) {
    final rng = math.Random(26);
    for (final (col, width, rise) in [
      (0.0, 11.0, 134.0),
      (8.0, 14.0, 171.0),
      (20.0, 15.0, 192.0),
      (57.0, 11.0, 215.0),
      (73.0, 17.0, 234.0),
      (97.0, 14.0, 177.0),
    ]) {
      final x = col * _tile;
      final w = width * _tile;
      final crestX = x + w * .45;
      final talus = Path()
        ..moveTo(x, floor)
        ..lineTo(x + w * .22, floor - rise * .64)
        ..lineTo(crestX, floor - rise)
        ..lineTo(x + w * .61, floor - rise * .58)
        ..lineTo(x + w * .73, floor - rise * .48)
        ..lineTo(x + w, floor)
        ..close();
      canvas.drawPath(
        talus,
        _p
          ..shader = Gradient.linear(
            Offset(crestX, floor - rise),
            Offset(x + w * .72, floor),
            const [Color(0xe9faf3fa), Color(0xcf8ca4bf)],
          ),
      );
      _p.shader = null;
      for (var i = 0; i < 13; i++) {
        final px = x + w * (.24 + rng.nextDouble() * .51);
        final y = floor - 12.0 - rng.nextDouble() * rise * .26;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px, y), width: 25, height: 4.2),
          _p..color = const Color(0x86f5f7ff),
        );
      }
    }

    for (final (col, incline) in [(5, -1), (13, 1), (24, 1), (44, -1)]) {
      final x = col * _tile;
      final flag = Path()
        ..moveTo(x, floor - 92)
        ..quadraticBezierTo(
          x + incline * 22,
          floor - 103,
          x + incline * 53,
          floor - 95,
        )
        ..lineTo(x + incline * 48, floor - 73)
        ..quadraticBezierTo(x + incline * 18, floor - 77, x, floor - 70)
        ..close();
      canvas.drawPath(flag, _p..color = const Color(0xffd995a7));
      canvas.drawLine(
        Offset(x, floor),
        Offset(x, floor - 102),
        _p
          ..color = _ink
          ..strokeWidth = 3.0,
      );
      canvas.drawCircle(Offset(x, floor - 103), 4, _p..color = _snow);
    }

    final forBell = floor - WhiteSnowCourse.falconRise * _tile;
    final center =
        (WhiteSnowCourse.bellLeft + WhiteSnowCourse.bellRight) * _tile / 2;
    final cup = Rect.fromCenter(
      center: Offset(center, forBell - 11),
      width: 124,
      height: 23,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cup, const Radius.circular(10)),
      _p..color = _ink,
    );
    canvas.drawLine(
      Offset(center - 48, forBell - 11),
      Offset(center + 48, forBell - 11),
      _p
        ..color = _ice
        ..strokeWidth = 4.1,
    );
    canvas.drawCircle(
      Offset(center, forBell - 28),
      11,
      _p..color = const Color(0xfff2bf8f),
    );
  }

  static void drawSnowline(Canvas canvas, double floor) {
    // Stone shutters below the tread bind snowy scenery to the actual path.
    for (final (from, to) in [(0, 41), (42, 94), (96, 128)]) {
      final edge = Path()..moveTo(from * _tile, floor + 1);
      for (var x = from; x < to; x++) {
        final left = x * _tile;
        edge.quadraticBezierTo(
          left + 23,
          floor - (x % 4 + 1) * 1.5,
          left + _tile,
          floor + 1,
        );
      }
      edge.lineTo(to * _tile, floor + 13);
      edge.lineTo(from * _tile, floor + 17);
      edge.close();
      canvas.drawPath(edge, _p..color = const Color(0xeef8fafd));
      for (var x = from; x < to; x += 2) {
        final ridge = x * _tile + 21;
        final shard = Path()
          ..moveTo(ridge, floor + 11)
          ..lineTo(ridge + 18, floor + 11)
          ..lineTo(ridge + 11, floor + 27)
          ..lineTo(ridge + 5, floor + 22)
          ..close();
        canvas.drawPath(shard, _p..color = const Color(0xa8a7ccd9));
      }
    }
  }

  static void drawBridge(Canvas canvas, Size size, bool lit) {
    final outer = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height,
      const Radius.circular(6),
    );
    canvas.drawRRect(outer, _p..color = lit ? _ink : const Color(0x448594ac));
    for (var x = 3.0; x < size.width - 5; x += 24) {
      final crystal = Path()
        ..moveTo(x, 4)
        ..lineTo(x + 20, 4)
        ..lineTo(x + 14, size.height + 12)
        ..lineTo(x + 7, size.height + 17)
        ..close();
      canvas.drawPath(
        crystal,
        _p..color = lit ? _ice : const Color(0x588b9db4),
      );
    }
  }

  static void drawSpirit(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool alert,
  ) {
    final winged = kind == EnemyKind.swooper;
    final w = size.width;
    final h = size.height;
    final base = switch (kind) {
      EnemyKind.shell => const Color(0xff9abfc9),
      EnemyKind.roller => const Color(0xffbaa7bb),
      EnemyKind.hopper => const Color(0xffdab5b6),
      _ => _lavender,
    };
    for (final side in [-1, 1]) {
      final step = math.sin(phase * 4.1 + side) * 3;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * w * .3, winged ? -h * .64 + step : -3 + step),
          width: w * .34,
          height: winged ? h * .73 : h * .19,
        ),
        _p..color = _ink,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * .48),
        width: w * .76,
        height: h * .83,
      ),
      _p..color = base,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -h * .5),
        width: w * .61,
        height: h * .56,
      ),
      _p..color = alert ? const Color(0xffffc0ad) : _snow,
    );
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        Offset(side * w * .125, -h * .54),
        2.6,
        _p..color = _ink,
      );
      canvas.drawCircle(
        Offset(side * w * .21, -h * .39),
        2.15,
        _p..color = const Color(0xffdc9bb5),
      );
    }
    if (winged) {
      final beak = Path()
        ..moveTo(-5, -h * .41)
        ..lineTo(5, -h * .41)
        ..lineTo(0, -h * .28)
        ..close();
      canvas.drawPath(beak, _p..color = const Color(0xfff4be86));
    }
  }
}
