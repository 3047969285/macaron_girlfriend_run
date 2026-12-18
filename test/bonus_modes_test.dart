import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<MacaronGame> _boot(WidgetTester tester, {int level = 0}) async {
  final game = MacaronGame(
    worldIndex: 0,
    levelIndex: level,
    role: PlayerRole.girlfriend,
  );
  await tester.pumpWidget(GameWidget(game: game));
  await tester.pump(const Duration(milliseconds: 100));
  game.pauseEngine();
  return game;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });

  test('实机与浏览器预热列表只暂停四段旧插曲，歌曲音符和角色声音仍可用', _music);
  testWidgets('读车票、撑伞、起飞到落地都不切换关卡歌曲', _journey);

  testWidgets('每个常规关都能遇到黄伞、围巾和纸飞机', (tester) async {
    final game = await _boot(tester);
    final kinds = game.bonusPickups.map((p) => p.kind).toSet();
    expect(kinds, BonusKind.values.toSet());
  });

  testWidgets('相机取景时能吸引远处的纪念物', (tester) async {
    final game = await _boot(tester);
    final center = Vector2(
      game.player.position.x,
      game.player.position.y - game.player.size.y * 0.5,
    );
    final far = MacaronCoin(position: center + Vector2(380, 0));
    game.coins
      ..clear()
      ..add(far);
    final start = far.position.clone();
    game.attractCoinsForTest(0.1);
    expect(far.position, start, reason: 'no gun, no pull that far');
    game.gunTimer = 5;
    game.attractCoinsForTest(0.1);
    expect(far.position.x, lessThan(start.x));
  });

  _scarfCases();
  testWidgets('纸飞机支持上下左右四向飞行', _fly);
  _rideAndSoundCases();
}

void _scarfCases() {
  testWidgets('围巾先护航最近的怪', (tester) async {
    final game = await _boot(tester);
    final enemy = game.enemies.first;
    enemy.position = game.player.position + Vector2(160, 0);
    enemy.simActive = false; // 固定攻击靶，避免旧出生高度的跳跃轨迹改变测试位置。
    final before = game.enemies.length;
    game.superTimer = 5;
    game.update(0.02);
    expect(game.enemies.length, before - 1);
    expect(game.enemies.contains(enemy), isFalse);
  });

  testWidgets('围巾优先击中近处首领', (tester) async {
    final game = await _boot(tester, level: GameConstants.levelsPerWorld - 1);
    final boss = game.boss!;
    game.player.position.setValues(boss.position.x - 120, boss.position.y);
    game.player.facingRight = true;
    final enemy = SoftEnemy(
      position: boss.position + Vector2(100, 0),
      leftBound: boss.position.x + 100,
      rightBound: boss.position.x + 100,
      difficulty: game.level.difficulty,
      speed: 0,
    );
    game.enemies
      ..clear()
      ..add(enemy);
    game.world.add(enemy);
    game.superTimer = 5;
    final beforeEffects = game.fx.auxiliaryEffectCount;
    game.update(0.02);
    expect(
      game.fx.auxiliaryEffectCount,
      greaterThan(beforeEffects),
      reason: 'the beam actually fired',
    );
    expect(enemy.dead, isFalse, reason: 'the boss is closer than the monster');
    expect(game.enemies, contains(enemy));
  });
}

Future<void> _fly(WidgetTester tester) async {
  final game = await _boot(tester);
  game.update(1 / 60);
  final plane = game.bonusPickups.firstWhere((p) => p.kind == BonusKind.plane);
  game.player.position.setFrom(plane.position + Vector2(0, 40));
  game.update(1 / 60);
  expect(game.planeTimer, greaterThan(0));
  game.rightPressed = false;
  game.leftPressed = false;

  Future<(double, double)> fly({
    bool right = false,
    bool left = false,
    bool up = false,
    bool down = false,
  }) async {
    game.rightPressed = right;
    game.leftPressed = left;
    game.upPressed = up;
    game.downPressed = down;
    final start = game.player.position.clone();
    for (var i = 0; i < 40; i++) {
      game.update(1 / 60);
    }
    game.rightPressed = game.leftPressed = false;
    game.upPressed = game.downPressed = false;
    return (game.player.position.x - start.x, game.player.position.y - start.y);
  }

  final hover = await fly();
  expect(hover.$1.abs(), lessThan(8), reason: 'no input hovers');
  expect(hover.$2.abs(), lessThan(40));

  // 先放到一块开阔的空地（天空层以下、地面以上），再依次试四个方向。
  game.player.position.setValues(144, 240); // 空旷天空，四方向控制与地形碰撞分别验收。
  final u = await fly(up: true);
  expect(u.$2, lessThan(-20), reason: 'up climbs');
  final d = await fly(down: true);
  expect(d.$2, greaterThan(20), reason: 'down descends');
  final r = await fly(right: true);
  expect(r.$1, greaterThan(100), reason: 'right flies right');
  final l = await fly(left: true);
  expect(l.$1, lessThan(-100), reason: 'left flies left');
}

void _rideAndSoundCases() {
  testWidgets('末班车沿路撞开前方的怪物', (tester) async {
    final game = await _boot(tester);
    final p = game.player.position;
    final enemy = SoftEnemy(
      position: Vector2(p.x + 170, p.y),
      leftBound: p.x + 100,
      rightBound: p.x + 260,
      difficulty: 1,
      speed: 0,
      kind: EnemyKind.walker,
    );
    game.enemies
      ..clear()
      ..add(enemy);
    game.world.add(enemy);
    game.vehicleTimer = 8;
    for (var i = 0; i < 120 && game.enemies.contains(enemy); i++) {
      game.update(1 / 60);
    }
    expect(game.enemies.contains(enemy), isFalse);
  });

  test('march, waltz and the outro are valid, distinct wav files', () {
    final march = SynthWav.marchLoop();
    final gum = SynthWav.gumLoop();
    final out = SynthWav.mambaOut();
    for (final wav in [march, gum, out]) {
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    }
    expect(march.length, isNot(gum.length));
    expect(out.length, greaterThan(100000));
  });
}

void _music() {
  final paused = {AudioCue.march, AudioCue.gum, AudioCue.kill, AudioCue.mamba};
  expect(AudioCue.values.toSet().difference(AudioCue.gameplay.toSet()), paused);
  for (final role in PlayerRole.values) {
    expect(AudioCue.gameplay, contains(AudioCue.voiceOf(role)));
  }
  expect(
    AudioCue.gameplay,
    containsAll([AudioCue.jump, AudioCue.coin, AudioCue.shutter]),
  );
}

Future<void> _journey(WidgetTester tester) async {
  final game = await _boot(tester);
  game.update(1 / 60);
  final ticket = VehiclePickup(position: game.player.position - Vector2(0, 35));
  game.vehiclePickups.add(ticket);
  game.update(1 / 60);
  expect(game.vehicleTimer, greaterThan(0));
  expect(AudioService.instance.theme, isNull);
  for (final kind in [BonusKind.gum, BonusKind.plane]) {
    final item = game.bonusPickups.firstWhere((item) => item.kind == kind);
    game.player.position.setFrom(item.position + Vector2(0, 40));
    game.update(1 / 60);
    expect(item.collected, isTrue);
    expect(AudioService.instance.theme, isNull);
  }
  game.planeTimer = .001;
  game.gumTimer = .001;
  game.vehicleTimer = .001;
  game.update(1 / 60);
  expect(game.player.flying, isFalse);
  expect(game.player.gumBubble, isFalse);
  expect(AudioService.instance.theme, isNull);
}
