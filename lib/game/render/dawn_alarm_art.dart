import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/dawn_alarm_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 睡铃不是可阻挡的砖：只有脚踩进它的范围并真正完成下砸才会唤醒。
class DawnAlarm extends PositionComponent {
  DawnAlarm(Vector2 at)
    : super(
        position: at,
        anchor: Anchor.bottomCenter,
        size: Vector2(112, 160),
        priority: 12,
      );

  bool awake = false;
  double _pulse = 0;
  final _paint = Paint();

  bool wakeAt(Vector2 feet) {
    if (awake || (feet.x - x).abs() > 47 || (feet.y - y).abs() > 7) {
      return false;
    }
    awake = true;
    _pulse = 1;
    return true;
  }

  @override
  void update(double dt) {
    _pulse = math.max(0, _pulse - dt * 1.8);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPicture(awake ? DawnAlarmArt.woken : DawnAlarmArt.sleeping);
    if (_pulse == 0) return;
    _paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..color = const Color(0xfffef3c8).withValues(alpha: .85 * _pulse);
    for (final side in [-1.0, 1.0]) {
      final radius = 45 + (1 - _pulse) * 52;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(56, 62), radius: radius),
        side < 0 ? 2.6 : -.54,
        1.1,
        false,
        _paint,
      );
    }
  }
}

/// 只有第二关使用铸铜钟面、露水沟和折叠桥。图片先录制成矢量 Picture，
/// 走动时不重建路径；响铃阶段只画两段声波，不加渐变滤镜或新素材。
abstract final class DawnAlarmArt {
  static const _tile = GameConstants.tileSize;
  static final _brass = Paint()..color = const Color(0xffc36c50);
  static final _cream = Paint()..color = const Color(0xfffff2d4);
  static final _cocoa = Paint()..color = const Color(0xff502f4c);
  static final _leaf = Paint()..color = const Color(0xff6ac3b2);
  static final _rose = Paint()..color = const Color(0xffe96c84);
  static final _salt = Paint()..color = const Color(0xffd6ad67);
  static final _detail = Paint()
    ..color = _cocoa.color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.4;
  static final sleeping = _recordClock(false);
  static final woken = _recordClock(true);

