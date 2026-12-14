import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/briar_corridor.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/briar_latch.dart';
import 'package:macaron_girlfriend_run/game/render/briar_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;
const _stage = 58;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 135,
      'unlocked_level': _stage,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(_stage - 2, 3);
    await SaveService.instance.setStars(_stage - 1, 2);
  });

  test('两道藤结是真正不同的瞄准高度，不影响下方石拱', () {
    final level = LevelCatalog.load(5, 3);
    final g = level.height - 3;
    for (final (x, rise) in BriarCorridor.gates) {
      expect(level.tileAt(x, g - rise - 1), 'b');
      expect(level.tileAt(x, g - rise), 'U');
      expect(level.tileAt(x, g + 1), '#');
      expect(level.tileAt(x, g + 2), '#');
    }
    expect(LevelCatalog.load(5, 2).rows.join(), isNot(contains('b')));
  });

  test('蔷薇住客的轮廓和预警各自可辨，裁切不越碰撞区', () async {
    final silhouettes = <Set<int>>[];
    for (final kind in [
      EnemyKind.popper,
      EnemyKind.roller,
      EnemyKind.hopper,
      EnemyKind.shell,
      EnemyKind.bruiser,
      EnemyKind.trapper,
    ]) {
      expect(BriarArt.applies(5, 3, kind), isTrue);
      expect(BriarArt.applies(5, 2, kind), isFalse);
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..translate(24, 44);
      for (final warning in [false, true]) {
        BriarArt.drawEnemy(
          canvas,
          size: const Size(48, 44),
          kind: kind,
          distance: warning ? 6.5 : 0,
          ready: warning,
          guarding: false,
          air: false,
          charge: false,
        );
        canvas.translate(48, 0);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(96, 44);
      final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      image.dispose();
      picture.dispose();
      final mask = <int>{};
      var alertPixels = 0;
      for (var y = 0; y < 44; y++) {
        for (var x = 0; x < 48; x++) {
          final i = (y * 96 + x) * 4;
          final rgb = pixels.getUint32(i);
          if (rgb & 255 != 0) mask.add(y * 48 + x);
          if (rgb != pixels.getUint32(i + 48 * 4)) alertPixels++;
        }
      }
      expect(mask.length, greaterThan(400));
      expect(alertPixels, greaterThan(170));
      for (final other in silhouettes) {
        expect(
          mask.difference(other).length + other.difference(mask).length,
          greaterThan(24),
        );
      }
      silhouettes.add(mask);
    }
  });

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    const ways = ['只跳石拱', '两层点射', '口香糖', '披风', '飞机', '不剪碰到真刺'];
    for (var way = 0; way < (viewport.width == 844 ? ways.length : 2); way++) {
      final upper = way == 1 || way == 5;
      testWidgets('荆棘回廊 ${ways[way]} $viewport $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 5, 3, hz, viewport: viewport);
        final game = run.game;
        expect(game.role, PlayerRole.lumei);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.popper,
          EnemyKind.roller,
          EnemyKind.hopper,
          EnemyKind.shell,
          EnemyKind.bruiser,
          EnemyKind.trapper,
        ]);
        final enemies = List.of(game.enemies);
        final gates = game.world.children.whereType<BriarLatch>().toList()
          ..sort((a, b) => a.position.x.compareTo(b.position.x));
        expect(gates, hasLength(2));
        expect(gates[0].knot.overlaps(gates[1].knot), isFalse);
        final floor = (game.level.height - 2) * _tile;

        if (way == 2) {
          await run.advance(11.75);
          await run.advance(15.35, jump: true, settle: .34);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[0],
          ]);
          await run.release();
          return;
        }
        await run.advance(28.8);
        await run.advance(35.7, jump: true, settle: .39);
        await run.approach(enemies[0], 165);
        await run.advance(47.65, jump: true, settle: .39);
        await run.advance(62.65);
        await run.advance(69.25, jump: true, settle: .38);
        await run.approach(enemies[1], 160);
        await run.advance(81.6, jump: true, settle: .39);
        await run.advance(86.6);
        await run.advance(94.55, duck: true);
        await run.approach(enemies[2], 163);
        await run.advance(108.6, jump: true, settle: .39);
        await run.advance(109.65);
        await run.advance(111.45, jump: true);
        await run.advance(117.4, settle: .35);
        expect(game.player.position.y, closeTo(floor, 3));
        if (upper) {
          await run.advance(123.58, jump: true, settle: .36);
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
          expect(game.weaponVisible, isTrue);
          await run.advance(124.1);
          if (way == 5) {
            for (var f = 0; f < hz * 2 && !game.player.dead; f++) {
              game.update(1 / hz);
            }
            expect(game.player.dead, isTrue);
            expect(gates.every((gate) => !gate.clipped), isTrue);
            expect(SaveService.instance.walletCoins, 135);
            expect(SaveService.instance.unlockedGlobalIndex, _stage);
            expect(SaveService.instance.starsOf(_stage - 2), 3);
            await run.release();
            return;
          }
          final shoot = find.text('射击').hitTestable();
          var shot = await tester.startGesture(tester.getCenter(shoot));
          await run.advance(125.55, settle: .35);
          await shot.up();
          expect(gates[0].clipped, isTrue);
          await run.advance(131.5);
          final lowShot = await tester.startGesture(tester.getCenter(shoot));
          await run.advance(131.5, settle: 1.18);
          await lowShot.up();
          expect(gates[1].clipped, isFalse, reason: '弹丸已经走到上层亮结列，但同高度射击够不到');
          await run.advance(138.3, jump: true, settle: .25);
          expect(game.player.position.y, closeTo(floor - 6 * _tile, 3));
          await run.advance(139.35);
          shot = await tester.startGesture(tester.getCenter(shoot));
          await run.advance(140.9, settle: .35);
          await shot.up();
          expect(gates[1].clipped, isTrue);
          await run.advance(150.65);
          expect(game.hearts.single.collected, isTrue);
          await run.advance(163.3, settle: .42);
        } else {
          await run.advance(131.9);
          await run.advance(139.15, jump: true, settle: .38);
          await run.advance(153.75);
          await run.advance(161.8, jump: true, settle: .43);
          expect(gates.every((gate) => !gate.clipped), isTrue);
          expect(game.weaponVisible, isFalse);
          expect(game.hearts.single.collected, isFalse);
        }
        expect(game.spawnPoint.x, 161.5 * _tile);
        await run.approach(enemies[3], 167);
        await run.advance(184.7, jump: true, settle: .41);
        await run.advance(191.75, settle: .27);
        await run.advance(198.6, jump: true, settle: .4);
        if (way == 3) {
          await run.advance(200.2, settle: .27);
          await run.advance(203.65, jump: true, settle: .40);
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
          await run.advance(206.7, jump: true, settle: .64);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[1],
          ]);
          await run.release();
          return;
        }
        await run.advance(211.5);
        await run.approach(enemies[4], 170);
        await run.advance(228.3, jump: true, settle: .39);
        await run.advance(229.75);
        await run.advance(236.6, jump: true, settle: .40);
        await run.advance(239.5, settle: .32);
        await run.approach(enemies[5], 166);
        await run.advance(251.5, jump: true, settle: .43);
        await run.advance(263.7);
        await run.advance(271, jump: true, settle: .42);
        if (way == 4) {
          expect(game.bonusPickups[2].collected, isFalse);
          await run.advance(272.5, jump: true, settle: .54);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[2],
          ]);
          await run.release();
          return;
        }
        await run.advance(280.99);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, upper ? 5 : 4);
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(_stage - 2), 3);
        expect(save.starsOf(_stage - 1), 2);
        expect(save.starsOf(_stage), game.starRating());
        expect(save.unlockedGlobalIndex, _stage + 1);
        expect(save.walletCoins, 135 + game.collected);
      });
    }
  }
}
