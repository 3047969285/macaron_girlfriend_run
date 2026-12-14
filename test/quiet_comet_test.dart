import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_comet.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/entities/comet_stride.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_comet_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .34, jump: true);
  await run.advance(shore, settle: .44);
}

Future<void> _reachFork(PhoneRun run) async {
  final trapper = run.game.enemies.firstWhere(
    (e) => e.kind == EnemyKind.trapper,
  );
  await _hop(run, 27.55, 30.65);
  await run.advance(31.7, settle: .14);
  await run.advance(42.45, jump: true, settle: .30);
  await _hop(run, 50.54, 54.75);
  await run.advance(55.35);
  await run.advance(62.5, duck: true);
  await run.approach(trapper, 175);
  await run.cast();
  await run.advance(71.8, jump: true, settle: .34);
  await _hop(run, 75.55, 80.45);
}

Future<void> _reachTrack(PhoneRun run) async {
  await run.advance(85.65, jump: true, settle: .45);
  await run.advance(91.45);
  await run.advance(97.85, jump: true, settle: .49);
  expect(
    run.game.player.position.y,
    closeTo((run.game.level.height - 2 - QuietComet.track.rise) * _tile, 5),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 293,
      'unlocked_level': 39,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(38, 3);
  });

  test('只在星砂跑道蓄速，跨口时可沿原方向滑行或反向刹车', () {
    final map = LevelCatalog.load(3, 6);
    final g = map.height - 3;
    expect(map.width, 302);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(299, g), 'F');
    expect(map.rows[g - 4].substring(94, 111), '{' * 17);
    final stride = CometStride(1248);
    const feet = 1248 - 5 * _tile;
    double sample(
      double dt,
      double velocity, {
      bool grounded = true,
      bool brake = false,
      bool jump = false,
    }) => stride.adjust(
      dt,
      x: 100 * _tile,
      feet: feet,
      velocity: velocity,
      grounded: grounded,
      running: true,
      braking: brake,
      takingOff: jump,
    );
    expect(sample(.15, 380), greaterThan(380));
    expect(stride.charge, lessThan(CometStride.readyAt));
    expect(sample(.4, 380, jump: true), greaterThan(630));
    expect(sample(.1, 0, grounded: false), greaterThan(630));
    expect(sample(.1, -380, grounded: false), -380);
    expect(sample(.1, 0, grounded: false), 0);
    expect(sample(.1, 380, brake: true), 380);
  });

  test('月灯枭、尾星糖和轻纱鱼的预警剪影都在原命中框内', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.popper, EnemyKind.roller]) {
      expect(QuietCometArt.isCometVisitor(3, 6, kind), isTrue);
      expect(QuietCometArt.isCometVisitor(3, 5, kind), isFalse);
      for (final (phase, warn) in [(0.0, false), (7.0, false), (7.0, true)]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        QuietCometArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          phase,
          warn,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final rgba = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final colors = <int>[];
        for (var i = 0; i < 64 * 64; i++) {
          if (rgba.getUint8(i * 4 + 3) == 0) continue;
          expect(
            const ui.Rect.fromLTWH(
              11,
              14,
              42,
              36,
            ).contains(ui.Offset((i % 64).toDouble(), (i ~/ 64).toDouble())),
            isTrue,
          );
          colors.addAll([i, rgba.getUint32(i * 4)]);
        }
        expect(colors.length, greaterThan(420));
        expect(seen.add(Object.hashAll(colors)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  testWidgets('不蓄速的普通跳跃到不了对岸高台，低处可安全返回', (tester) async {
    final run = await PhoneRun.start(tester, 3, 6, 60);
    final game = run.game;
    await _reachFork(run);
    await _reachTrack(run);
    await run.advance(110.4, walk: true, settle: .14);
    await run.advance(125.5, jump: true, settle: .61);
    final floor = (game.level.height - 2) * _tile;
    expect(game.player.position.y, closeTo(floor, 5));
    expect(game.hearts.single.collected, isFalse);
    await run.release();
  });

  testWidgets('星砂长跳中朝反方向推杆会降回原速，不继续惯性前冲', (tester) async {
    final run = await PhoneRun.start(tester, 3, 6, 60);
    final game = run.game;
    await _reachFork(run);
    await _reachTrack(run);
    await run.advance(110.4);
    await run.advance(115.5, jump: true);
    expect(game.player.velocity.x, greaterThan(600));
    await run.advance(113.6, left: true, settle: .82);
    expect(game.player.position.y, closeTo((game.level.height - 2) * _tile, 5));
    expect(game.hearts.single.collected, isFalse);
    await run.release();
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [true, false]) {
        testWidgets('流星滑道 ${upper ? '星砂加速长跳' : '沿岸普通跑跳'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            6,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (QuietComet.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _reachFork(run);
          if (upper) {
            await _reachTrack(run);
            expect(game.routeCue, '顺着星光跑，再跳远');
            await run.advance(110.4);
            expect(game.player.velocity.x, greaterThan(600));
            expect(game.routeCue, '已提速，到边再跳');
            await run.advance(126.6, jump: true, settle: .36);
            expect(
              game.player.position.y,
              closeTo(floor - QuietComet.ledge.rise * _tile, 5),
            );
            await run.advance(138.1);
            expect(heart.collected, isTrue);
            expect(game.gunPickups.single.collected, isTrue);
            await run.advance(147.15, settle: .69);
          } else {
            await run.advance(138.1, settle: .22);
            expect(game.player.position.y, closeTo(floor, 5));
            expect(heart.collected, isFalse);
          }
          await _hop(run, 147.55, 152.4);
          await run.approach(enemies[EnemyKind.hopper]!, 180);
          await run.advance(168.5, jump: true, settle: .30);
          await _hop(run, 183.54, 187.2);
          await run.approach(enemies[EnemyKind.bruiser]!, 175);
          await run.advance(199.5, jump: true, settle: .30);
          await _hop(run, 209.53, 214.4);
          await run.approach(enemies[EnemyKind.roller]!, 180);
          await run.advance(233.1, jump: true, settle: .30);
          await run.advance(247.65, settle: .2);
          await run.approach(enemies[EnemyKind.popper]!, 174);
          await run.advance(271.4, jump: true, settle: .31);
          await run.advance(275.8);
          await run.advance(283.2, duck: true);
          await run.advance(298.92, settle: .36);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(38), 3);
          expect(save.starsOf(39), game.starRating());
          expect(save.unlockedGlobalIndex, 40);
          expect(save.walletCoins, 293 + game.collected);
        });
      }
    }
  }
}
