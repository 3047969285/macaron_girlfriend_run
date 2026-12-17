import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/entities/bridge_grip.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart'
    show drawCarLabel;
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

/// 每张图集都是相同的成年男主。缺帧时只从已经解码的同一套原画里选。
enum _Sheet {
  dance,
  stride,
  swing,
  air,
  ride;

  static final _atlases = [
    for (final sheet in values) GameSheet.character('boyfriend_${sheet.name}'),
  ];
  GameSheet get atlas => _atlases[index];
}

/// source 是图集中的独立裁切区。以骨盆的横坐标和鞋底为基准，
/// 伸出去的脚和抬起的手不参与居中。悬挂时改用手心对齐横杆。
enum BoyfriendFrame {
  idle(_Sheet.dance, Rect.fromLTRB(220, 5, 419, 622), 314, 122),
  invite(_Sheet.dance, Rect.fromLTRB(835, 3, 1060, 621), 934, 122),
  turn(_Sheet.dance, Rect.fromLTRB(179, 633, 587, 1247), 313, 126),
  bow(_Sheet.dance, Rect.fromLTRB(731, 680, 1125, 1250), 895, 111),

  reach(_Sheet.stride, Rect.fromLTRB(12, 4, 608, 616), 304, 110, lift: 3),
  plant(_Sheet.stride, Rect.fromLTRB(793, 2, 1105, 617), 924, 111),
  dash(_Sheet.stride, Rect.fromLTRB(16, 631, 618, 1239), 311, 109),
  push(_Sheet.stride, Rect.fromLTRB(773, 633, 1084, 1250), 925, 112),
  pass(_Sheet.swing, Rect.fromLTRB(16, 5, 581, 613), 302, 111, lift: 2),
  step(_Sheet.swing, Rect.fromLTRB(754, 5, 1068, 619), 923, 113),
  drive(_Sheet.swing, Rect.fromLTRB(42, 632, 512, 1249), 293, 111, lift: 2),
  contact(_Sheet.swing, Rect.fromLTRB(679, 632, 1190, 1249), 920, 110),

  jump(_Sheet.air, Rect.fromLTRB(58, 3, 512, 648), 285, 110, lift: 3),
  fall(_Sheet.air, Rect.fromLTRB(693, 2, 1062, 621), 936, 116),
  duck(_Sheet.air, Rect.fromLTRB(25, 853, 620, 1219), 240, 67),
  hang(_Sheet.air, Rect.fromLTRB(782, 625, 1101, 1216), 945, 105),

  saddle(_Sheet.ride, Rect.fromLTRB(21, 54, 600, 636), 282, 126),
  gallop(_Sheet.ride, Rect.fromLTRB(604, 107, 1254, 560), 906, 97, lift: 11),
  car(_Sheet.ride, Rect.fromLTRB(0, 805, 621, 1121), 292, 74),
  plane(_Sheet.ride, Rect.fromLTRB(622, 785, 1254, 1120), 918, 81);

  const BoyfriendFrame(
    this._sheet,
    this.source,
    this.anchor,
    this.height, {
    this.lift = 0,
  });

  final _Sheet _sheet;
  final Rect source;
  final double anchor, height, lift;
  Image? get image => _sheet.atlas.image;

  Rect destination(double clearance) {
    final extent = this == duck ? clearance.clamp(0.0, height) : height;
    final scale = extent / source.height;
    final y = this == hang ? -BridgeGrip.handHeight - 3 : -extent - lift;
    return Rect.fromLTWH(
      (source.left - anchor) * scale,
      y,
      source.width * scale,
      extent,
    );
  }
}

/// 只读取物理角色的状态。实际位移而非渲染帧数决定步相，左右转身不断步。
class BoyfriendArt {
  BoyfriendArt(this.player);
  final GirlfriendPlayer player;

  static const portrait = 'assets/character/boyfriend.webp';
  static final _paint = Paint()..filterQuality = FilterQuality.medium;
  static final _shadow = Paint()..color = const Color(0x4924192e);
  static const _stride = [
    BoyfriendFrame.reach,
    BoyfriendFrame.plant,
    BoyfriendFrame.push,
    BoyfriendFrame.drive,
    BoyfriendFrame.pass,
    BoyfriendFrame.contact,
    BoyfriendFrame.step,
    BoyfriendFrame.jump,
  ];
  double? _lastX;
  double _phase = 0;

  static Future<void> preload() async {
    await Future.wait([for (final sheet in _Sheet.values) sheet.atlas.load()]);
  }

