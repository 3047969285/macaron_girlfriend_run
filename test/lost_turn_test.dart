import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_turn.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/lost_turn_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _shortHop(PhoneRun run, double takeoff, double shore) async {
  await run.advance(takeoff);
  await run.advance(takeoff + .33, jump: true);
  await run.advance(shore, settle: .29);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 551,
      'unlocked_level': 56,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(55, 3);
  });

  test('回旋台阶只有一块脚控台，台下道路全通且矮阁留有实体出入口', () {
    final map = LevelCatalog.load(5, 1);
    final g = map.height - 3;
    expect(map.width, 248);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(245, g), 'F');
    expect(map.rows[g - 3].substring(67, 72), 'IIIII');
    expect(map.rows[g - 4].substring(74, 80), '======');
    expect(map.rows[g - 1].substring(72, 81), 'U' * 9);
    expect(map.rows[g + 1].substring(67, 81), '#' * 14);
    expect(map.tileAt(LostTurn.rewardColumn, g - 2), 'H');
  });

  test('邮袋和送信员只在回旋台阶绘制，预警与脚步不越出命中框', () async {
    for (final kind in EnemyKind.values) {
      final courier = kind == EnemyKind.walker || kind == EnemyKind.trapper;
      expect(LostTurnArt.isCourier(5, 1, kind), courier);
      expect(LostTurnArt.isCourier(5, 0, kind), isFalse);
      expect(LostTurnArt.isCourier(3, 1, kind), isFalse);
      if (!courier) continue;
      final snapshots = <int>{};
      for (final (distance, warning) in const [
        (0.0, false),
        (6.2, false),
        (6.2, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 54);
        LostTurnArt.drawCourier(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
          warning,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final visible = <int>[];
        const bounds = ui.Rect.fromLTWH(11, 18, 42, 36);
        for (var i = 0; i < 64 * 64; i++) {
          if (bytes.getUint8(4 * i + 3) == 0) continue;
          final pixel = ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble());
          expect(bounds.contains(pixel), isTrue, reason: '$kind 角色图案不得越界');
          visible.addAll([i, bytes.getUint32(i * 4)]);
        }
        expect(visible, hasLength(greaterThan(280)));
        expect(snapshots.add(Object.hashAll(visible)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  for (final hz in [30, 60, 120]) {
    for (final (label, parcel, bonus) in const [
      ('蹲降进入折页阁', true, false),
      ('地面绕行', false, false),
      ('三件额外道具全收集', true, true),
    ]) {
      testWidgets('Lost 回旋台阶 $label $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 5, 1, hz);
        final game = run.game;
        final floor = (game.level.height - 2) * _tile;
        final lift = game.stagePlatforms.singleWhere((p) => p.pedalTravel > 0);
        expect(game.songTheme.signatureSkill, HeroSkill.grapple);
        expect(game.role, PlayerRole.lumei);
        expect(lift.pedalTravel, LostTurn.liftDrop * _tile);
        expect(lift.paintSurface, isNotNull);
        expect(
          game.bonusPickups.map((p) => p.kind).toSet(),
          BonusKind.values.toSet(),
        );
        for (final pickup in game.bonusPickups) {
          expect(
            game.level.tileAt(
              (pickup.position.x / _tile).floor(),
              (pickup.position.y / _tile).floor(),
            ),
            ' ',
          );
        }
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == (LostTurn.rewardColumn + .5) * _tile,
        );
        final enemies = {for (final e in game.enemies) e.kind: e};

        if (bonus) {
          await run.advance(11.5);
          await run.advance(13.2, jump: true, settle: .92);
          expect(game.gumTimer, greaterThan(0));
        }
        await _shortHop(run, 25.45, 31.1);
        await run.advance(33.55, settle: .48);
        await run.advance(46.9, duck: true);
        await run.approach(enemies[EnemyKind.trapper]!, 157);
        await run.advance(62.7, jump: true, settle: .43);
        if (parcel) {
          if (game.player.position.y > floor - 2 * _tile + 3) {
            // 低更新率下越过邮包时先落回地面，可原地补跳登折页。
            await run.advance(63.65, jump: true, settle: .92);
          }
          expect(game.player.position.y, closeTo(floor - 2 * _tile, 3));
          await run.advance(64.05);
          await run.advance(68.6, jump: true, settle: .40);
          expect(game.player.position.y, closeTo(lift.origin.y, 3));
          expect(game.routeCue, '站上台，按住蹲下降');

          await run.advance(69.0, settle: .44);
          expect(lift.position.y, lift.origin.y);
          await run.advance(69.5, duck: true, settle: .20);
          expect(
            lift.position.y - lift.origin.y,
            inExclusiveRange(4, lift.pedalTravel),
          );
          expect(game.player.position.y, closeTo(lift.position.y, 3));
          await run.advance(69.5, settle: .70);
          expect(lift.position.y, lift.origin.y, reason: '只在台上按住蹲才会降下');
          await run.advance(70.1, duck: true, settle: .90);
          expect(lift.position.y, lift.origin.y + lift.pedalTravel);
          expect(game.player.position.y, closeTo(lift.position.y, 3));

          await run.advance(73.2, duck: true);
          await run.advance(77.8);
          expect(game.player.position.y, closeTo(floor - 2 * _tile, 3));
          expect(heart.collected, isTrue);
          expect(lift.position.y, lift.origin.y, reason: '下台后正常回到起始层');
          expect(game.player.ducking, isFalse, reason: '降下后释放蹲不困在屋里');
        } else {
          await run.advance(66.3, settle: .35);
          expect(game.player.position.y, closeTo(floor, 3));
          await run.advance(69.5, duck: true, settle: .74);
          expect(lift.position.y, lift.origin.y, reason: '街道下蹲不会遥控台面');
          await run.advance(82.2);
          expect(heart.collected, isFalse);
        }

        await _shortHop(run, 89.5, 96.2);
        await run.advance(100.6);
        await run.advance(106.55, duck: true);
        if (bonus) {
          await run.advance(109.65);
          await run.advance(114.6, jump: true, settle: .50);
          await run.advance(115.5, jump: true, settle: .74);
          expect(game.superTimer, greaterThan(0));
        } else {
          await _shortHop(run, 110.5, 114.55);
        }
        await run.advance(118.3, settle: .30);
        await run.approach(enemies[EnemyKind.shell]!, 166);
        await run.advance(131.9, jump: true);
        await run.advance(144.3);
        await _shortHop(run, 147.45, 153.75);
        await run.approach(enemies[EnemyKind.bruiser]!, 188);
        await run.cast();
        await run.advance(176.2);
        await _shortHop(run, 187.48, 191.9);
        await run.approach(enemies[EnemyKind.hopper]!, 172);
        await run.advance(203.9, jump: true);
        await _shortHop(run, 208.55, 214);
        await run.approach(enemies[EnemyKind.popper]!, 174);
        await run.advance(226.4, jump: true, settle: .18);
        await _shortHop(run, 230.5, 235.5);
        if (bonus) {
          await run.advance(236.2, jump: true, settle: .55);
          expect(game.planeTimer, greaterThan(0));
          await run.advance(245.1, duck: true);
        } else {
          await run.advance(245.1);
        }

        expect(game.player.reachedGoal, isTrue);
        expect(lift.position.y, lift.origin.y);
        expect(heart.collected, parcel);
        expect(game.bonusPickups.every((p) => p.collected == bonus), isTrue);
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.lives, greaterThanOrEqualTo(2));
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(55), 3);
        expect(save.starsOf(56), game.starRating());
        expect(save.unlockedGlobalIndex, 57);
        expect(save.walletCoins, 551 + game.collected);
      });
    }
  }
}
