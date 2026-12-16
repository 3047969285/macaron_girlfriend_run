import 'dart:ui';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';

/// 每三条街共用一张图集，按原画的实际分界取样，留出采样边距。
abstract final class SongWalkway {
  static final _sheets = [GameSheet('streets-0'), GameSheet('streets-1')];
  static const _bands = [
    (7, 311),
    (315, 622),
    (626, 939),
    (9, 314),
    (318, 628),
    (633, 939),
  ];
  static final _texture = Paint()..filterQuality = FilterQuality.medium;
  static const _width = 528.0;
  static GameSheet forTheme(SongWorldTheme theme) => _sheets[theme.index ~/ 3];

  /// 镜像衔接水平长边，各段对齐世界坐标。底部保留一像素与地层相接。
  static bool paint(
    Canvas canvas,
    Rect r,
    SongWorldTheme theme, {
    required bool lower,
  }) {
    final image = forTheme(theme).image;
    if (image == null) return false;
    final (a, b) = _bands[theme.index];
    final src = Rect.fromLTRB(2, a.toDouble(), image.width - 2, b.toDouble());
    const tile = GameConstants.tileSize;
    final top = r.top - (lower ? tile : 0);
    canvas.save();
    canvas.clipRect(r, doAntiAlias: false);
    for (var i = (r.left / _width).floor(); i * _width < r.right; i++) {
      canvas.save();
      canvas.translate((i.isOdd ? i + 1 : i) * _width, top);
      if (i.isOdd) canvas.scale(-1, 1);
      canvas.drawImageRect(
        image,
        src,
        const Rect.fromLTWH(0, 0, _width, 2 * tile - 1),
        _texture,
      );
      canvas.restore();
    }
    if (lower) {
      final fade = Gradient.linear(
        Offset(r.left, r.bottom - 16),
        r.bottomLeft,
        [theme.dark.withValues(alpha: 0), theme.dark],
      );
      canvas.drawRect(
        Rect.fromLTWH(r.left, r.bottom - 16, r.width, 15),
        Paint()..shader = fade,
      );
      fade.dispose();
    } else {
      canvas.drawRect(
        Rect.fromLTWH(r.left, r.top, r.width, 1.3),
        Paint()..color = const Color(0xcaffedce),
      );
    }
    canvas.restore();
    return true;
  }
}
