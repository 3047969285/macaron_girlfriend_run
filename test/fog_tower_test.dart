import 'package:macaron_girlfriend_run/game/entities/fog_tower_wind.dart';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'unlocked_level': 59,
      'wallet_coins': 108,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(58, 3);
  });
  test('塔井和雾塔住客能绘制实际像素', () async {
    final recorder = PictureRecorder();
    FogTowerWind(1248).render(Canvas(recorder)..translate(15, 600));
    final picture = recorder.endRecording();
    final image = await picture.toImage(370, 500);
    final pixels = (await image.toByteData())!;
    expect(pixels.buffer.asUint8List().any((p) => p != 0), isTrue);
    image.dispose();
    picture.dispose();
  });
  for (final view in [
    const Size(844, 390),
    const Size(667, 320),
    const Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (view.width == 844 ? 5 : 2); way++) {
        final climb = way == 1;
        testWidgets('雾中塔楼 ${climb ? "松跳升空" : "石门跑跳"} $view $hz $way', (
          t,
        ) async {
          final r = await PhoneRun.start(t, 5, 4, hz, viewport: view);
          final g = r.game;
          const tile = GameConstants.tileSize;
          final floor = (g.level.height - 2) * tile;
          final e = List.of(g.enemies);
          if (way == 2) {
            await r.advance(13.5);
            await r.advance(18.5, jump: true, settle: .42);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[0],
            ]);
            await r.release();
            return;
          }
          await r.approach(e[0], 185);
          await r.advance(31.3, jump: true, settle: .4);
          await r.advance(35.4, settle: .2);
          await r.advance(42.4, jump: true, settle: .44);
          await r.approach(e[1], 178);
          await r.advance(64.1, jump: true, settle: .4);
          await r.advance(66.8, settle: .25);
          await r.advance(73.6, jump: true, settle: .45);
          if (climb) {
            await r.advance(79, jump: true);
            expect(g.jumpHeld, isFalse);
            final before = g.player.position.y;
            await r.advance(79, settle: 1.5);
            expect(g.jumpHeld, isFalse);
            expect(g.player.position.y, lessThan(before - tile / 3));
            expect(g.player.position.y, lessThan(floor - 11 * tile));
            await r.advance(90.64, settle: .65);
            expect(g.hearts.single.collected, isTrue);
            await r.advance(106.8, settle: .45);
          } else {
            await r.advance(96.8);
            await r.advance(104.2, jump: true, settle: .45);
          }
          await r.advance(108.3, settle: .32);
          await r.approach(e[2], 185);
          await r.advance(121.8, jump: true, settle: .40);
          await r.advance(125.3);
          await r.advance(132.4, duck: true);
          await r.advance(139.8, settle: .25);
          await r.advance(146.9, jump: true, settle: .42);
          await r.advance(152.1, settle: .32);
          await r.approach(e[3], 185);
          await r.advance(166.3, jump: true, settle: .43);
          if (way == 3) {
            await r.advance(170, settle: .45);
            await r.advance(172.45, jump: true, settle: .56);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(176.5, settle: .3);
          await r.advance(184.0, jump: true, settle: .42);
          await r.advance(185.5, settle: .32);
          await r.approach(e[4], 185);
          await r.advance(199.5, jump: true, settle: .4);
          await r.advance(215.7, settle: .3);
          await r.advance(222.4, jump: true, settle: .43);
          await r.advance(231.4, settle: .35);
          await r.approach(e[5], 209);
          await r.advance(243.9, jump: true, settle: .42);
          await r.advance(257.6, settle: .31);
          await r.advance(264.9, jump: true, settle: .43);
          await r.approach(e[6], 146);
          await r.advance(276.6, jump: true, settle: .43);
          await r.advance(285.7, settle: .3);
          await r.advance(293, jump: true, settle: .41);
          if (way == 4) {
            await r.advance(294.5, jump: true, settle: .45);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[2],
            ]);
            await r.release();
            return;
          }
          await r.advance(298.99);
          expect(g.player.reachedGoal, isTrue);
          expect(g.hearts.single.collected, climb);
          expect(g.bonusPickups.every((p) => !p.collected), isTrue);
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 60);
          expect(SaveService.instance.walletCoins, 108 + g.collected);
          expect(SaveService.instance.starsOf(58), 3);
        });
      }
    }
  }
}
