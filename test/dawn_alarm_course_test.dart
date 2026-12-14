import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/dawn_alarm_course.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_alarm_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

void main() {
  const tile = GameConstants.tileSize;
  final chapter = SaveService.toGlobal(4, 1);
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

  test('闹钟是实际落点，晨桥覆盖三个分开的缺口，不封主路', () {
    final level = LevelCatalog.load(4, 1);
    final base = LevelCatalog.loadBase(4, 1);
    final g = level.height - 3;
    expect(level.width, 230);
    expect(level.tileAt(DawnAlarmCourse.alarmColumn, g), '!');
    expect(level.rows.join().split('!'), hasLength(2));
    expect(LevelCatalog.load(4, 0).rows.join(), isNot(contains('!')));
    expect(LevelCatalog.load(4, 2).rows.join(), isNot(contains('!')));
    expect(LevelCatalog.load(8, 1).rows.join(), isNot(contains('!')));
    for (var i = 0; i < level.height; i++) {
      expect(level.rows[i].substring(55, 87), base.rows[i].substring(55, 87));
    }
    for (final start in DawnAlarmCourse.gapStarts) {
      expect(start, greaterThanOrEqualTo(DawnAlarmCourse.crossingStart));
      expect(
        start + 1,
        lessThan(DawnAlarmCourse.crossingStart + DawnAlarmCourse.crossingTiles),
      );
      expect(level.rows[g + 1].substring(start - 1, start + 3), '#  #');
      expect(level.tileAt(start, g - 3), 'C');
    }
  });

  for (final hz in [30, 60, 90, 120]) {
    for (final wake in [false, true]) {
      testWidgets('闹钟弹跳 ${wake ? "下砸开桥" : "三次跳跃"} $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 4, 1, hz);
        final game = run.game;
        final player = game.player;
        final floor = (game.level.height - 2) * tile;
        final alarm = game.world.children.whereType<DawnAlarm>().single;
        final track = game.coins
            .where(
              (c) =>
                  c.y == floor - 3.5 * tile &&
                  DawnAlarmCourse.gapStarts.contains((c.x / tile).floor()),
            )
            .toList();
        final initialPlatforms = game.stagePlatforms.length;
        expect(track, hasLength(3));
        expect(game.role, PlayerRole.lumei);
        expect(game.songTheme.signatureSkill, HeroSkill.pound);
        expect(
          find.text(HeroSkill.pound.shortLabel).hitTestable(),
          findsOneWidget,
        );
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.walker,
          EnemyKind.trapper,
          EnemyKind.popper,
          EnemyKind.swooper,
          EnemyKind.shell,
          EnemyKind.hopper,
        ]);
        final [walker, trapper, popper, _, shell, hopper] = game.enemies;
        await run.advance(10);
        await run.approach(walker, 80);
        await run.cast();
        await run.advance(40);
        // 从布谷上方穿过，把下砸留给闹钟：两条路都不需等技能冷却。
        await run.approach(trapper, 210);
        await run.advance(50.7, jump: true, settle: .24);
        await run.advance(58.2);
        expect(game.spawnPoint.x, 57.5 * tile);
        expect(game.routeCue, '下砸开桥，也能跳过去');
        expect(game.cooldownRatioOf(HeroSkill.pound), 0);
        expect(alarm.awake, isFalse);
        if (wake) {
          await run.advance(60.1, jump: true);
          expect(player.y, lessThan(floor - 3 * tile));
          expect(alarm.awake, isFalse);
          await run.cast();
          await run.advance(65);
          expect(alarm.awake, isTrue);
          expect(game.stagePlatforms.length, initialPlatforms + 1);
          final bridge = game.stagePlatforms.last;
          expect(bridge.kind, StagePlatformKind.oneWay);
          expect(bridge.rect.top, floor);
          expect(bridge.underlay, same(DawnAlarmArt.bridge));
          await run.advance(67.2);
          expect(game.routeCue, isNull);
          for (final col in DawnAlarmCourse.gapStarts) {
            await run.advance(col + 1.1);
            expect(player.y, closeTo(floor, 1));
            expect(game.jumpHeld, isFalse);
            expect(player.onGround, isTrue);
          }
          expect(track.every((c) => !c.collected), isTrue);
        } else {
          await run.advance(61.5, jump: true, settle: .61);
          expect(alarm.awake, isFalse, reason: '普通跳落在按钮上不算下砸');
          await run.advance(66.7);
          for (final (target, settle) in [
            (73.7, .21),
            (80.7, .25),
            (87.8, .25),
          ]) {
            await run.advance(target, jump: true, settle: settle);
          }
          expect(game.stagePlatforms.length, initialPlatforms);
          expect(alarm.awake, isFalse);
          expect(
            track.where((c) => c.collected),
            hasLength(greaterThanOrEqualTo(2)),
          );
        }
        await run.advance(88.5);
        expect(game.spawnPoint.x, 88.5 * tile);
        await run.advance(99);
        await run.advance(105.9, duck: true);
        await run.advance(115);
        await run.approach(popper, 219);
        await run.advance(player.x / tile + 2.8, jump: true);
        await run.cast();
        await run.advance(131.2);
        await run.advance(144);
        await run.advance(172);
        await run.approach(shell, 74);
        await run.cast();
        await run.advance(191.5);
        await run.advance(198, jump: true, settle: .1);
        await run.approach(hopper, 154);
        await run.advance(209.4, jump: true, settle: .26);
        await run.advance(220.5);
        await run.advance(227.2, jump: true, settle: .5);
        expect(player.reachedGoal, isTrue);
        expect(game.lives, 4);
        expect(game.bonusPickups, hasLength(3));
        for (final item in game.bonusPickups) {
          expect(item.collected, isFalse);
          final col = (item.x / tile).floor();
          final row = (item.y / tile).floor();
          expect(game.level.tileAt(col, row), ' ');
          expect(game.level.tileAt(col, row + 1), 'U');
        }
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
