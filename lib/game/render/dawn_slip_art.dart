import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_slip_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnSlipArt {
  static const _tile = GameConstants.tileSize;
  static const _deep = Color(0xff676f89);
  static const _blue = Color(0xff92bebd);
  static const _gold = Color(0xfff1c592);
  static const _cream = Color(0xfffff1dc);
  static final _paint = Paint()..strokeCap = StrokeCap.round;
  static final _board = _recordBoard();

  static void drawBoard(Canvas canvas, Size size) => canvas.drawPicture(_board);

  static Picture _recordBoard() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final w = (DawnSlipCourse.deck.right - DawnSlipCourse.deck.left) * _tile;
    final shape = RRect.fromLTRBR(0, 0, w, 18, const Radius.circular(6));
    canvas.drawRRect(shape, _paint..color = _deep);
    canvas.drawRRect(shape.deflate(2), _paint..color = _blue);
    canvas.drawLine(
      const Offset(5, 1),
      Offset(w - 6, 1),
      _paint
        ..strokeWidth = 2.3
        ..color = _cream,
    );
    for (var x = 22.0; x < w - 14; x += 62) {
      final vane = Path()
        ..moveTo(x - 3, 5)
        ..lineTo(x + 7, 9)
        ..lineTo(x - 3, 13)
        ..close();
      canvas.drawPath(vane, _paint..color = _cream);
    }
    // 岸边起跳线画在真实木板上，正好在脱离滑道之前。
    final stop = w - 3 * _tile;
    canvas.drawRRect(
      RRect.fromLTRBR(stop - 9, 2, stop + 10, 17, const Radius.circular(3)),
      _paint..color = _gold,
    );
    canvas.drawLine(
      Offset(stop - 3, 5),
      Offset(stop - 3, 13),
      _paint
        ..strokeWidth = 2
        ..color = _deep,
    );
    canvas.drawLine(
      Offset(stop + 4, 5),
      Offset(stop + 4, 13),
      _paint
        ..strokeWidth = 2
        ..color = _deep,
    );
    return recorder.endRecording();
  }

  static void drawShore(Canvas canvas, double floor) {
    final origin = DawnSlipCourse.deck.left * _tile;
    final shore = DawnSlipCourse.ledge.right * _tile;
    final bay = Path()
      ..moveTo(origin - 98, floor)
      ..quadraticBezierTo(origin - 26, floor - 57, origin + 220, floor - 53)
      ..quadraticBezierTo(shore - 233, floor - 77, shore + 43, floor)
      ..close();
    canvas.drawPath(bay, _paint..color = const Color(0x7697c4c2));
    for (var i = 0; i < 28; i++) {
      final x = origin - 28 + 47.0 * i;
      final h = 8.0 + (i * 19 % 37);
      canvas.drawLine(
        Offset(x, floor - h),
        Offset(x + 18 + (i % 4) * 12, floor - h),
        _paint
          ..strokeWidth = 1.8
          ..color = const Color(0xa2faeecf),
      );
    }
    for (final (col, rise) in [
      (55, 101.0),
      (61, 146.0),
      (68, 150.0),
      (72, 150.0),
      (75, 284.0),
      (83, 286.0),
      (108, 75.0),
      (167, 70.0),
      (217, 72.0),
      (263, 66.0),
      (295, 88.0),
    ]) {
      final x = col * _tile;
      canvas.drawLine(
        Offset(x, floor),
        Offset(x, floor - rise),
        _paint
          ..strokeWidth = 4
          ..color = const Color(0xbe77899a),
      );
      final stream = Path()
        ..moveTo(x, floor - rise)
        ..quadraticBezierTo(x + 29, floor - rise - 14, x + 57, floor - rise - 3)
        ..quadraticBezierTo(x + 33, floor - rise + 16, x, floor - rise + 13)
        ..close();
      canvas.drawPath(
        stream,
        _paint..color = (col.isEven ? _blue : _gold).withValues(alpha: .89),
      );
      canvas.drawCircle(Offset(x, floor - rise), 4, _paint..color = _cream);
    }
  }

  /// 沙蟹、小海鸟、背壳与晒网布偶保留原体型及各自攻击预警。
  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double clock,
  ) {
    final w = size.width;
    final h = size.height;
    final dye = switch (kind) {
      EnemyKind.swooper => const Color(0xffbfabd0),
      EnemyKind.hopper => _gold,
      EnemyKind.trapper => _blue,
      EnemyKind.bruiser => const Color(0xffd8899b),
      _ => const Color(0xffdda792),
    };
    for (final sign in [-1, 1]) {
      final beat = math.sin(clock * 4.3 + sign);
      final cx = sign * w * (kind == EnemyKind.swooper ? .32 : .29);
      final y = kind == EnemyKind.swooper
          ? -h * .68 + 3.4 * beat
          : -h * .12 + 1.5 * beat;
      final limb = Rect.fromCenter(
        center: Offset(cx, y),
        width: w * .25,
        height: h * (kind == EnemyKind.swooper ? .34 : .16),
      );
      canvas.drawOval(limb, _paint..color = _deep);
      if (kind == EnemyKind.swooper) {
        canvas.drawOval(limb.deflate(1.4), _paint..color = dye);
      }
    }
    final shell = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .44),
        width: w * (kind == EnemyKind.swooper ? .52 : .83),
        height: h * .70,
      ),
      Radius.circular(kind == EnemyKind.bruiser ? 6 : w * .27),
    );
    canvas.drawRRect(shell, _paint..color = _deep);
    canvas.drawRRect(shell.deflate(1.7), _paint..color = dye);
    if (kind == EnemyKind.hopper || kind == EnemyKind.bruiser) {
      final stripe = Rect.fromCenter(
        center: Offset(0, -h * .71),
        width: w * .48,
        height: h * .16,
      );
      canvas.drawOval(stripe, _paint..color = _deep);
      canvas.drawOval(stripe.deflate(1.5), _paint..color = _cream);
    }
    if (kind == EnemyKind.trapper) {
      for (final sign in [-1, 1]) {
        canvas.drawLine(
          Offset(sign * 2, -h * .78),
          Offset(sign * 8, -h * .94),
          _paint
            ..strokeWidth = 2.4
            ..color = _deep,
        );
        canvas.drawCircle(
          Offset(sign * 8, -h * .94),
          2.1,
          _paint..color = _gold,
        );
      }
    }
    for (final sign in [-1, 1]) {
      final eye = Offset(sign * w * .12, -h * .48);
      canvas.drawCircle(eye, 2.3, _paint..color = _deep);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(sign * 2.8, 4.3),
          width: 4.9,
          height: 2.6,
        ),
        _paint..color = _cream,
      );
    }
  }
}
