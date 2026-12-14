import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_dew_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 4);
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

  test('低花架是真实蹲高，上面另有花台', () {
    final map = LevelCatalog.load(4, 4);
    final g = map.height - 3;
    const span = DawnDewCourse.canopy;
    expect(map.rows[g - 2].substring(span.start, span.end), 'D' * 6);
    expect(map.rows[g + 1].substring(span.start, span.end), '#' * 6);
    expect(map.tileAt(73, g - 5), 'H');
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final upper in [false, true]) {
      testWidgets('第一缕光 ${upper ? "跳上花架" : "压低穿叶"} $hz Hz $viewport', (
        tester,
      ) async {
        final run = await PhoneRun.start(tester, 4, 4, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.swooper,
          EnemyKind.hopper,
          EnemyKind.trapper,
          EnemyKind.bruiser,
        ]);
        final [walker, _, hopper, trapper, bruiser] = game.enemies;
        await run.approach(walker, 74);
        await run.cast();
        await run.advance(36.7);
        await run.advance(44.9, jump: true, settle: .3);
        await run.advance(47.5);
        if (upper) {
          await run.advance(52, jump: true, settle: .58);
          expect(hero.y, closeTo(floor - 2 * tile, 4));
          await run.advance(59.9, jump: true, settle: .16);
          expect(hero.y, closeTo(floor - 4 * tile, 8));
          await run.advance(67.5, jump: true, settle: .32);
          expect(hero.y, closeTo(floor - 5 * tile, 4));
          await run.advance(74);
          expect(game.hearts.single.collected, isTrue);
        } else {
          await run.advance(61.1);
          expect(game.routeCue, '蹲过花叶，或从台上跳');
          await run.advance(68.9, duck: true);
          expect(hero.y, closeTo(floor, 4));
          expect(game.hearts.single.collected, isFalse);
          await run.advance(74);
        }
        await run.advance(92.9);
        await run.advance(101, jump: true, settle: .31);
        await run.advance(116.8);
        await run.advance(124.8, jump: true, settle: .3);
        await run.approach(hopper, 192);
        await run.advance(157, jump: true, settle: .26);
        await run.advance(171.8);
        await run.advance(179.6, jump: true, settle: .28);
        await run.approach(trapper, 79);
        await run.cast();
        await run.advance(193);
        await run.advance(201.8);
        await run.advance(209.6, jump: true, settle: .27);
        await run.approach(bruiser, 198);
        await run.advance(236.5, jump: true, settle: .33);
        await run.advance(247.5);
        await run.advance(255.8, jump: true, settle: .25);
        await run.advance(281);

        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          upper ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), anyOf('U', 'X'));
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
        expect(save.walletCoins, 124 + game.collected);
      });
    }
  }
}
