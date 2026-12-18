import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/white_saddle_course.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const tile = GameConstants.tileSize;
final chapter = SaveService.toGlobal(1, 3);

void main() {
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

  test('断口超过普通平跳的跨度，驿道下层保持连通', () {
    final map = LevelCatalog.load(1, 3);
    final base = LevelCatalog.loadBase(1, 3);
    final g = map.height - 3;
    const left = WhiteSaddleCourse.bridgeLeft;
    const right = WhiteSaddleCourse.bridgeRight;
    final vy = GameConstants.playerJumpVelocityFor(map.difficulty).abs();
    final fall =
        (vy + math.sqrt(vy * vy + 2 * GameConstants.gravity * tile)) /
        GameConstants.gravity;
    final reach = GameConstants.playerRunSpeedFor(map.difficulty) * fall;
    expect((right.start - left.end) * tile, greaterThan(reach + 52));
    expect(
      map.rows[g + 1].substring(left.start, right.end),
      '#' * (right.end - left.start),
    );
    expect(map.tileAt(WhiteSaddleCourse.hangingFoal, g - 4), 'E');
    for (var y = 0; y < map.height; y++) {
      expect(map.rows[y].substring(50, 90), base.rows[y].substring(50, 90));
    }
  });

  for (final (hz, viewport) in [
    for (final hz in [30, 60, 90, 120]) (hz, const Size(844, 390)),
    (60, const Size(390, 844)),
    (120, const Size(390, 844)),
    (60, const Size(667, 375)),
  ]) {
    for (final bridge in [false, true]) {
      testWidgets('马鞍断桥 ${bridge ? "踩马翻桥" : "沿石滩跑"} $hz Hz $viewport', (
        tester,
      ) async {
        await _race(tester, hz, viewport, bridge);
      });
    }
  }
}

Future<void> _race(
  WidgetTester tester,
  int hz,
  Size viewport,
  bool bridge,
) async {
  final run = await PhoneRun.start(tester, 1, 3, hz, viewport: viewport);
  final game = run.game;
  final lives = game.lives;
  expect(game.role, PlayerRole.lumei);
  expect(game.songTheme.signatureSkill, HeroSkill.dash);
  expect(game.enemies.map((e) => e.kind), [
    EnemyKind.walker,
    EnemyKind.walker,
    EnemyKind.hopper,
    EnemyKind.swooper,
    EnemyKind.roller,
    EnemyKind.trapper,
  ]);
  final [foal, walker, hopper, _, roller, trapper] = game.enemies;
  await run.advance(13.1);
  await run.advance(21.6, duck: true);
  await run.approach(walker, 140);
  await run.cast();
  await run.advance(36.7);
  await run.advance(44.9, jump: true, settle: .25);
  await run.advance(48.6);
  if (bridge) {
    await _jumpBridge(run, foal);
  } else {
    await _walkShore(run, foal);
  }
  await _finish(run, hopper, roller, trapper, bridge, lives);
}

Future<void> _jumpBridge(PhoneRun run, SoftEnemy foal) async {
  final game = run.game;
  final hz = run.hz;
  final hero = game.player;
  final floor = (game.level.height - 2) * tile;
  final heart = game.hearts.single;
  await run.advance(55.8, jump: true, settle: .24);
  expect(hero.y, closeTo(floor - 3 * tile, 4));
  await run.advance(62.3, jump: true, settle: .42);
  expect(hero.y, closeTo(floor - 5 * tile, 4));
  await run.advance(66.5, jump: true, settle: .61);
  expect(hero.y, closeTo(floor - 6 * tile, 4));
  expect(game.routeCue, '踩马背，接着跳过断桥');
  expect(
    game.camera.visibleWorldRect.contains(Offset(foal.x, foal.y - 15)),
    isTrue,
  );
  await run.advance(
    hz == 30
        ? 68.72
        : hz == 120
        ? 69.02
        : 68.87,
  );
  expect(
    game.camera.visibleWorldRect.contains(
      Offset(WhiteSaddleCourse.bridgeRight.start * tile, floor - 5 * tile),
    ),
    isTrue,
    reason: '踏空之前能同时看见空中马和落脚板',
  );
  await run.advance(77.7, jump: true);
  expect(foal.dead, isTrue);
  expect(hero.velocity.y, lessThan(0));
  await run.advance(84.9, settle: .25);
  expect(hero.y, closeTo(floor - 5 * tile, 4));
  expect(heart.collected, isTrue);
}

Future<void> _walkShore(PhoneRun run, SoftEnemy foal) async {
  final game = run.game;
  final hero = game.player;
  final floor = (game.level.height - 2) * tile;
  final heart = game.hearts.single;
  final before = game.kills;
  await run.advance(66.5);
  expect(game.routeCue, '沿下面的石滩走');
  expect(hero.y, closeTo(floor, 4));
  await run.bloom();
  await run.advance(87.5);
  expect(foal.dead, isTrue, reason: '石滩上点花开有信，悬空马在画面内消散');
  expect(game.kills, before + 1);
  expect(heart.collected, isFalse);
}

Future<void> _finish(
  PhoneRun run,
  SoftEnemy hopper,
  SoftEnemy roller,
  SoftEnemy trapper,
  bool bridge,
  int lives,
) async {
  final game = run.game;
  final hero = game.player;
  await run.advance(94.2, settle: .32);
  await run.advance(101.3, jump: true, settle: .42);
  await run.approach(hopper, 170);
  await run.cast();
  await run.advance(138.2);
  await run.advance(146.8, jump: true, settle: .29);
  await run.approach(roller, 178);
  await run.cast();
  await run.advance(164.8);
  await run.advance(170.6);
  await run.advance(178.8, jump: true, settle: .28);
  await run.approach(trapper, 184);
  await run.advance(192.8, jump: true, settle: .28);
  await run.advance(198.6);
  await run.advance(205.7, jump: true, settle: .27);
  await run.advance(209);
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
  expect(save.walletCoins, 123 + game.collected);
}
