import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_comet.dart';

abstract final class QuietCometArt {
  static const _tile = GameConstants.tileSize;
  static const _cream = Color(0xFFFFEAC5);
  static const _ink = Color(0xFF392D57);
  static const _mint = Color(0xFF8CBCC4);
  static const _violet = Color(0xFFAC98D6);
  static const _rose = Color(0xFFE7A3AD);
  static final _paint = Paint();
  static final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8;
  static final _track = _recordTrack();

  static Picture _recordTrack() {
    final picture = PictureRecorder();
    final canvas = Canvas(picture);
    final width = (QuietComet.track.right - QuietComet.track.left) * _tile;
    final plate = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, 19),
      const Radius.circular(7.5),
    );
    _paint.shader = Gradient.linear(
      const Offset(0, 0),
      Offset(width, 12),
      const [Color(0xFFA5B9D2), Color(0xFFC4AED7), Color(0xFFF4B999)],
      const [0, .57, 1],
    );
    canvas.drawRRect(plate, _paint);
    _paint.shader = null;
    _edge.color = _cream;
    canvas.drawRRect(plate, _edge);
    _paint.color = const Color(0xEEFFF5D8);
    for (var x = 27.0; x < width - 16; x += 43) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, 5)
          ..lineTo(x + 5, 9)
          ..lineTo(x - 4, 13)
          ..lineTo(x - 1, 9)
          ..close(),
        _paint,
      );
    }
    return picture.endRecording();
  }

  static void drawTrack(Canvas canvas, Size size) => canvas.drawPicture(_track);

  static void drawRidge(Canvas canvas, double floor) {
    final y = floor - QuietComet.track.rise * _tile;
    for (var c = QuietComet.track.left; c < QuietComet.track.right; c += 3) {
      final x = (c + .4) * _tile;
      _edge.color = const Color(0xA8AEAECF);
      canvas.drawPath(
        Path()
          ..moveTo(x, y + 17)
          ..lineTo(x + 32, y + 59)
          ..lineTo(x + 64, y + 17),
        _edge,
      );
      _paint.color = const Color(0xCFFFF0B9);
      canvas.drawCircle(Offset(x + 32, y + 53), 4, _paint);
    }
    final destination = QuietComet.ledge.left * _tile;
    for (var i = 0; i < 6; i++) {
      final x = destination + 33 + i * 136;
      final h = i.isEven ? 53.0 : 36.0;
      _edge.color = const Color(0x9FC2ACC7);
      canvas.drawLine(Offset(x, y), Offset(x, y - h), _edge);
      _paint.color = i.isEven ? _cream : _violet;
      canvas.drawPath(
        Path()
          ..moveTo(x, y - h - 10)
          ..quadraticBezierTo(x + 2, y - h - 2, x + 10, y - h)
          ..quadraticBezierTo(x + 2, y - h + 2, x, y - h + 10)
          ..quadraticBezierTo(x - 2, y - h + 2, x - 10, y - h)
          ..quadraticBezierTo(x - 2, y - h - 2, x, y - h)
          ..close(),
        _paint,
      );
    }
  }

  static bool isCometVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 6 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.roller ||
          kind == EnemyKind.popper);

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double distance,
    bool warning,
  ) {
    final w = size.width;
    final h = size.height;
    final y = -h * .46 + math.sin(distance * .18) * h * .05;
    final owl = kind == EnemyKind.walker;
    final meteor = kind == EnemyKind.roller;
    void oval(double cx, double cy, double sw, double sh, Color color) {
      _paint.color = color;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx * w, cy),
          width: sw * w,
          height: sh * h,
        ),
        _paint,
      );
    }

    if (owl) {
      oval(-.20, y - .22 * h, .15, .23, _mint);
      oval(.20, y - .22 * h, .15, .23, _mint);
    } else if (meteor) {
      _paint.color = _rose;
      canvas.drawPath(
        Path()
          ..moveTo(-w * .17, y + h * .2)
          ..quadraticBezierTo(w * -.36, y + h * .21, -w * .43, y - h * .27)
          ..quadraticBezierTo(-w * .27, y - h * .18, -w * .13, y - h * .09)
          ..close(),
        _paint,
      );
    } else {
      oval(-.28, y + .08 * h, .30, .20, _violet);
      oval(.28, y + .08 * h, .30, .20, _violet);
    }
    if (owl || !meteor) {
      oval(-.19, y + .25 * h, .14, .12, _ink);
      oval(.19, y + .25 * h, .14, .12, _ink);
    }
    oval(
      owl ? 0 : .025,
      y,
      meteor ? .69 : .71,
      meteor ? .66 : .58,
      owl
          ? _mint
          : meteor
          ? _rose
          : _violet,
    );
    for (final eye in [-.11, .12]) {
      if (owl) oval(eye, y - .05 * h, .20, .22, _cream);
      oval(eye, y - .076 * h, .064, warning ? .16 : .10, _ink);
    }
    oval(.01, y + .105 * h, .08, .065, _cream);
    if (warning) {
      oval(.36, y - .27 * h, .10, .19, _cream);
      oval(.36, y - .13 * h, .08, .07, _cream);
    }
  }
}
