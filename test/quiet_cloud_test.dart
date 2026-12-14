import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_cloud.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_cloud_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _shortHop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .32, jump: true);
  await run.advance(shore, settle: .32);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 572,
      'unlocked_level': 35,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(34, 3);
  });

  test('屏息浮岛的弹垫是自选空地，云端有实体落点，地面从下面通过', () {
    final map = LevelCatalog.load(3, 2);
    final g = map.height - 3;
    expect(map.width, 230);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(227, g), 'F');
    expect(
      map.tileAt(QuietCloud.seedColumn, g - QuietCloud.seedRowOffset),
      '@',
    );
    expect(map.tileAt(QuietCloud.springColumn, g - QuietCloud.springRise), '&');
    expect(
      map.tileAt(QuietCloud.springColumn, g + 1 - QuietCloud.springRise),
      'U',
    );
    expect(map.rows[g + 1].substring(QuietCloud.springColumn, 86), '#' * 17);
    expect(
      map.rows[g + 1 - QuietCloud.islandRise].substring(
        QuietCloud.islandStart,
        QuietCloud.islandEnd,
      ),
      'U' * (QuietCloud.islandEnd - QuietCloud.islandStart),
    );
  });

  for (final hz in [30, 60, 120]) {
    for (final (label, upper, bonus) in const [
      ('跳发花弹登云岸', true, false),
      ('地面花弹不误触', false, false),
      ('三件额外道具全收集', true, true),
    ]) {
      testWidgets('屏息浮岛 $label $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 3, 2, hz);
        final game = run.game;
        final floor = (game.level.height - 2) * _tile;
        final bud = game.world.children.whereType<QuietCloudBud>().single;
        expect(bud.bloomed, isFalse);
        expect(game.springs, hasLength(1));
        expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
        expect(game.role, PlayerRole.lumei);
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
          );
        }
        final island = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == QuietCloud.islandStart * _tile,
        );
        expect(island.paintSurface, isNotNull);
        final heart = game.hearts.singleWhere(
          (h) => h.position.x == 85.5 * _tile,
        );
        final enemies = {for (final e in game.enemies) e.kind: e};
        if (bonus) {
          await run.advance(10.5);
          await run.advance(12.2, jump: true, settle: .92);
          expect(game.gumTimer, greaterThan(0));
        }
        await run.advance(30.25, settle: .15);
        await run.advance(41.7, duck: true);
        await _shortHop(run, 43.56, 49.1);

        if (upper) {
          await run.advance(52.55);
          expect(game.routeCue, '先跳，再用花弹打种子');
          await run.advance(56.45, jump: true);
          expect(game.player.position.y, lessThan(floor - 3 * _tile));
          await run.cast();
          expect(bud.bloomed, isFalse, reason: '真实弹丸飞到前不许先开花');
          await run.advance(65.8, settle: .18);
          expect(bud.bloomed, isTrue);
          expect(game.springs, hasLength(2));
          expect(game.routeCue, '跳上叶台，踩新弹垫');
          // 松开摇杆让脚落在新弹垫，不靠瞬移或直接更改纵向速度。
          await run.advance(69.42, jump: true, settle: .56);
          expect(game.player.position.y, lessThan(floor - 4 * _tile));
          await run.advance(74.6, settle: .28);
          expect(game.player.position.y, closeTo(island.rect.top, 4));
          await run.advance(85.42);
          expect(heart.collected, isTrue);
          expect(game.gunPickups.single.collected, isTrue);
          await run.advance(91.2, settle: 1.65);
          expect(game.player.position.y, closeTo(floor, 5));
        } else {
          await run.advance(55.3);
          await run.cast();
          await run.advance(69.2);
          expect(bud.bloomed, isFalse, reason: '同一花弹在地面发出不能误触上方种子');
          expect(game.springs, hasLength(1));
          await _shortHop(run, 85.55, 91.95);
          expect(heart.collected, isFalse);
        }

        await run.advance(94.3);
        final trapper = enemies[EnemyKind.trapper]!;
        await run.approach(trapper, 175);
        await run.cast();
        await run.advance(112.44);
        expect(trapper.dead, isTrue);
        await run.advance(118.45, duck: true);
        await _shortHop(run, 122.52, 127.5);
        await run.advance(127.85, settle: .28);
        await run.approach(enemies[EnemyKind.bruiser]!, 190);
        await run.cast();
        await run.advance(139.9, jump: true, settle: .34);
        if (bonus) {
          final lift = game.stagePlatforms.singleWhere(
            (p) => p.kind == StagePlatformKind.verticalMover,
          );
          for (
            var frame = 0;
            frame < hz * 6 &&
                (lift.position.y < floor - 4.6 * _tile || lift.carriedDy <= 0);
            frame++
          ) {
            game.update(1 / hz);
          }
          await run.advance(141.5, jump: true, settle: .84);
          expect(game.player.position.y, closeTo(lift.position.y, 4));
          await run.advance(145.5, jump: true, settle: .77);
          expect(game.superTimer, greaterThan(0));
        }
        await run.advance(148.9, settle: .25);
        await run.approach(enemies[EnemyKind.shell]!, 165);
        await run.advance(161.45, jump: true);
        await _shortHop(run, 168.51, 174.1);
        await run.approach(enemies[EnemyKind.roller]!, 178);
        await run.advance(187.5, jump: true, settle: .25);
        await _shortHop(run, 196.53, 200.8);
        await run.approach(enemies[EnemyKind.popper]!, 175);
        await run.cast();
        await run.advance(214.5);
        await _shortHop(run, 215.57, 220.4);
        if (bonus) {
          await run.advance(223.6, jump: true, settle: .35);
          expect(game.planeTimer, greaterThan(0));
          await run.advance(223.6, duck: true, settle: .90);
          await run.advance(227.1, duck: true, settle: .53);
        } else {
          await run.advance(227.1);
        }

        expect(game.player.reachedGoal, isTrue);
        expect(game.bonusPickups.every((p) => p.collected == bonus), isTrue);
        expect(game.vehiclePickups.single.collected, isFalse);
        expect(game.lives, greaterThanOrEqualTo(2));
        expect(game.springs, hasLength(upper ? 2 : 1));
        expect(heart.collected, upper);
        await run.release();
        final saved = SaveService.instance;
        expect(saved.starsOf(34), 3);
        expect(saved.starsOf(35), game.starRating());
        expect(saved.unlockedGlobalIndex, 36);
        expect(saved.walletCoins, 572 + game.collected);
        if (hz == 60 && upper && !bonus) {
          final replay = await PhoneRun.start(tester, 3, 2, hz);
          expect(
            replay.game.world.children
                .whereType<QuietCloudBud>()
                .single
                .bloomed,
            isFalse,
            reason: '重开不用之前一局的开花状态',
          );
          expect(replay.game.springs, hasLength(1));
          await replay.release();
        }
      });
    }
  }
}
