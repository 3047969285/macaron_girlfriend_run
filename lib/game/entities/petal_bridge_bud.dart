import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/petal_bridge.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 只有向上撞到花荚才能放下花瓣；没有重复时钟或触发时的角色位移。
class PetalBridgeBud extends PositionComponent {
  PetalBridgeBud(double floor)
    : super(
        position: Vector2(
          (PetalBridge.bud.$1 + .5) * _tile,
          floor - (PetalBridge.bud.$2 + 1) * _tile,
        ),
        priority: 9,
      );

  static const _tile = GameConstants.tileSize;
  final _leafs = <StagePlatform>[];
  double _fall = 0;
  bool opened = false;
  static final _pink = Paint()..color = const Color(0xfff0b9c7);
  static final _shade = Paint()..color = const Color(0xff91678e);
  static final _green = Paint()
    ..color = const Color(0xffb6d3b1)
    ..strokeWidth = 4;
  static final _white = Paint()..color = const Color(0xfffee8df);
  static final _outline = Paint()
    ..color = const Color(0xdffff1ec)
    ..strokeWidth = 1.5
    ..style = PaintingStyle.stroke;
  static final _bud = Path()
    ..moveTo(0, 12)
    ..cubicTo(-25, -1, -25, -16, -12, -22)
    ..quadraticBezierTo(0, -21, 0, -15)
    ..quadraticBezierTo(0, -21, 12, -22)
    ..cubicTo(25, -16, 25, -1, 0, 12)
    ..close();

  void addLeaf(StagePlatform leaf) {
    leaf.solid = false;
    _leafs.add(leaf);
  }

  bool tap(Rect body, bool rising) {
    if (opened ||
        !rising ||
        !Rect.fromCenter(
          center: Offset(position.x, position.y + 29),
          width: 45,
          height: 32,
        ).overlaps(body)) {
      return false;
    }
    opened = true;
    return true;
  }

  @override
  void update(double dt) {
    if (!opened || _fall == 1) return;
    _fall = math.min(1, _fall + dt * 3.8);
    if (_fall == 1) {
      for (final leaf in _leafs) {
        leaf.solid = true;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawLine(const Offset(0, -38), const Offset(0, 5), _green);
    canvas.save();
    canvas.translate(0, 24);
    if (opened) {
      canvas.scale(1.15, .51);
    }
    canvas.drawPath(_bud, _shade);
    canvas.scale(.9, .9);
    canvas.drawPath(_bud, opened ? _green : _pink);
    canvas.drawPath(_bud, _outline);
    canvas.drawCircle(const Offset(0, -2), 3, _white);
    canvas.restore();
  }

  void drawLeaf(Canvas canvas, Size size, double originX) {
    if (!opened) {
      for (var x = 0.0; x < size.width; x += _tile) {
        canvas.drawCircle(Offset(x + _tile / 2, 6), 2.6, _white);
      }
      return;
    }
    canvas.save();
    canvas.translate(
      (position.x - originX - size.width / 2) * (1 - _fall),
      -76 * (1 - _fall) * (1 - _fall),
    );
    for (var x = 0.0; x < size.width; x += _tile) {
      final petal = Path()
        ..moveTo(x + 1, 8)
        ..quadraticBezierTo(x + 10, -6, x + _tile - 1, 1)
        ..quadraticBezierTo(x + _tile - 11, 22, x + 1, 8)
        ..close();
      canvas.drawPath(petal, _pink);
      canvas.drawPath(petal, _outline);
      canvas.drawLine(Offset(x + 12, 8), Offset(x + 34, 4), _white);
    }
    canvas.restore();
  }

  static final _ink = Paint()..color = const Color(0xff392a4d);
  static final _petalTint = Paint()
    ..shader = Gradient.linear(
      const Offset(-21, -43),
      const Offset(22, 2),
      const [Color(0xffffdddc), Color(0xffa77cab)],
    );
  static final _wing = Path()
    ..moveTo(-20, -10)
    ..quadraticBezierTo(-28, -31, -15, -40)
    ..quadraticBezierTo(-5, -33, 0, -21)
    ..quadraticBezierTo(13, -48, 22, -29)
    ..quadraticBezierTo(26, -10, 12, -4)
    ..quadraticBezierTo(0, 1, -20, -10)
    ..close();

  static void drawGuest(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    double travel,
    bool warning,
    bool defending,
  ) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44));
    final sway = math.sin(travel / 7);
    canvas.drawOval(const Rect.fromLTWH(-16, -7, 32, 7), _shade);
    canvas.translate(0, defending ? 6 : sway * 1.6);
    final fill = warning
        ? _white
        : kind.index.isEven
        ? _green
        : _petalTint;
    if (kind == EnemyKind.roller) {
      canvas.drawCircle(const Offset(0, -21), 20, _ink);
      canvas.drawCircle(const Offset(0, -21), 18, fill);
      canvas.drawArc(
        const Rect.fromLTWH(-15, -36, 30, 29),
        travel * .1,
        2.45,
        false,
        _outline,
      );
    } else {
      canvas.drawPath(_wing, _ink);
      canvas.save();
      canvas.scale(.88, .93);
      canvas.drawPath(_wing, fill);
      canvas.restore();
    }
    if (kind == EnemyKind.shell) {
      canvas.drawArc(
        const Rect.fromLTWH(-19, -31, 38, 18),
        3.28,
        2.79,
        false,
        _outline,
      );
    } else if (kind == EnemyKind.hopper) {
      canvas.drawOval(const Rect.fromLTWH(-9, -43, 6, 15), _white);
      canvas.drawOval(const Rect.fromLTWH(4, -43, 6, 15), _pink);
    } else if (kind == EnemyKind.trapper) {
      canvas.drawCircle(const Offset(-19, -12), 4, _pink);
      canvas.drawCircle(const Offset(18, -9), 4, _green);
    }
    for (final x in [-7.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -20),
          width: 4.3,
          height: warning ? 2.7 : 6.6,
        ),
        _ink,
      );
    }
    canvas.drawArc(
      const Rect.fromLTWH(-5, -20, 10, 10),
      .15,
      2.85,
      false,
      _outline,
    );
    canvas.restore();
  }
}
