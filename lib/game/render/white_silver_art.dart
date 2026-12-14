import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_silver_course.dart';

abstract final class WhiteSilverArt {
  static const _tile = GameConstants.tileSize;
  static const _iron = Color(0xff625f78);
  static const _silver = Color(0xffbecadd);
  static const _pearl = Color(0xfffff0dc);
  static const _gold = Color(0xffedb895);
  static final _pen = Paint()..strokeCap = StrokeCap.round;
  static final _shortDeck = _recordDeck(
    WhiteSilverCourse.first.right - WhiteSilverCourse.first.left,
  );
  static final _longDeck = _recordDeck(
    WhiteSilverCourse.next.right - WhiteSilverCourse.next.left,
  );

  static void drawDeck(Canvas canvas, Size size) {
    canvas.drawPicture(
      size.width ==
              _tile *
                  (WhiteSilverCourse.first.right - WhiteSilverCourse.first.left)
          ? _shortDeck
          : _longDeck,
    );
  }

  static Picture _recordDeck(int tiles) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final w = tiles * _tile;
    final base = RRect.fromLTRBR(0, 0, w, 23, const Radius.circular(6));
    canvas.drawRRect(base, _pen..color = _iron);
    canvas.drawRRect(base.deflate(2), _pen..color = _silver);
    canvas.drawLine(
      const Offset(5, 1),
      Offset(w - 5, 1),
      _pen
        ..color = _pearl
        ..strokeWidth = 3,
    );
    for (var x = 19.0; x < w - 14; x += 36) {
      canvas.drawLine(
        Offset(x - 6, 10),
        Offset(x + 7, 10),
        _pen
          ..color = _iron
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(Offset(x, 14), 2.1, _pen..color = _pearl);
    }
    final horseshoe = Path()
      ..moveTo(w / 2 - 11, 7)
      ..quadraticBezierTo(w / 2 - 12, 23, w / 2, 21)
      ..quadraticBezierTo(w / 2 + 12, 23, w / 2 + 11, 7);
    canvas.drawPath(
      horseshoe,
      _pen
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    _pen.style = PaintingStyle.fill;
    return recorder.endRecording();
  }

  /// 两组不具碰撞的导轨、桥口铜灯，分别标明初始、交接和高台位置。
  static void drawLiftShafts(Canvas canvas, double floor) {
    for (final (span, high) in [
      (WhiteSilverCourse.first, WhiteSilverCourse.next.rise),
      (WhiteSilverCourse.next, WhiteSilverCourse.ledge.rise),
    ]) {
      final left = span.left * _tile;
      final right = span.right * _tile;
      final top = floor - high * _tile;
      for (final x in [left + 27, right - 27]) {
        canvas.drawLine(
          Offset(x, floor),
          Offset(x, top - 40),
          _pen
            ..strokeWidth = 7
            ..color = const Color(0xa38d8398),
        );
        canvas.drawLine(
          Offset(x - 3, floor - 4),
          Offset(x - 3, top - 29),
          _pen
            ..strokeWidth = 2
            ..color = const Color(0xb9efdfbf),
        );
        canvas.drawCircle(Offset(x, top - 40), 7, _pen..color = _gold);
      }
      canvas.drawLine(
        Offset(left + 30, top - 39),
        Offset(right - 30, top - 39),
        _pen
          ..strokeWidth = 3
          ..color = const Color(0xa18c8494),
      );
      for (final d in [left + 56, right - 56]) {
        final lamp = RRect.fromLTRBR(
          d - 9,
          top - 31,
          d + 9,
          top - 12,
          const Radius.circular(4),
        );
        canvas.drawRRect(lamp, _pen..color = _iron);
        canvas.drawRRect(lamp.deflate(2.1), _pen..color = _gold);
        canvas.drawCircle(Offset(d, top - 21), 3.2, _pen..color = _pearl);
      }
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
    final tint = switch (kind) {
      EnemyKind.walker => const Color(0xffa3b7ce),
      EnemyKind.hopper => _gold,
      EnemyKind.swooper => const Color(0xffc2add3),
      EnemyKind.roller => const Color(0xffc0a1a3),
      _ => const Color(0xff95b6ad),
    };
    for (final side in [-1, 1]) {
      final beat = math.sin(clock * 4 + side);
      if (kind == EnemyKind.swooper) {
        final wing = Rect.fromCenter(
          center: Offset(side * w * .33, -h * .68 + 2.7 * beat),
          width: w * .30,
          height: h * .42,
        );
        canvas.drawOval(wing, _pen..color = _iron);
        canvas.drawOval(wing.deflate(2), _pen..color = tint);
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * w * .26, -4 + 1.5 * beat),
            width: w * .22,
            height: 6,
          ),
          _pen..color = _iron,
        );
      }
    }
    final pad = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .45),
        width: w * (kind == EnemyKind.swooper ? .55 : .84),
        height: h * .76,
      ),
      Radius.circular(w * (kind == EnemyKind.roller ? .41 : .22)),
    );
    canvas.drawRRect(pad, _pen..color = _iron);
    canvas.drawRRect(pad.deflate(1.7), _pen..color = tint);
    if (kind == EnemyKind.hopper) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-w * .19, -h * .84),
          width: w * .18,
          height: h * .25,
        ),
        _pen..color = _iron,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * .14, -h * .86),
          width: w * .15,
          height: h * .21,
        ),
        _pen..color = tint,
      );
    } else if (kind == EnemyKind.roller || kind == EnemyKind.walker) {
      final cap = Rect.fromCenter(
        center: Offset(0, -h * .71),
        width: w * .42,
        height: h * .14,
      );
      canvas.drawOval(cap, _pen..color = _silver);
      canvas.drawCircle(Offset(w * .09, -h * .71), 2, _pen..color = _pearl);
    }
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .13, -h * .45);
      canvas.drawCircle(eye, 2.3, _pen..color = _iron);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(d * 3, 4.3),
          width: 4.7,
          height: 2.8,
        ),
        _pen..color = _pearl,
      );
    }
  }
}
