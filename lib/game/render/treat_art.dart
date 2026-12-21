import 'dart:math' as math;
import 'dart:ui';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';

/// 六章的纪念物按歌曲顺序排列，其后是补给、机关和限时能力。
enum Treat {
  photo,
  map,
  mirror,
  cosmos,
  watch,
  torch,
  coffee,
  headphones,
  parcel,
  sneakers,
  bookmark,
  camera,
  ticket,
  scarf,
  plane,
  umbrella,
}

abstract final class TreatArt {
  static final _sheet = GameSheet('treats');
  static Future<void> preload() => _sheet.load();
  static bool get ready => _sheet.image != null;
  static final _sprite = Paint()..filterQuality = FilterQuality.medium;
  static final _edge = Paint()
    ..colorFilter = const ColorFilter.mode(Color(0xb3fff7e4), BlendMode.srcIn)
    ..filterQuality = FilterQuality.low;
  static final _glint = Paint();
  static final _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.04, -.07, .73, 0)
    ..quadraticBezierTo(.1, .1, 0, 1)
    ..quadraticBezierTo(-.07, .06, -.73, 0)
    ..quadraticBezierTo(-.08, -.1, 0, -1);
  // 原画切片保留纸边、流苏和伞柄，透明沟槽不参与缩放。
  static const _cells = [
    Rect.fromLTRB(39, 39, 289, 306),
    Rect.fromLTRB(322, 54, 606, 285),
    Rect.fromLTRB(660, 28, 901, 309),
    Rect.fromLTRB(973, 45, 1233, 301),
    Rect.fromLTRB(63, 333, 275, 626),
    Rect.fromLTRB(322, 371, 610, 599),
    Rect.fromLTRB(677, 345, 889, 616),
    Rect.fromLTRB(970, 342, 1225, 613),
    Rect.fromLTRB(38, 661, 294, 920),
    Rect.fromLTRB(315, 683, 628, 891),
    Rect.fromLTRB(663, 641, 905, 931),
    Rect.fromLTRB(945, 691, 1244, 885),
    Rect.fromLTRB(24, 991, 300, 1206),
    Rect.fromLTRB(342, 956, 600, 1239),
    Rect.fromLTRB(643, 987, 922, 1211),
    Rect.fromLTRB(952, 959, 1232, 1226),
  ];

  // 同格相邻的纪念物不重叠。放大补给时锚定底边，落脚的机关保留压缩量。
  static Rect _placement(
    Treat item,
    Offset center,
    double size,
    double? height,
  ) {
    if (height != null) {
      return Rect.fromCenter(center: center, width: size, height: height);
    }
    final extent = switch (item) {
      Treat.parcel || Treat.sneakers => size,
      Treat.coffee => 52.0,
      Treat.bookmark || Treat.camera => 56.0,
      Treat.headphones || Treat.scarf || Treat.plane || Treat.umbrella => 62.0,
      Treat.ticket => 66.0,
      Treat.cosmos => 45.0,
      _ => 43.0,
    };
    final src = _cells[item.index];
    final mask = src.size / math.max(src.width, src.height);
    final extra = (extent - size) * mask.height;
    final lift = item.index <= Treat.torch.index ? 2.0 : extra / 2;
    return Rect.fromCenter(
      center: center.translate(0, -lift),
      width: extent * mask.width,
      height: extent * mask.height,
    );
  }

  /// 图集下载期间由各实体沿用矢量画法，碰撞框不跟着画面缩放。
  static bool draw(
    Canvas canvas,
    Treat item,
    Offset center,
    double size, {
    double? height,
    double? phase,
  }) {
    final image = _sheet.image;
    if (image == null) return false;
    final src = _cells[item.index];
    final dst = _placement(item, center, size, height);
    canvas.save();
    if (phase != null) {
      final angle = .07 * math.sin(phase * .6 + item.index);
      canvas.translate(dst.center.dx, dst.center.dy);
      canvas.rotate(angle);
      canvas.translate(-dst.center.dx, -dst.center.dy);
    }
    if (phase != null) {
      canvas.drawImageRect(image, src, dst.inflate(1.15), _edge);
    }
    canvas.drawImageRect(image, src, dst, _sprite);
    if (phase != null) {
      final twinkle = math.sin(phase * .96 + center.dx * .13 + item.index * 3);
      if (twinkle > .55) {
        canvas.translate(
          dst.left + dst.width * .23,
          dst.top + dst.height * .19,
        );
        canvas.scale((twinkle - .55) * dst.longestSide * .44);
        canvas.drawPath(_star, _glint..color = const Color(0xfff4cb9a));
        canvas.scale(.77);
        canvas.drawPath(_star, _glint..color = const Color(0xfffffff9));
      }
    }
    canvas.restore();
    return true;
  }

  /// 同一把伞既是捡起的信物，也是三位跑者身上的保护提示。
  static void shelter(Canvas canvas, double height, {bool showRim = true}) {
    if (!showRim) {
      // 白裙的立绘高过碰撞盒。将护盾标志放在肩头外侧，保留完整的轮廓。
      final pin = Offset(29, -height * .82);
      draw(canvas, Treat.umbrella, pin, 32, height: 31);
      final light = Paint()..color = const Color(0xffffe3aa);
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(pin.translate(7 - 5.0*i, 17 + 4.0*i), 1.55 - .4*i, light);
      }
      return;
    }
    final center = Offset(0, -height * .51);
    final radius = math.max(36.0, height * .55);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xe6ffedbc);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0x21ffce80));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -.4,
      math.pi * 1.62,
      false,
      rim,
    );
    draw(canvas, Treat.umbrella, Offset(24, -height * .98), 38, height: 36);
  }
}
