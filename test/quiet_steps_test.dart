import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_steps.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_steps_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _shortHop(
  PhoneRun run,
  double x,
  double edge, {
  bool checkFloor = true,
}) async {
  await run.advance(x);
  await run.advance(x + .31, jump: true);
  await run.advance(edge, settle: .22);
  if (!checkFloor) return;
  expect(
    run.game.player.position.y,
    closeTo((run.game.level.height - 2) * _tile, 4),
    reason: '短跳过水沟后在 $edge 落回石岸',
  );
}

Future<void> _land(
  PhoneRun run,
  double x,
  int rise, {
  double settle = .49,
}) async {
  await run.advance(x, jump: true, settle: settle);
  expect(
    run.game.player.position.y,
    closeTo((run.game.level.height - 2 - rise) * _tile, 4),
    reason: '在 $x 落到第 $rise 级风铃阶',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 417,
      'unlocked_level': 34,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(33, 3);
  });

  test('轻声台阶保留出生和旗杆，矮石岸允许蹲行，高低各自有真实落点', () {
    final map = LevelCatalog.load(3, 1);
    final ground = map.height - 2;
    expect(map.width, 212);
    expect(map.tileAt(2, ground - 1), 'P');
    expect(map.tileAt(209, ground - 1), 'F');
    for (final (x, n) in QuietSteps.streamGaps) {
      expect(map.rows[ground].substring(x, x + n), ' ' * n);
    }
    for (final (x, n, rise) in QuietSteps.stairTreads) {
      expect(map.rows[ground - rise].substring(x, x + n), 'U' * n);
    }
    expect(map.rows[ground - 3].substring(76, 81), 'DDDDD');
    expect(
      RegExp('[UOX]').hasMatch(map.rows[ground - 4].substring(50, 99)),
      isFalse,
    );
  });

  test('纸鹊与芦蛙只在轻声台阶绘制，动作可辨且不越过命中框', () async {
    for (final kind in EnemyKind.values) {
      final applies = kind == EnemyKind.walker || kind == EnemyKind.hopper;
      expect(QuietStepsArt.isVisitor(3, 0, kind), isFalse);
      expect(QuietStepsArt.isVisitor(3, 1, kind), applies);
      if (!applies) continue;
      final states = <int>{};
      for (final (warn, airborne, distance) in const [
        (false, false, 0.0),
        (true, false, 0.0),
        (false, true, 6.0),
      ]) {
        final rec = ui.PictureRecorder();
        final canvas = ui.Canvas(rec)..translate(32, 55);
        QuietStepsArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warn,
          airborne,
        );
        final picture = rec.endRecording();
        final image = await picture.toImage(64, 64);
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final pixels = <int>[];
        const bounds = ui.Rect.fromLTWH(11, 19, 42, 36);
        for (var i = 0; i < 64 * 64; i++) {
          if (data.getUint8(i * 4 + 3) == 0) continue;
          expect(
            bounds.contains(ui.Offset(i % 64.0, (i ~/ 64).toDouble())),
            isTrue,
            reason: '$kind art outside collision box',
          );
          pixels.addAll([i, data.getUint32(i * 4)]);
        }
        expect(pixels, hasLength(greaterThan(200)));
        expect(states.add(Object.hashAll(pixels)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  for (final hz in [30, 60, 120]) {
    for (final (label, low, bonus) in const [
      ('贴水短跳和蹲行', true, false),
      ('长跳追上风铃阶', false, false),
      ('风铃阶额外道具支路', false, true),
    ]) {
      testWidgets('轻声台阶 $label $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 3, 1, hz);
        final game = run.game;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
        expect(
          game.bonusPickups.map((p) => p.kind).toSet(),
          BonusKind.values.toSet(),
        );
        for (final item in game.bonusPickups) {
          expect(
            game.level.tileAt(
              (item.position.x / _tile).floor(),
              (item.position.y / _tile).floor(),
            ),
            ' ',
            reason: '道具 ${item.kind} 落在空格且不挡主路',
          );
        }
        expect(
          game.stagePlatforms.where((p) => p.paintSurface != null),
          hasLength(7),
        );
        if (bonus) {
          await run.advance(11.5);
          await run.advance(13.2, jump: true, settle: .92);
          expect(
            game.player.position.y,
            closeTo((game.level.height - 2) * _tile, 4),
          );
          expect(
            game.bonusPickups
                .firstWhere((p) => p.kind == BonusKind.gum)
                .collected,
            isTrue,
          );
          await run.advance(31.0, settle: .24);
        }
        final enemies = {for (final e in game.enemies) e.kind: e};
        await run.approach(enemies[EnemyKind.walker]!, 180);
        await run.cast();
        await run.advance(48.7);
        expect(enemies[EnemyKind.walker]!.dead, isTrue);
        expect(game.routeCue, '沿水跳石岸，或上风铃阶');
        final upperHeart = game.hearts.singleWhere(
          (h) => h.position.x == 80.5 * _tile,
        );

        if (low) {
          await _shortHop(run, 52.6, 58.4);
          await _shortHop(run, 61.6, 67.9);
          await _shortHop(run, 70.6, 75.45);
          expect(game.routeCue, '低头穿过叶下');
          await run.advance(81.3, duck: true);
          await _shortHop(run, 84.6, 90.0);
          await _shortHop(run, 94.6, 99.1);
        } else {
          await _land(run, 52.2, 2);
          await _land(run, 57.3, 5);
          await run.advance(59.8);
          await _land(run, 65.4, 6);
          await run.advance(68.4);
          await _land(run, 73.7, 7);
          await run.advance(74.8);
          await _land(run, 80.3, 6);
          await run.advance(82.7);
          await _land(run, 88.3, 5);
          if (bonus) {
            await _land(run, 89.8, 5, settle: .88);
            expect(game.superTimer, greaterThan(0));
          }
          await run.advance(90.55);
          await _land(run, 96.4, 3);
        }
        expect(upperHeart.collected, !low);
        expect(game.gunPickups.single.collected, !low);
        expect(
          game.checkpoints.any(
            (k) => k.position.x == 66.5 * _tile && k.activated,
          ),
          low,
        );
        await run.advance(103.1);
        await run.approach(enemies[EnemyKind.shell]!, 185);
        await run.advance(118.4, jump: true);
        await run.advance(127.0);
        final trapper = enemies[EnemyKind.trapper]!;
        await run.approach(trapper, 177);
        await run.cast();
        await run.advance(142.0);
        expect(trapper.dead, isTrue);
        await _shortHop(run, 153.55, 157.1, checkFloor: false);
        final frog = enemies[EnemyKind.hopper]!;
        await run.approach(frog, 176);
        await run.advance(168.8, jump: true);
        await _shortHop(run, 172.55, 178.1, checkFloor: false);
        final popper = enemies[EnemyKind.popper]!;
        if (!popper.dead) await run.approach(popper, 177);
        if (!popper.dead) await run.cast();
        if (bonus) {
          await run.advance(191.65);
          await run.advance(196.25, jump: true);
          expect(game.planeTimer, greaterThan(0));
          await run.advance(199.2);
          await run.advance(209.1, duck: true);
        } else {
          await run.advance(194.6);
          await run.advance(209.1);
        }
        expect(popper.dead, isTrue);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, greaterThanOrEqualTo(3));
        expect(game.bonusPickups.every((p) => p.collected == bonus), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(33), 3);
        expect(save.starsOf(34), game.starRating());
        expect(save.unlockedGlobalIndex, 35);
        expect(save.walletCoins, 417 + game.collected);
      });
    }
  }
}
