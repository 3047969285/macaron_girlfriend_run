import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/hero_sprites.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Run with flutter test test/render_benchmark.dart -r expanded.
// Measures CPU time to record a static camera view, excluding rasterization.
void main() {
  for (final world in [0, 1, 2, 3, 4, 5]) {
    testWidgets('record song $world', (t) async {
      for (final id in [
        'xyz.luan/audioplayers',
        'xyz.luan/audioplayers.global/events',
        'xyz.luan/audioplayers.global',
      ]) {
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel(id),
          (call) async {
            if (call.method == 'create') {
              final playerId = call.arguments['playerId'];
              t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
                MethodChannel('xyz.luan/audioplayers/events/$playerId'),
                (call) async => null,
              );
            }
            return null;
          },
        );
      }
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const ui.Size(900, 400);
      SharedPreferences.setMockInitialValues({
        'sound_on': false,
        'music_on': false,
        'haptic_on': false,
      });
      await SaveService.instance.init();
      await t.runAsync(() async {
        await WorldArt.preload();
        await HeroSprites.preload();
      });
      final game = MacaronGame(
        worldIndex: world,
        levelIndex: 0,
        role: PlayerRole.girlfriend,
      );
      await t.pumpWidget(GameWidget(game: game));
      await t.pump(const Duration(milliseconds: 100));
      game.pauseEngine();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 160));
      });
      for (var i = 0; i < 10; i++) {
        game.update(1 / 60);
      }
      final times = <int>[];
      const rect = ui.Rect.fromLTWH(0, 0, 900, 400);
      for (var i = 0; i < 330; i++) {
        final sw = Stopwatch()..start();
        final r = ui.PictureRecorder();
        final c = ui.Canvas(r)..clipRect(rect);
        game.render(c);
        final pic = r.endRecording();
        sw.stop();
        if (i >= 30) times.add(sw.elapsedMicroseconds);
        pic.dispose();
      }
      times.sort();
      // ignore: avoid_print
      print(
        'world=$world count=${game.coins.length} render p50=${times[150]} p95=${times[285]} us',
      );
    });
  }
}
