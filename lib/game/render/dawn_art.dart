import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';

/// 城市在跑道上从蓝调变到晨光，不依赖播放进度或计时器。街景录入地形
/// Picture，车体跟随现成的移动台，敌人只读取动作状态。
abstract final class DawnArt {
  static const _tile = GameConstants.tileSize;
  static final _ink = Paint()..color = const Color(0xff422d48);
  static final _teal = Paint()..color = const Color(0xff278b89);
  static final _mint = Paint()..color = const Color(0xff9ce4cc);
  static final _paper = Paint()..color = const Color(0xfffff3d9);
  static final _peach = Paint()..color = const Color(0xffff9e96);
  static final _berry = Paint()..color = const Color(0xffce4360);
  static final _honey = Paint()..color = const Color(0xffffc55c);
  static final _stroke = Paint()
    ..color = _ink.color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2;
  static final _heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-16, -3, -5, -11, 0, -5)
    ..cubicTo(5, -11, 16, -3, 0, 7)
    ..close();

  static void drawMorning(Canvas canvas, double floor, double extension) {
    canvas.save();
    canvas.translate(0, floor);
    const sunrise = 108 * _tile;
    canvas.drawRect(
      Rect.fromLTRB(-extension, -floor, sunrise, 0),
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          Offset(sunrise, 0),
          const [
            Color(0x501b275e),
            Color(0x34583f79),
            Color(0x1adc7483),
            Color(0x00ffc182),
          ],
          const [0, .38, .69, 1],
        ),
    );
    final star = Paint()..color = const Color(0xbbfff4d6);
    for (var i = 0; i < 39; i++) {
      final x = (i * 79 - 550).toDouble();
      final y = -(245 + (i * 113) % 214).toDouble();
      canvas.drawCircle(Offset(x, y), i % 4 == 0 ? 2.5 : 1.3, star);
      if (i % 4 == 0) canvas.drawOval(Rect.fromLTWH(x - 1, y - 6, 2, 12), star);
    }
    _drawViaduct(canvas);
    _drawStationClock(canvas);
    _drawTickets(canvas);
    canvas.restore();
  }

  static void _drawViaduct(Canvas canvas) {
    // 铸铁高架与站梯。铁轨在车轮下，透空的拱门让地面威胁和下蹲入口清晰可见。
    const car = LevelCatalog.dawnTrain;
    final lineY = 73 - car.rise * _tile;
    final start = (car.start - 2) * _tile;
    final span = (car.length + 4) * _tile / 4;
    final iron = Paint()..color = const Color(0x92604c67);
    for (var i = 0; i < 4; i++) {
      final x = start + span * i;
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x, lineY)
          ..relativeLineTo(span, 0)
          ..lineTo(x + span, 0)
          ..relativeLineTo(-7, 0)
          ..lineTo(x + span - 7, lineY + 113)
          ..cubicTo(
            x + span - 7,
            lineY - 18,
            x + 7,
            lineY - 18,
            x + 7,
            lineY + 113,
          )
          ..lineTo(x + 7, 0)
          ..close(),
        iron,
      );
    }
    final beam = Paint()..color = const Color(0x99ffe2bb);
    canvas.drawRect(Rect.fromLTWH(start, lineY, span * 4, 6), iron);
    canvas.drawRect(Rect.fromLTWH(start, lineY, span * 4, 1.5), beam);
    final lamp = Paint()
      ..shader = Gradient.radial(Offset.zero, 84, const [
        Color(0xaaffc963),
        Color(0x00ffdba8),
      ]);
    for (final col in [4, 29, 52, 69, 86, 100, 146, 203]) {
      canvas.save();
      canvas.translate(col * _tile, 0);
      final y = (col == 69 || col == 86) ? lineY + 25 : -159.0;
      canvas.drawRect(Rect.fromLTRB(-4, y, 4, 0), iron);
      canvas.drawRect(Rect.fromLTWH(-3, y, 1.8, -y), beam);
      canvas.translate(0, y);
      if (col < 100) canvas.drawCircle(Offset.zero, 84, lamp);
      canvas.drawOval(const Rect.fromLTWH(-12, -22, 24, 29), iron);
      canvas.drawOval(
        const Rect.fromLTWH(-8, -19, 16, 23),
        col < 100 ? _paper : beam,
      );
      canvas.drawRect(const Rect.fromLTWH(-15, -23, 30, 5), iron);
      canvas.restore();
    }
    lamp.shader?.dispose();
  }

  static void _drawStationClock(Canvas canvas) {
    // 站前时钟指向 5:20，转角同时标出上层追时和低廊取心，不遮住起跳点。
    canvas.save();
    canvas.translate(52 * _tile, -230);
    canvas.drawCircle(Offset.zero, 50, _ink);
    canvas.drawCircle(Offset.zero, 46, _honey);
    canvas.drawCircle(Offset.zero, 41, _paper);
    for (var i = 0; i < 12; i++) {
      canvas.drawCircle(const Offset(0, -35), i % 3 == 0 ? 3 : 1.6, _ink);
      canvas.rotate(math.pi / 6);
    }
    final hand = Paint()
      ..color = _ink.color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    canvas.drawLine(Offset.zero, const Offset(7.5, 20.6), hand);
    canvas.drawLine(Offset.zero, const Offset(26, 15), hand..strokeWidth = 3.2);
    canvas.drawCircle(Offset.zero, 5, _berry);
    canvas.drawPath(
      Path()
        ..moveTo(67, 0)
        ..lineTo(98, -26)
        ..lineTo(80, -26)
        ..moveTo(98, -26)
        ..lineTo(96, -8),
      hand
        ..color = _paper.color
        ..strokeWidth = 6
        ..style = PaintingStyle.stroke,
    );
    canvas.translate(0, 109);
    canvas.drawPath(
      Path()
        ..moveTo(35, 0)
        ..lineTo(76, 0)
        ..lineTo(62, -12)
        ..moveTo(76, 0)
        ..lineTo(62, 12),
      hand,
    );
    canvas.drawCircle(Offset.zero, 22, _ink);
    canvas.drawCircle(Offset.zero, 19, _paper);
    canvas.scale(1.5);
    canvas.drawPath(_heart, _berry);
    canvas.restore();
  }

  static void _drawTickets(Canvas canvas) {
    // 终点站两张相靠的车票。呼应阳台上的两张合照。
    canvas.save();
    canvas.translate(203 * _tile, -118);
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.rotate(side * .36);
      canvas.translate(side * 16, 0);
      final ticket = RRect.fromLTRBR(
        -22,
        -38,
        22,
        36,
        const Radius.circular(6),
      );
      canvas.drawRRect(ticket, _ink);
      canvas.drawRRect(ticket.deflate(3), side < 0 ? _mint : _peach);
      canvas.translate(0, -11);
      canvas.scale(1.3);
      canvas.drawPath(_heart, _paper);
      for (var x = -12.0; x < 14; x += 6) {
        canvas.drawLine(Offset(x, 18), Offset(x + 2, 18), _stroke);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  /// 只录制一次；车顶的承重面、方向提示和载人位移仍由 StagePlatform 处理。
  static final Picture train = _buildTrain();

  static Picture _buildTrain() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final width = LevelCatalog.dawnTrain.length * _tile / 3;
    final window = Paint()
      ..shader = Gradient.linear(
        const Offset(0, 20),
        const Offset(0, 50),
        const [Color(0xffffedb4), Color(0xffffac79)],
      );
    // 车窗映着晨光，联结处放在门框之后，移动时三节车厢仍连成一列。
    canvas.drawRect(Rect.fromLTWH(8, 35, width * 3 - 16, 13), _ink);
    for (var i = 0; i < 3; i++) {
      for (final x in [26.0, width - 26]) {
        canvas.drawCircle(Offset(x, 62), 11, _ink);
        canvas.drawCircle(Offset(x, 62), 6.5, _honey);
        canvas.drawCircle(Offset(x, 62), 3, _ink);
      }
      final carriage = RRect.fromLTRBR(
        2,
        8,
        width - 2,
        63,
        const Radius.circular(13),
      );
      canvas.drawRRect(carriage, _ink);
      canvas.drawRRect(carriage.deflate(3), _teal);
      canvas.drawRect(Rect.fromLTWH(5, 16, width - 10, 1.5), _mint);
      canvas.drawRect(Rect.fromLTWH(5, 47, width - 10, 5), _paper);
      canvas.drawRect(Rect.fromLTWH(5, 52, width - 10, 2), _honey);
      for (var j = 0; j < 6; j++) {
        final x = 14.0 + j * 31;
        final pane = RRect.fromLTRBR(
          x,
          19,
          x + 25,
          43,
          const Radius.circular(6),
        );
        canvas.drawRRect(pane, _ink);
        canvas.drawRRect(pane.deflate(2), window);
        canvas.drawRect(Rect.fromLTWH(x + 5, 24, 2, 13), _paper);
        if (j == 1 && i == 1 || j == 4 && i == 2) {
          canvas.drawCircle(Offset(x + 14, 33), 6.5, _teal);
          canvas.drawCircle(Offset(x + 9, 28), 3, _teal);
          canvas.drawCircle(Offset(x + 19, 28), 3, _teal);
          canvas.drawOval(Rect.fromLTWH(x + 6, 36, 16, 5), _teal);
        }
      }
      canvas.save();
      canvas.translate(width / 2, 50);
      canvas.drawCircle(Offset.zero, 10, _paper);
      canvas.drawPath(_heart, _berry);
      canvas.restore();
      canvas.translate(width, 0);
    }
    return recorder.endRecording();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 4 &&
      level == 0 &&
      switch (kind) {
        EnemyKind.shell ||
        EnemyKind.roller ||
        EnemyKind.swooper ||
        EnemyKind.popper ||
        EnemyKind.trapper ||
        EnemyKind.hopper => true,
        _ => false,
      };

  static final _brass = Paint()
    ..shader = Gradient.linear(
      const Offset(-17, -24),
      const Offset(19, -10),
      const [Color(0xffd46e3b), Color(0xffffe591), Color(0xffec9650)],
      const [0, .38, 1],
    );
  static final _wing = Path()
    ..moveTo(-3, -4)
    ..lineTo(-22, -17)
    ..lineTo(-14, 0)
    ..lineTo(-3, 4)
    ..close();
  static final _bell = Path()
    ..moveTo(-21, -8)
    ..cubicTo(-11, -15, -19, -34, 0, -34)
    ..cubicTo(19, -34, 11, -15, 21, -8)
    ..lineTo(21, -5)
    ..lineTo(-21, -5)
    ..close();

  /// 保留外围的受击闪烁、落点、预警和进攻判定。压缩、振翅和收铃只在命中框内发生。
  static void drawEnemy(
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
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final stride = math.sin(distance / 6);
    final accent = warning ? _berry : _teal;
    canvas.translate(0, warning ? 1.5 : -stride.abs() * 1.3);
    switch (kind) {
      case EnemyKind.shell:
        // 双铃闹钟。受损掉一只铃，缩壳时金属百叶合上。
        for (final side in [-1.0, 1.0]) {
          final x = side * (10 + stride * 2);
          canvas.drawOval(Rect.fromLTWH(x - 5, -7, 10, 7), _ink);
          if (hitPoints < 2 && side < 0) continue;
          final bell = Offset(side * (guarding ? 8 : 13), guarding ? -29 : -34);
          canvas.drawCircle(bell, 8, _ink);
          canvas.drawCircle(bell, 6, _honey);
        }
        canvas.translate(0, guarding ? -15 : -19);
        canvas.drawCircle(Offset.zero, 18.5, _ink);
        canvas.drawCircle(Offset.zero, 16.4, accent);
        canvas.drawCircle(Offset.zero, 13, guarding ? _mint : _paper);
        if (guarding) {
          for (final y in [-6.0, 0.0, 6.0]) {
            canvas.drawLine(Offset(-10, y), Offset(10, y), _stroke);
          }
        } else {
          canvas.drawLine(const Offset(0, -8), const Offset(3, -5), _stroke);
          canvas.drawLine(const Offset(0, -8), const Offset(1, -3), _stroke);
          canvas.translate(0, 3);
        }
      case EnemyKind.roller:
        // 滚行邮包：缎带随走距转动，蓄力时邮袋由青转红。
        canvas.translate(0, -20);
        canvas.drawCircle(Offset.zero, 20, _ink);
        canvas.drawCircle(Offset.zero, 18, accent);
        canvas.save();
        canvas.rotate(distance / 18);
        for (var i = 0; i < 6; i++) {
          canvas.drawOval(const Rect.fromLTWH(-2, -17, 4, 6), _honey);
          canvas.rotate(math.pi / 3);
        }
        canvas.restore();
        canvas.drawCircle(Offset.zero, 12, _paper);
        canvas.drawRRect(
          RRect.fromLTRBR(-7, -22, 7, -15, const Radius.circular(2)),
          _ink,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(-4, -20, 4, -17, const Radius.circular(1)),
          _mint,
        );
      case EnemyKind.swooper:
        // 信鸥：悬停拍翼、俯冲前收翼，胸前一颗封蜡。
        canvas.translate(0, airborne ? -18 : -13);
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1);
          canvas.rotate(warning ? -.9 : math.sin(clock * 1.65) * .48);
          canvas.drawPath(_wing, _paper);
          canvas.drawPath(_wing, _stroke);
          canvas.restore();
        }
        canvas.drawOval(const Rect.fromLTWH(-14, -15, 28, 30), _ink);
        canvas.drawOval(const Rect.fromLTWH(-12, -13, 24, 26), _paper);
        canvas.drawRRect(
          RRect.fromLTRBR(-11, 4, 11, 14, const Radius.circular(3)),
          accent,
        );
        canvas.save();
        canvas.translate(0, 9);
        canvas.scale(.51);
        canvas.drawPath(_heart, _peach);
        canvas.restore();
        canvas.translate(0, -3);
      case EnemyKind.popper:
        // 报站铃：蓄力蹲低，腾空时铃舌伸出；震波仍由原实体发出。
        canvas.scale(
          1,
          warning
              ? .70
              : airborne
              ? 1
              : .91,
        );
        canvas.drawCircle(const Offset(0, -35), 6, _ink);
        canvas.drawCircle(const Offset(0, -35), 3, _peach);
        canvas.drawCircle(Offset(stride * 2, airborne ? -4 : -6), 5, _ink);
        canvas.drawPath(_bell, warning ? _berry : _brass);
        canvas.drawPath(_bell, _stroke);
        canvas.drawRRect(
          RRect.fromLTRBR(-21, -10, 21, -5, const Radius.circular(3)),
          accent,
        );
        canvas.translate(0, -20);
      case EnemyKind.trapper:
        // 早咖啡：杯套提示糖浆蓄力，泡沫随脚步晃动。
        canvas.drawCircle(const Offset(14, -17), 9, _ink);
        canvas.drawCircle(const Offset(14, -17), 6, _honey);
        final cup = RRect.fromLTRBR(-17, -30, 15, -2, const Radius.circular(7));
        canvas.drawRRect(cup, _ink);
        canvas.drawRRect(cup.deflate(2), _paper);
        canvas.drawRect(const Rect.fromLTWH(-15, -24, 28, 16), accent);
        for (final x in [-10.0, 0.0, 10.0]) {
          final puff = Offset(x, -32 + math.sin(clock + x) * 2);
          canvas.drawCircle(puff, 7, _ink);
          canvas.drawCircle(puff, 5.5, _paper);
        }
        canvas.drawRRect(
          RRect.fromLTRBR(-20, -31, 18, -25, const Radius.circular(3)),
          _brass,
        );
        canvas.translate(-1, -16);
      case EnemyKind.hopper:
        // 破壳雏鸟：脚收起时露出整片蛋壳。
        for (final side in [-1.0, 1.0]) {
          if (!airborne) {
            canvas.drawOval(
              Rect.fromLTWH(side * (10 + stride * 2) - 5, -7, 10, 6),
              _ink,
            );
          }
          canvas.drawOval(Rect.fromLTWH(side * 4 - 3, -41, 7, 12), _berry);
        }
        canvas.drawOval(const Rect.fromLTWH(-18, -36, 36, 33), _ink);
        canvas.drawOval(
          const Rect.fromLTWH(-16, -34, 32, 29),
          warning ? _peach : _honey,
        );
        canvas.drawArc(
          const Rect.fromLTWH(-19, -27, 38, 24),
          0,
          math.pi,
          false,
          _ink,
        );
        canvas.drawArc(
          const Rect.fromLTWH(-17, -28, 34, 23),
          0,
          math.pi,
          false,
          _paper,
        );
        canvas.translate(0, -23);
      default:
        canvas.restore();
        return;
    }
    if (!guarding) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(Rect.fromLTWH(side * 5.2 - 2, -3, 4, 5.8), _ink);
        canvas.drawCircle(Offset(side * 5.2 + .4, -1.8), .8, _paper);
        canvas.drawOval(Rect.fromLTWH(side * 8.7 - 2.2, 2, 4.4, 2.6), _peach);
        if (warning) {
          canvas.drawLine(Offset(side * 8, -6), Offset(side * 3, -3), _stroke);
        }
      }
      canvas.drawArc(
        const Rect.fromLTWH(-2.5, 1, 5, 5),
        0,
        math.pi,
        false,
        _stroke,
      );
    }
    canvas.restore();
  }
}
