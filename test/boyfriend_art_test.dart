import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/bridge_grip.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';

import 'support/detail_assets.dart';

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();
  test('同一男主的动作独立裁切，资源能解码且不跨越边框', _checkSheets);
  test('跑步由位移驱动，镜像、静止和传送不改变步相', _checkStride);
  test('上下行、低顶、悬挂与载具动作保留原来的物理边界', _checkPose);
  test('新装扮与道具可在每个动作下绘制，受击不掉回卡通形象', _checkOverlays);
}

Future<void> _checkSheets() async {
  await BoyfriendArt.preload();
  final groups = <Image, List<Rect>>{};
  for (final f in BoyfriendFrame.values) {
    expect(f.image, isNotNull, reason: f.name);
    final image = f.image!;
    final rect = f.source;
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(image.width));
    expect(rect.bottom, lessThanOrEqualTo(image.height));
    expect(f.anchor, inInclusiveRange(rect.left, rect.right));
    final used = groups.putIfAbsent(image, () => []);
    expect(used.any(rect.overlaps), isFalse, reason: f.name);
    used.add(rect);
  }
  expect(groups.length, 5);
  expect(groups.values.every((r) => r.length == 4), isTrue);
}

void _checkStride() {
  final player = GirlfriendPlayer(role: PlayerRole.boyfriend)..onGround = true;
  final art = BoyfriendArt(player);
  expect(art.pose, BoyfriendFrame.idle);
  player.velocity.x = 230;
  art.update();
  final frames = <BoyfriendFrame>{};
  for (var i = 0; i < 8; i++) {
    frames.add(art.pose);
    player.x += 154 / 8;
    art.update();
  }
  expect(frames.length, 8);
  final frame = art.pose;
  player.facingRight = false;
  player.x += 320;
  art.update();
  expect(art.pose, frame);
}

void _checkPose() {
  final player = GirlfriendPlayer(role: PlayerRole.boyfriend);
  final art = BoyfriendArt(player);
  player.velocity.y = -500;
  expect(art.pose, BoyfriendFrame.jump);
  player.velocity.y = 360;
  expect(art.pose, BoyfriendFrame.fall);
  player.bridgeHanging = true;
  expect(art.pose, BoyfriendFrame.hang);
  expect(art.pose.destination(100).top, closeTo(-BridgeGrip.handHeight, 4));
  player
    ..bridgeHanging = false
    ..onGround = true
    ..ducking = true;
  expect(art.pose, BoyfriendFrame.duck);
  expect(art.pose.destination(41).height, 41);
  player
    ..ducking = false
    ..isDriving = true;
  expect(art.pose, BoyfriendFrame.car);
  player
    ..isDriving = false
    ..hasWhiteHorse = true;
  expect(art.pose, BoyfriendFrame.saddle);
  player.flying = true;
  expect(art.pose, BoyfriendFrame.plane);
  expect(player.height, GirlfriendPlayer.standHeight);
}

Future<void> _checkOverlays() async {
  await BoyfriendArt.preload();
  final hero =
      GirlfriendPlayer(role: PlayerRole.boyfriend, cosmeticId: 'pea_buddy')
        ..onGround = true
        ..plantBuddyActive = true
        ..holdingCandyGun = true
        ..superMode = true
        ..gumBubble = true
        ..facingRight = false;
  final art = BoyfriendArt(hero);
  final recording = PictureRecorder();
  final canvas = Canvas(recording);
  for (final frame in BoyfriendFrame.values) {
    expect(art.draw(canvas, dance: frame), isTrue);
  }
  hero.invincibleTimer = .1;
  expect(art.draw(canvas), isTrue);
  recording.endRecording().dispose();
}
