import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/dawn_tide_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 挡板按实体顺序盖住过来的浪，不挡在噜妹前面。
class DawnTideShelter extends PositionComponent {
  DawnTideShelter(double floor)
    : super(
        position: Vector2(
          DawnTideCourse.breakwater.left * GameConstants.tileSize,
          floor,
        ),
        priority: 22,
      );

  @override
  void render(Canvas canvas) => canvas.drawPicture(DawnTideArt.shelter);
}

/// 码头是原画前的第二道岸线。水纹、布篷与廊柱全部录制，逐帧只画短暂的潮头和敌人。
abstract final class DawnTideArt {
  static const _tile = GameConstants.tileSize;
  static final _teal = Paint()..color = const Color(0xff4db3ae);
  static final _ink = Paint()..color = const Color(0xff423953);
  static final _plum = Paint()..color = const Color(0xff815a90);
  static final _rose = Paint()..color = const Color(0xffe97f8c);
  static final _cream = Paint()..color = const Color(0xffffecc7);
  static final _shell = Paint()..color = const Color(0xffffb3a6);
  static final _gold = Paint()..color = const Color(0xfff5c87e);
  static final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7
    ..strokeCap = StrokeCap.round
    ..color = _ink.color;

  static final Picture shelter = _recordShelter();

  static Picture _recordShelter() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final width =
        (DawnTideCourse.breakwater.right - DawnTideCourse.breakwater.left) *
        _tile;
    canvas.drawRRect(
      RRect.fromLTRBR(0, -10, width, 0, const Radius.circular(4)),
      _teal,
    );
    canvas.drawRect(Rect.fromLTWH(width - 20, -75, 20, 75), _ink);
    canvas.drawRect(Rect.fromLTWH(width - 17, -70, 14, 67), _gold);
    canvas.drawRRect(
      RRect.fromLTRBR(
        width - 29,
        -79,
        width + 5,
        -66,
        const Radius.circular(4),
      ),
      _plum,
    );
    final m = width / 2;
    final dry = Path()
      ..moveTo(m, -116)
      ..lineTo(m + 20, -105)
      ..lineTo(m + 16, -84)
      ..quadraticBezierTo(m + 8, -76, m, -72)
      ..quadraticBezierTo(m - 13, -78, m - 17, -85)
      ..lineTo(m - 21, -105)
      ..close();
    canvas.drawPath(dry, _cream);
    canvas.drawPath(dry, _line);
    final tear = Path()
      ..moveTo(m, -106)
      ..quadraticBezierTo(m + 14, -88, m, -86)
      ..quadraticBezierTo(m - 14, -88, m, -106)
      ..close();
    canvas.drawPath(tear, _teal);
    canvas.drawLine(Offset(m - 11, -103), Offset(m + 12, -83), _line);
    return recorder.endRecording();
  }

  static void drawPier(
    Canvas canvas,
    double floor,
    double extension,
    double width,
  ) {
    canvas.save();
    canvas.translate(0, floor);
    final marina = Paint()
      ..shader = Gradient.linear(
        const Offset(0, -215),
        const Offset(0, 0),
        const [
          Color(0x00418196),
          Color(0x654c9ca6),
          Color(0xae397f92),
          Color(0xdb608497),
        ],
        const [0, .43, .81, 1],
      );
    canvas.drawRect(
      Rect.fromLTRB(-extension, -215, width + extension, 25),
      marina,
    );
    final stripe = Paint()
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xa6f4b5a1);
    final rng = math.Random(520);
    for (var i = 0; i < 216; i++) {
      final x = -650 + i * 63 + rng.nextDouble() * 96;
      final y = -13.0 - rng.nextDouble() * 152;
      if (x >= width + extension) break;
      stripe
        ..color =
            (i % 4 == 0 ? const Color(0xffffbeac) : const Color(0xffd3efe7))
                .withValues(alpha: (1 + y / 170).clamp(.0, 1) * .48)
        ..strokeWidth = 1.1 + rng.nextDouble() * 1.6;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 18 + rng.nextDouble() * 61, y),
        stripe,
      );
    }

    // 两三艘小帆影而不是会误当平台的交通工具：只画船帆，压低轮廓亮度。
    final sail = Paint()..color = const Color(0x8affefce);
    final pier = Paint()..color = const Color(0x9461586f);
    for (final (col, rise, scale) in [
      (9, 145.0, .68),
      (59, 163.0, .58),
      (78, 166.0, .55),
      (106, 154.0, .74),
      (148, 143.0, .82),
      (202, 160.0, .63),
      (236, 148.0, .60),
    ]) {
      canvas.save();
      canvas.translate(col * _tile, -rise);
      canvas.scale(scale);
      canvas.drawPath(
        Path()
          ..moveTo(-38, 0)
          ..quadraticBezierTo(-10, 18, 27, 0)
          ..close(),
        pier,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-4, -46)
          ..lineTo(-4, -4)
          ..lineTo(-31, -4)
          ..close(),
        sail,
      );
      canvas.drawPath(
        Path()
          ..moveTo(2, -36)
          ..lineTo(26, -6)
          ..lineTo(2, -6)
          ..close(),
        sail,
      );
      canvas.restore();
    }

    // 鱼市和早饭铺：帆布的四道弧不进障碍间隙，支柱与灯都只在背景。
    final canvasShade = Paint()..color = const Color(0x6e744860);
    final trim = Paint()..color = const Color(0x9cffedce);
    for (final (col, tone, shade) in [
      (17, const Color(0xffd98485), 1.0),
      (34, const Color(0xff75bdb4), .80),
      (98, const Color(0xffe7af82), .83),
      (125, const Color(0xffc985a5), .95),
      (154, const Color(0xff63b1b3), .77),
      (178, const Color(0xffe59699), .89),
      (231, const Color(0xffe6ad87), 1.0),
    ]) {
      canvas.save();
      canvas.translate(col * _tile, 0);
      canvas.scale(shade);
      for (final side in [-1.0, 1.0]) {
        final x = side * 103;
        canvas.drawRect(Rect.fromLTWH(x - 3, -185, 6, 185), pier);
        canvas.drawRRect(
          RRect.fromLTRBR(x - 12, -133, x + 12, -104, const Radius.circular(5)),
          trim,
        );
      }
      canvas.drawRRect(
        RRect.fromLTRBR(-114, -127, 114, -97, const Radius.circular(5)),
        canvasShade,
      );
      final colored = Paint()..color = tone;
      for (var i = 0; i < 6; i++) {
        final x = -114.0 + i * 38;
        canvas.drawPath(
          Path()
            ..moveTo(x + 10, -195)
            ..lineTo(x + 48, -195)
            ..lineTo(x + 38, -140)
            ..quadraticBezierTo(x + 19, -124, x, -140)
            ..close(),
          i.isOdd ? trim : colored,
        );
      }
      canvas.drawRect(const Rect.fromLTWH(-104, -195, 228, 3), _cream);
      canvas.drawCircle(const Offset(0, -112), 12, _cream);
      canvas.drawPath(
        Path()
          ..moveTo(-6, -110)
          ..quadraticBezierTo(0, -120, 6, -110)
          ..quadraticBezierTo(0, -104, -6, -110)
          ..close(),
        _teal,
      );
      canvas.restore();
    }

    // 水尺和盘起的绳缆在真正出现起泡提示的位置，不另摆虚假触发标。
    canvas.save();
    canvas.translate(DawnTideCourse.signalColumn * _tile, 0);
    canvas.drawRRect(
      RRect.fromLTRBR(-8, -110, 8, -4, const Radius.circular(4)),
      _ink,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(-5, -107, 5, -6, const Radius.circular(3)),
      _cream,
    );
    for (var i = 0; i < 8; i++) {
      final y = -100.0 + i * 11;
      canvas.drawLine(Offset(-6, y), Offset(i.isOdd ? 4 : 12, y), _line);
    }
    canvas.drawCircle(const Offset(0, -113), 11, _ink);
    canvas.drawCircle(const Offset(0, -113), 9, _gold);
    canvas.drawCircle(const Offset(0, -113), 5, _cream);
    canvas.drawOval(const Rect.fromLTWH(-30, -10, 60, 10), _ink);
    canvas.drawOval(const Rect.fromLTWH(-22, -9, 44, 6), _gold);
    canvas.restore();
    canvas.restore();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 4 &&
      level == 2 &&
      (kind == EnemyKind.roller ||
          kind == EnemyKind.popper ||
          kind == EnemyKind.trapper);

  static void drawHarborEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double phase,
    required double distance,
    required bool warning,
    required bool airborne,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 48, hitSize.height / 44);
    canvas.clipRect(const Rect.fromLTWH(-24, -44, 48, 44), doAntiAlias: false);
    final wiggle = math.sin(phase);
    if (kind == EnemyKind.roller) {
      // 滚动海螺的槽将速度画出来，夹子只在朝向时打开。
      canvas.translate(0, -20);
      canvas.drawCircle(Offset.zero, 19.5, _ink);
      canvas.drawCircle(Offset.zero, 17.6, warning ? _rose : _shell);
      canvas.save();
      canvas.rotate(distance / 17);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(3, -7, 11, -4, 9, 4)
          ..cubicTo(5, 15, -16, 8, -12, -6)
          ..quadraticBezierTo(-10, -14, 2, -15),
        _line,
      );
      canvas.restore();
      canvas.drawRRect(
        RRect.fromLTRBR(-14, 1, 17, 13, const Radius.circular(6)),
        _cream,
      );
      canvas.translate(6, 5);
    } else if (kind == EnemyKind.popper) {
      // 浮球鱼缩低蓄势，升空后露出尾鳍；落地震波仍由已有怪物控制。
      canvas.translate(
        0,
        warning
            ? 5
            : airborne
            ? -2
            : 0,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-5, -10)
          ..lineTo(-24, -25)
          ..lineTo(-16, -8)
          ..close(),
        _teal,
      );
      canvas.drawOval(const Rect.fromLTWH(-20, -38, 40, 34), _ink);
      canvas.drawOval(
        const Rect.fromLTWH(-17, -35, 34, 28),
        warning ? _rose : _gold,
      );
      canvas.drawOval(const Rect.fromLTWH(-15, -21, 30, 14), _cream);
      for (final x in [-9.0, 2.0, 12.0]) {
        final tip = math.sin(phase + x) * 2;
        canvas.drawCircle(Offset(x, -31 + tip), 1.9, _ink);
      }
      canvas.translate(4, -23);
    } else {
      // 紫墨章鱼先卷触手再撒糖浆。足部摆动不越界，不改变减速范围。
      for (final x in [-15.0, -5.0, 5.0, 15.0]) {
        final swing = (warning ? 3 : wiggle * 3) * math.sin(x);
        canvas.drawOval(Rect.fromLTWH(x - 4 + swing, -12, 10, 11), _ink);
        canvas.drawOval(Rect.fromLTWH(x - 2 + swing, -10, 6, 7), _plum);
      }
      canvas.drawOval(const Rect.fromLTWH(-18, -38, 36, 32), _ink);
      canvas.drawOval(
        const Rect.fromLTWH(-16, -36, 32, 28),
        warning ? _rose : _plum,
      );
      canvas.drawOval(const Rect.fromLTWH(-11, -26, 22, 16), _cream);
      canvas.drawOval(const Rect.fromLTWH(-10, -34, 9, 5), _shell);
      canvas.translate(0, -20);
    }
    for (final side in [-1.0, 1.0]) {
      final x = side * 4.9;
      canvas.drawOval(Rect.fromLTWH(x - 1.6, -3, 3.2, 4.8), _ink);
      canvas.drawOval(Rect.fromLTWH(x + side * 2.3 - 1.5, .3, 3, 2.8), _rose);
    }
    canvas.drawArc(const Rect.fromLTWH(-2, 0, 4, 5), 0, math.pi, false, _line);
    canvas.restore();
  }
}
