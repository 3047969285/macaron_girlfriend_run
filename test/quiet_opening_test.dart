import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const tile = GameConstants.tileSize;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 321,
      'unlocked_level': 33,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(32, 3);
  });

  test('静夜星门：保留星门和旗杆，两排花下方与渡台下方有连续主路', () {
    final map = LevelCatalog.load(3, 0);
    final g = map.height - 3;
    expect(map.width, 194);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(191, g), 'F');
    expect(map.rows[g + 1].substring(2, 65), '#' * 63);
    expect(map.rows[g - 4].substring(20, 28), 'C' * 8);
    expect(map.rows[g - 3].substring(44, 58), 'UUUU  OO  XXXX');
    expect(map.tileAt(52, g - 4), 'H');
    expect(map.tileAt(94, g - 2), 'S');
    expect(map.rows[g + 1].substring(117, 119), '  ');
    expect(map.tileAt(157, g + 1), ' ');
  });

  for (final hz in [30, 60, 120]) {
    for (final (label, ferry, bonus) in const [
      ('疾跑直通', false, false),
      ('轻步引花乘渡台', true, false),
      ('六道具全收集', true, true),
    ]) {
      testWidgets('夜庭 $label $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 3, 0, hz);
        final game = run.game;
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
        expect(
          game.bonusPickups.map((p) => p.kind).toSet(),
          BonusKind.values.toSet(),
        );
        for (final item in game.bonusPickups) {
          final x = (item.position.x / tile).floor();
          final y = (item.position.y / tile).floor();
          expect(
            game.level.tileAt(x, y),
            ' ',
            reason: '${item.kind} 不应与场景或花瓣重叠',
          );
        }
        final ground = (game.level.height - 2) * tile;
        final mover = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 50 * tile,
        );
        final bridge = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == 54 * tile,
        );
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == 52.5 * tile,
        );
        final flowers = game.coins
            .where(
              (c) =>
                  c.position.y == ground - 4.5 * tile &&
                  c.position.x >= 20 * tile &&
                  c.position.x < 28 * tile,
            )
            .toList();
        expect(flowers, hasLength(8));
        final enemies = {for (final e in game.enemies) e.kind: e};
        expect(enemies, hasLength(6));
        if (bonus) {
          await run.advance(5);
          await run.advance(14.2, jump: true);
          expect(game.gumTimer, greaterThan(0));
          await run.advance(30.5, walk: true);
        } else {
          await run.advance(18.5);
          expect(game.collected, SongWorldTheme.rewardInterval);
          expect(game.routeCue, '慢走，让花瓣靠近');
          await run.advance(30.5, walk: ferry);
          expect(flowers.where((c) => c.collected), hasLength(ferry ? 8 : 0));
        }
        await run.approach(enemies[EnemyKind.walker]!, 180);
        await run.cast();
        await run.advance(39);
        expect(enemies[EnemyKind.walker]!.dead, isTrue);
        if (ferry) {
          await run.advance(46, jump: true, settle: .06);
          expect(game.routeCue, '等花台靠近再走');
          expect(game.player.position.y, closeTo(ground - 4 * tile, 4));
          // 松摇杆等花台靠岸，走上去再松开，让台子自己把人送到爱心下。
          for (var i = 0; i < hz * 5 && mover.position.x > 48.18 * tile; i++) {
            game.update(1 / hz);
          }
          await run.advance(49.1, walk: true, settle: .05);
          final boarded = game.player.position.x;
          for (var i = 0; i < hz * 3 && mover.position.x < 51.8 * tile; i++) {
            game.update(1 / hz);
          }
          expect(game.player.position.x - boarded, greaterThan(3 * tile));
          expect(game.player.position.y, closeTo(ground - 4 * tile, 4));
          expect(heart.collected, isTrue);
          await run.advance(55.5, walk: true);
          expect(bridge.crumbleRatio, greaterThan(0));
          if (!bonus) {
            await run.advance(55.5, walk: true, settle: 1.02);
            expect(bridge.solid, isFalse);
            expect(game.player.position.y, closeTo(ground, 4));
          }
        }
        await run.advance(65, jump: bonus);
        expect(heart.collected, ferry);
        expect(game.gunPickups.single.collected, bonus);
        await run.approach(enemies[EnemyKind.shell]!, 182);
        await run.advance(77, jump: true);
        await run.advance(80);
        if (bonus) {
          // 踩弹簧接碎叶，拿到伙伴后趁叶子还没落下再跳一次。
          await run.advance(87.75, duck: true);
          await run.advance(88.1);
          await run.advance(96, jump: true);
          expect(game.player.position.y, lessThan(ground - 6 * tile));
          await run.advance(103.5);
          expect(game.peaSeeds.single.collected, isTrue);
          await run.advance(111.5, jump: true);
          expect(game.superTimer, greaterThan(0));
          await run.advance(115.5, settle: .05);
        } else {
          await run.advance(87, duck: true);
          await run.approach(enemies[EnemyKind.trapper]!, 175);
          await run.cast();
          await run.advance(115.5);
          expect(enemies[EnemyKind.trapper]!.dead, isTrue);
        }
        await run.advance(120.5, jump: true, settle: .45);
        final roller = enemies[EnemyKind.roller]!;
        if (!roller.dead) await run.approach(roller, 164);
        await run.advance(132, jump: !roller.dead);
        if (bonus) {
          await run.advance(138.3, jump: true, settle: .27);
          await run.advance(146.7, jump: true);
          expect(game.vehiclePickups.single.collected, isTrue);
        } else {
          await run.approach(enemies[EnemyKind.hopper]!, 175);
          await run.advance(151, jump: true);
        }
        await run.advance(155.5);
        if (bonus) {
          await run.advance(163.3, jump: true);
          await run.advance(169, jump: true);
          expect(game.planeTimer, greaterThan(0));
          await run.advance(178);
        } else {
          await run.advance(167, jump: true);
          await run.approach(enemies[EnemyKind.popper]!, 180);
          await run.advance(182, jump: true);
        }
        await run.advance(191.1, duck: bonus);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, ferry ? 5 : 4);
        expect(game.bonusPickups.every((p) => p.collected == bonus), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(32), 3);
        expect(save.starsOf(33), game.starRating());
        expect(save.unlockedGlobalIndex, 34);
        expect(save.walletCoins, 321 + game.collected);
      });
    }
  }
}
