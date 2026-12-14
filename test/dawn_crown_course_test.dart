import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_crown_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 9);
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

  test('日轮台不接向右飞来的玩家，落稳可重新往右跑', () {
    expect(DawnCrownCourse.supports(-50, false), isTrue);
    expect(DawnCrownCourse.supports(50, false), isFalse);
    expect(DawnCrownCourse.supports(50, true), isTrue);
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final path in ['石廊', '顺刻度', '逆刻度']) {
      testWidgets('黎明之巅 $path $hz Hz $viewport', (tester) async {
        final run = await PhoneRun.start(tester, 4, 9, hz, viewport: viewport);
        final game = run.game;
        final hero = game.player;
        final floor = (game.level.height - 2) * tile;
        final lives = game.lives;
        final sign = game.songTheme.signatureSkill;
        expect(game.role, PlayerRole.lumei);
        expect(sign, HeroSkill.pound);
        final kinds = {for (final enemy in game.enemies) enemy.kind: enemy};
        expect(
          kinds.keys,
          containsAll(
            EnemyKind.values.where((kind) => kind != EnemyKind.bruiser),
          ),
        );
        await run.advance(13.7);
        await run.advance(22.8, duck: true);
        await run.approach(kinds[EnemyKind.walker]!, 74);
        await run.cast();
        await run.advance(40.8);
        await run.advance(48.2, jump: true, settle: .22);
        await run.advance(51.7);
        if (path != '石廊') {
          await run.advance(59, jump: true, settle: .39);
          expect(hero.y, closeTo(floor - 3 * tile, 4));
          if (path == '顺刻度') {
            await run.advance(62.1);

            await run.advance(71.2, jump: true, settle: .32);
            expect(hero.y, closeTo(floor - 4 * tile, 4));
            expect(game.routeCue, '往左跳，落在红台上');
            await run.advance(62.7, left: true, jump: true, settle: .13);
            expect(hero.y, closeTo(floor - 6 * tile, 4));
            expect(game.hearts.single.collected, isTrue);
          } else {
            await run.advance(65.7, jump: true);
            await run.coast(.47);
            expect(hero.y, greaterThan(floor - 6 * tile + 26));
            expect(game.hearts.single.collected, isFalse);
          }
        }
        await run.advance(89.7);
        await run.advance(97.6, jump: true, settle: .26);
        await run.advance(119.6);
        await run.advance(126.1, jump: true, settle: .26);
        await run.approach(kinds[EnemyKind.hopper]!, 190);
        await run.advance(137.2, jump: true, settle: .31);
        await run.advance(174.7);
        await run.advance(183.5, jump: true, settle: .27);
        await run.advance(207.6);
        await run.advance(214.7, jump: true, settle: .20);
        await run.approach(kinds[EnemyKind.trapper]!, 195);
        await run.advance(233.5, jump: true, settle: .27);
        await run.advance(247.8);
        await run.approach(kinds[EnemyKind.roller]!, 195);
        await run.advance(262, jump: true, settle: .36);
        await run.advance(263.6);
        await run.advance(273.2, jump: true, settle: .23);
        await run.advance(292.2);
        await run.approach(kinds[EnemyKind.popper]!, 195);
        await run.advance(306.2, jump: true, settle: .30);
        await run.advance(324.6);
        await run.advance(332.2, jump: true, settle: .22);
        await run.approach(kinds[EnemyKind.shell]!, 205);
        await run.advance(348);
        await run.advance(366.7);
        await run.advance(371.5, jump: true, settle: .37, tolerance: .75);
        await run.advance(372.3, tolerance: .8);
        expect(hero.reachedGoal, isTrue);
        expect(
          game.lives,
          path == '顺刻度' ? (lives + 1).clamp(0, GameConstants.maxLives) : lives,
        );
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(item.collected, isFalse);
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), 'U');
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