  static Picture _recordClock(bool awake) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..translate(56, 160);
    final plate = RRect.fromLTRBR(-55, -13, 55, 0, const Radius.circular(4));
    canvas.drawRRect(plate, _cocoa);
    canvas.drawRRect(plate.deflate(2), awake ? _leaf : _rose);
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(side * 28, -128), 14, _brass);
      canvas.drawCircle(Offset(side * 27, -130), 9, _salt);
      canvas.drawRRect(
        RRect.fromLTRBR(
          side * 17 - 4,
          -51,
          side * 17 + 4,
          -35,
          const Radius.circular(3),
        ),
        _cocoa,
      );
    }
    canvas.drawCircle(const Offset(0, -93), 41, _cocoa);
    canvas.drawCircle(const Offset(0, -93), 38, _brass);
    canvas.drawCircle(const Offset(0, -93), 31, _cream);
    for (var i = 0; i < 12; i++) {
      final theta = i * math.pi / 6;
      canvas.drawCircle(
        Offset(25 * math.sin(theta), -93 - 25 * math.cos(theta)),
        1.5,
        _brass,
      );
    }
    canvas.drawLine(const Offset(0, -93), const Offset(14, -85), _detail);
    canvas.drawLine(
      const Offset(0, -93),
      Offset(awake ? 1.5 : 4, awake ? -106 : -81),
      _detail,
    );
    if (awake) {
      for (final dx in [-11.0, 11.0]) {
        canvas.drawCircle(Offset(dx, -100), 2.6, _cocoa);
      }
      canvas.drawArc(
        const Rect.fromLTWH(-5, -91, 10, 8),
        0,
        math.pi,
        false,
        _detail,
      );
    } else {
      for (final dx in [-11.0, 11.0]) {
        canvas.drawArc(
          Rect.fromLTWH(dx - 3, -104, 6, 6),
          0,
          math.pi,
          false,
          _detail,
        );
      }
      // 下箭头印在踏板正上方，倾斜双铃明确这不是普通道具。
      canvas.drawPath(
        Path()
          ..moveTo(-2, -34)
          ..lineTo(2, -34)
          ..lineTo(2, -26)
          ..lineTo(10, -26)
          ..lineTo(0, -16)
          ..lineTo(-10, -26)
          ..lineTo(-2, -26)
          ..close(),
        _rose,
      );
    }
    return recorder.endRecording();
  }

  static final bridge = _recordBridge();
  static Picture _recordBridge() {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (var i = 0; i < DawnAlarmCourse.crossingTiles; i++) {
      final x = i * _tile;
      final joint = RRect.fromLTRBR(
        x + 1,
        6,
        x + _tile - 1,
        34,
        const Radius.circular(5),
      );
      canvas.drawRRect(joint, _cocoa);
      canvas.drawRRect(joint.deflate(2), i.isEven ? _leaf : _brass);
      canvas.drawLine(Offset(x + 6, 21), Offset(x + _tile - 6, 25), _detail);
      canvas.drawCircle(Offset(x + _tile / 2, 23), 4, _salt);
    }
    return recorder.endRecording();
  }

  static bool applies(int? world, int? level, EnemyKind kind) =>
      world == 4 &&
      level == 1 &&
      (kind == EnemyKind.popper || kind == EnemyKind.trapper);

  /// 木布谷跟着脚步摆翅，铜摆锤抬升蓄力。预警范围、陷阱、震波仍由实体负责。
  static void drawWorkshopEnemy(
    Canvas canvas, {
    required EnemyKind kind,
    required Size hitSize,
    required double phase,
    required bool warning,
    required bool airborne,
  }) {
    canvas.save();
    canvas.scale(hitSize.width / 42, hitSize.height / 36);
    canvas.clipRect(const Rect.fromLTWH(-21, -36, 42, 36), doAntiAlias: false);
    final swing = math.sin(phase) * 3.4;
    if (kind == EnemyKind.trapper) {
      canvas.translate(0, -1.5 - swing.abs() / 2);
      final body = RRect.fromLTRBR(-17, -26, 17, 0, const Radius.circular(10));
      canvas.drawRRect(body, _cocoa);
      canvas.drawRRect(body.deflate(2), warning ? _rose : _brass);
      canvas.drawPath(
        Path()
          ..moveTo(-20, -24)
          ..lineTo(0, -36)
          ..lineTo(20, -24)
          ..close(),
        _cocoa,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-15, -24)
          ..lineTo(0, -33)
          ..lineTo(15, -24)
          ..close(),
        _salt,
      );
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromLTWH(side * 12 - 5, -16 + side * swing, 11, 9),
          _cream,
        );
      }
      canvas.drawOval(const Rect.fromLTWH(-9, -22, 18, 19), _leaf);
      canvas.translate(0, -13);
    } else {
      canvas.translate(
        0,
        warning
            ? 3
            : airborne
            ? -1.5
            : 0,
      );
      final frame = RRect.fromLTRBR(-18, -29, 18, -2, const Radius.circular(7));
      canvas.drawRRect(frame, _cocoa);
      canvas.drawRRect(frame.deflate(2), warning ? _rose : _salt);
      canvas.drawCircle(const Offset(0, -27), 7, _cocoa);
      canvas.drawCircle(const Offset(0, -27), 4, _cream);
      canvas.drawLine(const Offset(0, -23), Offset(swing, -7), _detail);
      canvas.drawCircle(Offset(swing, -8), 7, _cocoa);
      canvas.drawCircle(Offset(swing, -8), 5, _brass);
      canvas.drawArc(
        const Rect.fromLTWH(-17, -40, 34, 26),
        .33,
        math.pi - .66,
        false,
        _detail,
      );
      canvas.translate(0, -18);
    }
    for (final side in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(side * 3.9, -1.4), 1.65, _cocoa);
      canvas.drawOval(Rect.fromLTWH(side * 6.3 - 2, 0, 4, 2.6), _rose);
    }
    canvas.drawArc(
      const Rect.fromLTWH(-2.7, .5, 5.4, 4),
      0,
      math.pi,
      false,
      _detail,
    );
    canvas.restore();
  }

  static void drawCourtyard(Canvas canvas, double floor) {
    canvas.save();
    canvas.translate(0, floor);
    final ink = Paint()..color = const Color(0x994e3c55);
    final glass = Paint()..color = const Color(0x62ffd8a4);
    // 堤岸钟表店的透空圆窗与檐下花盘。体块避开人物和着陆位置。
    for (final (x, width, height) in [
      (10, 172.0, 185.0),
      (39, 226.0, 148.0),
      (56, 263.0, 206.0),
      (100, 273.0, 174.0),
      (132, 186.0, 195.0),
      (165, 175.0, 158.0),
      (208, 192.0, 179.0),
    ]) {
      canvas.save();
      canvas.translate(x * _tile, 0);
      final arch = Path()
        ..moveTo(-width / 2, 0)
        ..lineTo(-width / 2, -height + 38)
        ..quadraticBezierTo(0, -height - 52, width / 2, -height + 38)
        ..lineTo(width / 2, 0)
        ..lineTo(width / 2 - 10, 0)
        ..lineTo(width / 2 - 10, -height + 48)
        ..quadraticBezierTo(0, -height - 23, -width / 2 + 10, -height + 48)
        ..lineTo(-width / 2 + 10, 0)
        ..close();
      canvas.drawPath(arch, ink);
      canvas.drawCircle(Offset(0, -height + 54), 25, glass);
      final glaze = Paint()
        ..color = const Color(0xb1ffebb8)
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(-22, -height + 54),
        Offset(22, -height + 54),
        glaze,
      );
      canvas.drawLine(Offset(0, -height + 32), Offset(0, -height + 76), glaze);
      canvas.restore();
    }
    final puddle = Paint()
      ..shader = Gradient.linear(
        const Offset(0, 0),
        const Offset(0, 82),
        const [Color(0x6054aab7), Color(0x992e5267)],
      );
    for (final c in DawnAlarmCourse.gapStarts) {
      final x = c * _tile;
      canvas.drawRect(Rect.fromLTWH(x, 14, 2 * _tile, 88), puddle);
      for (final (offset, y) in [(8.0, 8.0), (21.0, 15.0), (7.5, 26.0)]) {
        canvas.drawLine(
          Offset(x + offset, y + 14),
          Offset(x + offset + 35, y + 14),
          glass..strokeWidth = 1.7,
        );
      }
    }
    canvas.restore();
  }
}
