import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/song_backdrop.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';
import 'package:macaron_girlfriend_run/ui/play_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });

  test('sky islands and shafts preserve the image scale and aspect', () {
    for (final screen in const [
      Size(844, 390),
      Size(1920, 1080),
      Size(1280, 540),
      Size(1024, 768),
    ]) {
      for (final image in const [
        Size(2172, 724),
        Size(1774, 887),
        Size(1881, 836),
      ]) {
        Size? original;
        for (final mapH in [672.0, 1344.0, 2304.0]) {
          final map = Size(9600, mapH);
          for (final progress in [0.0, .5, 1.0]) {
            final origin = Offset(
              (map.width - screen.width) * progress,
              (map.height - screen.height) * progress,
            );
            final source = WorldBackdrop.sourceFor(image, origin & screen, map);
            original ??= source.size;
            expect(source.width, closeTo(original.width, .0001));
            expect(source.height, closeTo(original.height, .0001));
            expect(
              source.width / source.height,
              closeTo(screen.aspectRatio, .0001),
            );
            expect(source.intersect(Offset.zero & image), source);
          }
        }
      }
    }
  });

  testWidgets('every song has its own artwork, reward, skill and map preview', (
    tester,
  ) async {
    final themes = SongWorldTheme.values;
    expect(themes.map((t) => t.signatureSkill).toSet(), hasLength(6));
    expect(themes.map((t) => t.rewardName).toSet(), hasLength(6));
    expect({
      for (var i = 0; i < 6; i++) songLandscape(i).assetName,
    }, hasLength(6));
    for (final w in [6, 7, 8]) {
      expect(songLandscape(w), songLandscape(SongProfile.songIndexOf(w)));
    }
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(667, 320);
    await tester.pumpWidget(const MaterialApp(home: WorldMapPage()));
    for (var w = 0; w < 6; w++) {
      await tester.tap(find.text(SongProfile.of(w).title));
      await tester.pumpAndSettle();
      expect(find.textContaining(themes[w].skillTip), findsOneWidget);
      expect(find.text(themes[w].rewardDescription), findsOneWidget);
      expect(find.image(songLandscape(w)), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  for (var i = 0; i < 6; i++) {
    final theme = SongWorldTheme.forWorld(i);
    testWidgets(
      'touch and J use the same skill in ${SongProfile.of(i).title}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(844, 390);
        for (final keyboard in [false, true]) {
          await tester.pumpWidget(
            MaterialApp(home: PlayPage(worldIndex: i, levelIndex: 0)),
          );
          await tester.pump(const Duration(milliseconds: 100));
          final game = tester
              .widget<GameWidget<MacaronGame>>(
                find.byWidgetPredicate((w) => w is GameWidget<MacaronGame>),
              )
              .game!;
          final controls = tester.widget<TouchControls>(
            find.byType(TouchControls),
          );
          expect(controls.skillLabel, theme.signatureSkill.shortLabel);
          expect(game.coins.every((coin) => coin.theme == theme), isTrue);
          if (keyboard) {
            await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
          } else {
            await tester.tap(find.text(theme.signatureSkill.shortLabel));
          }
          await tester.pump();
          expect(game.cooldownRatioOf(theme.signatureSkill), greaterThan(0));
          expect(
            tester
                .widget<TouchControls>(find.byType(TouchControls))
                .skillCooldown,
            greaterThan(0),
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  }
}
