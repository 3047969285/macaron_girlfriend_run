import 'dart:ui' show Picture, PictureRecorder;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 三面向日镜只有在玩家向上穿过镜线时才亮。地面直跑、正下方掉落、
/// 蹲站转换都不触发。照亮后保留至本次游戏结束，不写入存档。
class DawnSunMirrors extends PositionComponent {
  DawnSunMirrors(double floor)
    : super(position: Vector2(0, floor), priority: 14);

  static const _tile = GameConstants.tileSize;
  static const _halfWidth = DawnSunCourse.mirrorHalfWidth;
  final _lit = <int>{};
  int get litCount => _lit.length;

  // 低步频时取实际穿越高度的横坐标，不能用落在光线之外的下一帧位置判定。
  bool advance(Rect before, Rect after) {
    if (after.bottom >= before.bottom ||
        after.top >= before.top ||
        litCount == DawnSunCourse.mirrors.length) {
      return false;
    }
    for (final (index, (column, height)) in DawnSunCourse.mirrors.indexed) {
      final beamY = y - height;
      if (_lit.contains(index) || before.top <= beamY || after.top > beamY) {
        continue;
      }
      final fraction = (before.top - beamY) / (before.top - after.top);
      final crossX =
          before.center.dx + (after.center.dx - before.center.dx) * fraction;
      if ((crossX - column * _tile).abs() <= _halfWidth) {
        _lit.add(index);
        return true;
      }
    }
    return false;
  }

  @override
  void render(Canvas canvas) {
    // 玻璃与天光同一坐标。镜下的箭头与短线提示从下面向上跳。
    final view = CameraComponent.currentCamera?.visibleWorldRect;
    for (final (index, (column, height)) in DawnSunCourse.mirrors.indexed) {
      final x = column * _tile;
      if (view != null && (x + 92 < view.left || x - 92 > view.right)) {
        continue;
      }
      canvas.save();
      canvas.translate(x, -height);
      canvas.drawPicture(_lit.contains(index) ? _litPicture : _shadePicture);
      canvas.restore();
    }
  }

  static final _shadePicture = _mirrorPicture(false);
  static final _litPicture = _mirrorPicture(true);

  static Picture _mirrorPicture(bool sunlit) {
    final recorder = PictureRecorder();
    const bounds = Rect.fromLTRB(-92, -96, 92, 155);
    final canvas = Canvas(recorder, bounds);
    final paint = Paint();
    final metal = const Color(0xff795362);
    final glaze = sunlit ? const Color(0xffff9b52) : const Color(0xffd790aa);
    final rim = sunlit ? const Color(0xfff6b95d) : const Color(0xffce8395);
    final glint = sunlit ? const Color(0xfffff5d4) : const Color(0xffffe6e4);

    for (final dir in [-1, 1]) {
      final edge = dir * (_halfWidth + 6);
      canvas.drawLine(
        Offset(edge, -78),
        Offset(edge, 4),
        paint
          ..color = metal
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(Offset(edge, 0), 6, paint..color = rim);
      canvas.drawCircle(Offset(edge, 0), 2.6, paint..color = glint);
      canvas.drawLine(
        Offset(dir * 22, -15),
        Offset(edge * .82, -34),
        paint
          ..color = glaze
          ..strokeWidth = 3,
      );
    }
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-30, -50, 30, -4),
      const Radius.circular(20),
    );
    canvas.drawRRect(frame, paint..color = metal);
    canvas.drawRRect(frame.deflate(2.8), paint..color = rim);
    canvas.drawRRect(frame.deflate(6), paint..color = glint);
    canvas.drawOval(
      const Rect.fromLTRB(-19, -38, 19, -15),
      paint..color = glaze,
    );
    canvas.drawOval(
      const Rect.fromLTRB(-15, -36, 5, -33),
      paint..color = glint,
    );
    canvas.drawCircle(const Offset(0, -26), 7, paint..color = glint);
    final rays = Path()
      ..moveTo(-14, -8)
      ..lineTo(-54, 88)
      ..lineTo(63, 88)
      ..lineTo(14, -8)
      ..close();
    if (sunlit) {
      paint.shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x7dffd26a), Color(0x00ffd26a)],
      ).createShader(const Rect.fromLTRB(-54, -8, 63, 88));
      canvas.drawPath(rays, paint);
      paint.shader = null;
    }
    for (var x = -_halfWidth + 4; x < _halfWidth - 5; x += 13.0) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 6, 0),
        paint
          ..color = sunlit ? glaze : metal.withValues(alpha: .70)
          ..strokeWidth = 1.5,
      );
    }
    if (!sunlit) {
      final chevron = Path()
        ..moveTo(-8, 21)
        ..lineTo(0, 12)
        ..lineTo(8, 21);
      canvas.drawPath(
        chevron,
        paint
          ..color = metal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }
    return recorder.endRecording();
  }
}
