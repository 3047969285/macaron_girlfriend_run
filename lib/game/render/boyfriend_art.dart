import 'dart:math' as math;
import 'dart:ui';

import 'package:macaron_girlfriend_run/game/entities/bridge_grip.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart'
    show drawCarLabel;
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/game_sheet.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

/// 每张图集都是同一位十八岁的男主。缺帧时只从已经解码的同一套原画里选。
enum _Sheet {
  poses,
  run,
  ride;

  static final _atlases = [
    for (final sheet in values) GameSheet.character('boyfriend_${sheet.name}'),
  ];
  GameSheet get atlas => _atlases[index];
}

/// source 是图集中的独立裁切区。以骨盆的横坐标和鞋底为基准，
/// 伸出去的脚和抬起的手不参与居中。悬挂时改用手心对齐横杆。
enum BoyfriendFrame {
  idle(_Sheet.poses, Rect.fromLTRB(161, 2, 297, 442), 217, 127),
  invite(_Sheet.poses, Rect.fromLTRB(586, 2, 734, 442), 663, 127),
  turn(_Sheet.poses, Rect.fromLTRB(980, 0, 1270, 441), 1097, 129),
  bow(_Sheet.poses, Rect.fromLTRB(1491, 20, 1634, 442), 1564, 121),

  reach(_Sheet.run, Rect.fromLTRB(13, 0, 443, 397), 228, 113, lift: 9),
  plant(_Sheet.run, Rect.fromLTRB(549, 1, 812, 433), 674, 122),
  pass(_Sheet.run, Rect.fromLTRB(1026, 1, 1217, 434), 1112, 121),
  push(_Sheet.run, Rect.fromLTRB(1427, 1, 1687, 434), 1553, 123),
  dash(_Sheet.run, Rect.fromLTRB(12, 444, 443, 847), 224, 115, lift: 8),
  contact(_Sheet.run, Rect.fromLTRB(526, 444, 834, 879), 666, 122),
  step(_Sheet.run, Rect.fromLTRB(1022, 444, 1223, 880), 1111, 121),
  drive(_Sheet.run, Rect.fromLTRB(1402, 444, 1687, 880), 1553, 123),

  jump(_Sheet.poses, Rect.fromLTRB(67, 450, 381, 885), 247, 124, lift: 4),
  fall(_Sheet.poses, Rect.fromLTRB(506, 455, 763, 885), 645, 122),
  duck(_Sheet.poses, Rect.fromLTRB(1010, 619, 1223, 887), 1081, 72),
  hang(_Sheet.poses, Rect.fromLTRB(1477, 444, 1666, 839), 1556, 107),

  saddle(_Sheet.ride, Rect.fromLTRB(30, 33, 555, 604), 278, 129),
  gallop(_Sheet.ride, Rect.fromLTRB(555, 98, 1247, 554), 906, 102, lift: 11),
  car(_Sheet.ride, Rect.fromLTRB(0, 768, 625, 1124), 290, 78),
  plane(_Sheet.ride, Rect.fromLTRB(625, 780, 1246, 1124), 920, 82);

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
    BoyfriendFrame.pass,
    BoyfriendFrame.push,
    BoyfriendFrame.dash,
    BoyfriendFrame.contact,
    BoyfriendFrame.step,
    BoyfriendFrame.drive,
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
    for (final spare in const [BoyfriendFrame.idle, BoyfriendFrame.step]) {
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
