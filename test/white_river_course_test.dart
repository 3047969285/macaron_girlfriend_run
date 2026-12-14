import 'dart:ui' show Size;

import 'package:flame/components.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_river_course.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(1, 4);
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 123,
      'unlocked_level': chapter,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(0, 3);
    await SaveService.instance.setStars(chapter - 1, 2);
  });

  test('渡船标记只覆盖甲板，浅滩保持完整', () {
    final map = LevelCatalog.load(1, 4);
    final g = map.height - 3;
    const boat = WhiteRiverCourse.boat;
    expect(map.rows[g - 2].substring(boat.start, boat.end), '~' * 6);
    expect(
      map.rows[g + 1].substring(boat.start, boat.dock),
      '#' * (boat.dock - boat.start),
    );
  });

  test('偏舷双向、船中停、贴岸不越界', () {
    final raft = StagePlatform(
      position: Vector2(100, 80),
      tiles: 6,
      kind: StagePlatformKind.oneWay,
      oarTravel: 120,
    );
    raft.step(.1);
    expect(raft.x, 100);
    raft.step(.2, balance: 1);
    expect(raft.x, 151);
    expect(raft.carriedDx, 51);
    raft.step(.1, balance: -1);
    expect(raft.x, 125.5);
    raft.step(2, balance: 1);
    expect(raft.x, 220);
    raft.step(2, balance: -1);
    expect(raft.x, 100);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final bridge in [false, true]) {
      testWidgets('云驹河流 ${bridge ? "站船头渡河" : "沿浅滩跑"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 1, 4, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.dash);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.swooper,
          EnemyKind.walker,
          EnemyKind.hopper,
          EnemyKind.trapper,
          EnemyKind.roller,
        ]);
        final [_, walker, hopper, trapper, roller] = game.enemies;
        final raft = game.stagePlatforms.singleWhere((p) => p.oarTravel > 0);
        await run.advance(18.3);
        await run.advance(24.8, duck: true);
        await run.approach(walker, 125);
        await run.cast();
        await run.advance(39.9);
        await run.advance(47.9, jump: true, settle: .28);
        await run.advance(55.5);
        if (bridge) {
          await run.advance(61, jump: true, settle: .44);
          expect(hero.y, closeTo(raft.y, 3));
          expect(raft.x, closeTo(WhiteRiverCourse.boat.start * tile, 2));
          await run.coast(.35);
          expect(raft.x, closeTo(WhiteRiverCourse.boat.start * tile, 2));
          await run.advance(62.3, walk: true);
          await run.coast(2.2);
          expect(raft.x, greaterThan(WhiteRiverCourse.boat.start * tile + 250));
          expect(hero.y, closeTo(raft.y, 3));
          await run.coast(2.5);
          expect(raft.x, closeTo(WhiteRiverCourse.boat.dock * tile, 2));
          await run.advance(90.1, jump: true, settle: .41);
          await run.advance(92.1);
          expect(game.hearts.single.collected, isTrue);
        } else {
          await run.advance(90);
          expect(hero.y, closeTo(floor, 4));
          expect(raft.x, closeTo(WhiteRiverCourse.boat.start * tile, 2));
          expect(game.hearts.single.collected, isFalse);
        }
        await run.advance(92.7);
        await run.advance(101.2, jump: true, settle: .26);
        await run.approach(hopper, 164);
        await run.cast();
        await run.advance(118);
        await run.advance(125.9, jump: true, settle: .28);
        await run.advance(143.7);
        await run.advance(151.5, jump: true, settle: .35);

        await run.advance(158.7);
        await run.advance(167, jump: true, settle: .27);
        await run.approach(trapper, 130);
        await run.cast();
        await run.advance(190.6);
        await run.approach(roller, 173);
        await run.advance(202.5, jump: true, settle: .26);
        await run.advance(205.8);
        await run.advance(213.8, jump: true, settle: .27);
        await run.advance(227);
        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          bridge ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(item.collected, isFalse);
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), anyOf('U', 'X', 'I'));
        }
        expect(game.peaSeeds.single.collected, isFalse);
        expect(game.gunPickups.single.collected, isFalse);
        expect(game.vehiclePickups.single.collected, isFalse);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(0), 3);
        expect(save.starsOf(chapter - 1), 2);
        expect(save.starsOf(chapter), game.starRating());
        expect(save.unlockedGlobalIndex, chapter + 1);
        expect(save.walletCoins, 123 + game.collected);
      });
    }
  }
}
