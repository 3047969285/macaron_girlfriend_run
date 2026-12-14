import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/quiet_cloud.dart';

/// 屏息浮岛的种子先缩成一团，花弹击中后才张开。绘制本身不参与判定。
class QuietCloudBud extends PositionComponent {
  QuietCloudBud(Vector2 at)
    : super(
        position: at,
        size: Vector2(68, 66),
        anchor: Anchor.center,
        priority: 23,
      );

  final _rays = Paint()
    ..color = const Color(0xffd8ffdf)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2;
  bool _bloomed = false;
  double _clock = 0;
  bool get bloomed => _bloomed;
  Rect get hitbox => Rect.fromCenter(
    center: Offset(position.x, position.y),
    width: 52,
    height: 50,
  );

  bool bloomAgainst(Rect petal) {
    if (_bloomed || !hitbox.overlaps(petal)) return false;
    _bloomed = true;
    _clock = 0;
    return true;
  }

  @override
  void update(double dt) => _clock = (_clock + dt).clamp(0.0, 20.0);

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    final pulse = 1 + .035 * math.sin(_clock * 5);
    canvas.scale(pulse);
    canvas.drawCircle(Offset.zero, 48, QuietCloudArt._glow);
    canvas.drawOval(
      const Rect.fromLTRB(-19, -18, 19, 20),
      QuietCloudArt._shell,
    );
    if (_bloomed) {
      final r = 18 + 12 * (_clock * 2).clamp(0.0, 1.0);
      for (var i = 0; i < 9; i++) {
        final a = math.pi * 2 / 9 * i;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(dir * (r - 6), dir * r, _rays);
        canvas.drawCircle(dir * (r + 3), 2, QuietCloudArt._cream);
      }
    } else {
      for (var i = -2; i <= 2; i++) {
        canvas.save();
        canvas.rotate(i * .27);
        canvas.drawPath(QuietCloudArt._puff, QuietCloudArt._dusk);
        canvas.restore();
      }
    }
    canvas.drawCircle(const Offset(-6, -1), 2, QuietCloudArt._ink);
    canvas.drawCircle(const Offset(6, -1), 2, QuietCloudArt._ink);
    canvas.drawArc(
      const Rect.fromLTRB(-5, 1, 5, 8),
      .20,
      2.73,
      false,
      QuietCloudArt._detail,
    );
    canvas.restore();
  }
}

abstract final class QuietCloudArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xff404065);
  static final _cream = Paint()..color = const Color(0xffeefff1);
  static final _dusk = Paint()..color = const Color(0xc0bdb5e9);
  static final _mint = Paint()..color = const Color(0xff88c9bd);
  static final _detail = Paint()
    ..color = const Color(0xc9555b8f)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _trail = Paint()
    ..color = const Color(0x9df4e7d2)
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _glow = Paint()
    ..shader = const RadialGradient(
      colors: [Color(0xbdf4ffd7), Color(0x3ee0fed0), Color(0x006fc9cb)],
      stops: [0, .49, 1],
    ).createShader(const Rect.fromLTWH(-48, -48, 96, 96));
  static final _shell = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.34, -.35),
      colors: [Color(0xfffffaeb), Color(0xffc8e8cc), Color(0xff8799bd)],
      stops: [0, .53, 1],
    ).createShader(const Rect.fromLTWH(-18, -18, 36, 37));
  static final _cloud = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xfff4fff2),
        Color(0xd3bbddde),
        Color(0x8fa3a7db),
        Color(0x009392cd),
      ],
      stops: [0, .31, .64, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 10, 52));
  static final _puff = Path()
    ..moveTo(0, -11)
    ..quadraticBezierTo(-11, -16, -7, -22)
    ..quadraticBezierTo(-3, -31, 1, -22)
    ..quadraticBezierTo(11, -17, 0, -11);

  /// 背景提示只录一次。丝线由地面跳到实物，不是跨屏的瞄准辅助。
  static void drawSky(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    for (final (column, y, scale) in const [
      (12.4, -.80, .94),
      (47.4, -.61, .76),
      (51.6, -1.5, 1.02),
      (65.0, -2.7, .84),
      (75.3, -7.82, 1.13),
      (86.6, -7.56, .93),
      (95.1, -3.54, .8),
      (137.5, -1.24, .94),
      (172.8, -4.4, .75),
      (222.8, -4.0, 1.16),
      (225.8, -.9, .86),
    ]) {
      canvas.save();
      canvas.translate(column * _tile, y * _tile);
      canvas.scale(scale);
      canvas.drawPath(_puff, _dusk);
      canvas.drawPath(
        Path()
          ..moveTo(0, -11)
          ..quadraticBezierTo(9, -3, 3, 7)
          ..quadraticBezierTo(-2, 10, 3, 16),
        _trail,
      );
      canvas.drawOval(const Rect.fromLTWH(-3, 6, 7, 10), _mint);
      canvas.restore();
    }
    for (var i = 0; i < 13; i++) {
      final t = i / 13;
      final x = (53 + 10 * t) * _tile;
      final y =
          -_tile *
          (.45 + (QuietCloud.seedRise - .6) * math.sin(t * math.pi / 2));
      canvas.drawCircle(
        Offset(x, y),
        i % 3 == 0 ? 2.9 : 1.6,
        i % 3 == 0 ? _cream : _dusk,
      );
    }
    for (var i = 0; i < 6; i++) {
      final x = (QuietCloud.springColumn + .5 + i * .8) * _tile;
      final y = -_tile * (2.5 + i * .69);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: 16, height: 10),
        3.84,
        1.74,
        false,
        _trail,
      );
    }
    canvas.restore();
  }

  static void drawIsland(Canvas canvas, Size size) {
    final w = size.width;
    final edge = Path()
      ..moveTo(0, 5)
      ..quadraticBezierTo(0, .5, 13, .5)
      ..lineTo(w - 14, .5)
      ..quadraticBezierTo(w, 1, w, 8);
    for (var x = w; x > 0; x -= 29) {
      final b = math.max(0.0, x - 29);
      edge.quadraticBezierTo((x + b) * .5, 44 + math.sin(x / 22) * 10, b, 24);
    }
    edge.close();
    canvas.drawPath(edge, _cloud);
    canvas.drawLine(const Offset(12, 2), Offset(w - 12, 2), _trail);
    for (var x = 26.0; x < w - 12; x += 55) {
      canvas.drawCircle(Offset(x, 12), 2.5, _cream);
      canvas.drawCircle(Offset(x + 11, 18), 1.7, _dusk);
    }
  }

  static void drawMouse(
    Canvas canvas,
    Size hitSize,
    double distance,
    bool warning,
  ) {
    final stride = math.sin(distance / 7);
    canvas.save();
    canvas.translate(0, -hitSize.height * .46);
    canvas.scale(hitSize.width / 45, hitSize.height / 42);
    canvas.drawOval(const Rect.fromLTRB(-19, -9, 19, 15), _shell);
    for (final side in [-1.0, 1.0]) {
      final x = side * 10;
      canvas.drawCircle(Offset(x, -10), 6.2, warning ? _mint : _dusk);
      canvas.drawCircle(Offset(x * .5, 1), 1.8, _ink);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + side * stride * 3, 11 + stride * side),
          width: 9,
          height: 5,
        ),
        _cream,
      );
    }
    canvas.drawArc(const Rect.fromLTRB(-4, 3, 4, 9), .23, 2.57, false, _detail);
    canvas.restore();
  }
}
