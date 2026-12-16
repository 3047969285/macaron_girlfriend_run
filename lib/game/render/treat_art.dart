import 'dart:math' as math;
import 'dart:ui';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';

/// 六个世界的糖果在前，接着是补给、机关和限时能力。
enum Treat {
  heart,
  horseshoe,
  tear,
  blossom,
  watch,
  lantern,
  heal,
  wings,
  gift,
  spring,
  seed,
  wand,
  car,
  cape,
  plane,
  gum,
}

abstract final class TreatArt {
  static final _sheet = GameSheet('treats');
  static Future<void> preload() => _sheet.load();
  static final _sprite = Paint()..filterQuality = FilterQuality.medium;
  static final _glint = Paint();
  static final _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.04, -.07, .73, 0)
    ..quadraticBezierTo(.1, .1, 0, 1)
    ..quadraticBezierTo(-.07, .06, -.73, 0)
    ..quadraticBezierTo(-.08, -.1, 0, -1);
  static const _cells = [
    Rect.fromLTRB(21, 39, 298, 294),
    Rect.fromLTRB(337, 21, 619, 300),
    Rect.fromLTRB(686, 18, 881, 308),
    Rect.fromLTRB(955, 28, 1235, 296),
    Rect.fromLTRB(33, 323, 276, 621),
    Rect.fromLTRB(369, 325, 571, 618),
    Rect.fromLTRB(655, 331, 912, 620),
    Rect.fromLTRB(940, 357, 1253, 608),
    Rect.fromLTRB(28, 648, 284, 914),
    Rect.fromLTRB(335, 646, 603, 916),
    Rect.fromLTRB(659, 652, 907, 915),
    Rect.fromLTRB(990, 635, 1223, 928),
    Rect.fromLTRB(7, 981, 308, 1211),
    Rect.fromLTRB(325, 964, 618, 1225),
    Rect.fromLTRB(627, 964, 932, 1209),
    Rect.fromLTRB(942, 974, 1246, 1201),
  ];

  // 相邻糖果只有一格间距。漂浮补给向上长，保持底边，不沉进站台。
  // 问号砖、弹簧直接对应可踩边界，沿用实体传入的宽高与压缩量。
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
      Treat.gift || Treat.spring => size,
      Treat.heal => 52.0,
      Treat.seed || Treat.wand => 56.0,
      Treat.wings || Treat.cape || Treat.plane || Treat.gum => 62.0,
      Treat.car => 66.0,
      _ => 44.0,
    };
    final src = _cells[item.index];
    final mask = src.size / math.max(src.width, src.height);
    final extra = (extent - size) * mask.height;
    final lift = item.index <= Treat.lantern.index ? 2.0 : extra / 2;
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
    canvas.drawImageRect(image, src, dst, _sprite);
    if (phase != null) {
      final twinkle = math.sin(phase * .96 + center.dx * .13 + item.index * 3);
      if (twinkle > .55) {
        canvas.translate(
          dst.left + dst.width * .23,
          dst.top + dst.height * .19,
        );
        canvas.scale((twinkle - .55) * dst.longestSide * .44);
        canvas.drawPath(_star, _glint..color = const Color(0xffffde7d));
        canvas.scale(.77);
        canvas.drawPath(_star, _glint..color = const Color(0xfffffff9));
      }
    }
    canvas.restore();
    return true;
  }
}
