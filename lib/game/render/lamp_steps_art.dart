import 'dart:math' as math;
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class LampStepsArt {
  static final _ink = Paint()..color = const Color(0xff416080);
  static final _gold = Paint()..color = const Color(0xffffe6a6);
  static final _copper = Paint()..color = const Color(0xffbb835f);
  static final _pale = Paint()..color = const Color(0xffe3f4f3);
  static final _halo = Paint()..color = const Color(0x39ffe7b1);
  static void draw(Canvas canvas, Size size) {
    final active = _gold;
    for (var x = 0.0; x < size.width; x += GameConstants.tileSize) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 1, 0, 46, 15),
          const Radius.circular(6),
        ),
        active,
      );
      canvas.drawLine(Offset(x + 5, 3), Offset(x + 40, 3), _pale);
    }
    final x = size.width / 2;
    final beam = Path()
      ..moveTo(x, -67)
      ..lineTo(x - 187, 4)
      ..lineTo(x - 90, 4)
      ..close();
    canvas.drawPath(beam, _halo);
    canvas.drawCircle(Offset(x, -68), 23, _halo);
    canvas.drawCircle(Offset(x, -68), 15, _halo);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 3, -74, 6, 73),
        const Radius.circular(3),
      ),
      _copper,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 14, -86, 28, 32),
        const Radius.circular(9),
      ),
      _ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 10, -81, 20, 22),
        const Radius.circular(6),
      ),
      active,
    );
    canvas.drawLine(Offset(x - 8, -78), Offset(x + 8, -78), _pale);
  }

  static final _rose = Paint()..color = const Color(0xffefabad);
  static final _mint = Paint()..color = const Color(0xff9cdbc8);
  static void drawWatcher(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    double step,
    bool alert,
  ) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44));
    final bob = math.sin(step / 8);
    final hue = alert
        ? _gold
        : kind.index.isOdd
        ? _mint
        : _rose;
    canvas.drawOval(const Rect.fromLTWH(-18, -7, 36, 7), _offShadow);
    canvas.translate(0, bob * 2);
    final width = 33.0 + kind.index % 4 * 3;
    final shell = RRect.fromRectAndRadius(
      Rect.fromLTWH(-width / 2, -38, width, 34),
      Radius.circular(7 + (kind.index % 5) * 2),
    );
    canvas.drawRRect(shell, _ink);
    canvas.drawRRect(shell.deflate(2), hue);
    for (final x in [-8.0, 7.0]) {
      canvas.drawCircle(Offset(x, -21), alert ? 2 : 2.8, _ink);
    }
    canvas.drawCircle(const Offset(0, -12), 3, _pale);
    switch (kind) {
      case EnemyKind.hopper:
        canvas.drawOval(const Rect.fromLTWH(-13, -43, 7, 14), _mint);
        canvas.drawOval(const Rect.fromLTWH(6, -43, 7, 14), _mint);
      case EnemyKind.shell:
        canvas.drawArc(
          const Rect.fromLTWH(-17, -36, 34, 21),
          3.35,
          2.7,
          false,
          _pale,
        );
      case EnemyKind.trapper:
        canvas.drawCircle(const Offset(-17, -11), 5, _gold);
        canvas.drawCircle(const Offset(17, -11), 5, _gold);
      default:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-8, -43, 16, 8),
            const Radius.circular(4),
          ),
          _copper,
        );
    }
    canvas.restore();
  }

  static final _offShadow = Paint()..color = const Color(0x5941597a);
}
