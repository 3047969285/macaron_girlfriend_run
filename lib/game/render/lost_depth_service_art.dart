import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_depth_service.dart';

/// 地图标线和舷标只指向真实检修台，不把背景误画成可踩面。
abstract final class LostDepthServiceArt {
  static const _tile = GameConstants.tileSize;
  static final _brick = Paint()..color = const Color(0xC52A4659);
  static final _metal = Paint()..color = const Color(0xE070A3AD);
  static final _stain = Paint()..color = const Color(0x6188B0BE);
  static final _yellow = Paint()..color = const Color(0xFFF3D5A8);
  static final _copper = Paint()..color = const Color(0xFFC58B85);
  static final _stroke = Paint()
    ..color = const Color(0xC7B7DCD6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  static final _solidLine = Paint()
    ..color = const Color(0xDDF4D7A5)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 3;

  static void draw(Canvas canvas) {
    // 首层的退潮刻度插在走道后方，不影响往下看到原接台。
    final first = Offset(10 * _tile, 6 * _tile);
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(first.dx - 39, first.dy - 126, 292, 133),
      const Radius.circular(21),
    );
    canvas.drawRRect(frame, _brick);
    canvas.drawRRect(frame.deflate(5), _stroke);
    final tracks = Path()
      ..moveTo(first.dx + 18, first.dy - 112)
      ..lineTo(first.dx + 233, first.dy - 20)
      ..moveTo(first.dx + 4, first.dy - 100)
      ..lineTo(first.dx + 224, first.dy - 3);
    canvas.drawPath(tracks, _stroke);
    for (var i = 0; i < 7; i++) {
      final x = first.dx + 14 + i * 32.0;
      final y = first.dy - 105 + i * 13.5;
      canvas.drawLine(Offset(x - 3, y + 17), Offset(x + 15, y - 5), _solidLine);
    }
    _gauge(canvas, Offset(25.5 * _tile, 6.0 * _tile - 8), 1.1);
    _gauge(canvas, Offset(32.8 * _tile, 11.0 * _tile - 4), .83);
    _arc(
      canvas,
      const Offset(28.8 * _tile, 6 * _tile - 10),
      const Offset(33.45 * _tile, 11 * _tile - 22),
      18,
    );

    const throat = LostDepthService.throat;
    const basin = LostDepthService.catcher;
    final left = throat.left * _tile;
    final height = LostDepthService.upperRow * _tile;
    final bottomY = LostDepthService.catchRow * _tile;
    _gauge(canvas, Offset(left + 32, height - 1), .90);
    _arc(
      canvas,
      Offset(43.3 * _tile, height - 12),
      Offset((throat.left + .9) * _tile, height - 10),
      107,
    );
    _arc(
      canvas,
      Offset((throat.right - .22) * _tile, height - 6),
      Offset((basin.left + 1.5) * _tile, bottomY - 22),
      20,
    );
    final platform = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        basin.left * _tile,
        bottomY + 27,
        basin.right * _tile,
        bottomY + 75,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(platform, _brick);
    canvas.drawRRect(platform.deflate(6), _stroke);
    for (var col = basin.left + 1; col < basin.right; col++) {
      final x = col * _tile;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, bottomY + 51), width: 23, height: 10),
        _metal,
      );
    }
    _gauge(canvas, Offset((basin.right - .42) * _tile, bottomY - 2), .73);
  }

  static void _gauge(Canvas canvas, Offset foot, double scale) {
    canvas.save();
    canvas.translate(foot.dx, foot.dy);
    canvas.scale(scale);
    final mast = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -114, 23, 116),
      const Radius.circular(6),
    );
    canvas.drawRRect(mast, _brick);
    canvas.drawRRect(mast.deflate(2), _stroke);
    for (var y = -104.0; y < -14; y += 12) {
      canvas.drawLine(Offset(-3, y), Offset(5, y), _solidLine);
    }
    canvas.drawPath(
      Path()
        ..moveTo(11, -113)
        ..lineTo(55, -113)
        ..lineTo(66, -102)
        ..lineTo(58, -85)
        ..lineTo(11, -85)
        ..close(),
      _metal,
    );
    canvas.drawCircle(const Offset(47, -98), 6.6, _copper);
    canvas.drawCircle(const Offset(47, -98), 3.1, _yellow);
    canvas.restore();
  }

  static void _arc(Canvas canvas, Offset a, Offset b, double lift) {
    final control = Offset((a.dx + b.dx) / 2, a.dy - lift);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
    canvas.drawPath(path, _solidLine);
    final tip = (b - control).direction;
    canvas.save();
    canvas.translate(b.dx, b.dy);
    canvas.rotate(tip);
    canvas.drawPath(
      Path()
        ..moveTo(-12, -6)
        ..lineTo(0, 0)
        ..lineTo(-12, 6),
      _solidLine,
    );
    canvas.restore();
    canvas.drawCircle(b, 10.5, _stain);
  }
}
