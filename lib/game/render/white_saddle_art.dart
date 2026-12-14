import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_saddle_course.dart';

/// 同一处山口的断木、驿旗与悬马。装饰不会在断口里添加看不见的碰撞。
abstract final class WhiteSaddleArt {
  static const _tile = GameConstants.tileSize;
  static const _claret = Color(0xff8e515b);
  static const _skin = Color(0xffefaa9e);
  static const _ivory = Color(0xffffecd4);
  static const _gold = Color(0xffe9bb79);
  static const _ink = Color(0xff633f47);
  static const _moss = Color(0xff8cb5a0);
  static final _fill = Paint();
  static final _line = Paint()..strokeCap = StrokeCap.round;
  static final _left = _paintDeck(
    WhiteSaddleCourse.bridgeLeft.end - WhiteSaddleCourse.bridgeLeft.start,
    true,
  );
  static final _right = _paintDeck(
    WhiteSaddleCourse.bridgeRight.end - WhiteSaddleCourse.bridgeRight.start,
    false,
  );

  static void drawDeck(Canvas canvas, Size size) {
    canvas.drawPicture(
      size.width ==
              _tile *
                  (WhiteSaddleCourse.bridgeLeft.end -
                      WhiteSaddleCourse.bridgeLeft.start)
          ? _left
          : _right,
    );
  }

