import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/silent_tunnel.dart';

/// 一道地面快跑可穿开的声膜；天台是不接触声膜的普通跳跃路线。
class SilentTunnelMembrane extends PositionComponent {
  SilentTunnelMembrane(this.floor)
    : super(
        position: Vector2(
          SilentTunnel.membrane * GameConstants.tileSize,
          floor,
        ),
        priority: -2,
      );

  final double floor;
  static const _depth = 264.0;
  static final _mint = Paint()..color = const Color(0xFFCBF7EE);
  static final _deep = Paint()
    ..color = const Color(0xBD3D5E73)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  static final _accent = Paint()
    ..color = const Color(0xFFA9EDF2)
    ..strokeWidth = 2.4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _mist = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -_depth),
      const Offset(0, 0),
      const [Color(0xE3EBFFFE), Color(0xAD7BC2CF), Color(0xC24F7D91)],
      const [0, .38, 1],
    );
  static final _shade = Paint()
    ..shader = Gradient.linear(
      const Offset(0, -272),
      const Offset(0, 0),
      const [Color(0x14263F57), Color(0x9B27374D), Color(0xE43C4E65)],
      const [0, .50, 1],
    );
  var _opened = false;
  bool get opened => _opened;

  Rect get wall =>
      Rect.fromLTRB(position.x + 4, floor - _depth, position.x + 28, floor);

  bool strike(Rect body, {required bool groundedSprint}) {
    if (opened || !groundedSprint || !wall.overlaps(body)) return false;
    _opened = true;
    return true;
  }

  @override
  void renderTree(Canvas canvas) {
    final view = CameraComponent.currentCamera?.visibleWorldRect;
    if (view != null &&
        (position.x < view.left - 480 || position.x > view.right + 440)) {
      return;
    }
    super.renderTree(canvas);
  }

  static final _roofRim = Paint()
    ..color = const Color(0xBD3D5E73)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  static final _roof = Paint()
    ..shader = Gradient.linear(
      Offset.zero,
      const Offset(0, 36),
      const [Color(0xFFF5FFFB), Color(0xFFA4D6D9), Color(0xFF648CA3)],
      const [0, .36, 1],
    );

  static void drawRoof(Canvas c, Size size) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 0, size.width - 2, size.height * .76),
      const Radius.circular(12),
    );
    c.drawRRect(body, _roof);
    c.drawRRect(body, _roofRim);
    c.drawLine(Offset(10, 5), Offset(size.width - 10, 5), _accent);
    for (var x = 21.0; x < size.width - 18; x += 48) {
      c.drawPath(
        Path()
          ..moveTo(x - 7, 12)
          ..quadraticBezierTo(x, 19, x + 7, 12)
          ..moveTo(x - 5, 17)
          ..quadraticBezierTo(x, 22, x + 5, 17),
        _accent,
      );
    }
  }

  @override
  void render(Canvas canvas) {
    final tunnel = Path()
      ..moveTo(-430, 0)
      ..lineTo(-430, -126)
      ..quadraticBezierTo(-342, -265, -242, -266)
      ..lineTo(344, -266)
      ..quadraticBezierTo(424, -254, 468, -129)
      ..lineTo(468, 0)
      ..close();
    canvas.drawPath(tunnel, _shade);
    for (var i = -4; i <= 4; i++) {
      final x = 92.0 * i;
      final arch = Path()
        ..moveTo(x - 21, -5)
        ..lineTo(x - 21, -77)
        ..quadraticBezierTo(x - 12, -126, x + 10, -141)
        ..quadraticBezierTo(x + 34, -121, x + 40, -77)
        ..lineTo(x + 40, -5);
      canvas.drawPath(arch, _deep);
      canvas.drawPath(arch.shift(const Offset(-1, -4)), _accent);
      canvas.drawCircle(Offset(x + 10, -144), 3.6, _mint);
    }
    for (final x in [-158.0, -105.0, -51.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, -12)
          ..lineTo(x + 10, -6)
          ..lineTo(x, 0),
        _accent,
      );
    }
    final beam = RRect.fromRectAndRadius(
      const Rect.fromLTRB(0, -_depth, 32, 0),
      const Radius.circular(13),
    );
    if (!opened) {
      canvas.drawRRect(beam, _mist);
      canvas.drawRRect(beam, _accent);
      for (var y = -_depth + 18; y < -9; y += 13) {
        canvas.drawPath(
          Path()
            ..moveTo(6, y)
            ..quadraticBezierTo(17, y + 9, 25, y),
          _accent,
        );
      }
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(0, -_depth)
          ..quadraticBezierTo(12, -196, 5, -77)
          ..quadraticBezierTo(4, -39, 1, -13)
          ..lineTo(13, 0)
          ..lineTo(0, 0)
          ..close(),
        _mist,
      );
      canvas.drawPath(
        Path()
          ..moveTo(29, -_depth + 8)
          ..lineTo(33, -31)
          ..lineTo(27, -7),
        _accent,
      );
      for (final (x, y, r) in [
        (41.0, -92.0, 3.1),
        (54.0, -100.0, 2.2),
        (65.0, -79.0, 2.0),
      ]) {
        canvas.drawCircle(Offset(x, y), r, _mint);
      }
    }
  }
}

