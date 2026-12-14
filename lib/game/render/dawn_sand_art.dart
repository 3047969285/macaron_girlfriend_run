import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/dawn_sand_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

abstract final class DawnSandArt {
  static const _tile = GameConstants.tileSize;
  static const _ochre = Color(0xffad7480);
  static const _shade = Color(0xff855d71);
  static const _pink = Color(0xffd88e9d);
  static const _sand = Color(0xffedc28d);
  static const _shell = Color(0xffffedcf);
  static final _pen = Paint()..strokeCap = StrokeCap.round;
  static final _lid = _recordRoof(true);
  static final _clearRoof = _recordRoof(false);

  static void drawRoof(Canvas canvas, Size size, {required bool solid}) {
    canvas.drawPicture(solid ? _lid : _clearRoof);
  }

  static Picture _recordRoof(bool solid) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final w = (DawnSandCourse.roof.right - DawnSandCourse.roof.left) * _tile;
    if (solid) {
      final slab = RRect.fromLTRBR(0, 0, w, 30, const Radius.circular(6));
      canvas.drawRRect(slab, _pen..color = _ochre);
      canvas.drawRRect(slab.deflate(2), _pen..color = _sand);
      canvas.drawLine(
        const Offset(5, 2),
        Offset(w - 5, 2),
        _pen
          ..color = _shell
          ..strokeWidth = 2.6,
      );
      for (var x = 18.0; x < w - 12; x += 26) {
        canvas.drawCircle(Offset(x, 13), 2, _pen..color = _shell);
        canvas.drawCircle(Offset(x + 4, 22), 1.3, _pen..color = _ochre);
      }
      for (final x in [w * .39, w * .50, w * .61]) {
        final dent = Path()
          ..moveTo(x - 4, 10)
          ..lineTo(x + 2, 15)
          ..lineTo(x - 1, 21);
        canvas.drawPath(
          dent,
          _pen
            ..color = _shade
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        _pen.style = PaintingStyle.fill;
      }
    } else {
      // 只有断缘保留少量砂粒，中间整片是真空。
      for (final side in [0.0, w]) {
        for (var j = 0; j < 6; j++) {
          final x = side == 0 ? 2.0 + j * 2 : w - 2.0 - j * 2;
          canvas.drawCircle(
            Offset(x, 11 + j * 4),
            2 + (j % 3) * .3,
            _pen..color = _sand,
          );
        }
      }
    }
    return recorder.endRecording();
  }

  /// 开场地面之上的沙堡剪影与贝扇。可跑地形随后盖在它前面。
  static void drawSandworks(Canvas canvas, double floor) {
    for (final (column, width, height, label) in [
      (1.0, 168.0, 128.0, true),
      (4.6, 134.0, 194.0, true),
      (8.0, 252.0, 139.0, false),
      (12.2, 144.0, 210.0, true),
      (17.0, 157.0, 155.0, true),
      (24.0, 172.0, 112.0, false),
      (59.0, 117.0, 280.0, true),
      (72.5, 121.0, 331.0, true),
    ]) {
      final x = column * _tile;
      final tower = Path()
        ..moveTo(x - width * .53, floor)
        ..lineTo(x - width * .48, floor - height + 17)
        ..lineTo(x - width * .52, floor - height + 16)
        ..lineTo(x - width * .52, floor - height);
      for (var i = 0; i < 4; i++) {
        final p = x - width / 2 + i * width / 4;
        tower
          ..lineTo(p + width * .12, floor - height)
          ..lineTo(p + width * .12, floor - height + 15)
          ..lineTo(p + width * .23, floor - height + 15)
          ..lineTo(p + width * .23, floor - height);
      }
      tower
        ..lineTo(x + width * .51, floor - height)
        ..lineTo(x + width * .55, floor)
        ..close();
      canvas.drawPath(
        tower,
        _pen
          ..shader = Gradient.linear(
            Offset(x - width * .4, floor - height),
            Offset(x + width * .55, floor),
            const [Color(0xc5f5d5a0), Color(0xc2e1ab88), Color(0xbaaa7783)],
            const [0, .60, 1],
          ),
      );
      _pen.shader = null;
      for (var i = 0; i < 5; i++) {
        final y = floor - height + 25 + i * 18.0;
        if (y > floor - 10) break;
        canvas.drawLine(
          Offset(x - width * .40, y),
          Offset(x + width * .39, y),
          _pen
            ..color = const Color(0x478d626f)
            ..strokeWidth = 1.8,
        );
      }
      final portal = RRect.fromLTRBR(
        x - 21,
        floor - height * .60,
        x + 21,
        floor - 3,
        const Radius.circular(20),
      );
      canvas.drawRRect(portal, _pen..color = const Color(0x99937383));
      canvas.drawRRect(
        portal.deflate(3),
        _pen..color = const Color(0x5deac6aa),
      );
      if (label) {
        final top = Offset(x + width * .2, floor - height - 51);
        canvas.drawLine(
          top,
          top.translate(0, 57),
          _pen
            ..color = _ochre
            ..strokeWidth = 3.6,
        );
        final flag = Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(top.dx + 25, top.dy - 5, top.dx + 56, top.dy + 10)
          ..quadraticBezierTo(top.dx + 25, top.dy + 11, top.dx, top.dy + 22)
          ..close();
        canvas.drawPath(flag, _pen..color = _pink);
        canvas.drawCircle(top, 4, _pen..color = _shell);
      }
    }
  }