  static Picture _paintDeck(int tiles, bool endBroken) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final w = tiles * _tile;
    if (!endBroken) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final plank = Path()
      ..moveTo(0, 1)
      ..lineTo(w, 1)
      ..lineTo(w - 9, 8)
      ..lineTo(w - 2, 13)
      ..lineTo(w - 20, 26)
      ..lineTo(w - 32, 21)
      ..lineTo(3, 28)
      ..close();
    canvas.drawPath(plank, _fill..color = _ink);
    final wood = Path()
      ..moveTo(4, 2)
      ..lineTo(w - 9, 2)
      ..lineTo(w - 16, 8)
      ..lineTo(w - 11, 14)
      ..lineTo(w - 24, 22)
      ..lineTo(w - 37, 17)
      ..lineTo(5, 24)
      ..close();
    canvas.drawPath(wood, _fill..color = const Color(0xffcd8c76));
    canvas.drawLine(
      const Offset(4, 2),
      Offset(w - 12, 2),
      _line
        ..color = _gold
        ..strokeWidth = 3.8,
    );
    for (var x = 24.0; x < w - 20; x += 24) {
      canvas.drawLine(
        Offset(x - 7, 6),
        Offset(x - 3, 17),
        _line
          ..strokeWidth = 1.1
          ..color = _claret,
      );
      canvas.drawCircle(Offset(x + 2, 8), 1.75, _fill..color = _ivory);
    }
    // 在坏掉的端头垂下几条布条，顶面的连续金线才是真实的落脚界线。
    for (var i = 0; i < 4; i++) {
      final x = w - 19 - i * 16.0;
      final h = 39.0 - i * 4.5;
      final ribbon = Path()
        ..moveTo(x, 15)
        ..quadraticBezierTo(x + 3, h - 6, x + 11, h + 6)
        ..lineTo(x + 4, h - 1)
        ..lineTo(x + 1, h + 8)
        ..quadraticBezierTo(x - 1, h - 4, x - 6, 17)
        ..close();
      canvas.drawPath(ribbon, _fill..color = i.isEven ? _claret : _skin);
    }
    return recorder.endRecording();
  }

  static void drawPass(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final paint = Paint();
    final rail = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final random = math.Random(1314);

    // 两尊剪影门柱把完整的踏板、坏掉的桥端和下面可走的石滩分开。
    for (final (c, h, w) in [
      (53, 88.0, 98.0),
      (64, 255.0, 96.0),
      (86, 218.0, 96.0),
      (101, 86.0, 80.0),
    ]) {
      final x = c * _tile;
      final edge = Path()
        ..moveTo(x - w, 0)
        ..lineTo(x - w * .55, -h * .79)
        ..quadraticBezierTo(x - w * .43, -h, x - 4, -h)
        ..quadraticBezierTo(x + w * .62, -h * .97, x + w * .70, -h * .70)
        ..lineTo(x + w, 0)
        ..close();
      paint.shader = Gradient.linear(
        Offset(x - w * .6, -h),
        Offset(x + w * .5, 0),
        const [Color(0xb8d4b292), Color(0x9e97686c), Color(0xc9856362)],
        const [0, .65, 1],
      );
      canvas.drawPath(edge, paint);
      paint.shader = null;
      for (var i = 1; i < 5; i++) {
        final y = -h + h * i / 5;
        canvas.drawPath(
          Path()
            ..moveTo(x - w * .42 - i * 4, y)
            ..quadraticBezierTo(x - 20, y + 8, x + w * .34 + i * 4, y - 3),
          rail
            ..color = const Color(0x96f3d5a5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.1,
        );
      }
    }

    for (final (x0, y0, width) in [(59, -288.0, 348.0), (80, -240.0, 385.0)]) {
      final x = x0 * _tile;
      for (final dx in [0.0, width]) {
        canvas.drawLine(
          Offset(x + dx, y0 + 20),
          Offset(x + dx, y0 - 60),
          rail
            ..color = const Color(0xa7795358)
            ..strokeWidth = 5,
        );
        canvas.drawCircle(Offset(x + dx, y0 - 61), 4.0, paint..color = _gold);
      }
      canvas.drawPath(
        Path()
          ..moveTo(x, y0 - 59)
          ..quadraticBezierTo(x + width * .52, y0 - 28, x + width, y0 - 59),
        rail
          ..color = const Color(0xba8c5a65)
          ..strokeWidth = 3.2,
      );
    }

    // 中段两股细绳吊住马具，不画假桥面。投影很浅，落脚轮廓仍由实木限定。
    final horseX = (WhiteSaddleCourse.hangingFoal + .5) * _tile;
    final harness = Path()
      ..moveTo(horseX - 68, -379)
      ..quadraticBezierTo(horseX - 7, -347, horseX - 10, -224)
      ..moveTo(horseX + 52, -375)
      ..quadraticBezierTo(horseX + 3, -337, horseX + 11, -224);
    canvas.drawPath(
      harness,
      rail
        ..color = const Color(0xb4c2957e)
        ..strokeWidth = 2.1
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(Offset(horseX, -359), 5.0, paint..color = _gold);

    // 岸边芦苇既给石滩轮廓留出空间，也在宽镜头里看得出方向。
    for (final c in [
      8,
      17,
      35,
      47,
      56,
      64,
      69,
      80,
      87,
      96,
      112,
      134,
      153,
      173,
      187,
      202,
    ]) {
      final x = c * _tile;
      canvas.drawOval(
        Rect.fromLTRB(x - 42, -11, x + 42, 1),
        paint..color = const Color(0x97816d68),
      );
      for (var i = 0; i < 6; i++) {
        final dx = i * 12 - 28.0;
        final h = 9.0 + random.nextDouble() * 25;
        final head = Offset(x + dx * 1.31, -h - 7);
        canvas.drawPath(
          Path()
            ..moveTo(x + dx, -5)
            ..quadraticBezierTo(x + dx - 3, -h * .65, head.dx, head.dy),
          rail
            ..color = const Color(0xba708979)
            ..strokeWidth = 2,
        );
        canvas.drawOval(
          Rect.fromCenter(center: head, width: 4.8, height: 7.8),
          paint..color = i.isEven ? _ivory : _skin,
        );
      }
    }

    for (final (c, lift) in [
      (17, 110.0),
      (42, 94.0),
      (67, 351.0),
      (83, 302.0),
      (112, 100.0),
      (146, 103.0),
      (197, 112.0),
    ]) {
      final x = c * _tile;
      final post = Offset(x, -lift);
      canvas.drawLine(
        post,
        post + const Offset(0, 67),
        rail
          ..color = _claret
          ..strokeWidth = 3.8,
      );
      canvas.drawCircle(post, 4, paint..color = _gold);
      final flag = Path()
        ..moveTo(x + 3, -lift + 4)
        ..quadraticBezierTo(x + 31, -lift - 3, x + 51, -lift + 10)
        ..lineTo(x + 33, -lift + 17)
        ..quadraticBezierTo(x + 19, -lift + 20, x + 3, -lift + 26)
        ..close();
      canvas.drawPath(flag, paint..color = _skin.withValues(alpha: .78));
      canvas.drawLine(
        Offset(x + 8, -lift + 9),
        Offset(x + 35, -lift + 9),
        rail
          ..color = _ivory
          ..strokeWidth = 1.8,
      );
    }
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 1 &&
      level == 3 &&
      switch (kind) {
        EnemyKind.walker ||
        EnemyKind.hopper ||
        EnemyKind.swooper ||
        EnemyKind.roller ||
        EnemyKind.trapper => true,
        _ => false,
      };

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size, {
    required bool suspended,
    required double phase,
    required double distance,
    required bool warned,
  }) {
    final w = size.width;
    final h = size.height;
    final tint = suspended
        ? _ivory
        : switch (kind) {
            EnemyKind.walker => _skin,
            EnemyKind.hopper => _gold,
            EnemyKind.swooper => const Color(0xffc69ebc),
            EnemyKind.roller => const Color(0xffe29e79),
            _ => _moss,
          };
    if (kind == EnemyKind.swooper) {
      final flap = .76 + .18 * math.sin(phase * 6);
      for (final side in [-1, 1]) {
        final wing = Path()
          ..moveTo(0, -h * .2)
          ..quadraticBezierTo(
            side * w * .8 * flap,
            -h * .53,
            side * w * .29 * flap,
            -h * .93,
          )
          ..quadraticBezierTo(side * w * .14, -h * .83, 0, -h * .29)
          ..close();
        canvas.drawPath(wing, _fill..color = _claret);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * w * .25 * flap, -h * .60),
            width: w * .29,
            height: h * .34,
          ),
          _fill..color = tint,
        );
      }
    }
    final rolling = kind == EnemyKind.roller;
    final belly = Rect.fromCenter(
      center: Offset(0, -h * .44),
      width: w * (rolling ? .91 : .85),
      height: h * (rolling ? .85 : .70),
    );
    final body = RRect.fromRectAndRadius(
      belly,
      Radius.circular(w * (rolling ? .47 : .23)),
    );
    canvas.drawRRect(body, _fill..color = _ink);
    canvas.drawRRect(body.deflate(1.65), _fill..color = tint);
    if (rolling) {
      canvas.save();
      canvas.translate(0, -h * .44);
      canvas.rotate(distance / 13);
      for (final d in [-1, 1]) {
        canvas.drawLine(
          Offset(d * w * .23, 2),
          Offset(d * w * .39, 2),
          _line
            ..color = _claret
            ..strokeWidth = 3,
        );
      }
      canvas.restore();
    }
    if (suspended) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * .16, -h * .41),
          width: w * .41,
          height: h * .26,
        ),
        _fill..color = const Color(0xfff2bbb2),
      );
      canvas.drawPath(
        Path()
          ..moveTo(-w * .34, -h * .50)
          ..quadraticBezierTo(-w * .24, -h * .97, -3, -h * .78)
          ..quadraticBezierTo(-w * .24, -h * .64, -w * .19, -h * .42)
          ..close(),
        _fill..color = _skin,
      );
    } else if (kind == EnemyKind.trapper) {
      canvas.drawPath(
        Path()
          ..moveTo(w * .28, -h * .26)
          ..lineTo(w * .47, -h * .56)
          ..lineTo(w * .47, -h * .38)
          ..lineTo(w * .33, -h * .15)
          ..close(),
        _fill..color = _claret,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-w * .13, -h * .63),
        width: w * .27,
        height: h * .13,
      ),
      _fill..color = _ivory,
    );
    for (final d in [-1, 1]) {
      final step = (1 + math.sin(distance / 4 + d)) * 1.6;
      if (kind != EnemyKind.swooper) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d * w * .26, -3.2 - step),
            width: w * .25,
            height: 6.4,
          ),
          _fill..color = _ink,
        );
      }
      if (suspended || kind == EnemyKind.hopper) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d * w * .23, -h * .84),
            width: w * .15,
            height: h * .26,
          ),
          _fill..color = _claret,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d * w * .23, -h * .86),
            width: w * .09,
            height: h * .14,
          ),
          _fill..color = tint,
        );
      }
    }
    if (suspended || kind == EnemyKind.trapper || kind == EnemyKind.roller) {
      final trim = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -h * .72),
          width: w * .66,
          height: h * .19,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(trim, _fill..color = _claret);
      canvas.drawCircle(Offset(0, -h * .72), w * .072, _fill..color = _gold);
      for (final d in [-1, 1]) {
        canvas.drawLine(
          Offset(d * w * .30, -h * .54),
          Offset(d * w * .39, -h * .24),
          _line
            ..color = _claret
            ..strokeWidth = 2.5,
        );
        canvas.drawCircle(
          Offset(d * w * .39, -h * .23),
          2.5,
          _fill..color = _gold,
        );
      }
    }
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .12, -h * .46);
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: 3.7, height: warned ? 3.0 : 5.0),
        _fill..color = _ink,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: eye + Offset(d * 4.2, 5.7),
          width: 5.1,
          height: 3.1,
        ),
        _fill..color = _skin,
      );
    }
    canvas.drawLine(
      Offset(-2.1, -h * .22),
      Offset(2.1, -h * .22),
      _line
        ..color = _ink
        ..strokeWidth = 1.45,
    );
  }
}
