import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_depth_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tile = GameConstants.tileSize;
int _row(int k) => LevelCatalog.depthFirstRow + k * LevelCatalog.depthRowGap;

/// 发 Pointer，不写任何玩家或奖励状态；更新时钟可模拟不同设备步频。
class _ServiceTouch {
  _ServiceTouch(
    this.t,
    this.game,
    this.hz,
    this._wheel,
    this._origin,
    this._right,
  );
  final WidgetTester t;
  final MacaronGame game;
  final int hz;
  final TestGesture _wheel;
  final Offset _origin;
  final Offset _right;
  TestGesture? _jump;
  TestGesture? _duck;
  int _dir = 0;
  bool lostLife = false;

  double get col => game.player.x / _tile;
  double get feet => game.player.y / _tile;

  static Future<_ServiceTouch> open(
    WidgetTester t,
    Size viewport,
    int hz,
  ) async {
    t.view.physicalSize = viewport;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      const MaterialApp(
        home: PlayPage(
          worldIndex: 5,
          levelIndex: GameConstants.depthLevelIndex,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    final game = t
        .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
        .game!;
    expect(game.levelReady, isTrue);
    expect(MacaronGame.spawnBonusPickups, isTrue);
    game.pauseEngine();
    final wheel = find.byKey(moveWheelKey);
    final origin = t.getCenter(wheel);
    final box = t.renderObject<RenderBox>(wheel);
    final axis =
        box.localToGlobal(const Offset(1, 0)) - box.localToGlobal(Offset.zero);
    return _ServiceTouch(
      t,
      game,
      hz,
      await t.startGesture(origin),
      origin,
      axis,
    );
  }

  Future<void> tick(int dir, {bool jump = false, bool duck = false}) async {
    if (_dir != dir) {
      _dir = dir;
      await _wheel.moveTo(_origin + _right * (60.0 * dir));
    }
    if (_jump == null && jump) {
      _jump = await t.startGesture(t.getCenter(find.text('跳').hitTestable()));
    } else if (_jump != null && !jump) {
      await _jump!.up();
      _jump = null;
    }
    if (_duck == null && duck) {
      _duck = await t.startGesture(t.getCenter(find.text('蹲').hitTestable()));
    } else if (_duck != null && !duck) {
      await _duck!.up();
      _duck = null;
    }
    final before = game.lives;
    game.update(1 / hz);
    lostLife |= game.player.dead || game.lives < before;
  }

  Future<void> waitGround(int row, {int dir = 0}) async {
    for (var i = 0; i < hz * 4; i++) {
      if (game.player.onGround && (feet - row).abs() <= .11) return;
      await tick(dir);
      expect(game.player.dead, isFalse, reason: '等待第 $row 行时 col=$col');
    }
    fail('未落在第 $row 行，而是在 col=$col feet=$feet');
  }

  Future<void> walk(
    double target, {
    int dir = 0,
    bool duck = false,
    bool obstacles = true,
  }) async {
    final facing = dir == 0 ? (target - col).sign.toInt() : dir;
    var jump = 0;
    for (
      var i = 0;
      i < hz * 18 && !game.player.reachedGoal && (target - col) * facing > 0;
      i++
    ) {
      if (game.player.onGround) {
        if (jump > 0) {
          await tick(0, duck: duck);
          jump = 0;
        }
        final ahead = (col + facing * 1.95).floor();
        final row = feet.round();
        final block = game.level.tileAt(ahead, row - 1) == '#';
        final enemy = game.enemies.any(
          (e) =>
              !e.dead &&
              (e.y - game.player.y).abs() < 40 &&
              (e.x / _tile - col) * facing > 0 &&
              (e.x / _tile - col) * facing < 2.75,
        );
        if (!duck && obstacles && (block || enemy)) jump = (hz * .43).ceil();
      }
      await tick(facing, duck: duck, jump: jump > 0);
      if (jump > 0) jump--;
      expect(
        game.player.dead,
        isFalse,
        reason: '前往 $target 时 col=$col feet=$feet',
      );
    }
    if (!game.player.reachedGoal) expect(col, closeTo(target, .44));
  }

  Future<void> descend(int k) async {
    final (left, width, _, dir) = LevelCatalog.depthLayers(5)[k];
    final edge = k == 5
        ? 52.75
        : dir > 0
        ? (left + width + 1.5)
        : (left - 1.6);
    await walk(edge, dir: dir);
    await waitGround(k < 7 ? _row(k + 1) : LevelCatalog.depthHeight - 2);
  }

  Future<void> close() async {
    await _jump?.up();
    await _duck?.up();
    await _wheel.up();
    await t.pump();
    await t.pump(const Duration(seconds: 7));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 234,
      'unlocked_level': 66,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(65, 3);
  });

  test('检修窄台与接台在安全边外，主路八层不变', () {
    final level = LevelCatalog.load(5, GameConstants.depthLevelIndex);
    expect(LevelCatalog.depthLayers(5), [
      (4, 25, 0, 1),
      (10, 34, 4, 1),
      (20, 30, 0, 1),
      (35, 27, 0, 1),
      (43, 23, 0, -1),
      (21, 28, 0, 1),
      (42, 24, 0, 1),
      (52, 18, 0, -1),
    ]);
    expect(level.tileAt(5, 5), 'P');
    expect(level.rows[20].contains('K'), isTrue);
    expect(level.rows[30].contains('K'), isTrue);
    expect(level.tileAt(69, 45), 'F');
    for (final col in [44, 45, 46]) {
      expect(level.tileAt(col, 11), ' ');
    }
    expect(level.tileAt(47, 11), '=');
    expect(level.tileAt(49, 11), '=');
    expect(level.tileAt(50, 11), ' ');
    expect(level.tileAt(51, 16), ' ');
    for (var col = 52; col < 59; col++) {
      expect(level.tileAt(col, 16), '=');
    }
    expect(level.tileAt(LostDepthService.heart, 15), 'H');
  });

  for (final (kind, layer, takeoff) in const [
    (BonusKind.gum, 1, 29.65),
    (BonusKind.plane, 3, 53.1),
    (BonusKind.superman, 5, 39.25),
  ]) {
    testWidgets('按原跳主动碰到 ${kind.name} 才改变模式', (t) async {
      final run = await _ServiceTouch.open(t, const Size(390, 844), 60);
      final game = run.game;
      await run.waitGround(_row(0));
      for (var i = 0; i < layer; i++) {
        await run.descend(i);
      }
      final pickup = game.bonusPickups.singleWhere((b) => b.kind == kind);
      expect(game.bonusPickups.every((b) => !b.collected), isTrue);
      if ((run.col - takeoff).abs() > .4) await run.walk(takeoff);
      expect(pickup.collected, isFalse);
      final face = (pickup.x / _tile - run.col).sign.toInt();
      for (var i = 0; i < 56 && !pickup.collected; i++) {
        final advance = (pickup.x / _tile - run.col) * face > 0;
        await run.tick(
          advance ? face : 0,
          jump: i < (kind == BonusKind.gum ? 3 : 27),
        );
        expect(game.player.dead, isFalse);
      }
      expect(
        pickup.collected,
        isTrue,
        reason:
            '未真碰到 ${kind.name}，人在 ${run.col},${run.feet}，物件在 ${pickup.x / _tile},${pickup.y / _tile}',
      );
      expect(game.bonusPickups.where((b) => b.collected).length, 1);
      expect(switch (kind) {
        BonusKind.gum => game.gumTimer,
        BonusKind.plane => game.planeTimer,
        BonusKind.superman => game.superTimer,
      }, greaterThan(0));
      await run.close();
    });
  }

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (final service in [false, true]) {
        testWidgets(
          'Lost 歌曲深处 ${service ? "跳窄口后落宽台" : "沿八层安全边"} $viewport $hz Hz',
          (t) async {
            final run = await _ServiceTouch.open(t, viewport, hz);
            final game = run.game;
            final life = game.lives;
            final heart = game.hearts.singleWhere(
              (p) =>
                  (p.x / _tile - (LostDepthService.heart + .5)).abs() < .1 &&
                  (p.y / _tile - (LostDepthService.catchRow - .5)).abs() < .5,
            );
            expect(
              game.bonusPickups.map((b) => b.kind).toSet(),
              BonusKind.values.toSet(),
            );
            await run.waitGround(_row(0));
            expect(run.col, closeTo(5.5, .03));
            for (var i = 0; i < LevelCatalog.depthLayerCount; i++) {
              if (i == 1 && service) {
                await run.walk(42.6);
                for (var j = 0; j < (hz * .12).ceil(); j++) {
                  await run.tick(0);
                }
                expect(run.feet, closeTo(11, .10));
                expect(game.routeCue, '短跳去小台，或沿原路下去');
                for (var j = 0; j < hz * 2 && run.col < 47.9; j++) {
                  await run.tick(1, jump: j < hz * .60);
                }
                await run.waitGround(11);
                expect(run.col, inInclusiveRange(47.3, 49.55));
                expect(game.routeCue, '走出右边，落到下方大台');
                expect(heart.collected, isFalse);
                await run.walk(54.0);
                await run.waitGround(16);
                expect(run.col, inInclusiveRange(52.3, 58.7));
                expect(game.routeCue, '接住了，向右回到主路');
                await run.walk(55.65);
                expect(heart.collected, isTrue);
                await run.walk(60.45);
                await run.waitGround(21);
                expect(run.col, lessThan(62));
                i++; // 已实际落到第三层实接台，并回第四层原路。
              } else {
                await run.descend(i);
              }
            }
            await run.walk(68.98);
            expect(game.player.reachedGoal, isTrue);
            expect(game.lives, greaterThanOrEqualTo(life));
            expect(run.lostLife, isFalse);
            expect(heart.collected, service);
            expect(game.bonusPickups.every((b) => !b.collected), isTrue);
            await run.close();
            expect(SaveService.instance.unlockedGlobalIndex, 66);
            expect(SaveService.instance.starsOf(65), 3);
            expect(SaveService.instance.walletCoins, 234 + game.collected);
          },
        );
      }
    }
  }
}
