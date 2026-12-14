import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/paired_mirror_bridge.dart';

/// 同曲镜城的第一次见面。从起点就能看到两半不相接的心镜和对称桥墩。
abstract final class PairedMirrorArt {
  static final _water = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -270),
      Offset.zero,
      const [Color(0x001B6D7E), Color(0x896BBAC9), Color(0x3E5D8C9E)],
      const [0, .45, 1],
    );
  static final _glass = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -190),
      const Offset(0, -18),
      const [Color(0xABF5FAF6), Color(0x6B8CBED7), Color(0xC15E8BAD)],
      const [0, .5, 1],
    );
  static final _edge = Paint()
    ..color = const Color(0xC1E3EBEE)
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _pink = Paint()..color = const Color(0xF0F9D3DF);

  static void drawBanks(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    canvas.save();
    canvas.translate(0, floor);
    for (final (center, scale) in [(8.4, 1.0), (26.5, 1.35), (40.5, .8)]) {
      final x = center * tile;
      canvas.save();
      canvas.translate(x, 0);
      canvas.scale(scale, scale);
      canvas.drawOval(const Rect.fromLTWH(-145, -27, 290, 31), _water);
      for (final direction in [-1.0, 1.0]) {
        canvas.save();
        canvas.scale(direction, 1);
        final mirror = Path()
          ..moveTo(11, -113)
          ..cubicTo(24, -196, 99, -201, 113, -140)
          ..cubicTo(123, -92, 81, -58, 19, -21)
          ..lineTo(11, -113)
          ..close();
        canvas.drawPath(mirror, _glass);
        canvas.drawPath(mirror, _edge);
        canvas.drawLine(const Offset(19, -105), const Offset(29, -45), _edge);
        canvas.drawOval(const Rect.fromLTWH(68, -153, 14, 8), _pink);
        canvas.restore();
      }
      for (final d in [-76.0, -49.0, 49.0, 76.0]) {
        canvas.drawLine(Offset(d - 11, -10), Offset(d + 11, -10), _edge);
      }
      canvas.restore();
    }
    for (final (left: lo, right: hi) in [
      PairedMirrorBridge.first,
      PairedMirrorBridge.second,
    ]) {
      final mid = (lo + hi) * tile / 2;
      final claw = Path()
        ..moveTo(mid - 66, 0)
        ..cubicTo(mid - 58, -45, mid - 26, -103, mid - 14, -159)
        ..lineTo(mid + 14, -159)
        ..cubicTo(mid + 26, -103, mid + 58, -45, mid + 66, 0)
        ..close();
      canvas.drawPath(claw, _water);
      canvas.drawPath(claw, _edge);
      canvas.drawCircle(Offset(mid, -129), 7, _pink);
    }
    canvas.restore();
  }

  static void drawGuest(Canvas canvas, Size size, EnemyKind kind, bool tense) {
    canvas.save();
    canvas.scale(size.width / 42, size.height / 41);
    final rim = Paint()..color = const Color(0xFF426782);
    final tint = switch (kind) {
      EnemyKind.swooper => const Color(0xFF8DC4E1),
      EnemyKind.shell => const Color(0xFFC4A6CE),
      EnemyKind.roller => const Color(0xFF8EB5CF),
      EnemyKind.trapper => const Color(0xFFF1BECE),
      _ => const Color(0xFF91CDC6),
    };
    final body = Paint()
      ..shader = Gradient.linear(const Offset(8, 3), const Offset(33, 38), [
        const Color(0xFFF7F9EF),
        tint,
      ]);
    if (kind == EnemyKind.swooper) {
      for (final d in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(21, 25)
            ..quadraticBezierTo(21 + 17 * d, -3, 21 + 20 * d, 8)
            ..lineTo(21 + 10 * d, 32)
            ..close(),
          rim,
        );
      }
    } else {
      canvas.drawOval(const Rect.fromLTWH(3, 29, 36, 12), rim);
    }
    final h = kind == EnemyKind.shell ? 31.0 : 30.0;
    final gem = Path()
      ..moveTo(20, 6)
      ..quadraticBezierTo(38, 4, 37, 19)
      ..quadraticBezierTo(33, 34, 21, h + 8)
      ..quadraticBezierTo(3, 28, 5, 15)
      ..quadraticBezierTo(6, 5, 20, 6)
      ..close();
    canvas.drawPath(gem, body);
    canvas.drawPath(gem, _edge);
    for (final x in [14.8, 27.1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 20.5),
          width: 4.1,
          height: tense ? 6.4 : 4.8,
        ),
        rim,
      );
    }
    canvas.drawCircle(const Offset(21, 27), tense ? 2.7 : 1.8, rim);
    if (tense) canvas.drawCircle(const Offset(21, 5.5), 3.5, _pink);
    canvas.restore();
  }
}
