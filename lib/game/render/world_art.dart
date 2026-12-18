import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/guardian_art.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

/// 与首页、选关页共用同一张原画，交给 Flutter 的 ImageCache 管理。
AssetImage songLandscape(int world, {int? level, bool compact = false}) {
  final scene = switch ((world, level)) {
    (0, 1 || 3 || 4 || 6) => 'clearBay',
    (0, 9 || 10) => 'together',
    _ => SongWorldTheme.forWorld(world).name,
  };
  final directory = compact ? 'assets/worlds/compact' : 'assets/worlds';
  return AssetImage('$directory/$scene.webp');
}

double _landscapeWidth(Size physical) =>
    math.max(physical.longestSide, physical.shortestSide * 1.8);

/// 小屏按实际像素解码，避免把完整的四千像素照片保留在手机显存里。
bool useCompactLandscape(Size physical) {
  final required = _landscapeWidth(physical);
  return kIsWeb &&
      required > 0 &&
      required <= 1920 &&
      physical.shortestSide < 960;
}

ImageProvider playLandscape(int world, int level, Size physical) {
  final required = _landscapeWidth(physical);
  // ResizeImage 只减少解码像素，网络仍会下载整张原图。小屏网页直接取匹配的文件。
  if (useCompactLandscape(physical)) {
    return songLandscape(world, level: level, compact: true);
  }
  final source = songLandscape(world, level: level);
  if (required <= 0 || required > 2400 || physical.shortestSide >= 960) {
    return source;
  }
  return ResizeImage(source, width: required <= 1600 ? 1600 : 2400);
}

/// 糖果的轮廓、描边和高光只录制一次。生命和强化不复用歌曲图案。
class WorldArt {
  WorldArt._();
  static final _badges = <SongWorldTheme, ui.Picture>{};
  static bool get ready => _badges.length == SongWorldTheme.values.length;

  static Future<void> preload() async {
    unawaited(GuardianArt.preload());
    unawaited(TreatArt.preload());
    for (final theme in SongWorldTheme.values) {
      _badges.putIfAbsent(theme, () => _record(theme));
    }
  }

  static void collectible(
    Canvas canvas,
    SongWorldTheme theme,
    Offset center, {
    double? phase,
  }) {
    if (TreatArt.draw(
      canvas,
      Treat.values[theme.index],
      center,
      32,
      phase: phase,
    )) {
      return;
    }
    final picture = _badges.putIfAbsent(theme, () => _record(theme));
    canvas.save();
    canvas.translate(center.dx, center.dy - 2);
    canvas.scale(1.45);
    canvas.drawPicture(picture);
    canvas.restore();
  }

  // 所有问号盒只用两张矢量图，弹起时仅移动画布。
  static final _full = _recordBox(false);
  static final _empty = _recordBox(true);
  static void bonusBox(Canvas canvas, bool used, double lift) {
    if (!used && TreatArt.draw(canvas, Treat.parcel, Offset(24, 24 - lift), 48)) {
      return;
    }
    canvas.save();
    canvas.translate(0, -lift);
    canvas.drawPicture(used ? _empty : _full);
    canvas.restore();
  }

  static ui.Picture _recordBox(bool used) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const rect = Rect.fromLTWH(1, 1, 46, 46);
    final body = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    final cocoa = used ? const Color(0xff786470) : const Color(0xff875031);
    final shader = ui.Gradient.linear(
      rect.topCenter,
      rect.bottomCenter,
      used
          ? const [
              Color(0xffebdce0),
              Color(0xffd6c4c3),
              Color(0xffac9397),
              Color(0xff91808c),
            ]
          : const [
              Color(0xfffff7c6),
              Color(0xffffde80),
              Color(0xffffb84e),
              Color(0xffcd7735),
            ],
      const [0, .3, .83, 1],
    );
    canvas.drawRRect(body, Paint()..shader = shader);
    shader.dispose();
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = cocoa,
    );
    canvas.drawRRect(
      body.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Colors.white60,
    );
    if (!used) {
      final q = Path()
        ..moveTo(17, 18)
        ..cubicTo(18, 9, 32, 10, 31, 18)
        ..cubicTo(31, 23, 24, 22, 24, 28);
      final paint = Paint()
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      for (final color in [Colors.white70, cocoa]) {
        canvas.save();
        if (color != cocoa) canvas.translate(0, 1.6);
        canvas.drawPath(
          q,
          paint
            ..style = PaintingStyle.stroke
            ..color = color,
        );
        canvas.drawCircle(
          const Offset(24, 35),
          2.6,
          paint..style = PaintingStyle.fill,
        );
        canvas.restore();
      }
    }
    return recorder.endRecording();
  }

  static ui.Picture _record(SongWorldTheme theme) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const rect = Rect.fromLTWH(-12, -12, 24, 24);
    final ink = Paint()..color = theme.dark;
    final rim = Paint()..color = const Color(0xfffff8d9);
    canvas.drawCircle(const Offset(0, 1), 14, ink);
    canvas.drawCircle(Offset.zero, 13.5, rim);
    canvas.drawCircle(
      Offset.zero,
      11.7,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            Color.lerp(theme.light, Colors.white, .18)!,
            theme.light,
            theme.dark,
          ],
          [0, .42, 1],
        ),
    );
    final white = Paint()..color = Colors.white;
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    switch (theme) {
      case SongWorldTheme.firstLove:
        canvas.drawPath(
          Path()
            ..moveTo(0, 7)
            ..cubicTo(-16, -4, -5, -11, 0, -5)
            ..cubicTo(5, -11, 16, -4, 0, 7),
          white,
        );
      case SongWorldTheme.whiteHorse:
        canvas.drawPath(
          Path()
            ..moveTo(-6, 5)
            ..cubicTo(-11, -11, 11, -11, 6, 5)
            ..lineTo(3, 5)
            ..moveTo(-6, 5)
            ..lineTo(-3, 5),
          stroke..strokeWidth = 3,
        );
      case SongWorldTheme.reflection:
        canvas.drawPath(
          Path()
            ..moveTo(0, -8)
            ..lineTo(6, 0)
            ..lineTo(0, 8)
            ..lineTo(-6, 0)
            ..close(),
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, -6)
            ..lineTo(5, 0)
            ..lineTo(0, 6)
            ..close(),
          white,
        );
      case SongWorldTheme.quietLove:
        for (var i = 0; i < 5; i++) {
          canvas.drawOval(const Rect.fromLTWH(-2.65, -8, 5.3, 7), white);
          canvas.rotate(math.pi * 2 / 5);
        }
        canvas.drawCircle(
          Offset.zero,
          2.3,
          Paint()..color = const Color(0xffffdb84),
        );
      case SongWorldTheme.dawn:
        canvas.drawCircle(Offset.zero, 7, stroke..strokeWidth = 1.8);
        canvas.drawPath(
          Path()
            ..moveTo(0, -4)
            ..lineTo(0, 0)
            ..lineTo(3, 2),
          stroke,
        );
      case SongWorldTheme.lost:
        canvas.drawPath(
          Path()
            ..moveTo(0, -9)
            ..quadraticBezierTo(1, -2, 8, 0)
            ..quadraticBezierTo(1, 2, 0, 9)
            ..quadraticBezierTo(-1, 2, -8, 0)
            ..quadraticBezierTo(-1, -2, 0, -9),
          white,
        );
    }
    canvas.drawArc(
      rect.deflate(2),
      3.75,
      .8,
      false,
      stroke
        ..strokeWidth = 1.25
        ..color = const Color(0xbaffffff),
    );
    return recorder.endRecording();
  }
}
