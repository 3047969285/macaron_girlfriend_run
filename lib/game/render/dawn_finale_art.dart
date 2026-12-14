import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_finale_course.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnFinaleArt {
  static const _tile = GameConstants.tileSize;
  static const _ink = Color(0xff374d57);
  static const _copper = Color(0xff80a6a1);
  static const _gold = Color(0xffffdcac);
  static const _stone = Color(0xffd5c4b0);
  static final _p = Paint()..strokeCap = StrokeCap.round;

  static void drawPromenade(Canvas canvas, double floor) {
    final rng = math.Random(678);
    for (final (left, right, lip) in [
      (0.0, 17.0, 33.0),
      (16.0, 36.0, 22.0),
      (163.0, 220.0, 26.0),
    ]) {
      final stone = Path()..moveTo(left * _tile, floor);
      for (var col = left; col <= right; col += 2) {
        stone.lineTo(col * _tile, floor - lip - (rng.nextDouble() * 11));
      }
      stone.lineTo(right * _tile, floor);
      stone.close();
      canvas.drawPath(stone, _p..color = const Color(0xcbcab3a0));
      for (var col = left + 1; col < right; col += 2.25) {
        final x = col * _tile;
        final y = floor - 8 - (rng.nextDouble() * 11);
        canvas.drawLine(
          Offset(x - 19, y),
          Offset(x + 16, y),
          _p
            ..color = const Color(0xaf6e7575)
            ..strokeWidth = 2,
        );
      }
    }

    for (final (col, height, scale) in [
      (7.0, 300.0, .86),
      (20.0, 233.0, .72),
      (DawnFinaleCourse.towerColumn + .5, 490.0, 1.35),
    ]) {
      final x = col * _tile;
      final top = floor - height;
      final breadth = 58 * scale;
      final body = Path()
        ..moveTo(x - breadth, floor)
        ..lineTo(x - breadth * .65, top + 70 * scale)
        ..lineTo(x + breadth * .65, top + 70 * scale)
        ..lineTo(x + breadth, floor)
        ..close();
      canvas.drawPath(
        body,
        _p
          ..shader = Gradient.linear(
            Offset(x - breadth, top),
            Offset(x + breadth, floor),
            const [Color(0xfde7c9ae), Color(0xf2989490)],
          ),
      );
      _p.shader = null;
      for (var y = top + 101 * scale; y < floor - 12; y += 26.0 * scale) {
        final frac = (y - top) / height;
        final width = breadth * (.6 + .32 * frac);
        canvas.drawLine(
          Offset(x - width, y),
          Offset(x + width, y),
          _p
            ..color = const Color(0x68726162)
            ..strokeWidth = 1.4,
        );
        canvas.drawCircle(
          Offset(x + width * .84, y - 7),
          1.5,
          _p..color = const Color(0x99907674),
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x - 53 * scale,
            top + 36 * scale,
            106 * scale,
            54 * scale,
          ),
          const Radius.circular(3),
        ),
        _p..color = _ink,
      );
      for (final pane in [-1, 0, 1]) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            x + (pane * 30 - 11) * scale,
            top + 42 * scale,
            x + (pane * 30 + 11) * scale,
            top + 76 * scale,
            const Radius.circular(3),
          ),
          _p..color = pane == 0 ? _gold : const Color(0xfff2bf92),
        );
      }
      final roof = Path()
        ..moveTo(x - 63 * scale, top + 41 * scale)
        ..quadraticBezierTo(x - 25 * scale, top + 13 * scale, x, top)
        ..quadraticBezierTo(
          x + 22 * scale,
          top + 13 * scale,
          x + 63 * scale,
          top + 41 * scale,
        )
        ..close();
      canvas.drawPath(roof, _p..color = _copper);
      canvas.drawCircle(Offset(x, top), 6 * scale, _p..color = _gold);
      canvas.drawLine(
        Offset(x - 67 * scale, top + 83 * scale),
        Offset(x + 67 * scale, top + 83 * scale),
        _p
          ..color = _ink
          ..strokeWidth = 4 * scale,
      );
      for (var i = -3; i <= 3; i++) {
        final pin = x + i * 19 * scale;
        canvas.drawLine(
          Offset(pin, top + 83 * scale),
          Offset(pin, top + 70 * scale),
          _p
            ..color = _ink
            ..strokeWidth = 2.2 * scale,
        );
      }
    }
  }

  static void drawFlagstones(Canvas canvas, double floor) {
    for (final (left, right) in [(0, 43), (45, 89), (174, 216)]) {
      canvas.drawRect(
        Rect.fromLTWH(left * _tile, floor, (right - left) * _tile, 19),
        _p..color = _ink,
      );
      for (var x = left * _tile + 3; x < right * _tile - 10; x += _tile) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            x,
            floor + 2,
            x + _tile - 4,
            floor + 14,
            const Radius.circular(3),
          ),
          _p..color = _stone,
        );
      }
    }
  }

  static void drawBalcony(Canvas canvas, double floor) {
    final deck = DawnFinaleCourse.deck;
    final deckY = floor - deck.rise * _tile;
    final start = deck.from * _tile;
    final end = deck.to * _tile;
    for (var x = start + 9; x < end; x += 34) {
      canvas.drawLine(
        Offset(x, deckY - 5),
        Offset(x, deckY - 27),
        _p
          ..color = _ink
          ..strokeWidth = 2.3,
      );
      canvas.drawCircle(Offset(x, deckY - 29), 4.4, _p..color = _gold);
    }
    canvas.drawLine(
      Offset(start + 5, deckY - 19),
      Offset(end - 5, deckY - 19),
      _p
        ..color = _copper
        ..strokeWidth = 3,
    );
    final lip = Path()
      ..moveTo(end - 27, deckY - 78)
      ..lineTo(end - 27, deckY - 49)
      ..lineTo(end - 36, deckY - 58)
      ..moveTo(end - 27, deckY - 49)
      ..lineTo(end - 18, deckY - 58);
    canvas.drawPath(
      lip,
      _p
        ..color = _gold
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke,
    );
    _p.style = PaintingStyle.fill;
  }
}
