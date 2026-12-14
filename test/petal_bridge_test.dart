import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/petal_bridge_bud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/phone_run.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
      'unlocked_level': 60,
      'wallet_coins': 102,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(59, 3);
  });
  test('花荚实际绘制并且不能被下降途中的头触发', () async {
    final bud = PetalBridgeBud(1248);
    final head = Rect.fromCenter(
      center: Offset(bud.position.x, bud.position.y + 29),
      width: 34,
      height: 36,
    );
    expect(bud.tap(head, false), isFalse);
    expect(bud.opened, isFalse);
    final recorder = PictureRecorder();
    bud.render(Canvas(recorder)..translate(40, 65));
    final picture = recorder.endRecording();
    final image = await picture.toImage(80, 128);
    final pixels = await image.toByteData();
    expect(pixels!.buffer.asUint8List().any((b) => b != 0), isTrue);
    image.dispose();
    picture.dispose();
  });
  for (final viewport in const [
    Size(844, 390),
    Size(667, 320),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (var way = 0; way < (viewport.width == 844 ? 5 : 2); way++) {
        final high = way == 1;
        testWidgets('花瓣断桥 ${high ? "顶开花心" : "地面旧桥"} $viewport $hz $way', (
          t,
        ) async {
          final r = await PhoneRun.start(t, 5, 5, hz, viewport: viewport);
          final g = r.game;
          final petals = g.world.children.whereType<PetalBridgeBud>().single;
          final e = List.of(g.enemies);
          final floor = (g.level.height - 2) * GameConstants.tileSize;
          const tile = GameConstants.tileSize;
          if (way == 2) {
            await r.advance(14.5);
            await r.advance(19.45, jump: true, settle: .42);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[0],
            ]);
            await r.release();
            return;
          }
          await r.approach(e[0], 184);
          await r.advance(31.3, jump: true, settle: .4);
          await r.advance(34.65, settle: .33);
          await r.advance(41.65, jump: true, settle: .40);
          await r.approach(e[1], 187);
          await r.advance(62.1, jump: true, settle: .41);
          await r.advance(63.2, settle: .32);
          if (high) {
            await r.advance(72.25, jump: true, settle: .30);
            expect(g.player.position.y, closeTo(floor - 3 * tile, 4));
            await r.advance(74.55);
            expect(petals.opened, isFalse);
            await r.advance(75.25, jump: true, settle: .42);
            expect(petals.opened, isTrue);
            await r.advance(81.55, jump: true, settle: .35);
            expect(g.player.position.y, closeTo(floor - 5 * tile, 4));
            await r.advance(83.95);
            await r.advance(90.45, jump: true, settle: .36);
            expect(g.player.position.y, closeTo(floor - 6 * tile, 4));
            await r.advance(94.2);
            await r.advance(98.52, jump: true, settle: .42);
            expect(g.hearts.single.collected, isTrue);
            await r.advance(109.55, settle: .49);
          } else {
            await r.advance(63.35);
            await r.advance(63.35, jump: true, settle: .045);
            await r.advance(70.0, settle: .30);
            await r.advance(75.35, settle: .22);
            await r.advance(81.9, jump: true, settle: .40);
            await r.advance(84.8, settle: .28);
            await r.advance(91.9, jump: true, settle: .42);
            await r.advance(95.7, settle: .3);
            await r.advance(102.8, jump: true, settle: .40);
            expect(petals.opened, isFalse);
          }
          await r.advance(116.4, settle: .34);
          await r.approach(e[2], 199);
          await r.advance(132.0, jump: true, settle: .40);
          await r.advance(138.65, duck: true);
          await r.advance(139.65, settle: .3);
          await r.advance(146.95, jump: true, settle: .4);
          await r.advance(151.2, settle: .33);
          await r.approach(e[3], 194);
          await r.advance(167.0, jump: true, settle: .40);
          if (way == 3) {
            await r.advance(179.7, settle: .33);
            await r.advance(181.45, jump: true, settle: .73);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[1],
            ]);
            await r.release();
            return;
          }
          await r.advance(185.6, settle: .32);
          await r.advance(192.8, jump: true, settle: .43);
          await r.advance(195.3, settle: .32);
          await r.approach(e[4], 194);
          await r.advance(209.5, jump: true, settle: .40);
          await r.advance(223.6, settle: .31);
          await r.advance(230.7, jump: true, settle: .41);
          await r.advance(233.4, settle: .32);
          await r.approach(e[5], 194);
          await r.advance(247.3, jump: true, settle: .42);
          await r.advance(261.7, settle: .33);
          await r.advance(269.1, jump: true, settle: .41);
          await r.advance(277.1, settle: .32);
          await r.approach(e[6], 193);
          await r.advance(291.4, jump: true);
          await r.advance(297.4, settle: .42);
          await r.advance(303.75, settle: .35);
          await r.advance(310.8, jump: true, settle: .43);
          if (way == 4) {
            await r.advance(312.5, jump: true, settle: .48);
            expect(g.bonusPickups.where((p) => p.collected), [
              g.bonusPickups[2],
            ]);
            await r.release();
            return;
          }
          await r.advance(317.0);
          for (var i = 0; i < 50 && !g.player.reachedGoal; i++) {
            g.update(1 / hz);
          }
          expect(g.player.reachedGoal, isTrue, reason: '${g.player.position}');
          expect(g.hearts.single.collected, high);
          expect(g.bonusPickups.every((p) => !p.collected), isTrue);
          await r.release();
          expect(SaveService.instance.unlockedGlobalIndex, 61);
          expect(SaveService.instance.walletCoins, 102 + g.collected);
          expect(SaveService.instance.starsOf(59), 3);
        });
      }
    }
  }
}
