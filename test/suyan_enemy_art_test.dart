import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_enemy_art.dart';

const _width = 76;
const _height = 58;
const _feet = 47;

Future<ByteData> _paint({
  required EnemyKind kind,
  double distance = 0,
  bool warning = false,
  bool airborne = false,
  double landing = 0,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..translate(_width / 2, _feet.toDouble());
  SuyanEnemyArt.draw(
    canvas,
    kind: kind,
    hitSize: const ui.Size(42, 36),
    distance: distance,
    clock: 0.9,
    warning: warning,
    airborne: airborne,
    landing: landing,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(_width, _height);
  final pixels = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return pixels;
}

int _alpha(ByteData data, int x, int y) =>
    data.getUint8((y * _width + x) * 4 + 3);

int _differentPixels(ByteData a, ByteData b, {int startRow = 0}) {
  var count = 0;
  for (var y = startRow; y < _height; y++) {
    for (var x = 0; x < _width; x++) {
      final index = (y * _width + x) * 4;
      for (var channel = 0; channel < 4; channel++) {
        if ((a.getUint8(index + channel) - b.getUint8(index + channel)).abs() >
            20) {
          count++;
          break;
        }
      }
    }
  }
  return count;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('新皮肤仅用于素颜第一关的两个敌型', () {
    for (final kind in EnemyKind.values) {
      expect(
        SuyanEnemyArt.applies(0, 0, kind),
        [EnemyKind.walker, EnemyKind.hopper].contains(kind),
      );
      for (final (world, level) in [(0, 1), (0, 11), (1, 0), (null, null)]) {
        expect(SuyanEnemyArt.applies(world, level, kind), isFalse);
      }
    }
  });

  test('腿步、伞盖和蓄力轮廓实际绘制且不越出原碰撞宽高', () async {
    final raincoat = await _paint(kind: EnemyKind.walker);
    final step = await _paint(kind: EnemyKind.walker, distance: 17);
    final charging = await _paint(kind: EnemyKind.walker, warning: true);
    final umbrella = await _paint(kind: EnemyKind.hopper);
    final jumping = await _paint(kind: EnemyKind.hopper, airborne: true);
    final landing = await _paint(kind: EnemyKind.hopper, landing: 1);
    expect(_differentPixels(raincoat, step, startRow: 40), greaterThan(20));
    expect(_differentPixels(raincoat, charging), greaterThan(95));
    expect(_differentPixels(umbrella, jumping), greaterThan(55));
    expect(_differentPixels(umbrella, landing), greaterThan(95));
    expect(_differentPixels(raincoat, umbrella), greaterThan(340));
    for (final image in [
      raincoat,
      step,
      charging,
      umbrella,
      jumping,
      landing,
    ]) {
      var opaque = 0;
      for (var y = 0; y < _height; y++) {
        for (var x = 0; x < _width; x++) {
          if (x < 17 || x >= 59 || y < 11 || y >= _feet) {
            expect(_alpha(image, x, y), 0);
          } else if (_alpha(image, x, y) > 190) {
            opaque++;
          }
        }
      }
      expect(opaque, greaterThan(260));
    }
  });

  test('和原怪同样巡逻、同帧预警与攻击、同碰撞盒和掉血', () {
    for (final kind in [EnemyKind.walker, EnemyKind.hopper]) {
      var tick = 0;
      List<(int, String)> events = [];
      List<(int, String)> legacyEvents = [];
      SoftEnemy at(int level, List<(int, String)> target) => SoftEnemy(
        position: Vector2(244, 476),
        worldIndex: 0,
        levelIndex: level,
        kind: kind,
        leftBound: 160,
        rightBound: 320,
        difficulty: 1,
        onSkillCue: (_, kind) => target.add((tick, kind.name)),
        onShoot: (_, _) => target.add((tick, 'shot')),
      );
      final themed = at(0, events);
      final legacy = at(1, legacyEvents);
      for (tick = 0; tick < 265; tick++) {
        for (final enemy in [themed, legacy]) {
          enemy.targetX = enemy.position.x + 121;
          enemy.targetY = 476;
          enemy.update(1 / 60);
        }
        expect(themed.position.x, legacy.position.x);
        expect(themed.position.y, legacy.position.y);
        expect(themed.dir, legacy.dir);
      }
      expect(events, isNotEmpty, reason: '实际走到了一次技能前摇：$kind');
      expect(events, legacyEvents);
      expect(themed.anchor, Anchor.bottomCenter);
      expect(themed.size, Vector2(42, 36));
      expect(themed.takeStomp(), legacy.takeStomp());
      expect(themed.hitPoints, legacy.hitPoints);
    }
  });
}
