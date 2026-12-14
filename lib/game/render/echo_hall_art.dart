import 'dart:ui';

import 'package:macaron_girlfriend_run/data/echo_hall.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 朦胧拱窗、低处回声柱、高处窗台。颜料不参与地形或敌方判定。
abstract final class EchoHallArt {
  static const _tile = GameConstants.tileSize;
  static final _glass = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -395),
      Offset.zero,
      const [
        Color(0x00675D92),
        Color(0x6D696086),
        Color(0xA95B557A),
        Color(0xD52D3755),
      ],
      const [0, .33, .69, 1],
    );
  static final _rim = Paint()
    ..color = const Color(0xE3DAB4CF)
    ..strokeWidth = 2.8
    ..style = PaintingStyle.stroke;
  static final _flute = Paint()..color = const Color(0x87666991);
  static final _panes = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -350),
      const Offset(0, -33),
      const [Color(0x38F5C7DF), Color(0x086D719A), Color(0x426A799C)],
      const [0, .54, 1],
    );
  static final _light = Paint()..color = const Color(0xEEE8C9D7);
  static final _bumper = Paint()..color = const Color(0xFF695C88);
  static final _rail = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 38),
      const [Color(0xFFFFEDF6), Color(0xFFC8B3E5), Color(0xFF8D769F)],
      const [0, .28, 1],
    );

  static void drawChamber(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(EchoHall.leftWall * _tile, floor);
    final width = (EchoHall.rightWall - EchoHall.leftWall) * _tile;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(-72, -395, width + 72, 0),
        topLeft: const Radius.circular(56),
        topRight: const Radius.circular(56),
      ),
      _glass,
    );
    for (var j = 0; j < 5; j++) {
      final x = 95.0 + j * (width - 190) / 4;
      final window = Path()
        ..moveTo(x - 58, -33)
        ..lineTo(x - 58, -258)
        ..quadraticBezierTo(x - 55, -326, x, -350)
        ..quadraticBezierTo(x + 55, -326, x + 58, -258)
        ..lineTo(x + 58, -33)
        ..close();
      canvas.drawPath(window, _panes);
      canvas.drawPath(window, _rim);
      canvas.drawLine(Offset(x, -337), Offset(x, -33), _rim);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, -311), width: 13, height: 15),
        _light,
      );
    }
    for (final x in [0.0, width]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 25, -102, x + 25, 0),
          const Radius.circular(16),
        ),
        _bumper,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 23, -97, x + 23, -1),
          const Radius.circular(15),
        ),
        _rim,
      );
      canvas.drawCircle(Offset(x, -73), 9, _light);
      canvas.drawCircle(Offset(x, -43), 6, _light);
    }
    canvas.restore();
  }

  static void drawBalcony(Canvas canvas, Size size) {
    final edge = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 0, size.width - 2, size.height * .8),
      const Radius.circular(11),
    );
    canvas.drawRRect(edge, _rail);
    canvas.drawRRect(edge, _rim);
    for (var x = 17.0; x < size.width - 12; x += 44) {
      canvas.drawCircle(Offset(x, 14), 3.8, _flute);
      canvas.drawLine(Offset(x + 8, 13), Offset(x + 27, 13), _rim);
    }
  }

  static void drawCreature(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    bool alert,
  ) {
    canvas.save();
    canvas.scale(size.width / 46, size.height / 42);
    final flying = kind == EnemyKind.swooper;
    final rolling = kind == EnemyKind.roller;
    final guard = kind == EnemyKind.shell || kind == EnemyKind.bruiser;
    final color = switch (kind) {
      EnemyKind.trapper => const Color(0xFFA6A4D9),
      EnemyKind.roller => const Color(0xFFC99CC0),
      EnemyKind.swooper => const Color(0xFF958EC8),
      EnemyKind.popper => const Color(0xFFDCA5B2),
      _ => const Color(0xFFB496C8),
    };
    final shaded = Paint()
      ..shader = Gradient.linear(const Offset(12, 8), const Offset(31, 39), [
        const Color(0xFFF8EAF6),
        color,
      ]);
    if (flying) {
      for (final s in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(23 + 7 * s, 20)
            ..quadraticBezierTo(23 + 17 * s, -4, 23 + 21 * s, 8)
            ..quadraticBezierTo(23 + 26 * s, 23, 23 + 6 * s, 28)
            ..close(),
          shaded,
        );
      }
    } else {
      for (final x in [12.0, 34.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 36), width: 15, height: 9),
          _bumper,
        );
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(rolling ? 7 : 3.5, guard ? 8 : 10, rolling ? 39 : 42.5, 36),
      Radius.circular(guard ? 7 : 14),
    );
    canvas.drawRRect(body, shaded);
    canvas.drawRRect(body, _rim);
    if (rolling || kind == EnemyKind.popper || guard) {
      canvas.drawOval(const Rect.fromLTWH(12, 12, 22, 22), _rim);
    } else if (kind == EnemyKind.hopper) {
      canvas.drawOval(const Rect.fromLTWH(13, 1, 7, 16), shaded);
      canvas.drawOval(const Rect.fromLTWH(26, 1, 7, 16), shaded);
    }
    for (final x in [17.0, 28.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 23),
          width: 3.4,
          height: alert ? 5.6 : 4.5,
        ),
        _bumper,
      );
    }
    canvas.drawCircle(const Offset(23, 28), alert ? 2.3 : 1.6, _bumper);
    if (alert) canvas.drawCircle(const Offset(23, 2.9), 3.3, _light);
    canvas.restore();
  }
}
