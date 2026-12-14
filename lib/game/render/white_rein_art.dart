import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/white_rein_pasture.dart';

/// 缰绳课：围栏、鞍架和路标是静态画面；鞍布同已经存在的台子一起晃，不参与判定。
abstract final class WhiteReinArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xff483344);
  static final _berry = Paint()..color = const Color(0xffad596c);
  static final _blush = Paint()..color = const Color(0xffeca19f);
  static final _honey = Paint()..color = const Color(0xffeabb6d);
  static final _mint = Paint()..color = const Color(0xff88c7ae);
  static final _cream = Paint()..color = const Color(0xffffedca);
  static final _mark = Paint()
    ..color = _ink.color
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final _heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-15, -3, -7, -11, 0, -5)
    ..cubicTo(7, -11, 15, -3, 0, 7)
    ..close();
  static final _decks = <int, Picture>{
    WhiteReinPasture.back.start: _recordDeck(
      WhiteReinPasture.back.end - WhiteReinPasture.back.start,
      _mint,
    ),
    WhiteReinPasture.forward.start: _recordDeck(
      WhiteReinPasture.forward.end - WhiteReinPasture.forward.start,
      _blush,
    ),
  };

  static Picture? deckAt(int column) => _decks[column];

  static Picture _recordDeck(int tiles, Paint canvasColor) {
    final r = PictureRecorder();
    final canvas = Canvas(r);
    final edge = tiles * _tile;
    final drape = Path()
      ..moveTo(0, 7)
      ..lineTo(edge, 7)
      ..lineTo(edge - 6, 23)
      ..cubicTo(edge * .73, 18, edge * .62, 36, edge * .48, 31)
      ..cubicTo(edge * .31, 22, edge * .19, 33, 6, 23)
      ..close();
    canvas.drawPath(drape, _ink);
    canvas.translate(0, -2);
    canvas.drawPath(drape, canvasColor);
    for (var x = 24.0; x < edge - 12; x += 24) {
      final y = 21 + math.sin(x / 31) * 2.3;
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, y)
          ..lineTo(x, y - 4)
          ..lineTo(x + 4, y)
          ..lineTo(x, y + 4)
          ..close(),
        _cream,
      );
    }
    return r.endRecording();
  }

  static void drawPasture(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final rails = Paint()
      ..color = const Color(0x90684b52)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final rope = Paint()
      ..color = const Color(0xbeedc589)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final petal = Paint()..color = const Color(0xcbe9a7a3);
    final rng = math.Random(102);
    for (var i = 0; i < 72; i++) {
      final x = -380 + i * 133.0;
      final y = -(6 + rng.nextDouble() * 25);
      final h = 15 + 21 * rng.nextDouble();
      final stalk = Path()
        ..moveTo(x - 21, y)
        ..quadraticBezierTo(x - 14, y - h * .75, x - 25, y - h)
        ..moveTo(x, y)
        ..quadraticBezierTo(x - 3, y - h * .75, x + 2, y - h - 10)
        ..moveTo(x + 14, y)
        ..quadraticBezierTo(x + 10, y - h * .5, x + 26, y - h + 3);
      canvas.drawPath(stalk, rope..strokeWidth = 1.25);
      canvas.drawOval(Rect.fromLTWH(x - 28, y - h - 2, 7, 4), petal);
      canvas.drawOval(Rect.fromLTWH(x - 1, y - h - 13, 7, 6), _cream);
      if (i % 2 == 0) {
        canvas.drawOval(Rect.fromLTWH(x + 22, y - h, 7, 4), petal);
      }
    }
    // 低矮木栏托着垂下的缰绳；只有开阔的草垛，没有再次过关楼。
    for (final (col, span, h) in [
      (8, 175.0, 87.0),
      (22, 215.0, 68.0),
      (44, 290.0, 84.0),
      (58, 240.0, 69.0),
      (72, 245.0, 99.0),
      (97, 292.0, 79.0),
      (116, 243.0, 86.0),
      (153, 287.0, 71.0),
      (173, 216.0, 82.0),
    ]) {
      final x = col * _tile;
      for (final lateral in [0.0, span / 2, span]) {
        final foot = x + lateral;
        canvas.drawLine(
          Offset(foot, 0),
          Offset(foot, -h),
          rails..strokeWidth = 9,
        );
        canvas.drawCircle(Offset(foot, -h), 6, _honey);
      }
      canvas.drawPath(
        Path()
          ..moveTo(x, -h + 14)
          ..quadraticBezierTo(x + span * .5, -h + 49, x + span, -h + 14)
          ..moveTo(x, -h + 38)
          ..lineTo(x + span, -h + 38),
        rails..strokeWidth = 5.2,
      );
      for (final dx in [span * .22, span * .64]) {
        canvas.drawPath(
          Path()
            ..moveTo(x + dx, -h + 25)
            ..quadraticBezierTo(x + dx + 8, -h + 65, x + dx + 21, -h + 47)
            ..quadraticBezierTo(x + dx + 26, -h + 38, x + dx + 13, -h + 32),
          rope..strokeWidth = 2.4,
        );
      }
    }

    // 岔路的两道缰绳：暖色回身拱向心，浅青箭头引导向前落脚。
    final sx = (WhiteReinPasture.spring.col + .5) * _tile;
    final sy = -WhiteReinPasture.spring.rise * _tile - 14;
    canvas.translate(sx, sy);
    final backInk = Paint()
      ..color = const Color(0xb2fff2d4)
      ..strokeWidth = 3.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final forwardInk = Paint()
      ..color = const Color(0xa05a937e)
      ..strokeWidth = 3.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(5, -27)
        ..quadraticBezierTo(19, -142, -80, -191)
        ..lineTo(-65, -189)
        ..moveTo(-80, -191)
        ..lineTo(-73, -173),
      backInk,
    );
    canvas.drawPath(
      Path()
        ..moveTo(22, -20)
        ..quadraticBezierTo(102, -106, 175, -99)
        ..lineTo(158, -108)
        ..moveTo(175, -99)
        ..lineTo(160, -90),
      forwardInk,
    );
    canvas.drawCircle(const Offset(-80, -212), 10, _berry);
    canvas.save();
    canvas.translate(-80, -212);
    canvas.scale(.62);
    canvas.drawPath(_heart, _cream);
    canvas.restore();
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 1 &&
      level == 2 &&
      (kind == EnemyKind.roller ||
          kind == EnemyKind.hopper ||
          kind == EnemyKind.shell);

  /// 木马、草卷与鞍毯甲沿用每只实体原有的动作时钟与可见范围。
  static void drawFoalYardEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double phase,
    required double distance,
    required bool warning,
    required bool airborne,
    required bool guarding,
    required int hp,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final trot = math.sin(phase);
    if (kind == EnemyKind.roller) {
      canvas.translate(0, -20);
      canvas.drawCircle(Offset.zero, 19.2, _ink);
      canvas.drawCircle(Offset.zero, 17.4, warning ? _berry : _honey);
      canvas.save();
      canvas.rotate(distance / 18);
      for (var i = 0; i < 4; i++) {
        canvas.drawArc(
          const Rect.fromLTWH(-15, -15, 30, 30),
          -.37,
          1.12,
          false,
          _mark,
        );
        canvas.drawOval(const Rect.fromLTWH(-3, -16, 6, 9), _cream);
        canvas.rotate(math.pi / 2);
      }
      canvas.restore();
      canvas.drawOval(const Rect.fromLTWH(-11, -9, 22, 20), _cream);
      canvas.translate(0, 1);
    } else if (kind == EnemyKind.hopper) {
      canvas.translate(0, airborne ? -3 : 0);
      for (final side in [-1.0, 1.0]) {
        final x = side * (10 + trot * 2);
        canvas.drawOval(Rect.fromLTWH(x - 5, -9, 10, 9), _ink);
        canvas.drawOval(Rect.fromLTWH(side * 7 - 3, -41, 7, 13), _ink);
        canvas.drawOval(Rect.fromLTWH(side * 7 - 1, -39, 3.5, 9), _blush);
      }
      final snout = RRect.fromLTRBR(
        -17,
        -34,
        19,
        -10,
        const Radius.circular(10),
      );
      canvas.drawRRect(snout, _ink);
      canvas.drawRRect(snout.deflate(2), warning ? _blush : _cream);
      canvas.drawOval(const Rect.fromLTWH(6, -27, 12, 12), _honey);
      canvas.drawRRect(
        RRect.fromLTRBR(-20, -18, -10, -5, const Radius.circular(5)),
        _berry,
      );
      canvas.drawLine(const Offset(-15, -15), const Offset(7, -15), _mark);
      canvas.translate(-2, -25);
    } else {
      canvas.drawOval(const Rect.fromLTWH(-20, -26, 40, 25), _ink);
      canvas.drawOval(
        const Rect.fromLTWH(-18, -24, 36, 20),
        guarding ? _honey : _cream,
      );
      final blanket = RRect.fromLTRBR(
        -21,
        -39,
        21,
        guarding ? -6 : -17,
        const Radius.circular(11),
      );
      canvas.drawRRect(blanket, _ink);
      canvas.drawRRect(blanket.deflate(2), warning ? _berry : _mint);
      for (final x in [if (hp > 1) -8.0, 8.0]) {
        canvas.drawCircle(Offset(x + trot, -29), 4.4, _ink);
        canvas.drawCircle(Offset(x + trot, -29), 3, _honey);
      }
      for (var x = -13.0; x < 17; x += 7) {
        final y = guarding ? -12.0 : -23.0;
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), _mark);
      }
      canvas.translate(0, -11);
    }
    if (!guarding) {
      for (final s in [-1.0, 1.0]) {
        canvas.drawOval(Rect.fromLTWH(s * 4.7 - 1.9, -3.3, 3.8, 5), _ink);
        canvas.drawOval(Rect.fromLTWH(s * 7.6 - 2, 1, 4, 2.4), _blush);
      }
      canvas.drawArc(
        const Rect.fromLTWH(-2.4, .2, 4.8, 4.8),
        0,
        math.pi,
        false,
        _mark,
      );
    }
    canvas.restore();
  }
}
