import 'package:flutter/widgets.dart';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

double variance(List<double> values) {
  final mean = values.reduce((a, b) => a + b) / values.length;
  return values.fold<double>(0, (s, x) => s + (x - mean) * (x - mean)) /
      values.length;
}

void main() {
  testWidgets('phone camera keeps its framing when the player reverses', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(740, 390);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
    });
    await SaveService.instance.init();
    final game = MacaronGame(
      worldIndex: 0,
      levelIndex: 0,
      role: PlayerRole.girlfriend,
      focusCameraOnMobile: true,
      enableWiderMapCamera: true,
    );
    await tester.pumpWidget(GameWidget(game: game));
    await tester.pump(const Duration(milliseconds: 100));
    game.pauseEngine();
    game.player.position.x = 600;
    game.player.facingRight = true;
    for (var tick = 0; tick < 120; tick++) {
      game.updateCameraForTesting(1 / 60);
    }
    expect(game.camera.viewfinder.zoom, closeTo(1.24, .001));
    final firstCameraX = game.camera.viewfinder.position.x;
    expect(firstCameraX, closeTo(600 + .12 * 740 / 1.24, .05));
    game.player.facingRight = false;
    for (var tick = 0; tick < 120; tick++) {
      game.updateCameraForTesting(1 / 60);
    }
    expect(game.camera.viewfinder.position.x, closeTo(firstCameraX, .05));
    game.player.wantsRun = true;
    game.updateCameraForTesting(1 / 60);
    expect(game.camera.viewfinder.position.x, closeTo(firstCameraX, .05));
    for (final x in [120.0, game.level.width * GameConstants.tileSize - 70]) {
      game.player.position.x = x;
      for (var tick = 0; tick < 160; tick++) {
        game.updateCameraForTesting(1 / 60);
      }
      final screenX =
          (game.player.position.x - game.camera.viewfinder.position.x) *
              game.camera.viewfinder.zoom +
          740 / 2;
      expect(screenX, closeTo(740 * .38, .06), reason: 'map edge x=$x');
    }
    for (final close in [false, true]) {
      game.player.position.y = 576;
      game.setCloseCamera(close);
      expect(game.camera.viewfinder.zoom, closeTo(close ? 1.24 : .76, .001));
      var speedY = -986.0;
      for (var tick = 0; tick < 28; tick++) {
        game.player.position.y += speedY / 60;
        speedY += 1950 / 60;
        game.updateCameraForTesting(1 / 60);
        final spriteTop =
            (game.player.position.y - game.camera.viewfinder.position.y - 142) *
                game.camera.viewfinder.zoom +
            195;
        expect(
          spriteTop,
          greaterThanOrEqualTo(0),
          reason: 'close=$close, tick=$tick',
        );
      }
    }

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'wide default fits a larger map and reveals a lower depth ledge',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(568, 320);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({
        'sound_on': false,
        'music_on': false,
        'close_camera':
            true, // Older close-up choice does not hide the new default.
      });
      await SaveService.instance.init();
      expect(SaveService.instance.closeCamera, isFalse);
      final game = MacaronGame(
        worldIndex: 0,
        levelIndex: GameConstants.depthLevelIndex,
        role: PlayerRole.girlfriend,
        enableWiderMapCamera: true,
        focusCameraOnMobile: SaveService.instance.closeCamera,
      );
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump(const Duration(milliseconds: 100));
      game.pauseEngine();
      game.player.position.setValues(600, 288);
      for (var step = 0; step < 120; step++) {
        game.updateCameraForTesting(1 / 60);
      }
      final zoom = game.camera.viewfinder.zoom;
      final nextLedge = game.player.position.y + 5 * GameConstants.tileSize;
      final screenY =
          (nextLedge - game.camera.viewfinder.position.y) * zoom + 160;
      expect(320 / zoom, greaterThanOrEqualTo(559));
      expect(568 / zoom, greaterThan(990));
      expect(screenY, inInclusiveRange(0, 300));
      expect(SaveService.instance.playerRole, PlayerRole.lumei);
      await SaveService.instance.setPlayerRole(PlayerRole.girlfriend);
      expect(SaveService.instance.playerRole, PlayerRole.girlfriend);
      await SaveService.instance.setCloseCamera(true);
      expect(SaveService.instance.closeCamera, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('game physics stays smooth during steady running', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
    for (final fps in [30, 60, 120]) {
      final game = MacaronGame(
        worldIndex: 0,
        levelIndex: 0,
        role: PlayerRole.girlfriend,
      );
      await tester.pumpWidget(GameWidget(game: game, key: ValueKey(fps)));
      await tester.pump(const Duration(milliseconds: 100));
      game.pauseEngine();
      for (final enemy in List.of(game.enemies)) {
        enemy.removeFromParent();
      }
      game.enemies.clear();
      game.rightPressed = true;
      for (var i = 0; i < fps; i++) {
        game.update(1 / fps);
      }
      final playerSteps = <double>[];
      final cameraSteps = <double>[];
      for (var i = 0; i < fps ~/ 3; i++) {
        final x = game.player.position.x;
        final cx = game.camera.viewfinder.position.x;
        game.update(1 / fps);
        playerSteps.add(game.player.position.x - x);
        cameraSteps.add(game.camera.viewfinder.position.x - cx);
      }
      // ignore: avoid_print
      print(
        'physics $fps FPS player=${variance(playerSteps)} camera=${variance(cameraSteps)} travel=${playerSteps.reduce((a, b) => a + b)}',
      );
      expect(playerSteps.reduce((a, b) => a + b), greaterThan(5));
      expect(variance(playerSteps), lessThan(0.01));
      expect(variance(cameraSteps), lessThan(0.01));
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets(
    'uniform player and camera motion have low frame displacement variance',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'sound_on': false,
        'music_on': false,
        'haptic_on': false,
      });
      await SaveService.instance.init();
      final game = MacaronGame(
        worldIndex: 0,
        levelIndex: 0,
        role: PlayerRole.girlfriend,
      );
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump(const Duration(milliseconds: 100));
      game.pauseEngine();
      for (final fps in [30, 60, 120]) {
        game.player.position.x = 400;
        game.player.facingRight = true;
        for (var i = 0; i < fps * 2; i++) {
          game.player.position.x += 50 / fps;
          game.updateCameraForTesting(1 / fps);
        }
        final playerSteps = <double>[];
        final cameraSteps = <double>[];
        for (var i = 0; i < fps; i++) {
          final x = game.player.position.x;
          final cx = game.camera.viewfinder.position.x;
          game.player.position.x += 50 / fps;
          game.updateCameraForTesting(1 / fps);
          playerSteps.add(game.player.position.x - x);
          cameraSteps.add(game.camera.viewfinder.position.x - cx);
        }
        final pv = variance(playerSteps);
        final cv = variance(cameraSteps);
        // ignore: avoid_print
        print('motion $fps FPS player=$pv camera=$cv');
        expect(pv, lessThan(0.01));
        expect(cv, lessThan(0.01));
        expect(cameraSteps.reduce((a, b) => a + b).abs(), greaterThan(20));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
