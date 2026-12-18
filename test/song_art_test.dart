import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/effects/star_effects.dart';
import 'package:macaron_girlfriend_run/game/render/guardian_art.dart';
import 'package:macaron_girlfriend_run/game/render/song_walkway.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

import 'support/detail_assets.dart';

void main() {
  enableBrowserAssets();
  TestWidgetsFlutterBinding.ensureInitialized();

  test('十六件道具在小尺寸下都有完整的独立轮廓', () async {
    await TreatArt.preload();
    final signatures = <int>{};
    for (final item in Treat.values) {
      final data = await _render((canvas) {
        expect(TreatArt.draw(canvas, item, const Offset(48, 48), 48), isTrue);
      });
      _checkAlpha(data);
      signatures.add(Object.hashAll(data));
    }
    expect(signatures, hasLength(16));
  });

  test('每个世界八种小怪和守护者分别解码，绘制时不带入邻格', _characters);
  test('怪物蓄力时收身，预警牌中心留空且脚底贴近地面', _warning);
  test('补给向上放大，包裹和运动鞋不越过平台边缘', _pickupSize);
  test('桥面只占地砖内的像素，悬崖和坑口留空', _ground);

  test('连续使用技能不无限堆积，动画结束能回收', () {
    final stars = StarEffects();
    for (final kind in SparkEvent.values) {
      stars.burst(kind, const Offset(48, 48), const Color(0xffff7799));
      stars.update(1 / 60, const Offset(52, 48));
      final recorder = PictureRecorder();
      stars.render(Canvas(recorder));
      recorder.endRecording().dispose();
      expect(stars.count, lessThanOrEqualTo(StarEffects.limit));
    }
    expect(stars.count, StarEffects.limit);
    stars.update(1, null);
    expect(stars.count, 0);
  });
}

Future<Uint8List> _render(void Function(Canvas) draw) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(96, 96);
  final bytes = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(bytes!);
}

Rect _outline(Uint8List bytes) {
  var left = 96, top = 96, right = 0, bottom = 0;
  for (var i = 0; i < 96 * 96; i++) {
    if (bytes[i * 4 + 3] <= 180) continue;
    final x = i % 96, y = i ~/ 96;
    if (x < left) left = x;
    if (x >= right) right = x + 1;
    if (y < top) top = y;
    if (y >= bottom) bottom = y + 1;
  }
  return Rect.fromLTRB(
    left.toDouble(),
    top.toDouble(),
    right.toDouble(),
    bottom.toDouble(),
  );
}

Future<void> _warning() async {
  await GuardianArt.preloadForWorld(0);
  for (final kind in EnemyKind.values) {
    const body = Size(42, 36);
    const feet = 80.0;
    final pixels = await _render((canvas) {
      canvas.translate(48, feet);
      GuardianArt.enemy(
        canvas,
        kind,
        body,
        world: 0,
        clock: 0,
        distance: 0,
        alert: true,
        guarding: false,
        damaged: false,
      );
    });
    final box = _outline(pixels);
    final badgeCenter = feet - body.height - 15;
    expect(box.top, greaterThan(badgeCenter), reason: '$kind $box');
    expect(box.bottom, closeTo(feet, 6), reason: '$kind $box');
  }
}

Future<void> _pickupSize() async {
  await TreatArt.preload();
  for (final (item, original, min, max) in [
    for (final item in Treat.values.take(6)) (item, 32.0, 40, 44),
    (Treat.coffee, 34.0, 46, 52),
    (Treat.headphones, 43.0, 53, 62),
    (Treat.bookmark, 40.0, 50, 56),
    (Treat.camera, 41.0, 50, 56),
    (Treat.ticket, 48.0, 59, 66),
    (Treat.scarf, 45.0, 54, 62),
    (Treat.plane, 45.0, 54, 62),
    (Treat.umbrella, 45.0, 54, 62),
    (Treat.parcel, 48.0, 42, 48),
    (Treat.sneakers, 48.0, 42, 48),
  ]) {
    final pixels = await _render((c) {
      TreatArt.draw(
        c,
        item,
        const Offset(48, 48),
        original,
        height: item == Treat.sneakers ? 18 : null,
      );
    });
    final box = _outline(pixels);
    expect(box.longestSide, inInclusiveRange(min, max), reason: '$item $box');
    expect(box.center.dx, closeTo(48, 3), reason: '$item $box');
    final bottom = switch (item) {
      Treat.sneakers => 57.0,
      _ when item.index < 6 => 68.0,
      _ => 48 + original / 2,
    };
    expect(box.bottom, lessThanOrEqualTo(bottom + .5), reason: '$item $box');
  }
}

void _checkAlpha(Uint8List bytes) {
  var opaque = 0;
  for (var i = 3; i < bytes.length; i += 4) {
    if (bytes[i] > 180) opaque++;
  }
  expect(opaque, inInclusiveRange(235, 3200));
  expect(bytes[3], 0);
  expect(bytes.last, 0);
}

Future<void> _characters() async {
  final signatures = <int>{};
  for (final theme in SongWorldTheme.values) {
    await GuardianArt.preloadForWorld(theme.index);
    expect(GuardianArt.ready, isTrue);
    for (final kind in EnemyKind.values) {
      final data = await _render((c) {
        // 按电脑远景镜头实测像素，保留原先的透明边界与面积限制。
        c.translate(48, 72);
        c.scale(.82);
        GuardianArt.enemy(
          c,
          kind,
          const Size.square(44),
          world: theme.index,
          clock: 0,
          distance: 0,
          alert: false,
          guarding: false,
          damaged: false,
        );
      });
      _checkAlpha(data);
      final outline = _outline(data);
      expect(
        outline.longestSide,
        greaterThanOrEqualTo(47),
        reason: '$theme $kind $outline',
      );
      expect(outline.top, greaterThan(0));
      expect(outline.bottom, closeTo(72, 6));
      signatures.add(Object.hashAll(data));
    }
    final boss = await _render((c) {
      c.translate(48, 83);
      c.scale(.76);
      GuardianArt.guardian(
        c,
        theme,
        clock: 0,
        enraged: false,
        flash: 0,
        warning: true,
      );
    });
    expect(boss[4 * (48 * 96 + 48) + 3], greaterThan(180));
    signatures.add(Object.hashAll(boss));
  }
  expect(
    signatures,
    hasLength(SongWorldTheme.values.length * (EnemyKind.values.length + 1)),
  );
}

Future<void> _ground() async {
  final signatures = <int>{};
  for (final theme in SongWorldTheme.values) {
    await SongWalkway.forTheme(theme).load();
    final data = await _render((c) {
      for (final row in [0, 1]) {
        expect(
          SongWalkway.paint(
            c,
            Rect.fromLTWH(0, 48.0 * row, 48, 48),
            theme,
            lower: row == 1,
          ),
          isTrue,
        );
      }
    });
    for (final y in [1, 47, 48, 92]) {
      expect(data[4 * (96 * y + 22) + 3], 255);
      expect(data[4 * (96 * y + 50) + 3], 0);
    }
    signatures.add(Object.hashAll(data));
  }
  expect(signatures, hasLength(SongWorldTheme.values.length));
}
