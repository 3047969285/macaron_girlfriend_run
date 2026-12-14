import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_finale_course.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 10);
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 124,
      'unlocked_level': chapter,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
    await SaveService.instance.setStars(chapter - 1, 2);
  });

  test('马厩低路与冲刺中庭是连续实地，雪鞍和枪可自选', () {
    final map = LevelCatalog.load(1, 10);
    final g = map.height - 3;
    expect(map.rows[g + 1].substring(149, 187), '#' * 38);
    expect(map.tileAt(WhiteFinaleCourse.bossColumn, g), 'B');
    expect(map.tileAt(157, g), 'W');
    expect(map.tileAt(WhiteFinaleCourse.saddle.spring, g - 2), 'S');
  });

  for (final (hz, viewport, path) in [
    for (final path in ['中庭', '雪鞍'])
      for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390), path),
    for (final path in ['中庭', '雪鞍']) (60, const Size(667, 375), path),
    for (final path in ['中庭', '雪鞍'])
      for (final hz in [60, 120]) (hz, const Size(390, 844), path),
    (60, const Size(844, 390), '两踩不开门'),
    (60, const Size(844, 390), '正面撞被挡'),
  ]) {
    testWidgets('白马城堡 $path $hz Hz $viewport', (tester) async {
      final run = await PhoneRun.start(tester, 1, 10, hz, viewport: viewport);
      final game = run.game;
      final hero = game.player;
      final b = game.boss!;
      final floor = (game.level.height - 2) * tile;
      final lives = game.lives;
      expect(game.role, PlayerRole.lumei);
      expect(game.songTheme.signatureSkill, HeroSkill.dash);
      expect(b.attackPattern, BossAttackPattern.rush);
      expect(b.hp, 3);
      final enemies = {for (final enemy in game.enemies) enemy.kind: enemy};

      await run.advance(13.6);
      await run.advance(22.8, duck: true);
      await run.approach(enemies[EnemyKind.walker]!, 142);
      await run.cast();
      await run.advance(39.7);
      await run.advance(47.9, jump: true, settle: .25);
      await run.advance(64.6);
      await run.advance(72.8, jump: true, settle: .25);
      await run.advance(99.6);
      await run.advance(107.7, jump: true, settle: .30);
      await run.advance(139.6);
      await run.advance(147.7, jump: true, settle: .25);
      if (path == '雪鞍') {
        await run.advance(152.7);
        await run.advance(158.1, jump: true, settle: .40);
        expect(hero.y, closeTo(floor - 2 * tile, 4));
        final spring = game.springs.single;
        await run.steerUntil(
          input: () => (hero.x < 161.4 * tile ? 60 : 0, true),
          done: () => spring.visualHeightFactor < .92,
          limit: 2,
        );
        expect(spring.visualHeightFactor, lessThan(.92));
        expect(hero.velocity.y, lessThan(-650));
      } else {
        await run.advance(163.8);
        expect(hero.y, closeTo(floor, 4));
        expect(game.routeCue, '走地面，也可上台踩弹垫');
      }

      if (path == '正面撞被挡') {
        await run.steerUntil(
          input: () => (60, false),
          done: () => game.lives < lives,
          limit: 3,
        );
        expect(game.lives, lives - 1);
        expect(b.hp, 3);
        expect(hero.reachedGoal, isFalse);
        await run.release();
        expect(SaveService.instance.unlockedGlobalIndex, chapter);
        return;
      }

      for (var hits = 1; hits <= (path == '两踩不开门' ? 2 : 3); hits++) {
        final wanted = 3 - hits;
        var holdFrames = 0;
        var wasJumpHeld = false;
        await run.steerUntil(
          input: () {
            final offset = b.x - hero.x;
            final track = offset - hero.velocity.x * .17;
            final near = offset.abs() < 205;
            if (!wasJumpHeld && holdFrames == 0 && hero.onGround && near) {
              holdFrames = (hz * .36).round();
            }
            final wantsJump = holdFrames > 0;
            if (wantsJump) holdFrames--;
            wasJumpHeld = wantsJump;
            final pauseAtTakeoff = near && hero.y > floor - 52;
            final axis = track.abs() < 14 || pauseAtTakeoff
                ? 0.0
                : track.sign * 60;
            return (axis, wantsJump);
          },
          done: () => b.hp <= wanted || hero.dead,
          limit: 9,
        );
        expect(
          b.hp,
          wanted,
          reason: '踩 $hits 次，人与 Boss：${hero.position} ${b.position}',
        );
        expect(b.enraged, isTrue);
        expect(hero.reachedGoal, isFalse);
        if (hits == 1) {
          await run.advance(163.8, left: true, settle: .22, tolerance: .75);
          await run.steerUntil(
            input: () => (0, false),
            done: () => b.isRushing,
            limit: 4.8,
          );
          expect(b.isRushing, isTrue);
          await run.steerUntil(
            input: () => (0, false),
            done: () => !b.isRushing,
            limit: 1,
          );
        }
      }
      expect(b.dead, path != '两踩不开门');
      await run.advance(184);
      await run.approach(enemies[EnemyKind.trapper]!, 122);
      await run.cast();
      await run.advance(200.7);
      await run.advance(208.8, jump: true, settle: .28);
      await run.advance(231.6);
      await run.advance(239.8, jump: true, settle: .27);
      await run.advance(265.6);
      await run.advance(273.8, jump: true, settle: .29);
      await run.advance(292.7);
      await run.advance(300.8, jump: true, settle: .28);
      await run.advance(326.6);
      await run.advance(334.4, jump: true, settle: .40, tolerance: .85);
      if (!hero.reachedGoal) await run.advance(335.4, tolerance: .9);

      expect(hero.reachedGoal, path != '两踩不开门');
      expect(b.hp, path == '两踩不开门' ? 1 : 0);
      expect(game.lives, lives);
      expect(game.bonusPickups.every((item) => !item.collected), isTrue);
      await run.release();
      final save = SaveService.instance;
      expect(save.starsOf(0), 3);
      expect(save.starsOf(chapter - 1), 2);
      if (path == '两踩不开门') {
        expect(save.unlockedGlobalIndex, chapter);
        expect(save.starsOf(chapter), 0);
        expect(save.walletCoins, 124);
      } else {
        expect(save.unlockedGlobalIndex, chapter + 1);
        expect(save.starsOf(chapter), game.starRating());
        expect(save.walletCoins, 124 + game.collected + 60 + 15);
      }
    });
  }
}
