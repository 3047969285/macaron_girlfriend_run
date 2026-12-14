import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/game/render/terrain_renderer.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('underground fills viewport and keeps gaps distinct', () async {
    const groundY = 96.0;
    const tiles = [
      TerrainTile(rect: Rect.fromLTWH(0, 48, 48, 48), isGround: true),
      TerrainTile(rect: Rect.fromLTWH(0, 96, 48, 48), isGround: true),
      TerrainTile(rect: Rect.fromLTWH(96, 48, 48, 48), isGround: true),
      TerrainTile(rect: Rect.fromLTWH(96, 96, 48, 48), isGround: true),
    ];
    final renderer = TerrainRenderer(
      solids: tiles,
      palette: WorldCatalog.palettes.first,
      mapWidth: 144,
      groundY: groundY,
      sceneSeed: 0,
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..clipRect(const Rect.fromLTWH(0, 0, 144, 260));
    renderer.render(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(144, 260);
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!.buffer.asUint8List();
    List<int> pixel(int x, int y) =>
        bytes.sublist((y * 144 + x) * 4, (y * 144 + x) * 4 + 4);
    expect(pixel(20, 220)[3], 255);
    expect(pixel(120, 220), pixel(20, 220));
    expect(pixel(70, 220)[3], 255);
    expect(pixel(70, 220), isNot(equals(pixel(20, 220))));
    image.dispose();
    picture.dispose();
    renderer.onRemove();
  });

  for (final (index, hasPit) in [(1, false), (1, true), (8, true)]) {
    test(
      'real level 1-${index + 1} renders ${hasPit ? "pit soil" : "solid soil"} at the camera edge',
      () async {
        final level = LevelCatalog.load(0, index);
        final row = level.rows.last;
        final pits = [
          for (var x = 1; x < row.length; x++)
            if (row[x - 1] == '#' && row[x] == ' ') x,
        ];
        final middle = row.length ~/ 2;
        if (hasPit) {
          expect(pits, isNotEmpty);
        } else {
          expect(row.substring(middle, middle + 2), '##');
        }
        const tile = GameConstants.tileSize;
        final groundY = (level.height - 1) * tile;
        final renderer = TerrainRenderer(
          worldIndex: 0,
          solids: [
            for (var y = 0; y < level.height; y++)
              for (var x = 0; x < level.width; x++)
                if (level.tileAt(x, y) == '#')
                  TerrainTile(
                    rect: Rect.fromLTWH(x * tile, y * tile, tile, tile),
                    isGround: true,
                  ),
          ],
          palette: WorldCatalog.paletteOf(0),
          mapWidth: level.width * tile,
          groundY: groundY,
          sceneSeed: GameConstants.sceneSeedFor(0, index),
        );
        addTearDown(renderer.onRemove);
        await WorldArt.preload();
        expect(WorldArt.ready, isTrue);
        await renderer.onLoad();
        final left = (hasPit ? pits[pits.length ~/ 2] - 1 : middle) * tile;
        final top = groundY + tile - 1;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..clipRect(const Rect.fromLTWH(0, 0, 96, 342))
          ..translate(-left, -top);
        renderer.render(canvas);
        final picture = recorder.endRecording();
        addTearDown(picture.dispose);
        final image = await picture.toImage(96, 342);
        addTearDown(image.dispose);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int pixel(int x, int y) => bytes.getUint32((y * 96 + x) * 4);

        expect(pixel(24, 1), pixel(24, 0), reason: '最后一排地砖与土层衔接');
        expect(
          {for (var x = 4; x < 44; x++) pixel(x, 12)}.length,
          greaterThan(3),
        );
        expect(pixel(24, 341) & 255, 255);
        expect(pixel(72, 341) & 255, 255);
        expect(
          pixel(72, 341),
          hasPit ? isNot(pixel(24, 341)) : equals(pixel(24, 341)),
        );
      },
    );
  }

  test(
    'nine platform materials survive picture caching and preserve bounds',
    () async {
      const tiles = [
        TerrainTile(rect: Rect.fromLTWH(24, 32, 48, 48), isGround: false),
        TerrainTile(rect: Rect.fromLTWH(72, 32, 48, 48), isGround: false),
        TerrainTile(rect: Rect.fromLTWH(120, 32, 48, 48), isGround: false),
      ];
      Future<List<int>> pixelsOf(TerrainRenderer renderer) async {
        final recorder = ui.PictureRecorder();
        renderer.render(Canvas(recorder));
        final picture = recorder.endRecording();
        final image = await picture.toImage(200, 112);
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final pixels = List<int>.of(
          data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        image.dispose();
        picture.dispose();
        return pixels;
      }

      final signatures = <String>{};
      for (final palette in WorldCatalog.palettes) {
        final renderer = TerrainRenderer(
          solids: tiles,
          palette: palette,
          mapWidth: 200,
          groundY: 640,
          sceneSeed: 7,
        );
        final direct = await pixelsOf(renderer);
        await renderer.onLoad();
        expect(await pixelsOf(renderer), equals(direct), reason: palette.name);
        signatures.add(base64Encode(direct));
        expect(tiles.first.rect, const Rect.fromLTWH(24, 32, 48, 48));
        expect(tiles.last.rect, const Rect.fromLTWH(120, 32, 48, 48));
        renderer.onRemove();
      }
      expect(signatures, hasLength(WorldCatalog.palettes.length));
    },
  );

  test('each world palette paints terrain without throwing', () async {
    expect(WorldCatalog.palettes, hasLength(GameConstants.worldCount));
    for (final palette in WorldCatalog.palettes) {
      final renderer = TerrainRenderer(
        solids: const [
          TerrainTile(rect: Rect.fromLTWH(0, 600, 48, 48), isGround: true),
          TerrainTile(rect: Rect.fromLTWH(96, 480, 48, 48), isGround: false),
        ],
        palette: palette,
        mapWidth: 960,
        groundY: 648,
        sceneSeed: 7,
      );
      await renderer.onLoad();
      final recorder = ui.PictureRecorder();
      renderer.render(Canvas(recorder));
      recorder.endRecording().dispose();
      renderer.onRemove();
    }
  });
}
