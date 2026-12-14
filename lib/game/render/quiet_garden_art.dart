import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 静夜星门：夜茉莉、星灯和露水苔都来自夜庭。花窗只录入地形缓存，
/// 访客使用原来怪物的巡逻、前摇、起落和护甲状态，不另起动画时钟。
class QuietGardenArt {
  QuietGardenArt._();

  static final _ink = Paint()..color = const Color(0xff322240);
  static final _milk = Paint()..color = const Color(0xfffff4dc);
  static final _gold = Paint()..color = const Color(0xffffd380);
  static final _rose = Paint()..color = const Color(0xffff8ba0);
  static final _alarm = Paint()..color = const Color(0xfffc5b64);
  static final _jade = Paint()..color = const Color(0xff6edfc3);
  static final _wing = Paint()..color = const Color(0xffc9c7ff);
  static final _mochi = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.20, -.44),
      radius: .8,
      colors: [Color(0xfffffdf7), Color(0xffffe8d2), Color(0xffde9fa0)],
      stops: [0, .7, 1],
    ).createShader(const Rect.fromLTWH(-16, -12, 32, 24));
  static final _pearl = Paint()
    ..shader = const RadialGradient(
      center: Alignment(-.25, -.45),
      radius: .76,
      colors: [Color(0xfff7e5ff), Color(0xffb0adff), Color(0xff8256a1)],
    ).createShader(const Rect.fromLTWH(-18, -18, 36, 36));
  static final _smile = Paint()
    ..color = const Color(0xff572441)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.4;
  static final _filament = Paint()
    ..color = const Color(0xffffdf96)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.6;
  static final _mist = Paint()
    ..shader = const RadialGradient(
      colors: [Color(0x99ffcd78), Color(0x33ffba70), Color(0x00ffc988)],
      stops: [0, .36, 1],
    ).createShader(const Rect.fromLTWH(-36, -36, 72, 72));
  static final _leaf = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-8, -14, 2, -28)
    ..quadraticBezierTo(11, -12, 0, 0);
  static final _petal = Path()
    ..moveTo(0, 0)
    ..cubicTo(-12, -8, -5, -20, 0, -15)
    ..cubicTo(5, -20, 12, -8, 0, 0);

  static void drawOpening(Canvas canvas, double floor) {
    const tile = GameConstants.tileSize;
    final timber = Paint()
      ..color = const Color(0xc04c355e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    final silk = Paint()
      ..color = const Color(0xb9ffd4a8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9;
    final leaf = Paint()..color = const Color(0xcd6ab7aa);
    final blossom = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xf5ffeed5), Color(0xdbf197a6), Color(0xcc923873)],
      ).createShader(const Rect.fromLTWH(-7, -17, 14, 17));
    final wisteria = Paint()..color = const Color(0xdeb8abe4);
    canvas.save();
    canvas.translate(0, floor);

    // 出生时一扇月窗，星灯渡台举高一扇，终点两扇相拥。
    for (final (x, height, radius, side) in const [
      (2.5, 74.0, 118.0, -1.0),
      (51.0, 116.0, 177.0, 1.0),
      (185.0, 89.0, 127.0, -1.0),
      (188.0, 89.0, 127.0, 1.0),
    ]) {
      canvas.save();
      canvas.translate(x * tile, -height);
      canvas.scale(side, 1);
      canvas.drawCircle(Offset.zero, radius, timber);
      canvas.drawCircle(Offset.zero, radius + 4, silk);
      canvas.drawCircle(Offset.zero, radius - 5, silk);
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.scale(side, 1);
        final arc = Path()
          ..moveTo(radius * .56, -radius * .82)
          ..lineTo(radius * .56, -radius * .49)
          ..lineTo(radius * .79, -radius * .49)
          ..moveTo(radius * .70, -radius * .65)
          ..lineTo(radius * .70, -radius * .37)
          ..lineTo(radius * .90, -radius * .37);
        canvas.drawPath(arc, silk);
        canvas.restore();
      }
      for (var i = 0; i < 8; i++) {
        canvas.save();
        canvas.rotate(-1.22 + i * .19);
        canvas.translate(radius, 0);
        canvas.rotate(i * .43);
        for (final angle in [-.6, 1.4]) {
          canvas.rotate(angle);
          canvas.drawPath(_leaf, leaf);
        }
        canvas.scale(i.isEven ? .95 : .62);
        for (var j = 0; j < 5; j++) {
          canvas.drawPath(_petal, i % 3 == 0 ? wisteria : blossom);
          canvas.rotate(math.pi * .4);
        }
        canvas.drawCircle(Offset.zero, 3.2, _gold);
        canvas.restore();
      }
      canvas.restore();
    }

    // 灯丝指向八朵会被脚步唤醒的悬花。暖色光晕低于交互层，不画假踏板。
    const flowers = SongWorldTheme.rewardInterval;
    const gardenX = (LevelCatalog.quietFlowerStart + flowers / 2) * tile;
    canvas.save();
    canvas.translate(gardenX, -4.5 * tile);
    canvas.drawPath(
      Path()
        ..moveTo(-252, -106)
        ..quadraticBezierTo(0, 15, 252, -106),
      silk,
    );
    for (final d in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(d * 252, -106);
      canvas.drawCircle(Offset.zero, 36, _mist);
      for (var i = 0; i < 5; i++) {
        canvas.rotate(math.pi * .4);
        canvas.drawPath(_petal, blossom);
      }
      canvas.drawCircle(Offset.zero, 3.2, _gold);
      canvas.restore();
    }
    for (var i = 0; i < flowers; i++) {
      final x = (i - (flowers - 1) / 2) * tile;
      final y = -45.5 - 60.5 * x * x / (252 * 252);
      canvas.drawLine(Offset(x, y), Offset(x, -26), silk);
      canvas.drawCircle(Offset(x, -26), 3.6, _gold);
      canvas.drawCircle(Offset(x, -26), 1.8, _milk);
      canvas.save();
      canvas.translate(x, -26);
      canvas.drawCircle(Offset.zero, 36, _mist);
      canvas.restore();
    }
    canvas.restore();

    // 只照亮花棚的两侧、起跳边缘和落地边缘，沟口始终留空。
    for (final (x, y) in const [
      (18.5, 0.0),
      (29.0, 0.0),
      (43.0, 0.0),
      (59.0, 0.0),
      (81.5, 3.0),
      (85.5, 3.0),
      (116.6, 0.0),
      (119.4, 0.0),
      (156.6, 0.0),
      (158.4, 0.0),
    ]) {
      canvas.save();
      canvas.translate(x * tile, -y * tile);
      for (var i = -3; i <= 3; i++) {
        canvas.save();
        canvas.rotate(i * .39);
        canvas.scale(1.1, 1.25 - .2 * i.abs());
        canvas.drawPath(_leaf, i.isEven ? leaf : wisteria);
        canvas.restore();
      }
      canvas.translate(0, -36);
      canvas.drawCircle(Offset.zero, 36, _mist);
      canvas.drawCircle(Offset.zero, 5.8, _gold);
      canvas.drawCircle(Offset.zero, 3.8, _milk);
      canvas.restore();
    }
    canvas.restore();
    blossom.shader?.dispose();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 3 &&
      level == 0 &&
      kind != EnemyKind.bruiser &&
      kind != EnemyKind.swooper;

  static void drawVisitor(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double distance,
    required double clock,
    required bool warning,
    required bool guarding,
    required bool airborne,
    required int hitPoints,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 42);
    canvas.clipRect(const Rect.fromLTWH(-24, -42, 48, 42), doAntiAlias: false);
    final stride = math.sin(distance / 6);
    final pulse = math.sin(clock);
    final alert = warning ? _alarm : _gold;
    final shell = kind == EnemyKind.shell;
    final tucked = shell && guarding;
    final tint = switch (kind) {
      EnemyKind.walker => _wing,
      EnemyKind.shell || EnemyKind.trapper => _jade,
      EnemyKind.hopper => _milk,
      EnemyKind.roller => _gold,
      _ => _rose,
    };
    final center = shell ? 10.0 : 0.0;
    canvas.translate(0, kind == EnemyKind.roller ? -21 : -15);
    if (kind == EnemyKind.roller) {
      canvas.drawCircle(Offset.zero, 18.5, _ink);
      canvas.drawCircle(Offset.zero, 16.9, _pearl);
    }
    for (final d in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(d, 1);
      if (kind != EnemyKind.roller) {
        final foot = Offset(9 + d * stride * 3, airborne ? 7 : 11);
        canvas.drawCircle(foot, 4.5, _ink);
        canvas.drawCircle(foot, 3.2, tint);
      }
      switch (kind) {
        case EnemyKind.walker: // 银翅蛾，循灯扑扇。
          canvas.drawLine(
            const Offset(2, -7),
            Offset(4, -18 + pulse * 2),
            _filament,
          );
          canvas.drawCircle(Offset(4, -18 + pulse * 2), 2.1, alert);
          canvas.translate(8, -1);
          canvas.rotate(.4 + .17 * pulse);
          canvas.drawOval(const Rect.fromLTWH(-5, -22, 15, 28), _ink);
          canvas.drawOval(const Rect.fromLTWH(-3, -20, 11, 25), _pearl);
          canvas.drawCircle(const Offset(2, -14), 4.5, _milk);
          canvas.drawCircle(const Offset(2, -14), 3.2, alert);
        case EnemyKind.hopper: // 月兔：蓄力时耳朵压平。
          canvas.translate(6, -5);
          canvas.rotate(
            warning
                ? .93
                : airborne
                ? .07
                : .28 + stride * .1,
          );
          canvas.drawOval(const Rect.fromLTWH(-6, -21, 12, 24), _ink);
          canvas.drawOval(const Rect.fromLTWH(-4, -19, 8, 21), _milk);
          canvas.drawOval(const Rect.fromLTWH(-2, -16, 4, 15), _rose);
        case EnemyKind.trapper: // 露水苔，叶尖挂着与陷阱同色的露珠。
          canvas.translate(0, -6);
          canvas.rotate(.73 + .19 * pulse);
          canvas.scale(.93, .82);
          canvas.drawPath(_leaf, tint);
          canvas.drawLine(const Offset(0, -1), const Offset(2, -21), _filament);
          canvas.drawCircle(const Offset(1, -22), 3.3, _wing);
          canvas.drawCircle(const Offset(0, -23), 1.7, _milk);
        case EnemyKind.popper: // 蓄力时收成一枚花苞，腾空时展开。
          canvas.translate(0, -3);
          canvas.rotate(
            airborne
                ? 1.2
                : warning
                ? .18
                : .64 + .14 * pulse,
          );
          canvas.scale(1.25, 1.28);
          canvas.drawPath(_petal, alert);
          canvas.drawLine(const Offset(0, -1), const Offset(0, -12), _filament);
        default:
          break;
      }
      canvas.restore();
    }

    if (shell) {
      // 露珠蜗牛的护甲由两颗星珠计数，缩壳时眼睛收回。
      canvas.drawOval(const Rect.fromLTWH(-21, 1, 42, 13), _ink);
      canvas.drawOval(const Rect.fromLTWH(-19, 3, 38, 9), _jade);
      if (!tucked) {
        for (final x in [6.0, 17.0]) {
          canvas.drawLine(Offset(x, -5), Offset(x, -16 + pulse), _filament);
          canvas.drawCircle(Offset(x, -17 + pulse), 3.4, alert);
        }
      }
    }
    if (!tucked) {
      canvas.save();
      canvas.translate(center, warning ? 2 : -stride.abs());
      final body = switch (kind) {
        EnemyKind.shell => const Rect.fromLTWH(-12, -11, 25, 22),
        EnemyKind.walker => const Rect.fromLTWH(-15, -13, 30, 27),
        EnemyKind.hopper => const Rect.fromLTWH(-17, -13, 34, 26),
        EnemyKind.trapper => const Rect.fromLTWH(-20, -11, 40, 23),
        EnemyKind.roller => const Rect.fromLTWH(-14, -14, 28, 28),
        _ => const Rect.fromLTWH(-18, -16, 36, 29),
      };
      canvas.drawOval(body, _ink);
      canvas.drawOval(body.deflate(1.8), warning ? _alarm : tint);
      canvas.drawOval(body.deflate(4.4), _mochi);
      if (kind == EnemyKind.popper) {
        for (final side in [-1.0, 1.0]) {
          canvas.drawArc(
            body.deflate(2.6),
            side > 0 ? -.83 : math.pi - .83,
            1.65,
            false,
            _filament,
          );
        }
      }
      for (final d in [-1.0, 1.0]) {
        final eye = Offset(1 + (shell ? 3.7 : 5.3) * d, -1);
        if (!warning && (kind == EnemyKind.trapper || pulse > .955)) {
          canvas.drawArc(
            Rect.fromCircle(center: eye, radius: 2),
            .15,
            math.pi - .3,
            false,
            _smile,
          );
        } else {
          canvas.drawCircle(eye, 2.25, _ink);
          canvas.drawCircle(eye + const Offset(.65, -.7), .7, _milk);
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(1 + 8 * d, 3),
            width: 3.8,
            height: 2.5,
          ),
          _rose,
        );
      }
      if (warning || kind == EnemyKind.walker) {
        canvas.drawCircle(const Offset(1, 3), warning ? 2.8 : 1.5, _ink);
      } else {
        canvas.drawArc(
          const Rect.fromLTWH(-1.5, 0, 5, 4.5),
          .14,
          math.pi - .28,
          false,
          _smile,
        );
      }
      if (kind == EnemyKind.hopper) {
        canvas.drawOval(const Rect.fromLTWH(-1, 0, 4, 2.4), _rose);
        for (final side in [-1.0, 1.0]) {
          final paw = Offset(side * 6, airborne ? 6 : 9 + stride * side);
          canvas.drawCircle(paw, 3.2, _ink);
          canvas.drawCircle(paw, 2.3, _milk);
        }
      }
      canvas.restore();
    }
    if (shell) {
      canvas.translate(tucked ? 0 : -9, tucked ? -5 : -3);
      canvas.rotate(stride * .11);
      final radius = tucked ? 20.0 : 14.9;
      canvas.drawCircle(Offset.zero, radius, _ink);
      canvas.drawCircle(Offset.zero, radius - 2, warning ? _alarm : _pearl);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius - 3.3),
        3.7,
        .65,
        false,
        _filament,
      );
      canvas.drawArc(
        const Rect.fromLTWH(-10, -10, 20, 20),
        .3,
        5.2,
        false,
        _filament,
      );
      for (var i = 0; i < hitPoints; i++) {
        canvas.drawCircle(Offset(-4 + i * 8, 0), 3.6, _milk);
      }
    } else if (kind == EnemyKind.roller) {
      // 花轮只按真实走过的距离转动，中间的脸不转。
      canvas.rotate(distance / 19);
      for (var i = 0; i < 8; i++) {
        canvas.rotate(math.pi / 4);
        canvas.drawOval(const Rect.fromLTWH(-4, -21, 8, 7), _ink);
        canvas.drawOval(const Rect.fromLTWH(-3, -20, 6, 5), alert);
      }
    }
    canvas.restore();
  }
}
