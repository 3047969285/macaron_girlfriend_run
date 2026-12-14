import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_seam.dart';

/// 断索的帷布和昏灯，连同会滚动、折叠或展开的地底住客。只读原有动作。
abstract final class LostSeamArt {
  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 5 &&
      level == 2 &&
      const {
        EnemyKind.roller,
        EnemyKind.shell,
        EnemyKind.bruiser,
        EnemyKind.popper,
        EnemyKind.trapper,
        EnemyKind.hopper,
      }.contains(kind);

  static final _ink = Paint()..color = const Color(0xff2a2647);
  static final _lily = Paint()..color = const Color(0xfffff1da);
  static final _apricot = Paint()..color = const Color(0xffffc486);
  static final _berry = Paint()..color = const Color(0xffc4648e);
  static final _lilac = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xfff8c0ee), Color(0xffaf79c5), Color(0xff635897)],
    ).createShader(const Rect.fromLTWH(-22, -41, 44, 41));
  static final _mint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffc1fbdf), Color(0xff7cc4bc), Color(0xff487a9c)],
    ).createShader(const Rect.fromLTWH(-22, -41, 44, 41));
  static final _flash = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffffda9e), Color(0xfffd886e), Color(0xffcb4e82)],
    ).createShader(const Rect.fromLTWH(-22, -41, 44, 41));
  static final _line = Paint()
    ..color = const Color(0xff2a2647)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 1.9;
  static final _trim = Paint()
    ..color = const Color(0xffffefbb)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.6;
  static final _ear = Path()
    ..moveTo(-3, -21)
    ..quadraticBezierTo(-9, -32, -4, -42)
    ..quadraticBezierTo(6, -38, 5, -32)
    ..quadraticBezierTo(1, -30, 4, -23)
    ..close();
  static final _bell = Path()
    ..moveTo(-22, -11)
    ..quadraticBezierTo(-16, -11, -14, -24)
    ..quadraticBezierTo(-11, -38, 0, -36)
    ..quadraticBezierTo(11, -38, 14, -24)
    ..quadraticBezierTo(16, -11, 22, -11)
    ..quadraticBezierTo(0, 1, -22, -11)
    ..close();
  static final _claw = Path()
    ..moveTo(5, -9)
    ..cubicTo(15, -15, 6, -20, -2, -16)
    ..quadraticBezierTo(-4, -23, -1, -30)
    ..cubicTo(-13, -31, -17, -17, -13, -10)
    ..quadraticBezierTo(-4, 0, 5, -9)
    ..close();
  static final _shell = Path()
    ..moveTo(-19, -14)
    ..quadraticBezierTo(-23, -31, -9, -36)
    ..quadraticBezierTo(10, -44, 19, -28)
    ..quadraticBezierTo(25, -9, 12, -7)
    ..quadraticBezierTo(-8, -3, -19, -14)
    ..close();

  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size size,
    required double moved,
    required bool warning,
    required bool guarding,
    required bool airborne,
    required bool charging,
    required int hitPoints,
  }) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final stride = math.sin(moved / 5);
    final lively = warning || charging;
    final pink = lively ? _flash : _lilac;
    final green = lively ? _flash : _mint;
    switch (kind) {
      case EnemyKind.roller:
        // 线团的丝线斜着滚，脸不会旋转成倒着走。
        canvas.translate(0, -21);
        canvas.drawCircle(Offset.zero, 20.8, _ink);
        canvas.drawCircle(Offset.zero, 18.8, pink);
        canvas.save();
        canvas.rotate(moved / 15);
        for (final (dy, tilt) in const [(-7.0, .5), (0.0, -.1), (6.0, -.7)]) {
          canvas.rotate(tilt);
          canvas.drawArc(
            Rect.fromLTWH(-18, dy - 7, 36, 14),
            .13,
            math.pi * 1.36,
            false,
            _trim,
          );
        }
        canvas.restore();
        canvas.drawOval(const Rect.fromLTWH(-10, -10, 21, 20), _lily);
        _face(canvas, 1, -1, lively);
      case EnemyKind.shell:
        for (final side in const [-1.0, 1.0]) {
          final x = side * (12 + stride * 2);
          canvas.drawOval(Rect.fromLTWH(x - 5, -10, 11, 9), _berry);
        }
        canvas.translate(0, guarding ? 3 : -stride.abs());
        canvas.drawPath(_shell, green);
        canvas.drawPath(_shell, _line);
        if (guarding) {
          for (final x in const [-9.0, 0.0, 9.0]) {
            canvas.drawLine(Offset(x - 6, -33), Offset(x + 4, -12), _trim);
          }
        } else {
          canvas.drawOval(const Rect.fromLTWH(-14, -25, 27, 19), _lily);
          _face(canvas, 0, -16, warning);
        }
      case EnemyKind.bruiser:
        for (final side in const [-1.0, 1.0]) {
          final leg = Rect.fromLTWH(side * (13 + stride * 3) - 5, -11, 10, 8);
          canvas.drawOval(leg, _berry);
          canvas.drawOval(leg, _line);
        }
        canvas.drawOval(const Rect.fromLTWH(-16, -29, 32, 25), pink);
        canvas.drawOval(const Rect.fromLTWH(-16, -29, 32, 25), _line);
        for (final side in const [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * (charging ? 13.0 : 10.5), lively ? 2 : 0);
          canvas.scale(side, 1);
          canvas.rotate(charging ? .33 : -.18 + stride * .052);
          canvas.drawPath(_claw, pink);
          canvas.drawPath(_claw, _line);
          canvas.restore();
        }
        canvas.drawOval(const Rect.fromLTWH(-10, -24, 20, 15), _lily);
        _face(canvas, 0, -17, lively);
      case EnemyKind.popper:
        final rise = airborne
            ? -6.0
            : warning
            ? 3.0
            : stride;
        canvas.drawOval(const Rect.fromLTWH(-12, -10, 24, 9), _berry);
        canvas.translate(0, rise);
        canvas.drawPath(_bell, pink);
        canvas.drawPath(_bell, _line);
        canvas.drawOval(const Rect.fromLTWH(-10, -26, 20, 13), _lily);
        canvas.drawCircle(const Offset(0, -37), 3.2, _apricot);
        _face(canvas, 0, -19, warning);
        canvas.drawArc(
          const Rect.fromLTWH(-16, -20, 32, 14),
          .1,
          math.pi - .2,
          false,
          _trim,
        );
      case EnemyKind.trapper:
        canvas.rotate(warning ? .2 : stride * .052);
        canvas.drawOval(const Rect.fromLTWH(-22, -14, 42, 12), _mint);
        canvas.drawOval(const Rect.fromLTWH(-22, -14, 42, 12), _line);
        canvas.drawCircle(const Offset(-7, -23), 15.7, pink);
        canvas.drawCircle(const Offset(-7, -23), 15.7, _line);
        canvas.drawArc(
          const Rect.fromLTWH(-19, -35, 23, 23),
          .6,
          5.1,
          false,
          _trim,
        );
        canvas.drawOval(const Rect.fromLTWH(1, -21, 22, 17), _lily);
        canvas.drawOval(const Rect.fromLTWH(1, -21, 22, 17), _line);
        _face(canvas, 12, -14, warning);
        if (warning) canvas.drawOval(const Rect.fromLTWH(15, -9, 8, 8), _mint);
      case EnemyKind.hopper:
        for (final side in const [-1.0, 1.0]) {
          final dx = side * (12 + stride * 2);
          canvas.drawOval(
            Rect.fromLTWH(dx - 6, airborne ? -12 : -8, 12, 7),
            _berry,
          );
          canvas.save();
          canvas.translate(side * 7, airborne ? -1 : 0);
          canvas.rotate(side * (warning ? .38 : -.24));
          canvas.drawPath(_ear, pink);
          canvas.drawPath(_ear, _line);
          canvas.restore();
        }
        canvas.translate(
          0,
          airborne
              ? -4
              : warning
              ? 2
              : -stride.abs(),
        );
        canvas.drawOval(const Rect.fromLTWH(-17, -29, 34, 20), pink);
        canvas.drawOval(const Rect.fromLTWH(-17, -29, 34, 20), _line);
        canvas.drawOval(const Rect.fromLTWH(-10, -22, 21, 11), _lily);
        _face(canvas, 1, -17, warning);
      default:
        break;
    }
    if (kind == EnemyKind.shell || kind == EnemyKind.bruiser) {
      for (var i = 0; i < hitPoints; i++) {
        canvas.drawCircle(
          Offset(i == 0 ? -5.5 : 5.5, kind == EnemyKind.shell ? -30 : -28),
          3.2,
          _apricot,
        );
      }
    }
    canvas.restore();
  }

  static void _face(Canvas c, double x, double y, bool warning) {
    for (final side in const [-1.0, 1.0]) {
      final eye = Offset(x + side * 4, y);
      c.drawOval(
        Rect.fromCenter(center: eye + Offset(side, 3), width: 4, height: 2.4),
        _berry,
      );
      if (warning) {
        c.drawLine(
          eye + Offset(side * 2, -2),
          eye - Offset(side * 2, 0),
          _line,
        );
      } else {
        c.drawCircle(eye, 1.8, _ink);
        c.drawCircle(eye + const Offset(-.4, -.6), .62, _lily);
      }
    }
    c.drawArc(Rect.fromLTWH(x - 2.5, y + 1, 5, 3.7), 0, math.pi, false, _line);
  }

  static final ui.Picture strands = _recordThreads();
  static ui.Picture _recordThreads() {
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    final width =
        (LostSeam.seam.$2 - LostSeam.seam.$1) * GameConstants.tileSize;
    final thread = Paint()
      ..color = const Color(0xffedb2a8)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var x = 9.0; x < width; x += 19) {
      c.drawPath(
        Path()
          ..moveTo(x, 7)
          ..quadraticBezierTo(x + 4, 19, x - 3, 23 + (x % 7))
          ..quadraticBezierTo(x - 6, 28, x - 1, 32 + (x % 4)),
        thread,
      );
    }
    return recorder.endRecording();
  }

  /// 画的是断索屋的衬布和索架，不是额外地形；正中的阴影留出可落区域。
  static void drawScenery(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    final left = LostSeam.niche.$1 * tile;
    final width = (LostSeam.niche.$2 - LostSeam.niche.$1) * tile;
    final rope = Paint()
      ..color = const Color(0xcbffd7a8)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final velvet = Paint()..color = const Color(0x6653476a);
    final rim = Paint()
      ..color = const Color(0xa6e9b0c2)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final lantern = Paint()..color = const Color(0xeaffd8a1);
    canvas.save();
    canvas.translate(left, floor - 3 * tile);
    final room = Path()
      ..moveTo(-3, 0)
      ..lineTo(-3, -176)
      ..quadraticBezierTo(width * .22, -194, width * .42, -178)
      ..quadraticBezierTo(width * .69, -163, width + 4, -185)
      ..lineTo(width + 4, 0)
      ..close();
    canvas.drawPath(room, velvet);
    canvas.drawPath(room, rim);
    for (final (x, sign) in [(-8.0, 1), (width + 15, -1)]) {
      canvas.save();
      canvas.translate(x, -192);
      canvas.scale(sign.toDouble(), 1);
      final fray = Path()
        ..moveTo(-103, -155)
        ..cubicTo(-74, -134, -22, -10, 0, 8)
        ..quadraticBezierTo(7, 17, 15, 21);
      canvas.drawPath(fray, rope);
      canvas.drawPath(
        Path()
          ..moveTo(-12, -14)
          ..quadraticBezierTo(8, -1, 16, -7),
        rim,
      );
      canvas.drawPath(
        Path()
          ..moveTo(5, 11)
          ..quadraticBezierTo(13, 14, 23, 12),
        rim,
      );
      canvas.restore();
    }
    for (var i = 0; i < 8; i++) {
      final x = 38 + i * (width - 76) / 7;
      final y = -206.0 + (i % 3) * 9;
      canvas.drawLine(Offset(x, y - 12), Offset(x, y + 7), rim);
      canvas.drawOval(Rect.fromLTWH(x - 4, y + 7, 8, 12), lantern);
      canvas.drawOval(Rect.fromLTWH(x - 4, y + 7, 8, 12), rim);
    }
    canvas.restore();
  }
}
