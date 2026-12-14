import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 玻璃温室由地形层整段缓存，怪物沿用现有巡逻速度和伤害轮廓。
abstract final class DawnSunArt {
  static const _tile = GameConstants.tileSize;
  static const _amber = Color(0xfff2bf7a);
  static const _bone = Color(0xffffefdb);
  static const _sill = Color(0xa6aa6f81);
  static const _ink = Color(0xff553643);
  static const _green = Color(0xff608d7a);
  static final _body = Paint();
  static final _detail = Paint()..strokeCap = StrokeCap.round;

  static void drawConservatory(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final fill = Paint();
    final line = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final (index, (column, lineHeight)) in DawnSunCourse.mirrors.indexed) {
      canvas.save();
      canvas.translate(column * _tile, 0);
      final span = const [275.0, 310.0, 255.0][index];
      final roof = -lineHeight - 105;
      final eave = roof + 74;
      final glass = Path()
        ..moveTo(-span, -7)
        ..lineTo(-span, eave + 7)
        ..quadraticBezierTo(-span * .58, eave - 18, -span * .14, roof + 7)
        ..quadraticBezierTo(0, roof - 11, span * .14, roof + 7)
        ..quadraticBezierTo(span * .58, eave - 18, span, eave + 7)
        ..lineTo(span, -7)
        ..close();
      canvas.drawPath(
        glass,
        fill
          ..shader = Gradient.linear(
            Offset(-span, roof),
            Offset(span * .60, 0),
            const [Color(0x9dfadfb8), Color(0x89d8e1c9), Color(0x28f1eee4)],
            const [0, .60, 1],
          ),
      );
      fill.shader = null;
      canvas.drawPath(
        glass,
        line
          ..color = _sill
          ..strokeWidth = 6,
      );

      for (final fraction in [-.72, -.39, .39, .72]) {
        final x = span * fraction;
        final y = roof + 74 * math.pow(fraction.abs(), 1.11);
        canvas.drawLine(
          Offset(x, y),
          Offset(x, -9),
          line
            ..color = const Color(0x94f7e5c9)
            ..strokeWidth = 4,
        );
        canvas.drawLine(
          Offset(x + 4, y + 1),
          Offset(x + 4, -12),
          line
            ..color = const Color(0x44774e60)
            ..strokeWidth = 1.7,
        );
        canvas.drawLine(
          Offset(x + 12, -65),
          Offset(x + 52, -140),
          line
            ..color = const Color(0x60fff7e9)
            ..strokeWidth = 2.6,
        );
      }
      canvas.drawLine(
        Offset(-span, eave + 35),
        Offset(span, eave + 35),
        line
          ..color = _sill
          ..strokeWidth = 4,
      );
      canvas.drawLine(
        Offset(-span, -46),
        Offset(span, -46),
        line
          ..color = const Color(0x81f9af98)
          ..strokeWidth = 5,
      );

      // 铜线贯通上方的镜架，不能拿装饰玻璃误判成挡路的平台。
      for (final dir in [-1, 1]) {
        final x = dir * (DawnSunCourse.mirrorHalfWidth + 6);
        final wire = Path()
          ..moveTo(dir * 122, eave + 15)
          ..quadraticBezierTo(dir * 88, eave + 7, x, -lineHeight - 78);
        canvas.drawPath(
          wire,
          line
            ..color = const Color(0xb7a97772)
            ..strokeWidth = 3,
        );
      }
      // 在落地层用三角给出起跳位置；三座花房的镜线有不同高度。
      for (var i = 0; i < 3; i++) {
        final x = -122.0 + i * 16;
        final fleck = Path()
          ..moveTo(x - 6, -7)
          ..lineTo(x, -14)
          ..lineTo(x + 6, -7);
        canvas.drawPath(
          fleck,
          line
            ..color = const Color(0xebf4b158)
            ..strokeWidth = 3.0,
        );
      }
      canvas.restore();
    }

