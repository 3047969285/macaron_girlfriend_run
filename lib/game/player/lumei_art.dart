import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// 抱爱心版噜妹。原点仍为脚底，贴图不改变碰撞范围。
class LumeiArt {
  LumeiArt._();

  static const double height = 91;
  static const asset = 'assets/character/lumei_heart.webp';
  static ui.Image? _portrait;
  static Future<void>? _loading;
  static final _portraitPaint = Paint()..filterQuality = FilterQuality.medium;
  static const _source = Rect.fromLTWH(0, 0, 389, 512);
  // Anchor the body, not the off-centre heart, to the player's existing feet.
  static const _portraitWidth = height * 389 / 512;
  static const _destination = Rect.fromLTWH(
    -_portraitWidth * .585,
    -height,
    _portraitWidth,
    height + 1.5,
  );

  static Future<void> preload() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      try {
        _portrait = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } catch (_) {
      // 保留矢量备选，不让贴图加载失败阻断游戏。
      _loading = null;
    }
  }

  static final _edge = Paint()
    ..color = const Color(0xff673b32)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  static final _fur = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-17, -84),
      const Offset(25, -6),
      const [Color(0xffefc494), Color(0xffc28158), Color(0xffa4604d)],
      const [0, .62, 1],
    );
  static final _face = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-15, -79),
      const Offset(28, -30),
      const [Color(0xffffd5a2), Color(0xffdc9e70), Color(0xffc48062)],
      const [0, .62, 1],
    );
  static final _cream = Paint()..color = const Color(0xfff9cd9d);
  static final _nose = Paint()..color = const Color(0xff613730);
  static final _paw = Paint()..color = const Color(0xffaa6953);
  static final _bow = Paint()..color = const Color(0xffd9496d);
  static final _bowLight = Paint()..color = const Color(0xffffa1af);
  static final _blush = Paint()..color = const Color(0xffe97e80);
  static final _shine = Paint()..color = const Color(0xffffecca);
  static final _rim = Paint()
    ..color = const Color(0xcffff1da)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  static final _body = Path()
    ..moveTo(-33, -17)
    ..cubicTo(-45, -26, -40, -51, -22, -55)
    ..cubicTo(-9, -59, 16, -58, 26, -46)
    ..cubicTo(36, -32, 29, -13, 17, -10)
    ..cubicTo(0, -6, -21, -8, -33, -17)
    ..close();
  static final _head = Path()
    ..moveTo(-9, -63)
    ..cubicTo(-7, -79, 11, -81, 23, -72)
    ..cubicTo(28, -69, 29, -63, 36, -62)
    ..cubicTo(44, -62, 46, -48, 41, -41)
    ..cubicTo(37, -35, 26, -34, 14, -37)
    ..cubicTo(0, -36, -14, -44, -13, -54)
    ..close();
  static final _muzzle = Path()
    ..moveTo(20, -57)
    ..cubicTo(25, -64, 37, -63, 42, -56)
    ..cubicTo(47, -46, 37, -38, 26, -40)
    ..cubicTo(17, -41, 13, -50, 20, -57)
    ..close();
  static final _bowShape = Path()
    ..moveTo(-2, -80)
    ..cubicTo(-7, -87, -17, -92, -22, -87)
    ..cubicTo(-27, -82, -22, -72, -13, -74)
    ..lineTo(-2, -78)
    ..cubicTo(3, -84, 9, -94, 15, -89)
    ..cubicTo(21, -87, 18, -74, 10, -74)
    ..close();

  static void draw(
    Canvas canvas, {
    required double phase,
    required bool running,
    required bool airborne,
    required bool blink,
  }) {
    final portrait = _portrait;
    if (portrait != null) {
      canvas.drawImageRect(portrait, _source, _destination, _portraitPaint);
      return;
    }
    final step = running ? math.sin(phase) * 7 : (airborne ? 3.0 : 0.0);
    void foot(double x, double offset, double y) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x + offset, y, 17, 16),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, _paw);
      canvas.drawRRect(r, _edge);
    }

    foot(-24, -step, -18);
    foot(10, step, -18);
    canvas.drawPath(_body, _fur);
    canvas.drawPath(_body, _edge);
    foot(-24, step, -15);
    foot(13, -step, -15);

    final ear = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-13, -80, 15, 17),
      const Radius.circular(6),
    );
    canvas.drawRRect(ear, _paw);
    canvas.drawRRect(ear, _edge);
    canvas.drawPath(_head, _face);
    canvas.drawPath(_head, _edge);
    canvas.drawPath(_muzzle, _cream);
    canvas.drawOval(const Rect.fromLTWH(32, -56, 9, 5), _nose);
    canvas.drawOval(const Rect.fromLTWH(7, -52, 10, 4), _blush);
    if (blink) {
      canvas.drawLine(const Offset(12, -60), const Offset(17, -60), _edge);
    } else {
      canvas.drawOval(const Rect.fromLTWH(12, -64, 5, 7), _nose);
      canvas.drawCircle(const Offset(15, -62), 1, _shine);
    }
    canvas.drawLine(const Offset(35, -48), const Offset(38, -47), _edge);
    canvas.drawPath(_bowShape, _bow);
    canvas.drawPath(_bowShape, _edge);
    canvas.drawCircle(const Offset(-2, -80), 4.8, _bowLight);
    canvas.drawCircle(const Offset(-2, -80), 4.8, _edge);
    canvas.drawLine(const Offset(-17, -85), const Offset(-12, -83), _rim);
    canvas.drawLine(const Offset(10, -86), const Offset(12, -84), _rim);
  }
}
