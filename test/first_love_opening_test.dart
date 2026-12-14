import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const tile = GameConstants.tileSize;
  const rejoin = 58.5;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });

  test('素颜保留原出生和终点，开场连续安全，舞池怪物与回落点隔开', () {
    final level = LevelCatalog.load(0, 0);
    final g = level.height - 3;
    expect(level.width, 140);
    expect(level.tileAt(2, g), 'P');
    expect(level.tileAt(137, g), 'F');
    for (var x = 2; x < 29; x++) {
      expect(level.tileAt(x, g + 1), '#');
      expect(level.tileAt(x, g), isNot(matches(RegExp('[AEGRTLYJBS]'))));
    }
    expect(level.rows[g].indexOf('E'), 68);
    expect(level.rows[g].indexOf('G'), 96);
    expect(level.rows[g].split(RegExp('[AEGRTLYJ]')).length - 1, 2);
    expect(level.rows[g - 2].substring(87, 89), 'OO');
    expect(level.tileAt(rejoin.floor(), g), 'K');
    expect(level.tileAt(137, g + 1), '#');
  });

  for (final upper in [false, true]) {
    testWidgets('从正式跑酷页用${upper ? '屋顶' : '下方小路'}走过雨中岔路', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      MacaronGame.spawnBonusPickups = false;
      addTearDown(() => MacaronGame.spawnBonusPickups = true);
      await tester.pumpWidget(
        const MaterialApp(home: PlayPage(worldIndex: 0, levelIndex: 0)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final widget = tester.widget<GameWidget<MacaronGame>>(
        find.byType(GameWidget<MacaronGame>),
      );
      final game = widget.game!;
      expect(game.levelReady, isTrue);
      game.pauseEngine();
      game.update(1 / 60);
      expect(game.enemies.map((enemy) => enemy.kind), [
        EnemyKind.walker,
        EnemyKind.hopper,
      ]);
      final ground = (game.level.height - 2) * tile;
      final heart = game.hearts.singleWhere(
        (item) => (item.position.x - 54.5 * tile).abs() < 1,
      );
      final lowCoins = [
        for (final coin in game.coins)
          if (coin.position.y == ground - tile / 2 &&
              (coin.position.x == 47.5 * tile ||
                  coin.position.x == 49.5 * tile))
            coin,
      ];
      expect(lowCoins, hasLength(2));

      // Start at the actual spawn and use normal movement over the first puddle.
      _moveTo(game, 36.05);
      _moveTo(game, 40.3, jump: true, run: true, settle: 35);
      expect(game.player.position.y, closeTo(ground, 5));
      if (upper) {
        _moveTo(game, 41.6);
        _moveTo(game, 44.35, jump: true, run: true, settle: 30);
        expect(
          game.player.position.y,
          closeTo(ground - 3 * tile, 5),
          reason: '入口矮台',
        );
        _moveTo(game, 49.35, run: true, settle: 14);
        expect(
          game.player.position.y,
          closeTo(ground - 3 * tile, 5),
          reason: '屋顶',
        );
        _moveTo(game, 54.55, jump: true, run: true, settle: 29);
        expect(heart.collected, isTrue);
        expect(lowCoins.every((coin) => !coin.collected), isTrue);
      } else {
        _moveTo(game, 44.9);
        _moveTo(game, 51.8, duck: true);
        expect(game.player.position.y, closeTo(ground, 5));
        expect(lowCoins.every((coin) => coin.collected), isTrue);
        expect(heart.collected, isFalse);
      }

      _moveTo(game, rejoin, run: true, settle: 35);
      expect(game.player.position.y, closeTo(ground, 5));
      expect(game.spawnPoint.x, rejoin * tile, reason: '同一个检查点');
      expect(game.lives, upper ? 4 : 3);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

/// 只使用现有移动输入和逐帧模拟；路线机器人不瞬移、不置位奖励或检查点。
void _moveTo(
  MacaronGame game,
  double column, {
  bool jump = false,
  bool duck = false,
  bool run = false,
  int settle = 0,
}) {
  final target = column * GameConstants.tileSize;
  game
    ..rightPressed = true
    ..runPressed = run
    ..setDuckPressed(duck)
    ..setJumpHeld(jump);
  for (var frame = 0; frame < 780 && game.player.position.x < target; frame++) {
    game.update(1 / 60);
    expect(game.player.dead, isFalse, reason: '前往第 $column 列第 $frame 帧');
  }
  expect(
    game.player.position.x,
    closeTo(target, 8),
    reason: '前往第 $column 列，脚底 ${game.player.position.y}',
  );
  game.rightPressed = false;
  for (var frame = 0; frame < settle; frame++) {
    game.update(1 / 60);
  }
  game
    ..setJumpHeld(false)
    ..setDuckPressed(false);
}