/// 清楚区别可预判的巡地软糖、俯冲空泡和贴地陷阱的剪影。
abstract final class SilentTunnelCreature {
  static void draw(Canvas c, double w, double h, EnemyKind kind) {
    final air = kind == EnemyKind.swooper;
    final trap = kind == EnemyKind.trapper;
    c.save();
    c.scale(w / 42, h / 41);
    final rim = Paint()..color = const Color(0xFF447485);
    final body = Paint()
      ..shader = Gradient.linear(const Offset(6, 4), const Offset(35, 35), [
        const Color(0xFFF3FFF9),
        switch (kind) {
          EnemyKind.shell => const Color(0xFFD4CBD9),
          EnemyKind.trapper => const Color(0xFFBDBAF0),
          EnemyKind.roller => const Color(0xFF92C6E2),
          EnemyKind.bruiser => const Color(0xFFB1E3E0),
          _ => const Color(0xFF8DD7CE),
        },
      ]);
    if (air) {
      c.drawPath(
        Path()
          ..moveTo(18, 19)
          ..quadraticBezierTo(4, -3, 1, 8)
          ..quadraticBezierTo(-2, 22, 14, 27)
          ..close(),
        rim,
      );
      c.drawPath(
        Path()
          ..moveTo(24, 19)
          ..quadraticBezierTo(38, -4, 41, 7)
          ..quadraticBezierTo(45, 19, 28, 27)
          ..close(),
        rim,
      );
    } else {
      for (final x in [9.0, 31.0]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(x, 35), width: 15, height: 10),
          rim,
        );
      }
    }
    if (trap) {
      c.drawOval(const Rect.fromLTWH(0, 31, 42, 9), body);
    } else if (kind == EnemyKind.roller) {
      c.drawOval(const Rect.fromLTWH(1, 8, 40, 33), rim);
      for (final x in [5.0, 37.0]) {
        c.drawCircle(Offset(x, 24), 2.6, body);
      }
    }
    final oval = Rect.fromLTWH(6, trap ? 15 : 4, 30, trap ? 20 : 30);
    c.drawOval(oval.inflate(1.8), rim);
    c.drawOval(oval, body);
    if (kind == EnemyKind.shell || kind == EnemyKind.bruiser) {
      final ring = Paint()
        ..color = const Color(0x95578299)
        ..strokeWidth = 1.7
        ..style = PaintingStyle.stroke;
      c.drawArc(oval.deflate(2), 3.2, 2.97, false, ring);
      c.drawArc(oval.deflate(5), 3.3, 2.75, false, ring);
    }
    c.drawOval(
      Rect.fromLTWH(11, oval.top + 4, 13, 6),
      Paint()..color = const Color(0xF6FFFFFF),
    );
    for (final x in [16.0, 26.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 22), width: 3.6, height: 5.1),
        rim,
      );
    }
    c.drawArc(
      Rect.fromLTWH(18, 24, 6, 4),
      0,
      3.14,
      false,
      rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    c.restore();
  }
}
