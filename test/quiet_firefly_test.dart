import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/quiet_firefly.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/entities/firefly_deck.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_firefly_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;

Future<void> _hop(PhoneRun run, double edge, double shore) async {
  await run.advance(edge);
  await run.advance(edge + .34, jump: true);
  await run.advance(shore, settle: .44);
}

void _waitForFreshLight(PhoneRun run, FireflyDeck deck) {
  for (var i = 0; i < run.hz * 5 && deck.lightRemaining < 2.35; i++) {
    run.game.update(1 / run.hz);
  }
  expect(deck.solid, isTrue);
  expect(deck.lightRemaining, greaterThanOrEqualTo(2.35));
}

Future<void> _reachPool(PhoneRun run) async {
  await _hop(run, 31.55, 36.3);
  await run.advance(39.85, settle: .15);
  await run.advance(49.10, jump: true, settle: .24);
  await _hop(run, 62.55, 65.5);
  await run.approach(
    run.game.enemies.firstWhere((e) => e.kind == EnemyKind.trapper),
    179,
  );
  await run.cast();
  await run.advance(76.65, jump: true, settle: .30);
  await _hop(run, 88.48, 93.2);
  await run.advance(94.35);
  await run.advance(102.6, duck: true);
  await _hop(run, 107.52, 110.45);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'wallet_coins': 291,
      'unlocked_level': 37,
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(36, 3);
  });

  test('双叶台白天也有轮廓，池岸不依赖光周期', () {
    final map = LevelCatalog.load(3, 4);
    final g = map.height - 3;
    expect(map.width, 266);
    expect(map.tileAt(2, g), 'P');
    expect(map.tileAt(263, g), 'F');
    expect(map.rows[g + 1].substring(112, 168), '#' * 56);
    for (final p in [QuietFirefly.first, QuietFirefly.second]) {
      expect(
        map.rows[g + 1 - p.rise].substring(p.left, p.right),
        p.marker * (p.right - p.left),
      );
    }
    final a = FireflyDeck(position: Vector2.zero(), tiles: 7, jade: false);
    final b = FireflyDeck(position: Vector2.zero(), tiles: 6, jade: true);
    a.step(1);
    b.step(1);
    expect(a.solid, isTrue);
    expect(b.solid, isFalse);
    a.step(1.1);
    b.step(1.1);
    expect(a.warning, isTrue);
    expect(b.warning, isFalse);
    expect(b.solid, isTrue);
    a.step(.60);
    expect(a.solid, isFalse);
    a.step(1.5);
    expect(a.solid, isTrue);
    expect(a.position, Vector2.zero());
  });

  test('苇蛙、露珠蜗牛和夜蛾有不同表情预警且像素不越过命中框', () async {
    final seen = <int>{};
    for (final kind in [EnemyKind.walker, EnemyKind.roller, EnemyKind.popper]) {
      expect(QuietFireflyArt.isMarshVisitor(3, 4, kind), isTrue);
      expect(QuietFireflyArt.isMarshVisitor(3, 3, kind), isFalse);
      for (final (distance, warn) in [
        (0.0, false),
        (6.0, false),
        (6.0, true),
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)..translate(32, 50);
        QuietFireflyArt.drawVisitor(
          canvas,
          kind,
          const ui.Size(42, 36),
          distance,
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
        expect(colors.length, greaterThan(450));
        expect(seen.add(Object.hashAll(colors)), isTrue);
        image.dispose();
        picture.dispose();
      }
    }
  });

  testWidgets('花光熄灭时叶台不挡坠落，到低路不会受伤', (tester) async {
    final run = await PhoneRun.start(tester, 3, 4, 60);
    final game = run.game;
    final floor = (game.level.height - 2) * _tile;
    final a = game.stagePlatforms.whereType<FireflyDeck>().singleWhere(
      (p) => !p.jade,
    );
    await _reachPool(run);
    await run.advance(116.5, jump: true, settle: .45);
    await run.advance(122.55, jump: true, settle: .42);
    await run.advance(127.43, settle: .10);
    _waitForFreshLight(run, a);
    for (var i = 0; i < 180 && a.solid; i++) {
      game.update(1 / 60);
    }
    expect(a.solid, isFalse);
    final lives = game.lives;
    await run.advance(134.5, jump: true, settle: .48);
    expect(game.player.position.y, closeTo(floor, 5));
    expect(game.lives, lives);
    await run.release();
  });

  for (final viewport in const [
    ui.Size(844, 390),
    ui.Size(667, 375),
    ui.Size(390, 844),
  ]) {
    for (final hz in [30, 48, 59, 60, 75, 90, 119, 120]) {
      for (final upper in [true, false]) {
        testWidgets('萤火平台 ${upper ? '借亮沿叶' : '沿芦苇池岸'} $viewport $hz Hz', (
          tester,
        ) async {
          final run = await PhoneRun.start(
            tester,
            3,
            4,
            hz,
            viewport: viewport,
          );
          final game = run.game;
          final floor = (game.level.height - 2) * _tile;
          final a = game.stagePlatforms.whereType<FireflyDeck>().singleWhere(
            (p) => !p.jade,
          );
          final b = game.stagePlatforms.whereType<FireflyDeck>().singleWhere(
            (p) => p.jade,
          );
          final heart = game.hearts.singleWhere(
            (p) => p.position.x == (QuietFirefly.heart + .5) * _tile,
          );
          final enemies = {for (final e in game.enemies) e.kind: e};
          expect(game.role, PlayerRole.lumei);
          expect(game.songTheme.signatureSkill, HeroSkill.petalVolley);
          expect(
            game.bonusPickups.map((p) => p.kind).toSet(),
            BonusKind.values.toSet(),
          );
          await _reachPool(run);

          if (upper) {
            await run.advance(116.5, jump: true, settle: .45);
            await run.advance(122.55, jump: true, settle: .42);
            expect(game.player.position.y, closeTo(floor - 2 * _tile, 5));
            expect(game.routeCue, '等叶台亮，再跳过去');
            await run.advance(127.43, settle: .10);
            _waitForFreshLight(run, a);
            await run.advance(137.5, jump: true, settle: .10);
            expect(game.player.position.y, closeTo(a.rect.top, 5));
            expect(b.solid, isFalse);
            _waitForFreshLight(run, b);
            expect(a.solid, isTrue, reason: '两段光有重叠，不靠失误落下');
            await run.advance(148.55, jump: true, settle: .08);
            expect(game.player.position.y, closeTo(b.rect.top, 5));
            await run.advance(156.65, jump: true, settle: .45);
            expect(
              game.player.position.y,
              closeTo(floor - QuietFirefly.shelter.rise * _tile, 5),
            );
            await run.advance(164.65);
            expect(heart.collected, isTrue);
            await run.advance(168.35, settle: .66);
          } else {
            await run.advance(135.5, settle: .28);
            expect(game.player.position.y, closeTo(floor, 5));
            await run.advance(167.9, settle: .20);
            expect(heart.collected, isFalse);
          }

          await _hop(run, 168.55, 172.6);
          await run.approach(enemies[EnemyKind.bruiser]!, 172);
          await run.advance(190.8, jump: true, settle: .31);
          await _hop(run, 201.56, 204.6);
          await run.approach(enemies[EnemyKind.roller]!, 171);
          await run.advance(220.55, jump: true, settle: .28);
          await _hop(run, 235.52, 240.85);
          await run.approach(enemies[EnemyKind.popper]!, 168);
          await run.advance(251.5, jump: true, settle: .26);
          await _hop(run, 253.55, 257.3);
          await run.advance(262.91, settle: .35);
          expect(game.player.reachedGoal, isTrue);
          expect(game.lives, greaterThanOrEqualTo(2));
          expect(game.bonusPickups.every((p) => !p.collected), isTrue);
          expect(game.vehiclePickups.single.collected, isFalse);
          await run.release();
          final save = SaveService.instance;
          expect(save.starsOf(36), 3);
          expect(save.starsOf(37), game.starRating());
          expect(save.unlockedGlobalIndex, 38);
          expect(save.walletCoins, 291 + game.collected);
        });
      }
    }
  }
}
