import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_hoop_course.dart';

abstract final class WhiteHoopArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xff6b536a);
  static const _rose = Color(0xffd591a1);
  static const _jade = Color(0xff90b8ac);
  static const _gold = Color(0xffe9be83);
  static const _ivory = Color(0xffffedce);
  static final _pen = Paint()..strokeCap = StrokeCap.round;
  static final _deck = _recordDeck();

  static void drawDeck(Canvas canvas, Size size) => canvas.drawPicture(_deck);

  static Picture _recordDeck() {
    final rec = PictureRecorder();
    final c = Canvas(rec);
    final w = (WhiteHoopCourse.deck.right - WhiteHoopCourse.deck.left) * _tile;
    final tray = RRect.fromLTRBAndCorners(
      0,
      0,
      w,
      28,
      topLeft: const Radius.circular(5),
      topRight: const Radius.circular(5),
      bottomLeft: const Radius.circular(19),
      bottomRight: const Radius.circular(19),
    );
    c.drawRRect(tray, _pen..color = _ink);
    c.drawRRect(tray.deflate(2), _pen..color = _jade);
    c.drawLine(
      const Offset(5, 2),
      Offset(w - 5, 2),
      _pen
        ..strokeWidth = 3
        ..color = _ivory,
    );
    for (var x = 22.0; x < w - 19; x += 31) {
      c.drawCircle(Offset(x, 13), 2.3, _pen..color = _ivory);
    }
    final medallion = Rect.fromCenter(
      center: Offset(w / 2, 13),
      width: 22,
      height: 12,
    );
    c.drawOval(medallion, _pen..color = _gold);
    c.drawOval(medallion.deflate(3), _pen..color = _ivory);
    return rec.endRecording();
  }

  /// 环画在真正的踏板轨迹上；箭头指向右侧离开位置。
  static void drawRing(Canvas canvas, double floor) {
    final x =
        (WhiteHoopCourse.deck.left + WhiteHoopCourse.deck.right) * _tile / 2;
    final center = Offset(
      x,
      floor - (WhiteHoopCourse.deck.rise + WhiteHoopCourse.vertical) * _tile,
    );
    final ellipse = Rect.fromCenter(
      center: center,
      width: WhiteHoopCourse.horizontal * _tile * 2,
      height: WhiteHoopCourse.vertical * _tile * 2,
    );
    canvas.drawOval(
      ellipse,
      _pen
        ..color = const Color(0x886c687c)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11,
    );
    canvas.drawOval(
      ellipse.deflate(3.5),
      _pen
        ..color = const Color(0xc6edcfab)
        ..strokeWidth = 3,
    );
    _pen.style = PaintingStyle.fill;
    for (final phase in [
      .30,
      .85,
      1.45,
      2.01,
      2.56,
      3.11,
      3.66,
      4.21,
      4.74,
      5.3,
      5.85,
    ]) {
      final at = center.translate(
        math.sin(phase) * ellipse.width / 2,
        math.cos(phase) * ellipse.height / 2,
      );
      canvas.drawCircle(at, 4.5, _pen..color = _ivory);
    }
    // 轴心和接岸旗不具碰撞，不制造伪平台。
    final mast = RRect.fromLTRBAndCorners(
      x - 8,
      center.dy - 46,
      x + 8,
      floor,
      topLeft: const Radius.circular(6),
      topRight: const Radius.circular(6),
    );
    canvas.drawRRect(mast, _pen..color = const Color(0xa98d767c));
    canvas.drawCircle(center, 27, _pen..color = _ink);
    canvas.drawCircle(center, 23, _pen..color = _rose);
    canvas.drawCircle(center, 15, _pen..color = _ivory);
    for (var j = 0; j < 4; j++) {
      final a = math.pi * (j + .3) / 2;
      canvas.drawLine(
        center,
        center.translate(math.sin(a) * 10, math.cos(a) * 10),
        _pen
          ..strokeWidth = 2
          ..color = _gold,
      );
    }
    final exit = Offset(
      WhiteHoopCourse.rim.left * _tile + 12,
      floor - WhiteHoopCourse.rim.rise * _tile - 35,
    );
    final arrow = Path()
      ..moveTo(exit.dx - 67, exit.dy - 3)
      ..lineTo(exit.dx - 14, exit.dy - 3)
      ..lineTo(exit.dx - 14, exit.dy - 8)
      ..lineTo(exit.dx, exit.dy)
      ..lineTo(exit.dx - 14, exit.dy + 8)
      ..lineTo(exit.dx - 14, exit.dy + 3)
      ..lineTo(exit.dx - 67, exit.dy + 3)
      ..close();
    canvas.drawPath(arrow, _pen..color = _gold);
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
      EnemyKind.walker => _rose,
      EnemyKind.hopper => _gold,
      EnemyKind.swooper => const Color(0xffbbafce),
      EnemyKind.roller => const Color(0xffe2ae98),
      _ => _jade,
    };
    for (final d in [-1, 1]) {
      final pulse = math.sin(phase * 4.1 + d);
      final at = Offset(
        d * w * .31,
        kind == EnemyKind.swooper ? -h * .66 + 3 * pulse : -4 + pulse,
      );
      final wing = Rect.fromCenter(
        center: at,
        width: w * .27,
        height: kind == EnemyKind.swooper ? h * .4 : 6,
      );
      canvas.drawOval(wing, _pen..color = _ink);
      if (kind == EnemyKind.swooper) {
        canvas.drawOval(wing.deflate(1.7), _pen..color = tint);
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .44),
        width: w * (kind == EnemyKind.swooper ? .53 : .84),
        height: h * .76,
      ),
      Radius.circular(w * (kind == EnemyKind.roller ? .43 : .25)),
    );
    canvas.drawRRect(body, _pen..color = _ink);
    canvas.drawRRect(body.deflate(1.7), _pen..color = tint);
    final windMark = Offset(0, -h * .72);
    for (var i = 0; i < 4; i++) {
      final a = (i + .3) * math.pi / 2 + (kind == EnemyKind.roller ? phase : 0);
      canvas.drawOval(
        Rect.fromCenter(
          center: windMark.translate(math.cos(a) * 3.7, math.sin(a) * 3.7),
          width: 4.2,
          height: 3.5,
        ),
        _pen..color = _ivory,
      );
    }
    canvas.drawCircle(windMark, 1.7, _pen..color = _ink);
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .12, -h * .45);
      canvas.drawCircle(eye, 2.1, _pen..color = _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(d * 3, 4.4),
          width: 4.8,
          height: 2.6,
        ),
        _pen..color = _ivory,
      );
    }
  }
}
