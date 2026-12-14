import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnCrownArt {
  static const _tile = GameConstants.tileSize;
  static const _gold = Color(0xffffdb98);
  static const _rose = Color(0xffbc8592);
  static const _ink = Color(0xff634459);
  static final _brush = Paint()..strokeCap = StrokeCap.round;

  /// 粉白石壁和铜刻度盘在出发镜头与折角两处重复，留下自然景深。
  static void drawTerrace(Canvas canvas, double floor) {
    for (final (col, height, width) in [
      (6.0, 193.0, 115.0),
      (14.0, 259.0, 150.0),
      (23.0, 310.0, 171.0),
      (35.0, 222.0, 150.0),
      (76.5, 440.0, 225.0),
      (107.0, 256.0, 158.0),
      (194.0, 289.0, 179.0),
      (343.0, 378.0, 214.0),
    ]) {
      final center = col * _tile;
      final top = floor - height;
      final wall = Path()
        ..moveTo(center - width * .56, floor)
        ..lineTo(center - width * .38, top + 34)
        ..lineTo(center - width * .25, top + 34)
        ..lineTo(center - width * .22, top)
        ..lineTo(center + width * .25, top)
        ..lineTo(center + width * .28, top + 34)
        ..lineTo(center + width * .4, top + 34)
        ..lineTo(center + width * .58, floor)
        ..close();
      canvas.drawPath(
        wall,
        _brush
          ..shader = Gradient.linear(
            Offset(center - width / 2, top),
            Offset(center + width / 2, floor),
            const [Color(0xe9ffe8ca), Color(0xb891789d)],
          ),
      );
      _brush.shader = null;
      final disc = Offset(center, top + 74);
      canvas.drawCircle(disc, 37, _brush..color = const Color(0xe88f687b));
      canvas.drawCircle(disc, 33, _brush..color = const Color(0xfff9cfa1));
      for (var n = 0; n < 12; n++) {
        final theta = n / 12 * math.pi * 2;
        final normal = Offset(math.cos(theta), math.sin(theta));
        canvas.drawLine(
          disc + normal * (n % 3 == 0 ? 24 : 27),
          disc + normal * 30,
          _brush
            ..color = _ink
            ..strokeWidth = 1.65,
        );
      }
      canvas.drawLine(
        disc - const Offset(0, 1),
        disc + const Offset(18, -16),
        _brush
          ..color = _ink
          ..strokeWidth = 3.5,
      );
      canvas.drawCircle(disc, 4, _brush..color = _rose);
      for (var y = top + 139; y < floor - 7; y += 32) {
        canvas.drawLine(
          Offset(center - 33, y),
          Offset(center + 34, y),
          _brush
            ..color = const Color(0x747c5a77)
            ..strokeWidth = 1.6,
        );
      }
    }
    for (final (col, rise, left) in [
      (56, 3, false),
      (73, 5, true),
      (76, 5, true),
    ]) {
      final x = col * _tile;
      final y = floor - rise * _tile - 45;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 23, y - 13, 46, 26),
          const Radius.circular(7),
        ),
        _brush..color = _ink,
      );
      _arrow(canvas, x, y, left ? -1 : 1);
    }
  }

  static void drawLedge(Canvas canvas, Size size) {
    final deck = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(7),
    );
    canvas.drawRRect(deck, _brush..color = _ink);
    canvas.drawRRect(deck.deflate(2.8), _brush..color = _rose);
    for (var x = 23.0; x < size.width - 9; x += 48) {
      _arrow(canvas, x, size.height / 2, -1);
    }
  }

  static void drawKeeper(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
    bool warning,
  ) {
    final base = switch (kind) {
      EnemyKind.shell => const Color(0xffad8ba5),
      EnemyKind.popper => const Color(0xffc78a86),
      EnemyKind.roller => const Color(0xffca8e66),
      EnemyKind.swooper => const Color(0xffa5a5bb),
      _ => const Color(0xffceaa93),
    };
    final w = size.width;
    final h = size.height;
    final head = Offset(0, -h * .53);
    if (kind == EnemyKind.swooper) {
      for (final side in [-1, 1]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * w * .38, -h * .62 + math.sin(phase * 4) * 4),
            width: w * .24,
            height: h * .60,
          ),
          _brush..color = const Color(0xffead8c9),
        );
      }
    } else {
      for (final side in [-1, 1]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * w * .22, -3 + math.sin(phase * 4 + side) * 2),
            width: w * .25,
            height: h * .16,
          ),
          _brush..color = _ink,
        );
      }
    }
    final shell = Rect.fromCenter(
      center: head,
      width: w * .83,
      height: h * .83,
    );
    canvas.drawOval(shell, _brush..color = _ink);
    canvas.drawOval(shell.deflate(1.8), _brush..color = base);
    canvas.drawOval(
      Rect.fromCenter(
        center: head + Offset(0, h * .07),
        width: w * .63,
        height: h * .51,
      ),
      _brush
        ..color = warning ? const Color(0xffff917a) : const Color(0xfffce2bd),
    );
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        head + Offset(side * w * .12, 0),
        2.4,
        _brush..color = _ink,
      );
      canvas.drawCircle(
        head + Offset(side * w * .2, h * .13),
        2.8,
        _brush..color = _rose,
      );
    }
    canvas.drawCircle(
      head - Offset(0, h * .31),
      w * .12,
      _brush..color = _gold,
    );
    canvas.drawLine(
      head - Offset(0, h * .31),
      head + Offset(w * .055, -h * .35),
      _brush
        ..color = _ink
        ..strokeWidth = 1.35,
    );
  }

  static void _arrow(Canvas canvas, double x, double y, int dir) {
    final arrow = Path()
      ..moveTo(x - dir * 12, y)
      ..lineTo(x + dir * 12, y)
      ..lineTo(x + dir * 5, y - 5)
      ..moveTo(x + dir * 12, y)
      ..lineTo(x + dir * 5, y + 5);
    canvas.drawPath(
      arrow,
      _brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.7
        ..color = _gold,
    );
    _brush.style = PaintingStyle.fill;
  }
}
