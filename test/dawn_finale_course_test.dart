import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_finale_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 10);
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

  test('灯塔下层没有断口，远程救济保留原位置范围', () {
    final map = LevelCatalog.load(4, 10);
    final floor = map.rows[map.height - 2];
    final row = map.rows[map.height - 3];
    expect(floor.substring(176, 216), '#' * 40);
    expect(row[DawnFinaleCourse.towerColumn], 'B');
    expect(row.substring(182, 189), contains('W'));
  });

  for (final (hz, viewport, path) in [
    for (final path in ['贴海岸', '灯廊'])
      for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390), path),
    for (final path in ['贴海岸', '灯廊']) (60, const Size(667, 375), path),
    for (final path in ['贴海岸', '灯廊'])
      for (final hz in [60, 120]) (hz, const Size(390, 844), path),
    (60, const Size(844, 390), '三踩不开门'),
    (60, const Size(844, 390), '正面撞被挡'),
  ]) {
    testWidgets('二十分灯塔 $path $hz Hz $viewport', (tester) async {
      final run = await PhoneRun.start(tester, 4, 10, hz, viewport: viewport);
      final game = run.game;
      final hero = game.player;
      final b = game.boss!;
      final floor = (game.level.height - 2) * tile;
      final lives = game.lives;
      expect(game.role, PlayerRole.lumei);
      expect(game.songTheme.signatureSkill, HeroSkill.pound);
      expect(b.attackPattern, BossAttackPattern.trap);
      expect(b.hp, 4);
      final enemies = {for (final enemy in game.enemies) enemy.kind: enemy};

      await run.advance(13.7);
      await run.advance(22.8, duck: true);
      await run.approach(enemies[EnemyKind.walker]!, 74);
      await run.cast();
      await run.advance(41.7);
      await run.advance(49.7, jump: true, settle: .25);
      await run.advance(76.9);
      await run.advance(87.8);
      await run.advance(95, jump: true, settle: .32);
      await run.advance(119.6);
      await run.advance(127.4, jump: true, settle: .31);
      await run.advance(147.7);
      await run.advance(155.9, jump: true, settle: .23);
      await run.advance(175.8);
      if (path == '灯廊') {
        await run.advance(180.3, jump: true, settle: .40);
        await run.advance(185.6, jump: true, settle: .48);
        await run.advance(190.3, jump: true, settle: .48);
        expect(hero.y, closeTo(floor - 5 * tile, 4));
        expect(game.routeCue, '从灯廊跳下，踩它头顶');
      } else {
        await run.advance(190.3);
        expect(hero.y, closeTo(floor, 4));
        expect(game.routeCue, '绕开陷阱，跳起来踩它');
      }

      if (path == '正面撞被挡') {
        await run.steerUntil(
          input: () => (60, false),
          done: () => game.lives < lives,
          limit: 3,
        );
        expect(game.lives, lives - 1);
        expect(b.hp, 4);
        expect(hero.reachedGoal, isFalse);
        await run.release();
        expect(SaveService.instance.unlockedGlobalIndex, chapter);
        return;
      }

      for (var hits = 1; hits <= (path == '三踩不开门' ? 3 : 4); hits++) {
        final wanted = 4 - hits;
        var holdFrames = 0;
        await run.steerUntil(
          input: () {
            final offset = b.x - hero.x;
            final track = offset - hero.velocity.x * .17;
            final axis = track.abs() < 14 ? 0.0 : track.sign * 60;
            final launch = path == '灯廊' && hits == 1 ? 340 : 154;
            if (holdFrames == 0 && hero.onGround && offset.abs() < launch) {
              holdFrames = (hz * .33).round();
            }
            return (axis, holdFrames > 0 && holdFrames-- > 0);
          },
          done: () => b.hp <= wanted || hero.dead,
          limit: 9,
        );
        expect(
          b.hp,
          wanted,
          reason: '踩 $hits 次，人与 Boss: ${hero.position} ${b.position}',
        );
        expect(b.enraged, hits >= 2);
        expect(hero.reachedGoal, isFalse);
      }
      expect(b.dead, path != '三踩不开门');
      await run.advance(219.3);
      await run.advance(224.6);
      await run.advance(231.7, jump: true, settle: .22);
      await run.approach(enemies[EnemyKind.trapper]!, 179);
      await run.advance(241.1, jump: true, settle: .20);
      await run.advance(264.6);
      await run.advance(272.8, jump: true, settle: .28);
      await run.advance(290.6);
      await run.advance(306.6);
      await run.advance(314.7, jump: true, settle: .28);
      await run.advance(335.7);
      await run.advance(343.8, jump: true, settle: .26);
      await run.advance(363.6);
      await run.advance(372, jump: true, settle: .29);
      await run.advance(389.45, tolerance: .9);
      expect(hero.reachedGoal, path != '三踩不开门');
      expect(b.hp, path == '三踩不开门' ? 1 : 0);
      expect(game.lives, lives);
      expect(game.bonusPickups.every((item) => !item.collected), isTrue);
      await run.release();
      final save = SaveService.instance;
      expect(save.starsOf(0), 3);
      expect(save.starsOf(chapter - 1), 2);
      if (path == '三踩不开门') {
        expect(save.unlockedGlobalIndex, chapter);
        expect(save.starsOf(chapter), 0);
        expect(save.walletCoins, 124);
      } else {
        expect(save.unlockedGlobalIndex, chapter + 1);
        expect(save.starsOf(chapter), game.starRating());
        expect(save.walletCoins, 124 + game.collected + 60 + 4 * 15);
      }
    });
  }
}
