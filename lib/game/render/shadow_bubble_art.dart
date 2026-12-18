import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 镜面框把一组真实的脚步折到两个高度。泡壳只装饰可踩面，
/// 粉、青两组都用颜色之外的实线与虚线区分，低层也不会被带子遮住。
abstract final class ShadowBubbleArt {
  static const _tile = GameConstants.tileSize;
  static final _frost = Paint()..color = const Color(0xffecfff9);
  static final _ink = Paint()..color = const Color(0xff2c3f61);
  static final _prism = Paint()..color = const Color(0xffa2eee4);
  static final _petal = Paint()..color = const Color(0xffffb1d3);
  static final _gold = Paint()..color = const Color(0xffffd39f);
  static final _hint = Paint()..color = const Color(0xaa354b69);
  static final _rim = Paint()
    ..color = const Color(0xffe4fff9)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _sleep = Paint()
    ..color = const Color(0x9cded7ef)
    ..strokeWidth = 1.7
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _frame = Paint()
    ..color = const Color(0xbbe9fff8)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _ghost = Paint()..color = const Color(0xc181ddd7);
  static final _ghostOutline = Paint()
    ..color = const Color(0x9c4f6e8c)
    ..strokeWidth = 2.4
    ..style = PaintingStyle.stroke;
  static final _ghostFace = Paint()..color = const Color(0xd9effffa);
  static final _shadow = Paint()..color = const Color(0x78364a74);
  static final _tealGradient = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffe4fff4), Color(0xff9cdddf), Color(0xff6b9fc4)],
    ).createShader(const Rect.fromLTWH(-24, -42, 48, 44));
  static final _pinkGradient = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffe7eb), Color(0xffe8abda), Color(0xff9789c5)],
    ).createShader(const Rect.fromLTWH(-24, -42, 48, 44));
  static final _threat = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffffebae), Color(0xffff947a), Color(0xffb66ea3)],
    ).createShader(const Rect.fromLTWH(-24, -42, 48, 44));
  static final _upperFill = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffdef9ff), Color(0xff91dcd6), Color(0xff63a3be)],
    ).createShader(const Rect.fromLTWH(0, 0, _tile, 23));
  static final _lowerFill = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffffeff8), Color(0xffe8b1d8), Color(0xffa385be)],
    ).createShader(const Rect.fromLTWH(0, 0, _tile, 23));
  static final _face = Path()
    ..moveTo(-19, -15)
    ..quadraticBezierTo(-24, -25, -15, -32)
    ..quadraticBezierTo(-11, -41, -2, -38)
    ..quadraticBezierTo(1, -40, 6, -37)
    ..quadraticBezierTo(17, -43, 20, -34)
    ..quadraticBezierTo(20, -29, 18, -27)
    ..quadraticBezierTo(25, -14, 17, -7)
    ..quadraticBezierTo(3, 1, -19, -15)
    ..close();
  static final _shell = Path()
    ..moveTo(-21, -8)
    ..cubicTo(-26, -31, -9, -38, 1, -36)
    ..cubicTo(18, -39, 23, -13, 21, -8)
    ..quadraticBezierTo(1, 0, -21, -8)
    ..close();
  static final _tear = Path()
    ..moveTo(0, -38)
    ..cubicTo(9, -26, 25, -18, 19, -9)
    ..cubicTo(16, 3, -17, 1, -20, -12)
    ..cubicTo(-22, -23, -7, -24, 0, -38)
    ..close();
  static final _fin = Path()
    ..moveTo(7, -9)
    ..quadraticBezierTo(21, -8, 23, -22)
    ..quadraticBezierTo(17, -29, 11, -21)
    ..lineTo(7, -9)
    ..close();
  static final _crown = Path()
    ..moveTo(-20, -25)
    ..lineTo(-22, -38)
    ..lineTo(-10, -32)
    ..lineTo(-3, -42)
    ..lineTo(5, -34)
    ..lineTo(16, -42)
    ..lineTo(19, -27)
    ..close();
  static final _heart = Path()
    ..moveTo(0, 8)
    ..cubicTo(-2, 4, -14, -2, -10, -8)
    ..cubicTo(-7, -12, -2, -10, 0, -6)
    ..cubicTo(4, -12, 10, -12, 11, -5)
    ..cubicTo(12, 0, 3, 5, 0, 8)
    ..close();

  static final _labels = [
    for (final s in ['跃过 · 上泡', '跑过 · 下泡'])
      TextPainter(
        text: TextSpan(
          text: s,
          style: const TextStyle(
            color: Color(0xfff5fcff),
            fontSize: 17,
            fontWeight: FontWeight.w700,
            fontFamily: MacaronColors.fontFamily,
            fontFamilyFallback: MacaronColors.fontFallback,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
  ];
  static final _constellation = () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final line = Path()
      ..moveTo(-114, -8)
      ..quadraticBezierTo(-59, -20, 0, -34)
      ..quadraticBezierTo(48, -86, 109, -113)
      ..moveTo(-110, -10)
      ..quadraticBezierTo(-58, -208, 0, -202)
      ..quadraticBezierTo(49, -204, 109, -113);
    canvas.drawPath(line, _sleep);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -238, 32, 237),
        const Radius.circular(16),
      ),
      _frame,
    );
    for (final (i, y) in [-202.0, -34.0].indexed) {
      final label = _labels[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(20, y - 14, label.width + 14, 27),
          const Radius.circular(9),
        ),
        _hint,
      );
      label.paint(canvas, Offset(27, y - 12));
    }
    for (final (x, y, r) in const [
      (-42.0, -116.0, 3.2),
      (-66.0, -83.0, 3.0),
      (-88.0, -54.0, 3.6),
      (76.0, -126.0, 2.8),
      (113.0, -114.0, 4.2),
      (141.0, -103.0, 3.4),
    ]) {
      canvas.drawCircle(Offset(x, y), r, _frost);
    }
    return recorder.endRecording();
  }();

  static void drawRelay(
    Canvas canvas, {
    required Offset? echo,
    required bool? high,
  }) {
    canvas.drawPicture(_constellation);
    for (final (upper, center) in const [
      (true, Offset(0, -202)),
      (false, Offset(0, -34)),
    ]) {
      canvas.drawCircle(
        center,
        13,
        high == upper ? (upper ? _prism : _petal) : _hint,
      );
      canvas.drawCircle(center, 14, high == upper ? _rim : _sleep);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 8),
        3.5,
        1.4,
        false,
        _rim,
      );
    }
    if (echo == null || echo.dx < -250 || echo.dx > 560) return;
    canvas.save();
    canvas.translate(echo.dx, echo.dy);
    canvas.scale(.86, .86);
    canvas.drawOval(const Rect.fromLTWH(-20, -33, 40, 33), _ghost);
    canvas.drawOval(const Rect.fromLTWH(-20, -33, 40, 33), _ghostOutline);
    canvas.translate(0, -13);
    canvas.drawPath(_face, _ghost);
    canvas.drawPath(_face, _ghostOutline);
    canvas.drawCircle(const Offset(4, -24), 2.8, _ghostFace);
    canvas.drawArc(const Rect.fromLTWH(5, -26, 10, 7), .15, 2.75, false, _rim);
    canvas.translate(-7, 14);
    canvas.drawPath(_heart, _ghostFace);
    canvas.restore();
  }

  static void drawBubbles(
    Canvas canvas,
    Size size, {
    required bool upper,
    required bool solid,
  }) {
    final fill = upper ? _upperFill : _lowerFill;
    for (var x = 0.0; x < size.width; x += _tile) {
      final cell = Rect.fromLTWH(x + 1, 1, _tile - 2, solid ? 22 : 19);
      final bubble = RRect.fromRectAndRadius(cell, const Radius.circular(11));
      if (solid) {
        canvas.drawRRect(bubble, fill);
        canvas.drawRRect(bubble, _rim);
        canvas.drawLine(Offset(x + 10, 6), Offset(x + 27, 6), _rim);
        canvas.drawCircle(Offset(x + 35, 15), 2.5, _frost);
      } else {
        canvas.drawArc(cell, 3.25, 1.05, false, _sleep);
        canvas.drawArc(cell, 4.58, .9, false, _sleep);
        canvas.drawArc(cell, 5.75, .99, false, _sleep);
        canvas.drawArc(cell, .73, .93, false, _sleep);
      }
    }
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 2 &&
      level == 3 &&
      kind != EnemyKind.walker &&
      kind != EnemyKind.swooper;

  static void drawEnemy(
    Canvas canvas, {
    required Size size,
    required EnemyKind kind,
    required double moved,
    required bool warning,
    required bool guarding,
    required bool airborne,
    required bool charging,
  }) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final wobble = math.sin(moved / 7);
    final danger = warning || charging;
    final crystal = danger
        ? _threat
        : switch (kind) {
            EnemyKind.hopper ||
            EnemyKind.roller ||
            EnemyKind.popper => _pinkGradient,
            _ => _tealGradient,
          };
    final face = switch (kind) {
      EnemyKind.shell => _shell,
      EnemyKind.trapper || EnemyKind.popper => _tear,
      _ => _face,
    };
    canvas.drawOval(const Rect.fromLTWH(-18, -6, 36, 6), _shadow);
    canvas.translate(
      0,
      guarding
          ? 5
          : airborne
          ? -3
          : wobble * 1.3,
    );
    if (kind == EnemyKind.roller) {
      canvas.rotate(wobble * .38);
      canvas.drawCircle(const Offset(0, -22), 20, _ink);
      canvas.drawCircle(const Offset(0, -22), 18.2, crystal);
      canvas.drawArc(
        const Rect.fromLTWH(-17, -37, 34, 31),
        3.22,
        1.16,
        false,
        _rim,
      );
      canvas.drawArc(
        const Rect.fromLTWH(-16, -32, 32, 24),
        .12,
        1.39,
        false,
        _rim,
      );
      canvas.rotate(-wobble * .38);
    } else {
      canvas.drawPath(face, _ink);
      canvas.save();
      canvas.scale(.92, .95);
      canvas.drawPath(face, crystal);
      canvas.restore();
      switch (kind) {
        case EnemyKind.bruiser:
          canvas.drawPath(_crown, danger ? _gold : _prism);
          canvas.drawCircle(const Offset(3, -33), 3.3, _frost);
        case EnemyKind.trapper:
          canvas.drawPath(_fin, _petal);
          canvas.scale(-1, 1);
          canvas.drawPath(_fin, _petal);
          canvas.scale(-1, 1);
        case EnemyKind.hopper:
          canvas.drawOval(const Rect.fromLTWH(-10, -43, 6, 14), _petal);
          canvas.drawOval(const Rect.fromLTWH(4, -43, 6, 14), _prism);
        case EnemyKind.shell:
          canvas.drawArc(
            const Rect.fromLTWH(-15, -32, 29, 26),
            3.35,
            2.42,
            false,
            _rim,
          );
          canvas.drawArc(
            const Rect.fromLTWH(-9, -26, 18, 19),
            3.35,
            2.42,
            false,
            _rim,
          );
        case EnemyKind.popper:
          canvas.drawCircle(const Offset(-14, -31), 5.2, _petal);
          canvas.drawCircle(const Offset(13, -30), 4.2, _prism);
        default:
          break;
      }
    }
    for (final x in [-6.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -21),
          width: 4.6,
          height: danger ? 2.8 : 6.3,
        ),
        _ink,
      );
      if (!danger && !guarding) {
        canvas.drawCircle(Offset(x + 1, -22), .9, _frost);
      }
    }
    canvas.drawArc(
      const Rect.fromLTWH(-4, -21, 8, 9),
      .12,
      2.88,
      false,
      _frame,
    );
    canvas.drawCircle(const Offset(-11, -14), 2.3, _petal);
    canvas.drawCircle(const Offset(12, -14), 2.3, _petal);
    canvas.restore();
  }
}
