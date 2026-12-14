import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/shadow_bubble_course.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/entities/shadow_bubble_relay.dart';
import 'package:macaron_girlfriend_run/game/render/shadow_bubble_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/phone_run.dart';

const _tile = GameConstants.tileSize;
const _stage = 25;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'music_on': false,
      'sound_on': false,
      'haptic_on': false,
      'wallet_coins': 135,
      'unlocked_level': _stage,
    });
    await SaveService.instance.init();
    await SaveService.instance.setStars(_stage - 2, 3);
    await SaveService.instance.setStars(_stage - 1, 2);
  });

  test('裂口没有旧地板，泡泡踏面有独立高低位置，只在第四关', () {
    final map = LevelCatalog.load(2, 3);
    final g = map.height - 3;
    for (final (start, end) in ShadowBubbleCourse.echoGaps) {
      expect(map.rows[g + 1].substring(start, end), ' ' * (end - start));
    }
    final (hi, hiEnd, rise) = ShadowBubbleCourse.highDeck;
    expect(map.rows[g - rise].substring(hi, hiEnd), 'u' * (hiEnd - hi));
    for (final (from, to, rise) in ShadowBubbleCourse.lowDecks) {
      expect(map.rows[g - rise].substring(from, to), 'v' * (to - from));
    }
    expect(
      LevelCatalog.load(2, 2).rows.join(),
      isNot(contains(RegExp('[uv]'))),
    );
  });

  test('镜像必须到达才点亮，死亡复位放弃还没播到的脚步', () {
    final relay = ShadowBubbleRelay(Vector2.zero());
    final upper = StagePlatform(
      position: Vector2(10, -100),
      tiles: 1,
      kind: StagePlatformKind.oneWay,
    );
    final lower = StagePlatform(
      position: Vector2(10, -20),
      tiles: 1,
      kind: StagePlatformKind.oneWay,
    );
    relay.addDeck(upper, high: true);
    relay.addDeck(lower, high: false);
    final foot = Vector2.zero();
    for (var f = 0; f < 85; f++) {
      foot.setValues(f * 3 - 100, -90);
      expect(relay.advance(foot, 1 / 120), isFalse, reason: '尚未到镜框的帧率采样');
    }
    expect(upper.solid || lower.solid, isFalse);
    for (var f = 85; f < 120; f++) {
      foot.setValues(f * 3 - 100, -90);
      expect(relay.advance(foot, 1 / 120), f == 96);
    }
    expect(upper.solid, isTrue);
    expect(lower.solid, isFalse);
    relay.reset();
    expect(upper.solid || lower.solid, isFalse);
    for (var f = 0; f < 80; f++) {
      foot.setValues(-100, 0);
      expect(relay.advance(foot, 1 / 120), isFalse);
    }
    expect(upper.solid || lower.solid, isFalse);
  });

  test('六个泡泡住客不是同图换色，露出警戒表情也留在碰撞范围内', () async {
    const kinds = [
      EnemyKind.popper,
      EnemyKind.hopper,
      EnemyKind.bruiser,
      EnemyKind.shell,
      EnemyKind.roller,
      EnemyKind.trapper,
    ];
    final silhouettes = <Set<int>>[];
    for (final kind in kinds) {
      expect(ShadowBubbleArt.applies(2, 3, kind), isTrue);
      expect(ShadowBubbleArt.applies(2, 2, kind), isFalse);
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..translate(24, 44);
      for (final warning in [false, true]) {
        ShadowBubbleArt.drawEnemy(
          canvas,
          size: const Size(48, 44),
          kind: kind,
          moved: warning ? 7.3 : 0,
          warning: warning,
          guarding: false,
          airborne: false,
          charging: false,
        );
        canvas.translate(48, 0);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(96, 44);
      final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      image.dispose();
      picture.dispose();
      final silhouette = <int>{};
      var warningPixels = 0;
      for (var y = 0; y < 44; y++) {
        for (var x = 0; x < 48; x++) {
          final i = (y * 96 + x) * 4;
          final rgb = pixels.getUint32(i);
          if (rgb & 255 != 0) silhouette.add(y * 48 + x);
          if (rgb != pixels.getUint32(i + 48 * 4)) warningPixels++;
        }
      }
      expect(silhouette.length, greaterThan(480), reason: '$kind 清晰可见');
      expect(warningPixels, greaterThan(150), reason: '$kind 有明确预警');
      for (final other in silhouettes) {
        expect(
          silhouette.difference(other).length +
              other.difference(silhouette).length,
          greaterThan(25),
        );
      }
      silhouettes.add(silhouette);
    }
  });

  for (final (viewport, hz) in [
    for (final viewport in const [
      Size(844, 390),
      Size(667, 320),
      Size(390, 844),
    ])
      for (final hz in const [30, 60, 120]) (viewport, hz),
  ]) {
    const ways = ['跑出下泡', '跳出上泡', '回头换泡', '口香糖', '披风', '飞机'];
    for (var way = 0; way < (viewport.width == 844 ? ways.length : 2); way++) {
      final high = way == 1 || way == 2;
      testWidgets('影子气泡：${ways[way]} $viewport $hz Hz', (tester) async {
        final run = await PhoneRun.start(tester, 2, 3, hz, viewport: viewport);
        final game = run.game;
        expect(game.role, PlayerRole.lumei);
        expect(game.enemies.map((e) => e.kind), [
          EnemyKind.popper,
          EnemyKind.hopper,
          EnemyKind.bruiser,
          EnemyKind.shell,
          EnemyKind.roller,
          EnemyKind.trapper,
        ]);
        final enemies = List.of(game.enemies);
        final floor = (game.level.height - 2) * _tile;
        final highDeck = game.stagePlatforms.singleWhere(
          (p) => p.origin.x == ShadowBubbleCourse.highDeck.$1 * _tile,
        );
        final lowDecks = [
          for (final (start, _, _) in ShadowBubbleCourse.lowDecks)
            game.stagePlatforms.singleWhere((p) => p.origin.x == start * _tile),
        ];

        if (way == 3) {
          await run.advance(14.65);
          await run.advance(18.55, jump: true, settle: .25);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[0],
          ]);
          await run.release();
          return;
        }
        await run.approach(enemies[0], 158);
        await run.advance(34.3, jump: true, settle: .41);
        await run.advance(34.5);
        await run.advance(40.8, jump: true, settle: .36);
        await run.approach(enemies[1], 166);
        await run.advance(51.1, jump: true, settle: .45);
        await run.advance(56.3);
        await run.advance(60.8, jump: way == 1);
        expect(highDeck.solid, isFalse, reason: '本人已过，影子尚未进框');
        expect(lowDecks.every((p) => !p.solid), isTrue);
        await run.advance(66.3);
        if (way == 2) {
          expect(lowDecks.every((p) => p.solid), isTrue);
          await run.advance(56.3, left: true);
          await run.advance(60.8, jump: true);
          expect(lowDecks.every((p) => p.solid), isTrue, reason: '回跑不会立刻换线');
          await run.advance(66.3);
        }
        expect(highDeck.solid, high);
        expect(lowDecks.every((p) => p.solid), !high);
        if (high) {
          await run.advance(71.7, jump: true, settle: .22);
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
          await run.advance(73.1);
          await run.advance(80.1, jump: true, settle: .18);
          expect(game.player.position.y, closeTo(floor - 4 * _tile, 3));
          await run.advance(90.58);
          expect(game.weaponVisible, isTrue);
          expect(game.hearts.single.collected, isFalse);
          await run.advance(97, settle: .42);
        } else {
          await run.advance(74.6);
          await run.advance(81.2, jump: true, settle: .23);
          expect(game.player.position.y, closeTo(floor - _tile, 3));
          await run.advance(88.9, jump: true, settle: .25);
          expect(game.player.position.y, closeTo(floor - 2 * _tile, 3));
          await run.advance(89.65);
          expect(game.hearts.single.collected, isTrue);
          expect(game.weaponVisible, isFalse);
          await run.advance(90.9);
          await run.advance(97, jump: true, settle: .4);
        }
        expect(game.spawnPoint.x, 96.5 * _tile);
        await run.approach(enemies[2], 167);
        await run.advance(113.65, jump: true, settle: .37);
        if (way == 4) {
          await run.advance(118.65, jump: true, settle: .25);
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
          await run.advance(119.12);
          await run.advance(124.12, jump: true, settle: .24);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[1],
          ]);
          await run.release();
          return;
        }
        await run.advance(118.8);
        await run.advance(126.1, jump: true, settle: .41);
        await run.advance(128.5);
        await run.advance(134.45, duck: true);
        await run.approach(enemies[3], 150);
        await run.advance(145.9, jump: true, settle: .37);
        await run.advance(147.7);
        await run.advance(154.9, jump: true, settle: .34);
        await run.approach(enemies[4], 138);
        await run.advance(166.1, jump: true, settle: .41);
        await run.advance(174.2);
        await run.approach(enemies[5], 170);
        await run.advance(193.5, jump: true, settle: .43);
        await run.advance(197.9, settle: .34);
        expect(game.player.position.y, closeTo(floor, 3));
        await run.advance(206.2, jump: true, settle: .43);
        if (way == 5) {
          await run.advance(210.6);
          await run.advance(216.3, jump: true, settle: .25);
          expect(game.player.position.y, closeTo(floor - 3 * _tile, 3));
          await run.advance(211.7, jump: true, settle: .3, left: true);
          expect(game.bonusPickups.where((p) => p.collected), [
            game.bonusPickups[2],
          ]);
          await run.release();
          return;
        }
        await run.advance(217.75);
        await run.advance(225.4, jump: true, settle: .41);
        await run.advance(226.99);
        expect(game.player.reachedGoal, isTrue);
        expect(game.lives, high ? 4 : 5);
        expect(game.bonusPickups, hasLength(3));
        expect(game.bonusPickups.every((p) => !p.collected), isTrue);
        await run.release();
        final save = SaveService.instance;
        expect(save.starsOf(_stage - 2), 3);
        expect(save.starsOf(_stage - 1), 2);
        expect(save.starsOf(_stage), game.starRating());
        expect(save.unlockedGlobalIndex, _stage + 1);
        expect(save.walletCoins, 135 + game.collected);
      });
    }
  }
}
