import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/effects/star_effects.dart';
import 'package:macaron_girlfriend_run/game/render/guardian_art.dart';
import 'package:macaron_girlfriend_run/game/render/song_walkway.dart';
import 'package:macaron_girlfriend_run/game/render/treat_art.dart';

void main() {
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
        c.translate(48, 72);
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
      signatures.add(Object.hashAll(data));
    }
    final boss = await _render((c) {
      c.translate(48, 83);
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