    for (final (i, c) in [
      8,
      16,
      34,
      54,
      66,
      72,
      82,
      97,
      113,
      129,
      150,
      169,
      175,
      199,
      225,
      241,
      258,
    ].indexed) {
      final x = c * _tile;
      final width = 60.0 + (i % 3) * 16;
      final tray = RRect.fromLTRBR(
        x - width / 2,
        -18,
        x + width / 2,
        -3,
        const Radius.circular(5),
      );
      canvas.drawRRect(tray, fill..color = const Color(0xbd9d6a76));
      canvas.drawLine(
        Offset(x - width / 2 + 5, -17),
        Offset(x + width / 2 - 5, -17),
        line
          ..color = const Color(0xaaf8d0a9)
          ..strokeWidth = 3,
      );
      for (var d = -2; d <= 2; d++) {
        final stemX = x + 13 * d;
        final h = 18.0 + (i * d + 22).abs() % 4 * 6;
        final petal = Offset(stemX + d * 3, -h - 16);
        canvas.drawPath(
          Path()
            ..moveTo(stemX, -18)
            ..quadraticBezierTo(stemX - 7, -h, petal.dx, petal.dy),
          line
            ..color = const Color(0xac6b9f88)
            ..strokeWidth = 2.8,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(stemX + 4, -19 - h * .42),
            width: 13,
            height: 6,
          ),
          fill..color = const Color(0x9c72af93),
        );
        for (var k = 0; k < 5; k++) {
          final theta = k * math.pi * 2 / 5;
          canvas.drawCircle(
            petal + Offset(5.2 * math.cos(theta), 5.2 * math.sin(theta)),
            d.isEven ? 4.2 : 3.1,
            fill
              ..color = d.isEven
                  ? const Color(0xc6e99b9e)
                  : const Color(0xc9ffc886),
          );
        }
        canvas.drawCircle(petal, 2.8, fill..color = _bone);
      }
    }

    // 跳过苗圃后，花房变成敞开的晨光步道。小旗只做背景层，不会挡住落脚。
    for (final (c, n) in [(108, 12), (151, 8), (196, 13), (230, 10)]) {
      final start = c * _tile;
      final width = n * _tile;
      for (final x in [start, start + width]) {
        canvas.drawLine(
          Offset(x, -5),
          Offset(x, -127),
          line
            ..color = const Color(0xa2ac7882)
            ..strokeWidth = 5,
        );
        canvas.drawCircle(Offset(x, -127), 5, fill..color = _amber);
      }
      canvas.drawPath(
        Path()
          ..moveTo(start, -123)
          ..quadraticBezierTo(start + width / 2, -56, start + width, -123),
        line
          ..color = const Color(0xb3d2a086)
          ..strokeWidth = 2.2,
      );
      for (var j = 1; j <= 6; j++) {
        final t = j / 7;
        final x = start + width * t;
        final y = -123 + 134 * t * (1 - t);
        final pennant = Path()
          ..moveTo(x - 8, y)
          ..lineTo(x + 8, y + 1)
          ..lineTo(x + 1, y + 21)
          ..close();
        canvas.drawPath(
          pennant,
          fill
            ..color = j.isEven
                ? const Color(0xbd88b7a3)
                : const Color(0xbcebab9f),
        );
      }
    }
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 4 &&
      level == 3 &&
      (kind == EnemyKind.walker ||
          kind == EnemyKind.swooper ||
          kind == EnemyKind.hopper ||
          kind == EnemyKind.trapper ||
          kind == EnemyKind.bruiser);

  /// 落地甲虫、卷花蜜饼、晨蝶、茶壶与托盘守卫，剪影区分原有威胁。
  static void drawEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double phase,
    required double distance,
    required bool warned,
    required int hp,
  }) {
    final w = hitSize.width;
    final h = hitSize.height;
    final faceY = h * -.51;
    final tint = switch (kind) {
      EnemyKind.walker => const Color(0xffdc8789),
      EnemyKind.swooper => const Color(0xffc397c8),
      EnemyKind.hopper => const Color(0xffefbe77),
      EnemyKind.trapper => const Color(0xff91bda3),
      _ => const Color(0xffd97f9b),
    };
    final stroke = _detail
      ..color = _ink
      ..strokeWidth = 1.8;
    if (kind == EnemyKind.swooper) {
      final flutter = .84 + .11 * math.sin(phase * 4.8);
      for (final sign in [-1, 1]) {
        canvas.save();
        canvas.scale(sign * flutter, 1);
        canvas.drawPath(
          Path()
            ..moveTo(1, -h * .18)
            ..cubicTo(w * .44, -h * .05, w * .48, -h * .90, w * .32, -h * .90)
            ..quadraticBezierTo(w * .14, -h * .96, 1, -h * .48)
            ..close(),
          _body..color = _ink,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * .27, -h * .54),
            width: w * .24,
            height: h * .41,
          ),
          _body..color = tint,
        );
        canvas.drawCircle(
          Offset(w * .29, -h * .61),
          w * .067,
          _body..color = _bone,
        );
        canvas.restore();
      }
    } else {
      for (final side in [-1, 1]) {
        final foot = Offset(
          side * w * .26,
          -2.7 - (1 + math.sin(distance / 4 + side)) * 1.3,
        );
        canvas.drawOval(
          Rect.fromCenter(center: foot, width: w * .27, height: 6),
          _body..color = _ink,
        );
      }
    }
    final rect = Rect.fromCenter(
      center: Offset(0, -h * .48),
      width: w * (kind == EnemyKind.swooper ? .50 : .84),
      height: h * .84,
    );
    final shell = RRect.fromRectAndRadius(rect, Radius.circular(w * .24));
    canvas.drawRRect(shell, _body..color = _ink);
    canvas.drawRRect(shell.deflate(2), _body..color = tint);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-w * .13, -h * .75),
        width: w * .24,
        height: h * .09,
      ),
      _body..color = _bone,
    );

    switch (kind) {
      case EnemyKind.walker:
        canvas.drawLine(
          Offset(-w * .28, faceY - h * .10),
          Offset(-w * .30, faceY + h * .16),
          stroke,
        );
        canvas.drawCircle(
          Offset(-w * .20, faceY + h * .20),
          w * .052,
          _body..color = _bone,
        );
      case EnemyKind.swooper:
        for (final dir in [-1, 1]) {
          canvas.drawLine(
            Offset(dir * w * .07, -h * .80),
            Offset(dir * w * .15, -h * .97),
            stroke,
          );
          canvas.drawCircle(
            Offset(dir * w * .15, -h * .97),
            2,
            _body..color = _amber,
          );
        }
      case EnemyKind.hopper:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -h * .84),
            width: w * .49,
            height: h * .17,
          ),
          _body..color = _green,
        );
        canvas.drawCircle(
          Offset(w * .15, -h * .89),
          w * .075,
          _body..color = _bone,
        );
      case EnemyKind.trapper:
        final spout = Path()
          ..moveTo(w * .24, faceY + 7)
          ..lineTo(w * .46, faceY - 7)
          ..lineTo(w * .46, faceY - 2)
          ..lineTo(w * .32, faceY + 11)
          ..close();
        canvas.drawPath(spout, _body..color = _green);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -h * .86),
            width: w * .57,
            height: h * .18,
          ),
          _body..color = _green,
        );
        canvas.drawCircle(Offset(0, -h * .94), 3, _body..color = _amber);
      case EnemyKind.bruiser:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, -h * .25),
              width: w * .93,
              height: h * .23,
            ),
            const Radius.circular(4),
          ),
          _body..color = hp > 1 ? const Color(0xff885161) : tint,
        );
        for (var i = 0; i < hp; i++) {
          canvas.drawCircle(
            Offset((i - .5) * w * .22, -h * .24),
            2.4,
            _body..color = _amber,
          );
        }
      default:
        break;
    }
    for (final side in [-1, 1]) {
      final eye = Offset(side * w * .12, faceY);
      canvas.drawOval(
        Rect.fromCenter(center: eye, width: 3.6, height: warned ? 3.2 : 4.7),
        _body..color = _ink,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: eye + Offset(side * 3.4, 5),
          width: 5,
          height: 3.4,
        ),
        _body..color = const Color(0xffffb5ab),
      );
    }
    canvas.drawLine(
      Offset(-2, faceY + 6),
      Offset(2, faceY + 6),
      stroke..strokeWidth = 1.35,
    );
  }
}