  void update() {
    final dx = (player.x - (_lastX ?? player.x)).abs();
    _lastX = player.x;
    if (player.dead || dx > 96 || !player.visuallyGrounded) return;
    _phase = (_phase + dx / 154) % 1;
  }

  BoyfriendFrame get pose {
    final moving = player.velocity.x.abs() > 10;
    if (player.bridgeHanging) return BoyfriendFrame.hang;
    if (player.ridingWhiteHorse) {
      return moving && _phase < .6
          ? BoyfriendFrame.gallop
          : BoyfriendFrame.saddle;
    }
    if (player.flying) return BoyfriendFrame.plane;
    if (player.isDriving) return BoyfriendFrame.car;
    if (player.ducking) return BoyfriendFrame.duck;
    if (player.skillDashing) return BoyfriendFrame.dash;
    if (player.pounding || player.dead) return BoyfriendFrame.fall;
    if (!player.visuallyGrounded) {
      return player.velocity.y > 45 ? BoyfriendFrame.fall : BoyfriendFrame.jump;
    }
    if (!moving) return BoyfriendFrame.idle;
    return _stride[(_phase * _stride.length).floor()];
  }

  // 某张图集还在下载时保留人物。完全没有可用图像才交给游戏的兜底画法。
  BoyfriendFrame? _available(BoyfriendFrame target) {
    if (target.image != null) return target;
    for (final spare in const [
      BoyfriendFrame.idle,
      BoyfriendFrame.step,
      BoyfriendFrame.plant,
      BoyfriendFrame.fall,
    ]) {
      if (spare.image != null) return spare;
    }
    return null;
  }

  bool draw(Canvas canvas, {BoyfriendFrame? dance}) {
    final frame = _available(dance ?? pose);
    if (frame == null) return false;
    if (player.invincibleTimer > 0 &&
        (player.invincibleTimer * 12).floor().isOdd) {
      return true;
    }
    final rect = frame.destination(player.crouchVisualClearance);
    if (rect.isEmpty) return true;
    canvas.save();
    canvas.translate(
      player.width / 2,
      player.height + (dance == null ? player.visualLift : 0),
    );
    if (!player.facingRight) canvas.scale(-1, 1);
    if (player.visuallyGrounded && !player.flying && !player.bridgeHanging) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 39, height: 8),
        _shadow,
      );
    }
    if (player.skillDashing || player.vehicleBoosting) _streaks(canvas, rect);
    if (player.superMode) {
      TreatArt.draw(
        canvas,
        Treat.cape,
        Offset(-14, rect.top * .65),
        42,
        height: 52,
      );
    }
    canvas.drawImageRect(frame.image!, frame.source, rect, _paint);
    if (frame == BoyfriendFrame.car) {
      drawCarLabel(canvas, const Offset(-2, -29), 8, 0);
    }
    _accessories(canvas, rect);
    canvas.restore();
    return true;
  }

  void _accessories(Canvas canvas, Rect rect) {
    final h = -rect.top;
    if (player.cosmeticId != 'classic') {
      canvas.save();
      if (player.cosmeticId != 'pea_buddy' &&
          player.cosmeticId != 'sunflower_buddy') {
        canvas.scale(h / player.height);
      }
      player.paintCosmeticOverlay(canvas);
      canvas.restore();
    }
    if (player.plantBuddyActive && player.cosmeticId != 'pea_buddy') {
      final side = player.plantFacingRight == player.facingRight ? 1 : -1;
      TreatArt.draw(
        canvas,
        Treat.seed,
        Offset(side * 23.0, -h * .68),
        26,
        height: 30,
      );
    }
    if (player.holdingCandyGun) {
      TreatArt.draw(canvas, Treat.wand, Offset(21, -h * .55), 32, height: 28);
    }
    if (player.gumBubble) {
      final center = Offset(0, -h * .5);
      final radius = math.max(36.0, h * .54);
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0x38ff91c0),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xc9fff4f7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _streaks(Canvas canvas, Rect rect) {
    final brush = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.3;
    for (var i = 0; i < 3; i++) {
      final from = Offset(rect.left - 7 - i * 4, rect.center.dy + 6 * i);
      brush.color = i.isEven
          ? const Color(0xcce7f5ff)
          : const Color(0xffffdfac);
      canvas.drawLine(from, from.translate(i == 1 ? 23 : 14, 0), brush);
    }
  }
}
