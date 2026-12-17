import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 每两首歌共用一张小怪图集，按不等宽的实际轮廓取样。脚底、转向和预警由原实体控制。
abstract final class GuardianArt {
  static final _bosses = GameSheet('song-guardians');
  static final _sets = [for (var i = 0; i < 3; i++) GameSheet('neighbors-$i')];

  // 每行四个角色，每首歌占两行。按 EnemyKind 顺序排列。
  static const _scenes = [
    Rect.fromLTRB(13, 20, 325, 307),
    Rect.fromLTRB(326, 3, 617, 310),
    Rect.fromLTRB(633, 24, 948, 313),
    Rect.fromLTRB(969, 5, 1253, 317),
    Rect.fromLTRB(5, 327, 325, 616),
    Rect.fromLTRB(331, 316, 614, 615),
    Rect.fromLTRB(627, 334, 939, 609),
    Rect.fromLTRB(944, 325, 1259, 614),
    Rect.fromLTRB(4, 617, 314, 904),
    Rect.fromLTRB(326, 629, 606, 901),
    Rect.fromLTRB(614, 626, 952, 906),
    Rect.fromLTRB(960, 645, 1257, 903),
    Rect.fromLTRB(3, 910, 342, 1235),
    Rect.fromLTRB(317, 949, 628, 1205),
    Rect.fromLTRB(632, 929, 925, 1218),
    Rect.fromLTRB(926, 926, 1261, 1238),
    Rect.fromLTRB(6, 35, 299, 289),
    Rect.fromLTRB(326, 15, 622, 286),
    Rect.fromLTRB(665, 11, 930, 291),
    Rect.fromLTRB(971, 46, 1262, 287),
    Rect.fromLTRB(10, 335, 309, 611),
    Rect.fromLTRB(320, 337, 630, 581),
    Rect.fromLTRB(649, 337, 927, 581),
    Rect.fromLTRB(960, 315, 1257, 593),
    Rect.fromLTRB(5, 624, 307, 898),
    Rect.fromLTRB(334, 620, 616, 878),
    Rect.fromLTRB(627, 622, 948, 885),
    Rect.fromLTRB(961, 613, 1254, 899),
    Rect.fromLTRB(8, 923, 298, 1221),
    Rect.fromLTRB(321, 921, 616, 1213),
    Rect.fromLTRB(638, 923, 940, 1222),
    Rect.fromLTRB(963, 924, 1259, 1222),
    Rect.fromLTRB(6, 9, 306, 299),
    Rect.fromLTRB(315, 3, 597, 300),
    Rect.fromLTRB(624, 5, 929, 298),
    Rect.fromLTRB(945, 6, 1261, 301),
    Rect.fromLTRB(3, 317, 308, 605),
    Rect.fromLTRB(315, 311, 621, 607),
    Rect.fromLTRB(632, 314, 927, 609),
    Rect.fromLTRB(941, 325, 1259, 601),
    Rect.fromLTRB(4, 623, 304, 920),
    Rect.fromLTRB(323, 629, 599, 915),
    Rect.fromLTRB(611, 618, 942, 914),
    Rect.fromLTRB(942, 629, 1259, 910),
    Rect.fromLTRB(7, 936, 309, 1228),
    Rect.fromLTRB(319, 935, 621, 1224),
    Rect.fromLTRB(629, 945, 923, 1226),
    Rect.fromLTRB(987, 938, 1247, 1236),
  ];
  static const _cells = [
    Rect.fromLTRB(4, 4, 313, 300),
    Rect.fromLTRB(337, 10, 604, 299),
    Rect.fromLTRB(622, 7, 940, 300),
    Rect.fromLTRB(949, 46, 1246, 299),
    Rect.fromLTRB(4, 321, 312, 609),
    Rect.fromLTRB(312, 330, 619, 597),
    Rect.fromLTRB(629, 333, 929, 598),
    Rect.fromLTRB(949, 318, 1239, 612),
    Rect.fromLTRB(3, 629, 307, 920),
    Rect.fromLTRB(309, 622, 620, 921),
    Rect.fromLTRB(621, 625, 931, 921),
    Rect.fromLTRB(931, 625, 1253, 919),
    Rect.fromLTRB(7, 932, 294, 1244),
    Rect.fromLTRB(306, 938, 627, 1243),
    Rect.fromLTRB(628, 946, 943, 1242),
    Rect.fromLTRB(944, 941, 1250, 1243),
  ];
  static final _paint = Paint()..filterQuality = FilterQuality.medium;
  static final _glint = Paint();
  static final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static bool get ready => _bosses.image != null;
  static Future<void> preload() => _bosses.load();

  static Future<void> preloadForWorld(int world) async {
    final theme = SongWorldTheme.forWorld(world);
    await Future.wait([preload(), _sets[theme.index ~/ 2].load()]);
  }

