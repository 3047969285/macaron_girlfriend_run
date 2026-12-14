import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_moon_bridge.dart';

/// 月石的空轮廓是真正不能踩的残影，铺实后才平亮。画面不会另外计时。
abstract final class QuietMoonBridgeArt {
  static const _tile = GameConstants.tileSize;
  static final _ice = Paint()..color = const Color(0xffebfff3);
  static final _ink = Paint()..color = const Color(0xff304162);
  static final _gold = Paint()..color = const Color(0xfffbd290);
  static final _rose = Paint()..color = const Color(0xffffb2ab);
  static final _mint = Paint()..color = const Color(0xff9ce2cb);
  static final _echo = Paint()
    ..color = const Color(0x87c1e6e4)
    ..strokeWidth = 1.35
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  static final _shine = Paint()
    ..color = const Color(0xeafff4c7)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.5;
  static final _water = Paint()
    ..color = const Color(0x78bcf4e4)
    ..strokeWidth = 1.65
    ..strokeCap = StrokeCap.round;
  static final _slab = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffe7fff6), Color(0xff80c8cc), Color(0xff5f6a97)],
      stops: [0, .60, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 8, 21));
  static final _porcelain = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.3, -.4),
      colors: [Color(0xfff8f8d7), Color(0xffb0dcd7), Color(0xff6a79b1)],
      stops: [0, .49, 1],
    ).createShader(const Rect.fromLTWH(-21, -20, 42, 40));
  static final _leaf = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-19, -8, -21, -22)
    ..quadraticBezierTo(-2, -23, 0, 0);
  static final _star = Path()
    ..moveTo(0, -8)
    ..quadraticBezierTo(2, -2, 8, 0)
    ..quadraticBezierTo(2, 2, 0, 8)
    ..quadraticBezierTo(-2, 2, -8, 0)
    ..quadraticBezierTo(-2, -2, 0, -8)
    ..close();
  static final _moon = Path()
    ..moveTo(0, -10)
    ..cubicTo(-8, -7, -9, 2, -2, 9)
    ..quadraticBezierTo(5, 10, 9, 5)
    ..quadraticBezierTo(-3, 5, 0, -10)
    ..close();

  static void drawShore(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    for (final (x, n) in QuietMoonBridge.gaps) {
      final center = (x + n * .5) * _tile;
      final width = n * _tile;
      for (var i = 0; i < 4; i++) {
        final span = width * (.31 - i * .052);
        final y = 11.0 + i * 8;
        canvas.drawLine(
          Offset(center - span, y),
          Offset(center + span, y),
          _water,
        );
      }
    }
    for (final (x, y, scale) in const [
      (8.2, -1.3, 1.08),
      (47.6, -.36, .8),
      (54.9, -1.18, .85),
      (58.8, -3.03, 1.06),
      (61.15, -1.28, .96),
      (80.6, -1.62, 1.04),
      (93.1, -1.13, .78),
      (98.62, -.35, .84),
      (137.36, -.48, 1.06),
      (180.1, -1.29, 1.02),
      (207.63, -.47, .86),
      (240.0, -1.49, 1.22),
    ]) {
      canvas.save();
      canvas.translate(x * _tile, y * _tile);
      canvas.scale(scale);
      canvas.drawPath(_leaf, _mint);
      canvas.save();
      canvas.scale(-1, 1);
      canvas.drawPath(_leaf, _echo);
      canvas.restore();
      canvas.drawPath(_moon, _gold);
      canvas.restore();
    }
    final echoes = QuietMoonBridge.echoes;
    for (var i = 0; i < echoes.length - 1; i++) {
      final (x, width, h) = echoes[i];
      final (next, _, nextRise) = echoes[i + 1];
      final left = (x + width - .18) * _tile;
      final right = (next + .15) * _tile;
      final from = -h * _tile + 7;
      final to = -nextRise * _tile + 4;
      for (var j = 1; j < 5; j++) {
        final t = j / 5;
        canvas.drawCircle(
          Offset(
            left + (right - left) * t,
            from + (to - from) * t - 12 * math.sin(math.pi * t),
          ),
          j.isEven ? 2.5 : 1.5,
          _gold,
        );
      }
    }
    canvas.restore();
  }

  static void drawStone(Canvas canvas, Size size, {required bool solid}) {
    final w = size.width;
    final step = Path()
      ..moveTo(0, 6)
      ..lineTo(9, 1)
      ..lineTo(w - 9, 1)
      ..lineTo(w, 6)
      ..lineTo(w - 14, 19)
      ..lineTo(15, 19)
      ..close();
    if (solid) {
      canvas.drawPath(step, _slab);
      canvas.drawLine(const Offset(12, 2), Offset(w - 12, 2), _shine);
      canvas.save();
      canvas.translate(w * .5, 12);
      canvas.scale(.55);
      canvas.drawPath(_moon, _ice);
      canvas.restore();
      for (final dx in [18.0, w - 18]) {
        canvas.drawCircle(Offset(dx, 11), 3.1, _gold);
      }
    } else {
      canvas.drawPath(step, _echo);
      for (var x = 14.0; x < w - 12; x += 18) {
        canvas.drawCircle(Offset(x, 8), 1.9, _ice);
      }
    }
  }

  static bool isRiverVisitor(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 3 &&
      (kind == EnemyKind.shell || kind == EnemyKind.popper);

  static void drawRiverVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size box,
    double travelled,
    bool warning,
    bool guarding,
  ) {
    final pace = math.sin(travelled / 7);
    canvas.save();
    canvas.translate(0, -.45 * box.height);
    canvas.scale(box.width / 54, box.height / 48);
    canvas.drawOval(const Rect.fromLTRB(-20, -15, 20, 17), _porcelain);
    for (final side in [-1.0, 1.0]) {
      final x = side * (kind == EnemyKind.shell ? 17 : 12);
      final y = kind == EnemyKind.shell ? -10.0 : -13.0;
      final shape = Rect.fromCenter(
        center: Offset(x + pace * side * 2, y),
        width: 13,
        height: 11,
      );
      canvas.drawOval(shape, warning ? _gold : (guarding ? _ice : _rose));
      canvas.drawCircle(Offset(side * 7, -4), 2, _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * (13 + 4 * pace), 15),
          width: 12,
          height: 5,
        ),
        _mint,
      );
    }
    canvas.save();
    canvas.translate(0, guarding ? 2 : -11);
    canvas.scale(.66);
    if (kind == EnemyKind.shell) {
      canvas.drawPath(_moon, _ice);
    } else {
      canvas.rotate(.13 + pace * .17);
      canvas.drawPath(_star, warning ? _gold : _ice);
    }
    canvas.restore();
    canvas.restore();
  }
}
