import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/silent_tunnel_membrane.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 28,
      'wallet_coins': 73,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(27, 3);
  });

  test('声膜必须接触且处于地面冲跑；打开不可重触发，两态真实绘制', () async {
    final gate = SilentTunnelMembrane(576);
    expect(gate.strike(gate.wall, groundedSprint: false), isFalse);
    expect(
      gate.strike(gate.wall.shift(const Offset(0, -280)), groundedSprint: true),
      isFalse,
    );
    for (final open in [false, true]) {
      if (open) {
        expect(gate.strike(gate.wall, groundedSprint: true), isTrue);
        expect(gate.strike(gate.wall, groundedSprint: true), isFalse);
      }
      final recorder = PictureRecorder();
      gate.render(Canvas(recorder)..translate(80, 268));
      final picture = recorder.endRecording();
      final image = await picture.toImage(160, 274);
      final pixels = await image.toByteData();
      expect(pixels!.buffer.asUint8List().any((n) => n > 0), isTrue);
      image.dispose();
      picture.dispose();
    }
  });

  final cases = [
    for (final size in const [Size(844, 390), Size(667, 320), Size(390, 844)])
      for (final hz in [30, 60, 120])
        for (var way = 0; way < (size.width == 844 ? 5 : 2); way++)
          (size, hz, way),
  ];
  for (final (size, hz, way) in cases) {
    testWidgets('空白隧道直跑、高台、自选道具 $size $hz $way', (t) async {
      final r = await PhoneRun.start(t, 2, 6, hz, viewport: size);
      final g = r.game;
      final gate = g.world.children.whereType<SilentTunnelMembrane>().single;
      final e = List.of(g.enemies);
      final lives = g.lives;
      final floor = (g.level.height - 2) * GameConstants.tileSize;
      const tile = GameConstants.tileSize;
      if (way == 2) {
        await r.advance(14.5);
        await r.advance(18.5, jump: true, settle: .45);
        expect(g.bonusPickups.where((b) => b.collected), [g.bonusPickups[0]]);
        await r.release();
        return;
      }
      await r.approach(e[0], 191);
      await r.advance(31.1, jump: true, settle: .42);
      await r.advance(34.9, settle: .33);
      await r.advance(41.4, jump: true, settle: .42);
      await r.advance(48.5, settle: .3);
      await r.advance(55.6, jump: true, settle: .43);
      await r.approach(e[1], 191);
      await r.advance(64.6, jump: true, settle: .42);
      if (way == 1) {
        await r.advance(68.75, jump: true, settle: .46);
        expect(g.player.position.y, closeTo(floor - 3 * tile, 4));
        await r.advance(70.85);
        await r.advance(76.3, jump: true, settle: .43);
        expect(g.player.position.y, closeTo(floor - 6 * tile, 4));
        await r.advance(92.4);
        expect(gate.opened, isFalse);
        await r.advance(101.2, settle: .7);
      } else {
        await r.advance(77.85, settle: .33);
        await r.advance(79.90, walk: true);
        expect(
          g.player.position.x,
          closeTo(gate.wall.left - g.player.size.x / 2, .01),
        );
        expect(gate.opened, isFalse, reason: '慢推摇杆或走路不能穿过去');
        await r.advance(87.4);
        expect(gate.opened, isTrue);
        expect(g.hearts.single.collected, isTrue);
        await r.advance(101.2, settle: .4);
      }
      await r.approach(e[2], 188);
      await r.advance(114.15, jump: true, settle: .42);
      await r.advance(120.65, settle: .32);
      await r.advance(126.35, jump: true, settle: .41);
      await r.advance(133.5, duck: true, settle: .34);
      await r.advance(136.8, settle: .3);
      await r.advance(143.15, jump: true, settle: .44);
      await r.approach(e[3], 191);
      await r.advance(154.2, jump: true, settle: .44);
      if (way == 3) {
        await r.advance(157.3, settle: .33);
        await r.advance(160.5, jump: true, settle: .5);
        expect(g.bonusPickups.where((b) => b.collected), [g.bonusPickups[1]]);
        await r.release();
        return;
      }
      await r.advance(171.7, settle: .3);
      await r.advance(177.65, jump: true, settle: .43);
      await r.approach(e[4], 195);
      await r.advance(201.85, jump: true, settle: .42);
      await r.advance(210.65, settle: .31);
      await r.advance(217.15, jump: true, settle: .41);
      if (way == 4) {
        await r.advance(218.5, settle: .32);
        await r.advance(221.5, jump: true, settle: .48);
        expect(g.bonusPickups.where((b) => b.collected), [g.bonusPickups[2]]);
        await r.release();
        return;
      }
      await r.advance(224.7, settle: .31);
      await r.advance(230.4, jump: true, settle: .43);
      await r.approach(e[5], 191);
      await r.advance(248.0, jump: true, settle: .42);
      await r.advance(255.3, settle: .32);
      await r.advance(261.1, jump: true, settle: .43);
      await r.approach(e[6], 191);
      await r.advance(275.85, jump: true, settle: .43);
      await r.advance(277.7, settle: .32);
      await r.advance(281.55, jump: true, settle: .68);
      expect(g.player.reachedGoal, isTrue);
      expect(g.bonusPickups.every((b) => !b.collected), isTrue);
      expect(g.hearts.single.collected, way == 0);
      expect(g.lives, lives + (way == 0 ? 1 : 0));
      await r.release();
      expect(SaveService.instance.unlockedGlobalIndex, 29);
      expect(SaveService.instance.walletCoins, 73 + g.collected);
      expect(SaveService.instance.starsOf(27), 3);
    });
  }
}