  static void _sprite(
    Canvas canvas,
    ui.Image image,
    Rect src,
    Size bounds, {
    double flash = 0,
  }) {
    final scale = math.min(
      bounds.width / src.width,
      bounds.height / src.height,
    );
    final w = src.width * scale, h = src.height * scale;
    _paint.colorFilter = flash > 0
        ? ColorFilter.mode(
            Colors.white.withValues(alpha: flash),
            BlendMode.srcATop,
          )
        : null;
    final target = Rect.fromLTWH(-w / 2, -h, w, h);
    // 相邻的鹰翼和鳞甲在左右方向交错，按各自的高度裁掉邻格。
    if (src == _scenes[12] || src == _scenes[13]) {
      canvas.save();
      final eagle = src == _scenes[12];
      final x = target.left + ((eagle ? 313 : 345) - src.left) * scale;
      final y = target.top + (1040 - src.top) * scale;
      canvas.clipRect(
        eagle
            ? Rect.fromLTRB(x, y, target.right, target.bottom)
            : Rect.fromLTRB(target.left, target.top, x, y),
        clipOp: ui.ClipOp.difference,
      );
      canvas.drawImageRect(image, src, target, _paint);
      canvas.restore();
    } else {
      canvas.drawImageRect(image, src, target, _paint);
    }
  }

  static const _rollerRadius = 34.0;

  // 小怪原来的身体宽度只有 42～52 个世界单位。按脚底等比铺图，
  // 大体型仍保留轮廓差异，蓄力时收身，为实体单独绘制的预警牌留出空间。
  static Size enemyBounds(EnemyKind kind, Size body, bool alert) {
    final bounds = switch (kind) {
      EnemyKind.bruiser => const Size(84, 76),
      EnemyKind.shell => const Size(78, 70),
      EnemyKind.roller => const Size.square(_rollerRadius * 2),
      _ => const Size(72, 66),
    };
    return alert ? Size(bounds.width, body.height + 10) : bounds;
  }

  static void enemy(
    Canvas canvas,
    EnemyKind kind,
    Size size, {
    required int? world,
    required double clock,
    required double distance,
    required bool alert,
    required bool guarding,
    required bool damaged,
  }) {
    final scene = world == null ? null : SongWorldTheme.forWorld(world);
    final sheet = scene == null ? null : _sets[scene.index ~/ 2].image;
    final src = sheet == null || scene == null
        ? _cells[kind.index]
        : _scenes[scene.index * EnemyKind.values.length + kind.index];
    canvas.save();
    final bounds = enemyBounds(kind, size, alert);
    final stride = math.sin(distance * .17);
    if (kind == EnemyKind.roller) {
      // 收身时只移动轴心，转角始终按巡逻半径计算，避免蓄力时跳帧。
      final height = math.min(
        bounds.height,
        bounds.width * src.height / src.width,
      );
      canvas.translate(0, -height / 2);
      canvas.rotate(distance / _rollerRadius);
      canvas.translate(0, height / 2);
    } else if (kind == EnemyKind.swooper || kind == EnemyKind.popper) {
      canvas.translate(0, -1.8 - 1.8 * math.sin(clock * 1.2));
    } else if (!guarding) {
      canvas.translate(0, -stride.abs() * 1.55);
      canvas.rotate(stride * .047);
    }
    if (alert) canvas.rotate(-.08);
    if (guarding) canvas.translate(0, 2);
    _sprite(canvas, sheet ?? _bosses.image!, src, bounds);
    if (damaged) {
      for (final x in [-5.0, 5.0]) {
        canvas.drawLine(
          Offset(x, -bounds.height * .78),
          Offset(x + 4, -bounds.height * .68),
          _line
            ..strokeWidth = 1.5
            ..color = Colors.white,
        );
      }
    }
    canvas.restore();
  }

  static const guardianSize = Size(92, 78);
  static double guardianScale(bool warning) => warning ? 1.03 : 1.25;

  static void guardian(
    Canvas canvas,
    SongWorldTheme theme, {
    required double clock,
    required bool enraged,
    required double flash,
    required bool warning,
  }) {
    canvas.save();
    canvas.scale(guardianScale(warning));
    final pulse = math.sin(clock);
    final tint = enraged ? const Color(0xffff6144) : theme.light;
    canvas.drawOval(
      const Rect.fromLTWH(-39, -7, 78, 11),
      _glint..color = Colors.black26,
    );
    const arc = Rect.fromLTWH(-44, -74, 88, 80);
    for (var i = 0; i < 6; i++) {
      final a = clock * .26 + i * math.pi / 3;
      canvas.drawArc(
        arc,
        a,
        .77,
        false,
        _line
          ..color = tint.withValues(alpha: enraged ? .88 : .65)
          ..strokeWidth = enraged ? 3.3 : 1.6,
      );
      final p = arc.center + Offset(44 * math.cos(a), 40 * math.sin(a));
      canvas.drawCircle(p, 2.4, _glint..color = const Color(0xffffeda3));
    }
    canvas.save();
    canvas.translate(0, warning ? 2 : -1.2 - pulse * 1.2);
    _sprite(
      canvas,
      _bosses.image!,
      _cells[8 + theme.index],
      guardianSize,
      flash: flash,
    );
    canvas.restore();
    if (enraged || warning) {
      _sparks(canvas, clock, Offset(0, -34 - 1.8 * pulse));
    }
    canvas.restore();
  }

  static void _sparks(Canvas canvas, double clock, Offset center) {
    for (var i = 0; i < 6; i++) {
      final t = (clock * .27 + i / 6) % 1;
      final p =
          center +
          Offset(
            (i.isOdd ? -1 : 1) * (37 + 4 * math.cos(i * 3.0 + clock)),
            34 - t * 61,
          );
      canvas.drawLine(
        p,
        p.translate(1.7, -6),
        _line
          ..strokeWidth = 2.6
          ..color = const Color(0xffff754d),
      );
      canvas.drawCircle(p, 1.6, _glint..color = const Color(0xfffff39d));
    }
  }
}
