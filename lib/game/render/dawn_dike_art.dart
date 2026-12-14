import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_dike_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnDikeArt {
  static const _tile = GameConstants.tileSize;
  static const _stone = Color(0xff81748b);
  static const _lace = Color(0xffffebd4);
  static const _sunset = Color(0xffe98991);
  static const _ink = Color(0xff604757);
  static final _pen = Paint()..strokeCap = StrokeCap.round;

  /// 只补真实槽缘与中墩：背景的栏杆不会跨槽，避免把空处误读为地。
  static void drawDike(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    for (final (left, wide) in [
      (DawnDikeCourse.first - 6, 6),
      (DawnDikeCourse.middle, 2),
      (DawnDikeCourse.shore, 6),
    ]) {
      final x = left * _tile;
      final span = wide * _tile;
      final apron = RRect.fromLTRBR(
        x,
        1,
        x + span,
        24,
        const Radius.circular(4),
      );
      canvas.drawRRect(apron, _pen..color = _stone);
      canvas.drawLine(
        Offset(x + 2, 1),
        Offset(x + span - 2, 1),
        _pen
          ..strokeWidth = 3
          ..color = _lace,
      );
      for (var p = x + 17; p < x + span - 3; p += 21) {
        canvas.drawLine(
          Offset(p, 6),
          Offset(p - 6, 20),
          _pen
            ..strokeWidth = 3
            ..color = wide == 2 ? _lace : _sunset,
        );
      }
      if (wide > 2) {
        final post = left == DawnDikeCourse.shore ? x + 21 : x + span - 19;
        canvas.drawLine(
          Offset(post, -4),
          Offset(post, -116),
          _pen
            ..strokeWidth = 7
            ..color = _stone,
        );
        canvas.drawCircle(Offset(post, -113), 12, _pen..color = _sunset);
        canvas.drawCircle(Offset(post, -115), 7, _pen..color = _lace);
      } else {
        final arrow = Path()
          ..moveTo(x + span * .5 - 7, -105)
          ..lineTo(x + span * .5, -98)
          ..lineTo(x + span * .5 + 7, -105);
        canvas.drawPath(
          arrow,
          _pen
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.7
            ..color = _lace,
        );
        _pen.style = PaintingStyle.fill;
      }
    }
    for (final col in [
      9,
      26,
      44,
      53,
      76,
      97,
      114,
      135,
      180,
      217,
      253,
      276,
      294,
    ]) {
      final x = col * _tile;
      for (final edge in [x, x + 88]) {
        canvas.drawLine(
          Offset(edge, -4),
          Offset(edge, -53),
          _pen
            ..strokeWidth = 3
            ..color = _stone,
        );
        canvas.drawCircle(Offset(edge, -55), 4.2, _pen..color = _lace);
      }
      canvas.drawPath(
        Path()
          ..moveTo(x, -49)
          ..quadraticBezierTo(x + 42, -23, x + 88, -49),
        _pen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _sunset,
      );
      _pen.style = PaintingStyle.fill;
      for (var i = 1; i <= 4; i++) {
        final p = x + i * 17.5;
        final h = -48 + (i < 3 ? i : 5 - i) * 4;
        final flag = Path()
          ..moveTo(p - 5, h.toDouble())
          ..lineTo(p + 5, h.toDouble())
          ..lineTo(p, h + 12.0)
          ..close();
        canvas.drawPath(flag, _pen..color = i.isOdd ? _lace : _sunset);
      }
    }
    canvas.restore();
  }

  /// 贴着早市环境的小包、软礼帽与围裙；保留原来的攻击动作。
  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double clock,
  ) {
    final w = size.width;
    final h = size.height;
    final dye = switch (kind) {
      EnemyKind.walker => _sunset,
      EnemyKind.hopper => const Color(0xffe7b475),
      EnemyKind.trapper => const Color(0xff96c3ad),
      _ => const Color(0xffb8a0c4),
    };
    for (final sign in [-1, 1]) {
      final x = sign * w * .26;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -4 + 1.4 * math.sin(clock * 2.3 + sign)),
          width: w * .24,
          height: 5.8,
        ),
        _pen..color = _ink,
      );
    }
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .43),
        width: w * .86,
        height: h * .72,
      ),
      Radius.circular(w * (kind == EnemyKind.bruiser ? .15 : .24)),
    );
    canvas.drawRRect(rect, _pen..color = _ink);
    canvas.drawRRect(rect.deflate(1.75), _pen..color = dye);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-w * .14, -h * .65),
        width: w * .28,
        height: h * .09,
      ),
      _pen..color = _lace,
    );
    if (kind == EnemyKind.hopper) {
      for (final d in [-1, 1]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d * w * .22, -h * .83),
            width: w * .15,
            height: h * .23,
          ),
          _pen..color = _ink,
        );
      }
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -h * .79),
            width: w * .55,
            height: h * .19,
          ),
          const Radius.circular(4),
        ),
        _pen..color = kind == EnemyKind.trapper ? _stone : _ink,
      );
    }
    if (kind == EnemyKind.bruiser || kind == EnemyKind.trapper) {
      final strap = Path()
        ..moveTo(-w * .29, -h * .61)
        ..lineTo(w * .30, -h * .22);
      canvas.drawPath(
        strap,
        _pen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = _lace,
      );
      _pen.style = PaintingStyle.fill;
    }
    for (final sign in [-1, 1]) {
      final eye = Offset(sign * w * .13, -h * .44);
      canvas.drawCircle(eye, 2.1, _pen..color = _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(sign * 3, 4),
          width: 4.5,
          height: 2.5,
        ),
        _pen..color = _lace,
      );
    }
  }
}
