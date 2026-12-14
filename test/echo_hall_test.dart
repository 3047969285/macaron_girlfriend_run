import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/echo_hall.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/echo_hall_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 61,
      'wallet_coins': 90,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(60, 3);
  });

  test('钟壳只有踩中才开始，折返要碰到实体柱，收回既不会再伤害也不刷分', () async {
    final shell = EchoHallShell(576);
    expect(
      shell.touch(shell.hitbox, shell.hitbox.bottom),
      EchoShellAction.none,
    );
    expect(shell.touch(shell.hitbox, shell.hitbox.top), EchoShellAction.kicked);
    expect(shell.returning, isFalse);
    var bounces = 0;
    for (var i = 0; i < 300; i++) {
      if (shell.roll(1 / 60)) {
        bounces++;
        expect(
          shell.x,
          closeTo(EchoHall.rightWall * GameConstants.tileSize - 20, 12),
        );
        expect(shell.returning, isTrue);
      }
    }
    expect(bounces, 1);
    expect(shell.spent, isTrue);
    expect(shell.touch(shell.hitbox, shell.hitbox.top), EchoShellAction.none);
    shell.reset();
    expect(shell.spent, isFalse);
    expect(shell.moving, isFalse);
    final recorder = PictureRecorder();
    shell.render(Canvas(recorder)..translate(40, 51));
    final picture = recorder.endRecording();
    final image = await picture.toImage(80, 70);
    final buffer = await image.toByteData();
    expect(buffer!.buffer.asUint8List().any((b) => b > 0), isTrue);
    image.dispose();
    picture.dispose();
  });

  for (final size in const [Size(844, 390), Size(667, 320), Size(390, 844)]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (size.width == 844 ? 5 : 2); way++) {
        testWidgets('失落大厅 原跑跳、自选道具 $size $hz $way', (t) async {
          final r = await PhoneRun.start(t, 5, 6, hz, viewport: size);
          final g = r.game;
          final shell = g.world.children.whereType<EchoHallShell>().single;
          final e = List.of(g.enemies);
          final lives = g.lives;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final hallHeart = g.hearts.singleWhere(
            (h) => (h.x / tile).floor() == 96,
          );
          if (way == 2) {
            await r.advance(10.5);
            await r.advance(14.45, jump: true, settle: .43);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.first,
            ]);
            await r.release();
            return;
          }
          await r.approach(e[0], 196);
          await r.advance(30.65, jump: true, settle: .45);
          await r.advance(34.75, settle: .31);
          await r.advance(41.4, jump: true, settle: .45);
          await r.advance(47.8, settle: .32);
          await r.advance(53.0, jump: true, settle: .45);
          await r.approach(e[1], 195);
          await r.advance(62.3, jump: true, settle: .44);
          await r.advance(62.9, settle: .35);
          await r.advance(69.65, jump: true, settle: .43);
          if (way == 1) {
            await r.advance(73.5, jump: true, settle: .48);
            expect(g.player.position.y, closeTo(floor - 3 * tile, 4));
            await r.advance(75.1);
            await r.advance(80.5, jump: true, settle: .48);
            expect(g.player.position.y, closeTo(floor - 6 * tile, 4));
            await r.advance(101.1);
            expect(shell.moving, isFalse);
            expect(shell.spent, isFalse);
            expect(e[2].dead, isFalse);
            await r.advance(109.4, settle: .65);
          } else {
            await r.advance(72.65, settle: .33);
            await r.advance(77.5, jump: true, settle: .41);
            expect(shell.moving, isTrue);
            expect(shell.returning, isFalse);
            await r.advance(86.7, settle: .48);
            expect(e[2].dead, isTrue, reason: '地面小怪实被往前滚的壳扫走');
            expect(shell.returning, isTrue, reason: '撞右端后才向左回来');
            expect(shell.x, greaterThan(g.player.position.x + 150));
            await r.advance(93.65, jump: true, settle: .45);
            await r.advance(98.8, settle: .35);
            expect(hallHeart.collected, isTrue);
            await r.advance(109.4, settle: .33);
          }
          await r.approach(e[3], 191);
          await r.advance(119.25, jump: true, settle: .43);
          await r.advance(119.95, settle: .32);
          await r.advance(126.5, jump: true, settle: .43);
          await r.advance(135.4, duck: true, settle: .3);
          await r.advance(139.7, settle: .32);
          await r.advance(145.5, jump: true, settle: .43);
          await r.approach(e[4], 181);
          await r.advance(153.15, jump: true, settle: .43);
          await r.advance(158.6, settle: .32);
          await r.advance(164.3, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(165.1, settle: .35);
            await r.advance(167.65, jump: true, settle: .46);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(168.8, settle: .31);
          await r.advance(175.0, jump: true, settle: .43);
          await r.approach(e[5], 185);
          await r.advance(189.3, jump: true, settle: .43);
          await r.advance(198.65, settle: .31);
          await r.advance(205.15, jump: true, settle: .43);
          await r.advance(209.7, settle: .31);
          await r.advance(215.1, jump: true, settle: .43);
          await r.approach(e[6], 185);
          await r.advance(227.4, jump: true, settle: .43);
          await r.advance(241.7, settle: .31);
          await r.advance(247.5, jump: true, settle: .43);
          if (way == 4) {
            await r.advance(248.3, settle: .36);
            await r.advance(251.5, jump: true, settle: .46);
            expect(g.bonusPickups.where((b) => b.collected), [
              g.bonusPickups.last,
            ]);
            await r.release();
            return;
          }
          await r.advance(261.7, settle: .32);
          await r.advance(267.65, jump: true, settle: .43);
          await r.approach(e[7], 180);
          await r.advance(275.85, jump: true, settle: .43);
          await r.advance(290.65, settle: .31);
          await r.advance(296.8, jump: true, settle: .44);
          await r.advance(301.7, settle: .31);
          await r.advance(308.3, jump: true, settle: .44);
          await r.approach(e[8], 188);
          await r.advance(317.65, jump: true, settle: .43);
          await r.advance(328.7, settle: .31);
          await r.advance(335.5, jump: true, settle: .68);
          expect(g.player.reachedGoal, isTrue);
          expect(g.bonusPickups.every((b) => !b.collected), isTrue);
          expect(hallHeart.collected, way == 0);
          expect(g.lives, lives + (way == 0 ? 1 : 0));
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 62);
          expect(SaveService.instance.walletCoins, 90 + g.collected);
          expect(SaveService.instance.starsOf(60), 3);
        });
      }
    }
  }
}
