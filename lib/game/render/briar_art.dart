import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// Lost 的蔷薇高廊。开门只卷回藤条；石砖和小灯留在原位。
abstract final class BriarArt {
  static const _tile = GameConstants.tileSize;
  static final _shade = Paint()..color = const Color(0x5b231d46);
  static final _border = Paint()..color = const Color(0xff322445);
  static final _berry = Paint()..color = const Color(0xffc96999);
  static final _pink = Paint()..color = const Color(0xfff7b6c8);
  static final _syrup = Paint()..color = const Color(0xffffd4ac);
  static final _leaf = Paint()..color = const Color(0xff89c1a1);
  static final _film = Paint()..color = const Color(0xffeadbf3);
  static final _wire = Paint()
    ..color = const Color(0xff729b89)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4.5;
  static final _archInk = Paint()
    ..color = const Color(0xaaa48c99)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _arch = Path()
    ..moveTo(-20, -8)
    ..lineTo(-23, -71)
    ..cubicTo(-23, -91, -12, -104, 0, -115)
    ..cubicTo(12, -104, 23, -91, 23, -71)
    ..lineTo(20, -8);
  static final _shine = Paint()
    ..color = const Color(0xfff9e5cc)
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _pinkFrost = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xfffae2e5), Color(0xffd39ebc), Color(0xff73538b)],
    ).createShader(const Rect.fromLTWH(-24, -44, 48, 44));
  static final _pear = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffd7efd3), Color(0xff92bd9c), Color(0xff49697a)],
    ).createShader(const Rect.fromLTWH(-24, -44, 48, 44));
  static final _flare = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffbc96), Color(0xfff07d99), Color(0xff8a4c89)],
    ).createShader(const Rect.fromLTWH(-24, -44, 48, 44));
  static final _rail = () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const glaze = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffefc8d8), Color(0xffc89bbd), Color(0xff9a7ca4)],
    );
    final surface = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, .9, _tile, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      surface,
      Paint()..shader = glaze.createShader(surface.outerRect),
    );
    canvas.drawLine(const Offset(2, 2), const Offset(_tile - 2, 2), _shine);
    canvas.drawArc(
      const Rect.fromLTWH(2, -9, 44, 45),
      .15,
      2.84,
      false,
      _shine,
    );
    canvas.drawCircle(const Offset(24, 34), 3, _syrup);
    return recorder.endRecording();
  }();
  static final _thorn = Path()
    ..moveTo(0, 4)
    ..quadraticBezierTo(10, 1, 12, -8)
    ..quadraticBezierTo(5, -5, -3, -3)
    ..close();
  static final _berryLeaf = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-3, -12, 8, -16)
    ..quadraticBezierTo(15, -3, 0, 0)
    ..close();
  static final _pod = Path()
    ..moveTo(-19, -14)
    ..cubicTo(-19, -37, -7, -38, 0, -42)
    ..cubicTo(13, -39, 21, -29, 20, -13)
    ..quadraticBezierTo(13, 2, -13, -4)
    ..close();
  static final _petal = Path()
    ..moveTo(0, 6)
    ..quadraticBezierTo(-9, 1, -8, -8)
    ..quadraticBezierTo(-4, -15, 0, -9)
    ..quadraticBezierTo(9, -14, 9, -6)
    ..quadraticBezierTo(5, 4, 0, 6)
    ..close();
  static final _shield = Path()
    ..moveTo(-21, -14)
    ..quadraticBezierTo(-24, -33, -7, -37)
    ..quadraticBezierTo(3, -45, 13, -36)
    ..quadraticBezierTo(24, -26, 20, -10)
    ..quadraticBezierTo(9, 2, -21, -14)
    ..close();

  static void drawRail(Canvas canvas, Size size) {
    canvas.save();
    for (var x = 0.0; x < size.width; x += _tile) {
      canvas.drawPicture(_rail);
      canvas.translate(_tile, 0);
    }
    canvas.restore();
  }

  static void drawLatch(
    Canvas canvas, {
    required double curl,
    required double sway,
    required bool clipped,
  }) {
    canvas.drawOval(const Rect.fromLTWH(-24, -3, 48, 14), _shade);
    canvas.drawPath(_arch, _archInk);
    for (final x in [-18.0, 18.0]) {
      canvas.drawCircle(Offset(x, -9), 2.6, _syrup);
    }
    final bend = curl * curl * 78;
    canvas.save();
    canvas.translate(0, -8);
    final stem = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-14 - sway * 4, -20, -4 + bend * .4, -40 + bend * .2)
      ..quadraticBezierTo(
        18 + bend * .72,
        -68 + bend * .44,
        5 + bend,
        -91 + bend * .88,
      );
    canvas.drawPath(stem, _wire);
    for (final (idx, y) in [-18.0, -34.0, -51.0, -67.0, -80.0].indexed) {
      final t = (idx + 1) / 5;
      final offset = Offset(
        math.sin(idx * 1.17) * 5 + bend * t * t,
        y + bend * t,
      );
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(sway * .12 + curl * idx * .18);
      canvas.drawPath(_berryLeaf, _leaf);
      if (!clipped || curl < .56) {
        if (idx.isOdd) canvas.scale(-1, 1);
        canvas.drawPath(_thorn, _berry);
        canvas.scale(-.83, .83);
        canvas.drawPath(_thorn, _pink);
      }
      canvas.restore();
    }
    if (!clipped) {
      canvas.translate(0, -36);
      for (var i = 0; i < 5; i++) {
        canvas.drawPath(_petal, _pink);
        canvas.rotate(math.pi * .4);
      }
      canvas.drawCircle(Offset.zero, 4.5, _syrup);
      canvas.drawCircle(Offset.zero, 7.2, _shine);
    }
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 5 &&
      level == 3 &&
      kind != EnemyKind.walker &&
      kind != EnemyKind.swooper;

  static void drawEnemy(
    Canvas canvas, {
    required Size size,
    required EnemyKind kind,
    required double distance,
    required bool ready,
    required bool guarding,
    required bool air,
    required bool charge,
  }) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final wobble = math.sin(distance / 6);
    final alert = ready || charge;
    final body = alert
        ? _flare
        : switch (kind) {
            EnemyKind.hopper ||
            EnemyKind.roller ||
            EnemyKind.trapper => _pinkFrost,
            _ => _pear,
          };
    canvas.drawOval(const Rect.fromLTWH(-17, -5, 34, 5), _shade);
    canvas.translate(
      0,
      guarding
          ? 6
          : air
          ? -3
          : wobble * 1.2,
    );
    if (kind == EnemyKind.roller) {
      canvas.drawCircle(const Offset(0, -21), 20.6, _border);
      canvas.drawCircle(const Offset(0, -21), 18.8, body);
      canvas.save();
      canvas.translate(0, -21);
      canvas.rotate(distance / 13);
      for (var i = 0; i < 3; i++) {
        canvas.drawPath(_petal, _pink);
        canvas.rotate(math.pi * 2 / 3);
      }
      canvas.restore();
    } else {
      final shape = kind == EnemyKind.shell ? _shield : _pod;
      canvas.drawPath(shape, _border);
      canvas.save();
      canvas.scale(.93, .96);
      canvas.drawPath(shape, body);
      canvas.restore();
      switch (kind) {
        case EnemyKind.hopper:
          for (final side in [-1.0, 1.0]) {
            canvas.save();
            canvas.translate(side * 8, -26);
            canvas.rotate(side * .47);
            canvas.drawPath(_berryLeaf, _leaf);
            canvas.restore();
          }
        case EnemyKind.popper:
          canvas.save();
          canvas.translate(0, -31);
          canvas.rotate(wobble * .23);
          for (var i = 0; i < 3; i++) {
            canvas.drawPath(_petal, _berry);
            canvas.rotate(math.pi * 2 / 3);
          }
          canvas.restore();
        case EnemyKind.trapper:
          canvas.save();
          canvas.translate(-9, -23);
          canvas.rotate(-.41);
          canvas.drawPath(_thorn, _syrup);
          canvas.translate(13, -4);
          canvas.drawPath(_thorn, _syrup);
          canvas.restore();
        case EnemyKind.bruiser:
          for (final side in [-1.0, 1.0]) {
            canvas.save();
            canvas.translate(side * 13, -24);
            canvas.scale(side, 1);
            canvas.drawPath(_thorn, _syrup);
            canvas.restore();
          }
        case EnemyKind.shell:
          canvas.drawArc(
            const Rect.fromLTWH(-14, -36, 29, 30),
            3.4,
            2.38,
            false,
            _shine,
          );
          canvas.drawArc(
            const Rect.fromLTWH(-8, -28, 16, 18),
            3.4,
            2.38,
            false,
            _shine,
          );
        default:
          break;
      }
    }
    for (final x in [-7.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -20),
          width: 4.5,
          height: alert ? 3 : 6.4,
        ),
        _border,
      );
      if (!alert && !guarding) {
        canvas.drawCircle(Offset(x + 1, -21), .8, _film);
      }
    }
    canvas.drawArc(
      const Rect.fromLTWH(-5, -20, 10, 10),
      .13,
      2.84,
      false,
      _shine,
    );
    canvas.drawCircle(const Offset(-13, -13), 2.5, _berry);
    canvas.drawCircle(const Offset(13, -13), 2.5, _berry);
    canvas.restore();
  }
}
