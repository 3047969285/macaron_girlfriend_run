import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/canyon_mirror.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';

/// 实际朝向触发，不录轨迹，也没有逐个点亮的前置条件。
class CanyonMirrorGate extends PositionComponent {
  CanyonMirrorGate(double floor, this.deck)
    : super(
        position: Vector2(CanyonMirror.gate.$1 * _tile, floor),
        priority: 9,
      );
  static const _tile = GameConstants.tileSize;
  final StagePlatform deck;
  double _turn = 0;
  double _shine = 0;
  static final _ink = Paint()..color = const Color(0xb2345573);
  static final _pearl = Paint()..color = const Color(0xffe3fcf3);
  static final _glow = Paint()..color = const Color(0xffa3e0c6);
  static final _gold = Paint()..color = const Color(0xffffdca4);
  static final _line = Paint()
    ..color = const Color(0xb5f3faff)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round;
  static final _frame = RRect.fromRectAndRadius(
    const Rect.fromLTWH(28, -424, 120, 291),
    const Radius.circular(59),
  );
  bool look(Vector2 feet, {required bool facingRight, required bool grounded}) {
    if (deck.solid || facingRight || grounded) return false;
    final x = feet.x - position.x;
    final y = feet.y - position.y;
    if (x < 0 ||
        x >= (CanyonMirror.gate.$2 - CanyonMirror.gate.$1) * _tile ||
        y > -_tile * 3.4 ||
        y < -_tile * 9) {
      return false;
    }
    deck.solid = true;
    return true;
  }

  void reset() {
    deck.solid = false;
    _turn = 0;
  }

  @override
  void update(double dt) {
    _shine = (_shine + dt * 1.6) % (math.pi * 2);
    if (deck.solid) _turn = math.min(1, _turn + dt * 5);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(_frame, _ink);
    canvas.drawRRect(_frame, _line);
    for (final (x, y) in const [
      (54.0, -326.0),
      (125.0, -297.0),
      (57.0, -190.0),
      (114.0, -156.0),
    ]) {
      canvas.drawCircle(Offset(x, y), 2.3, _gold);
    }
    canvas.save();
    canvas.translate(88, -240);
    canvas.rotate(.04 * math.sin(_shine));
    final arrow = Path()
      ..moveTo(23, -17)
      ..lineTo(-22, -17)
      ..lineTo(-10, -28)
      ..moveTo(-22, -17)
      ..lineTo(-10, -6)
      ..moveTo(-8, 10)
      ..lineTo(25, 10)
      ..lineTo(14, 1)
      ..moveTo(25, 10)
      ..lineTo(14, 19);
    canvas.drawPath(arrow, _line);
    canvas.restore();
  }

  void drawSpan(Canvas canvas, Size size) {
    for (var x = 0.0; x < size.width; x += _tile) {
      final panel = RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 1, 0, _tile - 2, 6 + _turn * 13),
        const Radius.circular(6),
      );
      if (deck.solid) {
        canvas.drawRRect(panel, _glow);
        canvas.drawLine(Offset(x + 4, 1.5), Offset(x + _tile - 4, 1.5), _pearl);
      } else {
        canvas.drawRRect(panel, _line);
        canvas.drawCircle(Offset(x + _tile / 2, 9), 2, _gold);
      }
    }
  }

  static final _mask = Paint()..color = const Color(0xff30354f);
  static final _rose = Paint()..color = const Color(0xffffbbd6);
  static final _opal = Paint()
    ..shader = Gradient.linear(
      const Offset(-20, -39),
      const Offset(18, 0),
      const [Color(0xffdbfff2), Color(0xff83b0d1)],
    );
  static final _peach = Paint()
    ..shader = Gradient.linear(
      const Offset(-20, -39),
      const Offset(18, 0),
      const [Color(0xffffe3c0), Color(0xffcc7dab)],
    );
  static final _diamond = Path()
    ..moveTo(-23, -16)
    ..lineTo(-13, -29)
    ..lineTo(-4, -40)
    ..lineTo(15, -34)
    ..lineTo(22, -15)
    ..lineTo(12, -5)
    ..lineTo(-14, -4)
    ..close();

  static void drawGuard(
    Canvas canvas,
    Size size,
    EnemyKind kind,
    double step,
    bool warning,
    bool guarding,
  ) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44));
    final sway = math.sin(step / 8);
    final fill = warning ? _peach : (kind.index.isEven ? _opal : _rose);
    canvas.drawOval(const Rect.fromLTWH(-18, -7, 36, 7), _ink);
    canvas.translate(0, guarding ? 6 : sway * 1.9);
    switch (kind) {
      case EnemyKind.roller:
        canvas.drawCircle(const Offset(0, -21), 20, _mask);
        canvas.drawCircle(const Offset(0, -21), 18, fill);
        canvas.drawArc(
          const Rect.fromLTWH(-16, -36, 32, 29),
          step * .1,
          2.3,
          false,
          _line,
        );
      case EnemyKind.shell:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-21, -38, 42, 33),
            const Radius.circular(12),
          ),
          _mask,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-19, -36, 38, 29),
            const Radius.circular(10),
          ),
          fill,
        );
        canvas.drawArc(
          const Rect.fromLTWH(-12, -33, 24, 22),
          3.25,
          2.65,
          false,
          _line,
        );
      default:
        canvas.drawPath(_diamond, _mask);
        canvas.save();
        canvas.scale(.88, .93);
        canvas.drawPath(_diamond, fill);
        canvas.restore();
    }
    if (kind == EnemyKind.hopper) {
      canvas.drawOval(const Rect.fromLTWH(-12, -43, 6, 15), _gold);
      canvas.drawOval(const Rect.fromLTWH(6, -43, 6, 15), _rose);
    } else if (kind == EnemyKind.trapper) {
      canvas.drawCircle(const Offset(-18, -11), 4, _gold);
      canvas.drawCircle(const Offset(18, -11), 4, _opal);
    } else if (kind == EnemyKind.bruiser) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-20, -37, 12, 9),
          const Radius.circular(5),
        ),
        _gold,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(7, -37, 12, 9),
          const Radius.circular(5),
        ),
        _gold,
      );
    }
    for (final x in [-8.0, 7.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, -22),
          width: 4.6,
          height: warning ? 2.8 : 6.4,
        ),
        _mask,
      );
    }
    canvas.drawArc(
      const Rect.fromLTWH(-5, -22, 10, 11),
      .17,
      2.78,
      false,
      _line,
    );
    canvas.restore();
  }
}
