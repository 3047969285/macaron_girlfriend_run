import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_throne_arena.dart';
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
    bool fromSpawn = false,
  }) async {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: PlayPage(worldIndex: 3, levelIndex: 10)),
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
    if (!fromSpawn) {
      // 只把实操起点摆在已有的竞技场检查点；入场后走位、攻击和伤害全靠触控。
      final col = game.level.width ~/ 2 - 14;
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
    for (var i = 0; i < 4 * hz && (x - game.player.x) * dir > 0; i++) {
      await input(dir, jump: jump);
      expect(game.player.dead, isFalse);
    }
    expect(game.player.x, closeTo(x, 28));
    for (var i = 0; i < settle * hz; i++) {
      await input(0, jump: false);
    }
  }

  Future<void> runStreet(double until) async {
    final row = game.level.height - 2;
    final gaps = [
      for (var col = 3; col < game.level.width - 3; col++)
        if (game.level.tileAt(col, row) == ' ' &&
            game.level.tileAt(col - 1, row) == '#')
          col * _tile,
    ];
    final roofs = [
      for (var col = 3; col < game.level.width - 3; col++)
        if (game.level.tileAt(col, row - 3) == 'D') col * _tile,
    ];
    TestGesture? duck;
    var jumpTicks = 0;
    for (
      var frame = 0;
      frame < hz * 125 &&
          game.lives > 0 &&
          !game.player.reachedGoal &&
          game.player.x < until;
      frame++
    ) {
      final player = game.player;
      final low = roofs.any(
        (x) => x - .65 * _tile < player.x && player.x < x + 1.3 * _tile,
      );
      if (low && duck == null) {
        duck = await tester.startGesture(
          tester.getCenter(find.text('蹲').hitTestable()),
        );
      } else if (!low && duck != null) {
        await duck.up();
        duck = null;
      }
      final nearGap = gaps.any((x) => x >= player.x && x - player.x <= 48);
      final threat = game.enemies.any(
        (e) =>
            !e.dead &&
            (e.y - player.y).abs() < 75 &&
            e.x > player.x - 4 &&
            e.x < player.x + 146,
      );
      if (player.onGround) {
        if (_jump != null) await input(1, jump: false);
        jumpTicks = !low && (nearGap || threat) ? 1 : 0;
      } else if (jumpTicks > 0) {
        jumpTicks++;
      }
      if (threat && game.skillCooldownRatio <= 0 && !player.dead) {
        final skill = find
            .byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_SkillButton',
            )
            .hitTestable();
        if (skill.evaluate().isNotEmpty) await tester.tap(skill);
      }
      await input(
        player.dead ? 0 : 1,
        jump: jumpTicks > 0 && jumpTicks < (hz * .24).ceil(),
      );
    }
    await duck?.up();
    await input(0, jump: false);
    expect(
      game.player.reachedGoal || game.player.x >= until,
      isTrue,
      reason:
          'x=${game.player.x / _tile} y=${game.player.y} lives=${game.lives} time=${game.timeLeft}',
    );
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

