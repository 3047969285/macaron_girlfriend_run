import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const tile = GameConstants.tileSize;
const axis = LevelCatalog.mirrorAxis;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 88,
      'unlocked_level': 22,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(11, 3);
  });

  test('双塔两侧的水隙、摆渡台和镜片都应真正对称', () {
    final level = LevelCatalog.load(2, 0);
    final g = level.height - 3;
    for (int dx = 1; dx <= 18; dx++) {
      for (int y = 0; y < level.height; y++) {
        expect(
          level.tileAt(axis - dx, y),
          level.tileAt(axis + dx, y),
          reason: 'x偏移=$dx, y=$y',
        );
      }
    }
    expect(level.tileAt(axis, g - 5), 'N');
    expect(level.tileAt(axis, g), 'L');
    expect(level.rows[g + 1].substring(20, 22), '  ');
    expect(level.rows[g - 4].substring(19, 24), 'OOOOO');
    expect(level.rows[g - 4].substring(27, 34), 'XXXXXXX');
  });
  for (final hz in [30, 60, 120]) {
    for (final (route, upper, island) in const [
      ('贴水开盾', false, false),
      ('镜台结伴', true, false),
      ('心岛接力', false, true),
    ]) {
      testWidgets('谁 · $route 双指到旗 $hz Hz', (tester) async {
        final run = await _crossTowers(tester, hz, upper);
        await _reachFlag(run, upper, island);
        await _verifyResult(run);
      });
    }
  }
}

Future<PhoneRun> _crossTowers(WidgetTester tester, int hz, bool upper) async {
  final run = await PhoneRun.start(tester, 2, 0, hz);
  final game = run.game;
  expect(game.role, PlayerRole.lumei);
  expect(game.enemies.map((e) => e.kind), [
    EnemyKind.shell,
    EnemyKind.popper,
    EnemyKind.roller,
  ]);
  final mirror = game.enemies.first;
  final glass = game.stagePlatforms.singleWhere(
    (p) => p.origin.x == (axis - 3) * tile,
  );
  final floor = (game.level.height - 2) * tile;
  var earlyBloom = false;
  if (upper) {
    await run.advance(8.6);
    await run.advance(14.55, jump: true, settle: .25);
    await run.advance(21.4, jump: true, settle: .12);
    expect(game.player.position.y, closeTo(floor - 5 * tile, 3));
    await run.advance(30.25, jump: true, settle: .08);
    expect(glass.crumbleRatio, greaterThan(0));
    expect(game.player.hasPlantBuddy, isTrue);
    await run.advance(38.2, jump: true, settle: .09);
    expect(game.player.position.y, closeTo(floor - 5 * tile, 3));
    await run.advance(45.8, jump: true, settle: .2);
  } else {
    await run.advance(18.4);
    await run.advance(19.05, jump: true);
    await run.advance(24.8, settle: .2);
    // 跳键与起舞结束接近同一帧。按真实收翼阶段判断这一轮何时清屏。
    final power = game.world.children.whereType<HeartDance>().single.power;
    earlyBloom = power.stage == LoveStage.longing;
    if (earlyBloom) {
      expect(
        game.camera.visibleWorldRect.overlaps(mirror.toAbsoluteRect()),
        isTrue,
      );
      expect(power.age, lessThan(LovePower.bloomTime));
    }
    await run.approach(mirror, 128);
    await run.cast();
    expect(game.player.invincibleTimer, greaterThan(0));
    await run.advance(37.5);
    await run.advance(38.15, jump: true);
    await run.advance(43.3, settle: .15);
    expect(game.player.hasPlantBuddy, isFalse);
    expect(glass.crumbleRatio, 0);
  }
  await run.advance(53.55);
  expect(game.spawnPoint.x, 53.5 * tile);
  expect(mirror.hitPoints, earlyBloom ? 0 : 2);
  expect(game.kills, earlyBloom ? 1 : 0);
  expect(game.collected, upper ? lessThan(8) : equals(16));
  expect(game.peaSeeds.single.collected, upper);
  return run;
}

Future<void> _reachFlag(PhoneRun run, bool upper, bool island) async {
  final game = run.game;
  final ripple = game.enemies[game.enemies.length - 2];
  final roller = game.enemies.last;
  final floor = (game.level.height - 2) * tile;
  await run.advance(58.8);
  await run.advance(67.3, duck: true);
  if (upper) {
    await run.advance(72.8, settle: 1.1);
  } else {
    await run.approach(ripple, 186);
  }
  await run.advance(83.1, jump: !upper, settle: .25);
  expect(ripple.dead, upper);
  await run.advance(88.4);
  await run.advance(93.1, jump: true, settle: .55);
  if (island) {
    await run.advance(96.4);
    await run.advance(101.6, jump: true, settle: .4);
    await run.advance(106.5, jump: true, settle: .45);
    expect(game.gunPickups.single.collected, isTrue);
    await run.advance(112.5, jump: true, settle: .35);
    // 这里松开跳跃。高出七格的心岛只能靠弹簧接力，不能直接从地面跳上。
    await run.advance(120.25);
    expect(game.player.position.y, closeTo(floor - 7 * tile, 3));
  }
  await run.advance(127.5);
  await run.approach(roller, 176);
  await run.advance(141.2, jump: true, settle: .2);
  if (island) {
    await run.advance(147.35, jump: true, settle: .22);
    expect(game.vehicleTimer, greaterThan(0));
  }
  await run.advance(island ? 152.65 : 152.25);
  await run.advance(159.1, jump: true, settle: .06);
  expect(game.player.position.y, closeTo(floor - 3 * tile, 3));
  await run.advance(162.35, jump: true, settle: .53);
  expect(game.player.position.y, closeTo(floor - 5 * tile, 3));
  await run.advance(173.1);
}

Future<void> _verifyResult(PhoneRun run) async {
  final game = run.game;
  expect(game.player.reachedGoal, isTrue);
  expect(game.lives, 3);
  expect(game.bonusPickups, hasLength(3));
  for (final item in game.bonusPickups) {
    expect(item.collected, isFalse);
    expect(
      game.level.tileAt(
        (item.position.x / tile).floor(),
        (item.position.y / tile).floor(),
      ),
      ' ',
      reason: '${item.kind} 被遮挡',
    );
  }
  await run.release();
  final save = SaveService.instance;
  expect(save.starsOf(11), 3);
  expect(save.starsOf(22), game.starRating());
  expect(save.unlockedGlobalIndex, 23);
  expect(save.walletCoins, 88 + game.collected);
}
