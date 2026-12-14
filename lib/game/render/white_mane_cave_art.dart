import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_mane_cave.dart';

/// 白鬃洞穴的色带和钟乳石只进入静态 Picture。白石标记真的在可落脚处，
/// 伙伴洞外的亮粉色晶面只是背景，不画成假平台。
abstract final class WhiteManeCaveArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xff392842);
  static final _cream = Paint()..color = const Color(0xffffe8d4);
  static final _blush = Paint()..color = const Color(0xfff494a9);
  static final _copper = Paint()..color = const Color(0xffc97483);
  static final _mint = Paint()..color = const Color(0xff83d6cc);
  static final _topaz = Paint()..color = const Color(0xfff7c977);
  static final _line = Paint()
    ..color = _ink.color
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static void drawCave(Canvas canvas, double floor, double extension) {
    canvas.save();
    canvas.translate(0, floor);

    // 洞壁从莓紫变成出口的杏金，最后露回草原原画。洞壁本身不参与物理。
    final edge = 102 * _tile;
    Path profile(double shift) => Path()
      ..moveTo(-extension, -floor)
      ..lineTo(edge + 760 + shift, -floor)
      ..lineTo(edge + 760 + shift, -500)
      ..cubicTo(
        edge + 552 + shift,
        -547,
        edge + 378 + shift,
        -394,
        edge + 304 + shift,
        -298,
      )
      ..cubicTo(
        edge + 204 + shift,
        -270,
        edge + 124 + shift,
        -166,
        edge + 71 + shift,
        -40,
      )
      ..lineTo(edge + 52 + shift, 0)
      ..lineTo(-extension, 0)
      ..close();
    final wall = Paint()
      ..shader = Gradient.linear(
        const Offset(0, -660),
        const Offset(0, 12),
        const [Color(0xff4e456d), Color(0xff453350), Color(0xff322b4b)],
        const [0, .53, 1],
      );
    canvas.drawPath(profile(25), Paint()..color = const Color(0xff80657b));
    canvas.drawPath(profile(1), wall);
    for (final (offset, opacity) in [(18.0, .28), (7.0, .16)]) {
      final trace = Path()
        ..moveTo(edge + 725 + offset, -494)
        ..cubicTo(
          edge + 518 + offset,
          -535,
          edge + 376 + offset,
          -390,
          edge + 300 + offset,
          -298,
        )
        ..cubicTo(
          edge + 197 + offset,
          -272,
          edge + 123 + offset,
          -167,
          edge + 69 + offset,
          -39,
        );
      canvas.drawPath(
        trace,
        Paint()
          ..color = const Color(0xfffbd79f).withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    // 远壁不是一张平色：不同深度的石层在蓝绿与红陶之间穿插。
    // 矿点比马蹄踪小一个数量级，且不摆在跳跃路线里。
    canvas.save();
    canvas.clipPath(profile(0));
    final rng = math.Random(511);
    final deep = Paint();
    for (var i = 0; i < 15; i++) {
      final x = i * 405.0 - 415;
      final width = 336 + rng.nextDouble() * 265;
      final upper = -588.0 + rng.nextDouble() * 169;
      final lower = -6.0 - rng.nextDouble() * 102;
      final cool = i % 3 != 1;
      deep.shader = Gradient.linear(
        Offset(x - 45, upper),
        Offset(x + width, lower),
        cool
            ? const [Color(0x106d9ebb), Color(0x938796b5), Color(0x07222647)]
            : const [Color(0x10b08c9e), Color(0x80a17798), Color(0x07222647)],
        const [0, .60, 1],
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 66, lower)
          ..cubicTo(
            x - 42,
            upper + 280,
            x + 34,
            upper + 176,
            x + width * .2,
            upper + 132,
          )
          ..quadraticBezierTo(
            x + width * .26,
            upper + 103,
            x + width * .36,
            upper,
          )
          ..quadraticBezierTo(
            x + width * .54,
            upper + 63,
            x + width * .68,
            upper + 156,
          )
          ..cubicTo(
            x + width * .73,
            upper + 229,
            x + width * .91,
            upper + 260,
            x + width,
            lower - 7,
          )
          ..close(),
        deep,
      );
      final vein = Paint()
        ..color = (cool ? const Color(0xff9abece) : const Color(0xffdd9eae))
            .withValues(alpha: .12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var v = 0; v < 4; v++) {
        final dx = 16.0 * v;
        final y = lower - 26.0 - 20 * v;
        canvas.drawPath(
          Path()
            ..moveTo(x + dx, y)
            ..cubicTo(
              x + width * .21,
              y - 78,
              x + width * .40,
              y - 44,
              x + width * .64,
              y - 124,
            )
            ..relativeQuadraticBezierTo(48, -17, 63, -23),
          vein,
        );
      }
      final grain = Paint()
        ..color = (cool ? const Color(0xffb3c8d7) : const Color(0xffecc2c9))
            .withValues(alpha: .38);
      for (var j = 0; j < 18; j++) {
        final center = Offset(
          x + rng.nextDouble() * width,
          upper + rng.nextDouble() * (lower - upper),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: 2.1 + 1.5 * rng.nextDouble(),
            height: 1.2 + 2.7 * rng.nextDouble(),
          ),
          grain,
        );
      }
    }
    canvas.restore();

    // 钟乳岩帘，尖端不会伸进可玩跳跃弧。在近地面画另一层矿纹保留空间感。
    final stratum = Paint()
      ..shader = Gradient.linear(
        const Offset(0, -612),
        const Offset(0, -171),
        const [Color(0x554e415f), Color(0x775f5176), Color(0x22594871)],
        const [0, .7, 1],
      );
    for (var i = 0; i < 18; i++) {
      final x = i * 338.0 - 580;
      final y = -518.0 - (i * 67 % 117);
      final h = 88.0 + i * 49 % 109;
      canvas.drawPath(
        Path()
          ..moveTo(x - 165, y - 180)
          ..lineTo(x + 148, y - 180)
          ..lineTo(x + 113, y + 22)
          ..quadraticBezierTo(x + 77, y + 110, x + 47, y + 45)
          ..quadraticBezierTo(x + 22, y + 13, x + 14, y + h)
          ..quadraticBezierTo(x + 6, y + h + 27, x - 8, y + h - 1)
          ..quadraticBezierTo(x - 46, y + 27, x - 94, y + 70)
          ..quadraticBezierTo(x - 160, y + 93, x - 151, y + 10)
          ..close(),
        stratum,
      );
      final ribbon = Path()
        ..moveTo(x - 159, -98)
        ..cubicTo(x - 36, -127, x + 19, -70, x + 164, -91);
      canvas.drawPath(
        ribbon,
        Paint()
          ..color = const Color(0x498d6c87)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }

    // 方解石像白鬃，浅色的尖端和扇形辉光从进洞到伙伴窝逐步抬高。
    for (final (col, height, scale, warm) in [
      (5, 0.0, .9, false),
      (17, .04, .7, true),
      (31, 0.0, 1.35, false),
      (
        WhiteManeCave.entry.start + 1,
        WhiteManeCave.entry.rise.toDouble(),
        1.10,
        true,
      ),
      (
        WhiteManeCave.ledge.start + 1,
        WhiteManeCave.ledge.rise.toDouble(),
        .84,
        false,
      ),
      (
        WhiteManeCave.ledge.end - 2,
        WhiteManeCave.ledge.rise.toDouble(),
        .84,
        false,
      ),
      (
        WhiteManeCave.buddyColumn + 2,
        WhiteManeCave.alcove.rise.toDouble(),
        1.28,
        true,
      ),
      (84, 5.0, .8, false),
      (92, 0.0, 1.28, false),
      (102, 0.0, 1.18, true),
    ]) {
      canvas.save();
      canvas.translate(col * _tile, -height * _tile);
      canvas.scale(scale);
      final glow = Paint()
        ..shader = Gradient.radial(
          const Offset(0, -40),
          124,
          warm
              ? const [Color(0x61f9af97), Color(0x00eab48d)]
              : const [Color(0x6167c4cf), Color(0x006dc2c5)],
        );
      canvas.drawCircle(const Offset(0, -40), 124, glow);
      final bed = Path()
        ..moveTo(-55, 0)
        ..lineTo(-46, -11)
        ..lineTo(-13, -17)
        ..lineTo(5, -14)
        ..lineTo(21, -19)
        ..lineTo(44, -12)
        ..lineTo(54, 0)
        ..close();
      canvas.drawPath(bed, Paint()..color = const Color(0xff77788f));
      canvas.drawPath(
        Path()
          ..moveTo(-55, 0)
          ..lineTo(-46, -11)
          ..lineTo(-13, -17)
          ..lineTo(2, -11)
          ..lineTo(21, -19)
          ..lineTo(29, -12)
          ..lineTo(14, -6)
          ..close(),
        Paint()..color = const Color(0xffaaa1ae),
      );
      for (final (x, lean, top, body) in [
        (-29.0, -.4, 51.0, const Color(0xff8b9ec8)),
        (4.0, .09, 86.0, const Color(0xffb4dae4)),
        (30.0, .52, 52.0, const Color(0xffd99cb3)),
      ]) {
        canvas.save();
        canvas.translate(x, 0);
        canvas.rotate(lean);
        canvas.drawPath(
          Path()
            ..moveTo(-13, -2)
            ..lineTo(-12, -top * .63)
            ..lineTo(-3, -top)
            ..lineTo(11, -top * .73)
            ..lineTo(12, -2)
            ..close(),
          Paint()..color = body,
        );
        canvas.drawPath(
          Path()
            ..moveTo(-8, -top * .62)
            ..lineTo(-3, -top)
            ..lineTo(2, -top * .70)
            ..lineTo(-1, -8)
            ..close(),
          Paint()..color = const Color(0x99fff2cf),
        );
        canvas.restore();
      }
      canvas.restore();
    }

    // 两个比例不同的蹄印：先向上见洞台，再在起跳边缘看到闪冲箭头。
    final routeInk = Paint()
      ..color = const Color(0xfffae4bd)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (final (col, y, rise) in [
      (WhiteManeCave.entry.start - 1, -36.0, -29.0),
      (WhiteManeCave.ledge.end, -WhiteManeCave.ledge.rise * _tile - 23, -19.0),
    ]) {
      canvas.save();
      canvas.translate(col * _tile, y);
      canvas.drawArc(
        const Rect.fromLTWH(-26, -31, 28, 34),
        -.35,
        math.pi + .70,
        false,
        routeInk,
      );
      canvas.drawPath(
        Path()
          ..moveTo(12, -12)
          ..lineTo(56, rise)
          ..lineTo(41, rise - 8)
          ..moveTo(56, rise)
          ..lineTo(50, rise + 13),
        routeInk,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 1 &&
      level == 1 &&
      (kind == EnemyKind.swooper ||
          kind == EnemyKind.shell ||
          kind == EnemyKind.trapper);

  static final _wing = Path()
    ..moveTo(-5, -10)
    ..quadraticBezierTo(-15, -27, -24, -12)
    ..quadraticBezierTo(-17, -11, -17, -5)
    ..quadraticBezierTo(-9, -7, -5, 2)
    ..close();
  static final _sugar = Paint()
    ..shader = Gradient.linear(
      const Offset(-12, -31),
      const Offset(18, -9),
      const [Color(0xfff9e0ec), Color(0xffbf9bcf), Color(0xff6c7aa7)],
      const [0, .52, 1],
    );

  /// 象牙蝠、甜霜虫、双珠晶甲使用同一个命中框和原有预警。
  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double phase,
    required bool warning,
    required bool guarding,
    required int hp,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final stride = math.sin(phase);
    if (kind == EnemyKind.swooper) {
      canvas.translate(0, -16 + stride * 1.1);
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.scale(side, 1);
        canvas.rotate(warning ? -.55 : stride * .36);
        canvas.drawPath(_wing, warning ? _blush : _mint);
        canvas.drawPath(_wing, _line);
        canvas.restore();
      }
      for (final x in [-7.0, 7.0]) {
        canvas.drawOval(Rect.fromLTWH(x - 4, -25, 8, 15), _ink);
        canvas.drawOval(Rect.fromLTWH(x - 2, -22, 4, 9), _blush);
      }
      canvas.drawOval(const Rect.fromLTWH(-16, -18, 32, 31), _ink);
      canvas.drawOval(const Rect.fromLTWH(-13, -15, 26, 25), _cream);
    } else if (kind == EnemyKind.trapper) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromLTWH(side * (12 + stride * 3) - 5, -9, 11, 9),
          _ink,
        );
      }
      canvas.drawOval(const Rect.fromLTWH(-19, -30, 38, 25), _ink);
      canvas.drawOval(
        const Rect.fromLTWH(-17, -28, 34, 21),
        warning ? _blush : _copper,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-17, -23)
          ..lineTo(-10, -38)
          ..lineTo(-2, -42)
          ..lineTo(13, -33)
          ..lineTo(17, -19)
          ..quadraticBezierTo(12, -16, 9, -22)
          ..quadraticBezierTo(2, -14, -3, -23)
          ..quadraticBezierTo(-12, -17, -17, -23)
          ..close(),
        _sugar,
      );
      canvas.translate(0, -16);
    } else {
      canvas.drawOval(const Rect.fromLTWH(-20, -28, 40, 26), _ink);
      canvas.drawOval(
        const Rect.fromLTWH(-18, -26, 36, 21),
        guarding ? _copper : _cream,
      );
      canvas.save();
      canvas.translate(stride * 1.7, guarding ? 2 : 0);
      canvas.drawPath(
        Path()
          ..moveTo(-19, -22)
          ..lineTo(-13, -39)
          ..lineTo(5, -43)
          ..lineTo(18, -36)
          ..lineTo(22, -20)
          ..lineTo(13, -15)
          ..close(),
        warning ? _blush : _sugar,
      );
      for (final x in [if (hp > 1) -7.0, 8.0]) {
        canvas.drawCircle(Offset(x, -30), 4.0, _ink);
        canvas.drawCircle(Offset(x, -30), 2.8, _topaz);
      }
      canvas.restore();
      canvas.translate(0, -11);
    }
    if (!guarding) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(Rect.fromLTWH(side * 5.5 - 2, -3.5, 3.8, 5.6), _ink);
        canvas.drawOval(Rect.fromLTWH(side * 8 - 2.1, 1, 4.2, 2.2), _blush);
      }
      canvas.drawArc(
        const Rect.fromLTWH(-2.8, 1, 5.6, 5),
        0,
        math.pi,
        false,
        _line,
      );
    }
    canvas.restore();
  }
}