  /// 土黄地面前沿与埋入砂壁的扇贝从第一屏开始可辨，并且不覆盖角色。
  static void drawTrim(Canvas canvas, double floor) {
    final sand = RRect.fromLTRBR(
      0,
      floor + 1,
      27 * _tile,
      floor + 56,
      const Radius.circular(7),
    );
    canvas.drawRRect(sand, _pen..color = const Color(0xc6c9957e));
    canvas.drawLine(
      Offset(1, floor + 2),
      Offset(27 * _tile - 1, floor + 2),
      _pen
        ..color = _shell
        ..strokeWidth = 3.2,
    );
    for (final column in [2.1, 5.4, 9.8, 12.5, 18.6, 22.0, 25.3]) {
      final x = column * _tile;
      final y = floor + 30 + (column.floor() % 3) * 4;
      final fan = Path()
        ..moveTo(x, y + 11)
        ..quadraticBezierTo(x - 22, y - 17, x, y - 17)
        ..quadraticBezierTo(x + 22, y - 17, x, y + 11)
        ..close();
      canvas.drawPath(fan, _pen..color = _shell);
      for (var stem = -2; stem <= 2; stem++) {
        canvas.drawLine(
          Offset(x, y + 8),
          Offset(x + stem * 5.1, y - 11),
          _pen
            ..color = _pink
            ..strokeWidth = 1.2,
        );
      }
    }
  }

  /// 封闭堡心的石墙和脚下的梁使用碰撞格大小，碎掉后也不画回屋顶。
  static void drawChamberMasonry(Canvas canvas, double floor) {
    const roof = DawnSandCourse.roof;
    final base = floor - DawnSandCourse.chamberRise * _tile;
    final lid = floor - roof.rise * _tile;
    for (final column in [roof.left - 1, roof.right]) {
      final x = column * _tile;
      for (var y = lid; y < base; y += _tile) {
        final cell = RRect.fromLTRBR(
          x + 1,
          y + 1,
          x + _tile - 1,
          y + _tile - 1,
          const Radius.circular(5),
        );
        canvas.drawRRect(cell, _pen..color = _ochre);
        canvas.drawRRect(cell.deflate(2), _pen..color = _sand);
        canvas.drawLine(
          Offset(x + 6, y + 5),
          Offset(x + _tile - 6, y + 5),
          _pen
            ..color = _shell
            ..strokeWidth = 2,
        );
        canvas.drawCircle(Offset(x + 13, y + 30), 1.4, _pen..color = _ochre);
        canvas.drawCircle(Offset(x + 32, y + 23), 1.8, _pen..color = _ochre);
      }
    }
    final left = (roof.left - 1) * _tile;
    final right = (roof.right + 1) * _tile;
    final sill = RRect.fromLTRBR(
      left + 1,
      base,
      right - 1,
      base + _tile,
      const Radius.circular(6),
    );
    canvas.drawRRect(sill, _pen..color = _ochre);
    canvas.drawRRect(sill.deflate(2), _pen..color = _sand);
    canvas.drawLine(
      Offset(left + 7, base + 3),
      Offset(right - 7, base + 3),
      _pen
        ..color = _shell
        ..strokeWidth = 2.6,
    );
    for (var x = left + 15; x < right - 11; x += 25) {
      canvas.drawCircle(Offset(x, base + 22), 2, _pen..color = _ochre);
    }
  }

  static void drawVisitor(
    Canvas canvas,
    EnemyKind kind,
    Size size,
    double phase,
  ) {
    final w = size.width;
    final h = size.height;
    final tint = switch (kind) {
      EnemyKind.walker => _pink,
      EnemyKind.hopper => _sand,
      EnemyKind.swooper => const Color(0xffbea8c9),
      EnemyKind.trapper => const Color(0xff8fbead),
      _ => const Color(0xffeaa391),
    };
    for (final d in [-1, 1]) {
      final foot = math.sin(phase * 4 + d);
      if (kind == EnemyKind.swooper) {
        final wing = Rect.fromCenter(
          center: Offset(d * w * .30, -h * .63 + 3 * foot),
          width: w * .35,
          height: h * .45,
        );
        canvas.drawOval(wing, _pen..color = _shade);
        canvas.drawOval(wing.deflate(1.6), _pen..color = _shell);
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(d * w * .26, -4 + 1.6 * foot),
            width: w * .25,
            height: 6,
          ),
          _pen..color = _shade,
        );
      }
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -h * .44),
        width: w * (kind == EnemyKind.swooper ? .57 : .86),
        height: h * .76,
      ),
      Radius.circular(w * (kind == EnemyKind.bruiser ? .15 : .26)),
    );
    canvas.drawRRect(body, _pen..color = _shade);
    canvas.drawRRect(body.deflate(1.7), _pen..color = tint);
    final shellY = -h * .76;
    for (final d in [-1, 0, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(d * w * .10, shellY + d.abs() * 2),
          width: w * .18,
          height: h * .16,
        ),
        _pen..color = _shell,
      );
    }
    for (final d in [-1, 1]) {
      final eye = Offset(d * w * .13, -h * .46);
      canvas.drawCircle(eye, 2.1, _pen..color = _shade);
      canvas.drawOval(
        Rect.fromCenter(
          center: eye.translate(d * 3, 4.5),
          width: 4.7,
          height: 2.6,
        ),
        _pen..color = _shell,
      );
    }
  }
}
