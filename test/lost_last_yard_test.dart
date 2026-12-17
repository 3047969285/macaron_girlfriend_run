import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/lost_last_yard.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_run.dart';

const _tile = GameConstants.tileSize;

/// 真 PlayPage 摇杆与跳键。只手动推进时钟；战斗中不调整敌我生命或碰撞。
class _ArenaTouch {
  _ArenaTouch(
    this.tester,
    this.game,
    this.hz,
    this.wheel,
    this.origin,
    this.axis,
  );
  final WidgetTester tester;
  final MacaronGame game;
  final int hz;
  final TestGesture wheel;
  final Offset origin;
  final Offset axis;
  TestGesture? _jump;
  int steer = 0;

  static Future<_ArenaTouch> begin(
    WidgetTester tester,
    Size viewport,
    int hz, {
    bool full = false,
  }) async {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: PlayPage(worldIndex: 5, levelIndex: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final game = tester
        .widget<GameWidget<MacaronGame>>(find.byType(GameWidget<MacaronGame>))
        .game!;
    game.pauseEngine();
    final move = find.byKey(moveWheelKey);
    final origin = tester.getCenter(move);
    final box = tester.renderObject<RenderBox>(move);
    final axis =
        box.localToGlobal(const Offset(1, 0)) - box.localToGlobal(Offset.zero);
    final wheel = await tester.startGesture(origin);
    if (!full) {
      // 第二条从已有检查点尝试检修台；全流程组不用任何位置夹具。
      final col = game.level.width ~/ 2 + 18;
      expect(game.level.tileAt(col, game.level.height - 3), 'K');
      game.player.position.setValues(
        (col + .5) * _tile,
        (game.level.height - 2) * _tile,
      );
    }
    game.update(1 / hz);
    return _ArenaTouch(tester, game, hz, wheel, origin, axis);
  }

  Future<void> input(int dir, {required bool jump}) async {
    if (steer != dir) {
      steer = dir;
      await wheel.moveTo(origin + axis * (60.0 * dir));
    }
    if (jump && _jump == null) {
      _jump = await tester.startGesture(
        tester.getCenter(find.text('跳').hitTestable()),
      );
    } else if (!jump && _jump != null) {
      await _jump!.up();
      _jump = null;
    }
    game.update(1 / hz);
  }

  Future<void> toward(double x, {bool jump = false, double settle = 0}) async {
    final dir = x > game.player.x ? 1 : -1;
    for (
      var i = 0;
      i < 16 * hz && !game.player.reachedGoal && (x - game.player.x) * dir > 0;
      i++
    ) {
      await input(dir, jump: jump);
      expect(game.player.dead, isFalse);
    }
    if (!game.player.reachedGoal) expect(game.player.x, closeTo(x, 28));
    for (var i = 0; i < settle * hz; i++) {
      await input(0, jump: false);
    }
  }

  Future<void> hop(int col, int gap) async {
    await toward((col - .48) * _tile);
    await toward((col + .28) * _tile, jump: true);
    await toward((col + gap + 1.4) * _tile, settle: .45);
  }

  Future<void> duckBelow(double col) async {
    final duck = await tester.startGesture(
      tester.getCenter(find.text('蹲').hitTestable()),
    );
    await toward(col * _tile);
    await duck.up();
  }

  Future<void> leave() async {
    await _jump?.up();
    await wheel.up();
    await tester.pump();
    if (game.player.reachedGoal) await readMemories(tester);
    await tester.pump(const Duration(seconds: 7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 410,
      'unlocked_level': 65,
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(64, 3);
  });

  test('地面双冲刺无断口，单侧检修台，原出口与两端检查点', () {
    final level = LevelCatalog.load(5, 10);
    final g = level.height - 3;
    final mid = level.width ~/ 2;
    expect(level.tileAt(mid, g), 'B');
    expect(level.tileAt(mid - 13, g), 'K');
    expect(level.tileAt(mid + 18, g), 'K');
    expect(level.tileAt(mid - 11, g), 'W');
    expect(level.tileAt(level.width - 3, g), 'F');
    for (var x = mid - 5; x <= mid + 4; x++) {
      expect(level.tileAt(x, g + 1), '#');
      expect(level.tileAt(x, g - 1), ' ');
    }
    for (final step in LostLastYard.steps) {
      expect(level.tileAt(mid + step.left, g + 1 - step.rise), '=');
    }
  });

  testWidgets('一血时已碰到旗仍不能过，第四次伤害后才放行', (tester) async {
    final run = await _ArenaTouch.begin(tester, const Size(390, 844), 60);
    final game = run.game;
    final boss = game.boss!;
    // 只为单测出口闸门布置一个一血模型。上面的实战数组由真触控得到。
    for (var i = 0; i < 3; i++) {
      boss.stompHit();
    }
    expect(boss.hp, 1);
    expect(boss.enraged, isTrue);
    game.player.position.setFrom(game.goal!.position);
    await run.input(0, jump: false);
    expect(game.player.reachedGoal, isFalse);
    expect(SaveService.instance.unlockedGlobalIndex, 65);
    boss.stompHit();
    expect(boss.dead, isTrue);
    await run.input(0, jump: false);
    expect(game.player.reachedGoal, isTrue);
    await run.leave();
    expect(SaveService.instance.unlockedGlobalIndex, 66);
  });

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 60, 120]) {
      for (final wing in [false, true]) {
        testWidgets('找回之心 ${wing ? "检修台入场" : "从出生到旗"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await _ArenaTouch.begin(
            tester,
            viewport,
            hz,
            full: !wing,
          );
          final game = run.game;
          final boss = game.boss!;
          final mid = game.level.width ~/ 2;
          final floor = (game.level.height - 2) * _tile;
          final hpStates = <int>[boss.hp];
          final aim = game.camera.viewfinder.angle;
          expect(boss.attackPattern, BossAttackPattern.doubleRush);
          expect(boss.hp, 4);
          expect(game.role, PlayerRole.lumei);
          if (wing) {
            await run.toward((mid + 15.8) * _tile);
            await run.toward((mid + 11.0) * _tile, jump: true, settle: .73);
            expect(game.player.y, closeTo(floor - 4 * _tile, 6));
          } else {
            expect(game.player.x, closeTo(2.5 * _tile, 2));
            for (final (col, width) in LostLastYard.gaps.take(5)) {
              if (col == 171) {
                await run.toward(152.7 * _tile);
                await run.duckBelow(160.4);
              }
              await run.hop(col, width);
            }
            await run.toward((mid - 5.1) * _tile, settle: .16);
            expect(game.player.y, closeTo(floor, 6));
          }
          var jumpFrames = 0;
          var sawRush = false;
          var sawWarning = false;
          var retreatX = 0.0;
          for (var i = 0; i < hz * 33 && !boss.dead && game.lives > 0; i++) {
            final dx = boss.x - game.player.x;
            if (game.player.onGround) {
              await run.input(0, jump: false);
              jumpFrames = dx.abs() <= 153 ? 1 : 0;
            } else if (jumpFrames > 0) {
              jumpFrames++;
            }
            // 第二次踩中后，让冲刺真正发生，不能靠连续压身跳过原阶段。
            final retreat =
                boss.enraged &&
                hpStates.length == 3 &&
                (!sawRush || boss.isRushing);
            final target = retreat ? retreatX - game.player.x : dx;
            await run.input(
              target.abs() > 18 ? target.sign.toInt() : 0,
              jump:
                  !retreat && jumpFrames > 0 && jumpFrames <= (hz * .18).ceil(),
            );
            sawWarning |= boss.isTelegraphing;
            sawRush |= boss.isRushing;
            if (hpStates.last == boss.hp) continue;
            expect(boss.hp, hpStates.last - 1);
            hpStates.add(boss.hp);
            if (boss.hp == 2) {
              expect(boss.enraged, isTrue);
              retreatX = game.player.x < boss.x
                  ? boss.leftBound - 192
                  : boss.rightBound + 192;
            }
            if (boss.hp == 1) {
              expect(boss.dead, isFalse);
              expect(game.player.reachedGoal, isFalse);
              expect(SaveService.instance.unlockedGlobalIndex, 65);
            }
          }
          expect(sawWarning, isTrue);
          expect(sawRush, isTrue);
          expect(hpStates, [4, 3, 2, 1, 0]);
          expect(boss.dead, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.camera.viewfinder.angle, aim);
          await run.input(0, jump: false);
          if (wing) {
            // 这一支从原检查点尝试检修台，此处单独取样出口。
            game.player.position.setFrom(game.goal!.position);
            await run.input(0, jump: false);
          } else {
            if (game.player.x < (mid + 9.4) * _tile) {
              if (game.player.x < (mid + 7.2) * _tile) {
                await run.toward((mid + 7.2) * _tile, settle: .4);
              }
              await run.toward((mid + 13.2) * _tile, jump: true, settle: .52);
            }
            for (final (col, width) in LostLastYard.gaps.skip(5)) {
              await run.hop(col, width);
            }
            await run.toward(game.goal!.x - 2, settle: .16);
          }
          expect(game.player.reachedGoal, isTrue);
          await run.leave();
          expect(SaveService.instance.starsOf(64), 3);
          expect(SaveService.instance.starsOf(65), game.starRating());
          expect(SaveService.instance.unlockedGlobalIndex, 66);
        });
      }
    }
  }
}
