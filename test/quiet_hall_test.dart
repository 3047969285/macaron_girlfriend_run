import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_hall.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_hall_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .34, jump: true);
  await run.advance(shore, settle: .44);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 293,
      'unlocked_level': 38,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(37, 3);
  });

  test('离开空木板脚步不累积，纸蛾一次唤醒；廊梁和池岸独立', () {
    final map = LevelCatalog.load(3, 5);
    final g = map.height - 3;
    expect(map.width, 284);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(281, g), 'F');
    expect(map.rows[g].substring(104, 113), '}' * 9);
    expect(map.rows[g + 1].substring(85, 134), '#' * 49);
    final roost = QuietHallRoost(Vector2.zero());
    expect(roost.hear(.1, runningOnBoards: true), isFalse);
    expect(roost.hear(.1, runningOnBoards: false), isFalse);
    expect(roost.hear(.1, runningOnBoards: true), isFalse);
    expect(roost.hear(.06, runningOnBoards: true), isTrue);
    expect(roost.hear(1, runningOnBoards: true), isFalse);
  });

  test('睡蛾、惊蛾、窗猫和小灯团的预警剪影都在原命中框内', () async {
    final seen = <int>{};
    for (final kind in [
      EnemyKind.walker,
      EnemyKind.popper,
      EnemyKind.swooper,
    ]) {
      expect(QuietHallArt.isHallVisitor(3, 5, kind), isTrue);
      expect(QuietHallArt.isHallVisitor(3, 4, kind), isFalse);
      for (final (phase, warn, asleep) in [
        (0.0, false, false),
        (7.0, false, false),
        (7.0, true, false),
        if (kind == EnemyKind.swooper) (0.0, false, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        QuietHallArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          phase,
          warn,
          sleeping: asleep,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final colors = <int>[];
        for (var i = 0; i < 64 * 64; i++) {
          if (rgba.getUint8(i * 4 + 3) == 0) continue;
          expect(
            const ui.Rect.fromLTWH(
              11,
              14,
              42,
              36,
            ).contains(ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble())),
            isTrue,
          );
          colors.addAll([i, rgba.getUint32(i * 4)]);
        }
        expect(colors.length, greaterThan(420));
        expect(seen.add(Object.hashAll(colors)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final roof in [true, false]) {
        testWidgets('无声回廊 ${roof ? '沿窗梁不惊蛾' : '走木板惊蛾'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            5,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (QuietHall.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(enemies.containsKey(EnemyKind.swooper), isFalse);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _hop(run, 28.55, 32.55);
          await run.advance(35.2, settle: .16);
          await run.advance(44.8, jump: true, settle: .25);
          await _hop(run, 55.48, 59.8);
          await run.advance(60.2);
          await run.advance(69.8, duck: true);
          await run.approach(enemies[EnemyKind.trapper]!, 158);
          await run.cast();
          await run.advance(76.2, jump: true, settle: .36);
          await _hop(run, 79.57, 83.1);
          if (roof) {
            await run.advance(86.2, settle: .19);
            await run.advance(91.1, jump: true, settle: .41);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            await run.advance(92.8);
            await run.advance(99.4, jump: true, settle: .43);
            expect(game.routeCue, '木板有声，上廊梁可绕过');
            await run.advance(101.25);
            await run.advance(109.7, jump: true, settle: .39);
            expect(game.player.position.y, closeTo(floor - 5 * _tile, 5));
            await run.advance(113.35);
            await run.advance(121.55, jump: true, settle: .40);
            expect(game.player.position.y, closeTo(floor - 6 * _tile, 5));
            await run.advance(129.32);
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(134.65, settle: .71);
            expect(
              game.enemies.any((e) => e.kind == EnemyKind.swooper),
              isFalse,
            );
          } else {
            await run.advance(106.85);
            final moth = game.enemies.singleWhere(
              (e) => e.kind == EnemyKind.swooper,
            );
            expect(moth.dead, isFalse);
            await run.advance(111.2);
            await run.cast();
            await run.advance(114.4, settle: .17);
            await run.advance(123.6, jump: true, settle: .31);
            await run.advance(134.35, settle: .24);
            expect(heart.collected, isFalse);
            expect(moth.dead, isTrue);
            expect(
              game.enemies.where((e) => e.kind == EnemyKind.swooper),
              isEmpty,
            );
          }
          await _hop(run, 134.56, 139.15);
          await run.approach(enemies[EnemyKind.hopper]!, 178);
          await run.advance(154.4, jump: true, settle: .34);
          await _hop(run, 164.53, 168.3);
          await run.approach(enemies[EnemyKind.bruiser]!, 175);
          await run.advance(180.6, jump: true, settle: .37);
          await _hop(run, 192.52, 196.7);
          await run.approach(enemies[EnemyKind.roller]!, 164);
          await run.advance(207.3, jump: true, settle: .26);
          await _hop(run, 221.55, 225.45);
          await run.approach(enemies[EnemyKind.popper]!, 170);
          await run.advance(238.35, jump: true, settle: .35);
          await _hop(run, 255.55, 260.35);
          await run.advance(280.91, settle: .35);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(37), 3);
          expect(save.starsOf(38), game.starRating());
          expect(save.unlockedGlobalIndex, 39);
          expect(save.walletCoins, 293 + game.collected);
          if (!roof && hz == 60 && viewport.width == 844) {
            final replay = await PhoneRun.start(tester, 3, 5, hz);
            expect(
              replay.game.enemies.any((e) => e.kind == EnemyKind.swooper),
              isFalse,
            );
            await replay.release();
          }
        });
      }
    }
  }
}