Future<void> _fight(_ArenaTouch run, {required bool shield}) async {
  final game = run.game;
  final tester = run.tester;
  final boss = game.boss!;
  final hz = run.hz;
  final hpStates = <int>[boss.hp];
  if (shield) {
    for (
      var i = 0;
      i < HeroSkill.values.length && game.selectedSkill != HeroSkill.shield;
      i++
    ) {
      await tester.tap(find.text('换').hitTestable());
      await tester.pump();
    }
    expect(game.selectedSkill, HeroSkill.shield);
  }
  var jumpFrames = 0;
  var sawPounce = false;
  var sawWarning = false;
  var retreatX = 0.0;
  for (var i = 0; i < hz * 33 && !boss.dead && game.lives > 0; i++) {
    final dx = boss.x - game.player.x;
    if (game.player.onGround) {
      await run.input(0, jump: false);
      jumpFrames = dx.abs() <= 153 ? 1 : 0;
      if (shield &&
          jumpFrames == 1 &&
          game.cooldownRatioOf(HeroSkill.shield) <= 0) {
        await tester.tap(
          find
              .byWidgetPredicate(
                (w) => w.runtimeType.toString() == '_SkillButton',
              )
              .hitTestable(),
        );
      }
    } else if (jumpFrames > 0) {
      jumpFrames++;
    }
    // 第二次踩中后，让扑击真正发生，不能靠连续压身跳过原阶段。
    final retreat =
        boss.enraged && hpStates.length == 3 && (!sawPounce || boss.isPouncing);
    final target = retreat ? retreatX - game.player.x : dx;
    await run.input(
      target.abs() > 18 ? target.sign.toInt() : 0,
      jump: !retreat && jumpFrames > 0 && jumpFrames <= (hz * .18).ceil(),
    );
    sawWarning |= boss.isTelegraphing;
    sawPounce |= boss.isPouncing;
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
      expect(SaveService.instance.unlockedGlobalIndex, 43);
    }
  }
  expect(sawWarning, isTrue);
  expect(sawPounce, isTrue);
  expect(hpStates, [4, 3, 2, 1, 0]);
  expect(boss.dead, isTrue);
  expect(game.lives, greaterThanOrEqualTo(2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 410,
      'unlocked_level': 43,
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(42, 3);
  });

  test('真实两翼石台不堵中央扑击场，旗与原检查点仍在', () {
    final level = LevelCatalog.load(3, 10);
    final mid = level.width ~/ 2;
    final g = level.height - 3;
    expect(level.tileAt(mid, g), 'B');
    expect(level.tileAt(mid - 14, g), 'K');
    expect(level.tileAt(level.width - 3, g), 'F');
    for (var col = mid - 3; col <= mid + 4; col++) {
      expect(level.tileAt(col, g + 1), '#');
      for (var rise = 1; rise < 7; rise++) {
        expect(
          level.tileAt(col, g + 1 - rise),
          col == mid && rise == 1 ? 'B' : ' ',
        );
      }
    }
    for (final wing in QuietThroneArena.wings) {
      expect(level.tileAt(mid + wing.start, g + 1 - wing.rise), '=');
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
    expect(SaveService.instance.unlockedGlobalIndex, 43);
    boss.stompHit();
    expect(boss.dead, isTrue);
    await run.input(0, jump: false);
    expect(game.player.reachedGoal, isTrue);
    await run.leave();
    expect(SaveService.instance.unlockedGlobalIndex, 44);
  });

  for (final fullViewport in const [Size(844, 390), Size(390, 844)]) {
    testWidgets('静夜王座从出生全程低路触摸到旗 $fullViewport 60 Hz', (tester) async {
      final run = await _ArenaTouch.begin(
        tester,
        fullViewport,
        60,
        fromSpawn: true,
      );
      final game = run.game;
      final mid = game.level.width ~/ 2;
      expect(game.player.x / _tile, closeTo(2.5, .01));
      await run.runStreet((mid - 5.2) * _tile);
      await _fight(run, shield: true);
      await run.runStreet(game.goal!.x);
      expect(game.player.reachedGoal, isTrue);
      expect(game.lives, greaterThanOrEqualTo(2));
      await run.leave();
      expect(SaveService.instance.starsOf(42), 3);
      expect(SaveService.instance.starsOf(43), game.starRating());
      expect(SaveService.instance.unlockedGlobalIndex, 44);
    });
  }

  for (final viewport in const [
    Size(844, 390),
    Size(667, 375),
    Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final wing in [false, true]) {
        testWidgets('静夜王座 ${wing ? "石翼入场" : "地面入场"} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await _ArenaTouch.begin(tester, viewport, hz);
          final game = run.game;
          final boss = game.boss!;
          final mid = game.level.width ~/ 2;
          final floor = (game.level.height - 2) * _tile;
          final aim = game.camera.viewfinder.angle;
          expect(boss.attackPattern, BossAttackPattern.pounce);
          expect(boss.hp, 4);
          expect(game.role, PlayerRole.lumei);
          if (wing) {
            await run.toward((mid - 13.2) * _tile);
            await run.toward((mid - 9.0) * _tile, jump: true, settle: .76);
            expect(game.player.y, closeTo(floor - 3 * _tile, 6));
            await run.toward((mid - 8.35) * _tile);
            await run.toward((mid - 5.65) * _tile, jump: true, settle: .76);
            expect(game.player.y, closeTo(floor - 4 * _tile, 6));
          } else {
            await run.toward((mid - 5.1) * _tile, settle: .16);
            expect(game.player.y, closeTo(floor, 6));
          }

          await _fight(run, shield: !wing);
          expect(game.camera.viewfinder.angle, aim);
          // 竞技场结束后单独取样旗杆碰撞；不声称本测试走过中庭以外的整张图。
          await run.input(0, jump: false);
          game.player.position.setFrom(game.goal!.position);
          await run.input(0, jump: false);
          expect(game.player.reachedGoal, isTrue);
          await run.leave();
          expect(SaveService.instance.starsOf(42), 3);
          expect(SaveService.instance.starsOf(43), game.starRating());
          expect(SaveService.instance.unlockedGlobalIndex, 44);
        });
      }
    }
  }
}
