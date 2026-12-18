import 'package:macaron_girlfriend_run/game/render/christmas_bench.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_depth_eaves_art.dart';
import 'package:macaron_girlfriend_run/data/dawn_depth_course.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_depth_art.dart';
import 'package:macaron_girlfriend_run/game/render/who_depth_echo_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_depth_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_finale_art.dart';
import 'package:macaron_girlfriend_run/game/render/answer_court_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_finale_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_heart_garden_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_crown_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_snow_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sand_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_meadow_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_beacon_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_hoop_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_slip_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_silver_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_dike_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_spiral_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_river_art.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart' show CameraComponent, PositionComponent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/synced_lyrics.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_scenes.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/song_landing.dart';
import 'package:macaron_girlfriend_run/game/render/song_walkway.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_fountain_art.dart';
import 'package:macaron_girlfriend_run/game/render/mist_rail_art.dart';
import 'package:macaron_girlfriend_run/game/render/question_storm_art.dart';
import 'package:macaron_girlfriend_run/game/render/paired_mirror_art.dart';
import 'package:macaron_girlfriend_run/game/render/nameless_tower_art.dart';
import 'package:macaron_girlfriend_run/game/render/reflection_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_lantern_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_seam_art.dart';
import 'package:macaron_girlfriend_run/game/render/echo_hall_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_maze_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_wayfinder_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_roof_return_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_last_yard_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_depth_service_art.dart';
import 'package:macaron_girlfriend_run/game/render/lost_turn_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_alarm_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_bay_art.dart';
import 'package:macaron_girlfriend_run/game/render/pale_photo_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_bell_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_slope_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_veil_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_dew_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_canyon_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_light_bridge_art.dart';
import 'package:macaron_girlfriend_run/game/render/suyan_flower_field_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_tide_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_sun_art.dart';
import 'package:macaron_girlfriend_run/game/render/dawn_dew_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_mane_cave_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_rein_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_saddle_art.dart';
import 'package:macaron_girlfriend_run/game/render/white_horse_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_garden_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_steps_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_cloud_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_moon_bridge_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_hall_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_comet_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_nap_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_whisper_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_star_vault_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_throne_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_depth_garden_art.dart';
import 'package:macaron_girlfriend_run/game/render/quiet_firefly_art.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

int _sceneValue(int seed, int lane, int salt) =>
    (seed * 73 + lane * 151 + salt * 199 + (seed ~/ 3) * 17) % 997;

/// 地形块
class TerrainTile {
  const TerrainTile({
    required this.rect,
    required this.isGround,
    this.isDuckCeiling = false,
  });

  final Rect rect;
  final bool isGround;
  final bool isDuckCeiling;
}

/// 平台跳跃地形与装饰绘制（离屏 Picture 缓存，避免每帧重绘砖块）
class TerrainRenderer extends PositionComponent {
  TerrainRenderer({
    required this.solids,
    required this.palette,
    required this.mapWidth,
    required this.groundY,
    required this.sceneSeed,
    this.worldIndex,
    this.isSongDepth = false,
    this.enableSyncedLyrics = false,
    this.extendCameraEdges = false,
    this.lyricChapter,
    this.scenes = const [],
    this.songTheme,
  }) : super(priority: 0);

  final List<TerrainTile> solids;
  final WorldPalette palette;
  final double mapWidth;
  final double groundY;
  final int sceneSeed;
  final int? worldIndex;
  final bool isSongDepth;
  final bool enableSyncedLyrics;
  final bool extendCameraEdges;
  static const double _edgeScenery = 2400;
  final LyricChapter? lyricChapter;
  final List<PlacedScene> scenes;
  final SongWorldTheme? songTheme;

  ui.Picture? _picture;
  // 场景标题只随关卡变化；每帧复画字形，无需反复做字体匹配和排版。
  final _sceneLabels = <(String, double, Color), TextPainter>{};
  late final List<Rect> _floorSpans = _makeFloorSpans();
  late final SongWorldTheme? _theme =
      songTheme ??
      (worldIndex == null ? null : SongWorldTheme.forWorld(worldIndex!));
  late final Color _base = _theme?.dark ?? palette.groundDark;
  // 横向的轻微色差延伸到屏幕底边，地坑处留空。
  late final Paint _soilPaint = Paint()
    ..shader = ui.Gradient.linear(
      Offset.zero,
      const Offset(48, 0),
      [
        _base,
        _base,
        Color.lerp(_base, Colors.white, .06)!,
        Color.lerp(_base, Colors.white, .06)!,
        _base,
        _base,
      ],
      const [0, .16, .39, .61, .84, 1],
      TileMode.repeated,
    );
  late final Paint _depthShade = Paint()
    ..shader = ui.Gradient.linear(
      Offset(0, groundY + GameConstants.tileSize),
      Offset(0, groundY + GameConstants.tileSize * 12),
      const [Colors.transparent, Color(0x7A000000)],
    );
  late final Paint _pitPaint = Paint()
    ..shader = ui.Gradient.linear(
      Offset(0, groundY - GameConstants.tileSize),
      Offset(0, groundY + GameConstants.tileSize / 3),
      [Colors.transparent, Color.lerp(palette.groundDark, Colors.black, .55)!],
    );
  List<LyricLine> _lyrics = const [];
  List<Rect> _lyricAreas = const [];
  TextPainter? _lyricPainter;
  String? _paintedLyric;
  bool _removed = false;
  static Future<void>? _lyricFont;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rebuildPicture();
    final theme = _theme;
    if (theme != null) {
      final sheet = SongWalkway.forTheme(theme);
      if (sheet.image == null) {
        unawaited(
          sheet.load().then((_) {
            if (!_removed && sheet.image != null) _rebuildPicture();
          }),
        );
      }
    }
    if (enableSyncedLyrics && worldIndex != null) {
      _lyricAreas = _makeLyricAreas();
      // 字体和歌词并行加载；字体没注册前不要画歌词，否则引擎会去挨个下载
      // fonts/notosanssc 的分片，网页端会出现一串 404。
      unawaited(_lyricFont ??= _loadLyricFont());
      unawaited(_loadLyrics());
    }
  }

  Future<void> _loadLyrics() async {
    final result = await SyncedLyrics.instance.load(
      SongProfile.songIndexOf(worldIndex!),
    );
    if (_removed || result.isEmpty) return;
    await (_lyricFont ??= _loadLyricFont());
    if (_removed) return;
    _lyrics = result;
    _paintedLyric = null;
  }

  static Future<void> _loadLyricFont() async {
    final loader = FontLoader(MacaronColors.lyricFallbackFamily)
      ..addFont(rootBundle.load('assets/fonts/NotoSansSC-Lyrics.ttf'));
    try {
      await loader.load();
    } catch (_) {
      _lyricFont = null;
    }
  }

  List<Rect> _makeLyricAreas() {
    final rows = <double, List<Rect>>{};
    for (final tile in solids) {
      if (tile.isDuckCeiling ||
          (tile.isGround && tile.rect.bottom > groundY + .5)) {
        continue;
      }
      (rows[tile.rect.top] ??= []).add(tile.rect);
    }
    final areas = <Rect>[];
    for (final row in rows.values) {
      row.sort((a, b) => a.left.compareTo(b.left));
      var area = row.first;
      for (final next in row.skip(1)) {
        if (next.left <= area.right + .5 &&
            (next.height - area.height).abs() < .5) {
          area = area.expandToInclude(next);
        } else {
          areas.add(area);
          area = next;
        }
      }
      areas.add(area);
    }
    return areas;
  }

  Rect _visibleBounds(Canvas canvas) {
    final clip = canvas.getLocalClipBounds();
    final camera = CameraComponent.currentCamera;
    return camera == null ? clip : clip.intersect(camera.visibleWorldRect);
  }

  void _drawLiveLyrics(Canvas canvas) {
    final audio = AudioService.instance;
    final time = audio.currentSongPosition;
    final song = worldIndex == null
        ? null
        : SongProfile.songIndexOf(worldIndex!);
    final lyric = time == null || audio.currentSong != song
        ? null
        : SyncedLyrics.lineAt(_lyrics, time);
    if (lyric == null) return;
    if (_paintedLyric != lyric) {
      _lyricPainter?.dispose();
      _paintedLyric = lyric;
      _lyricPainter = TextPainter(
        text: TextSpan(
          text: lyric,
          style: TextStyle(
            // 歌词直接用按需加载的完整子集，避免回退到引擎的 Noto 分片。
            fontFamily: MacaronColors.lyricFallbackFamily,
            fontFamilyFallback: const [
              MacaronColors.fontFamily,
              'NotoColorEmoji',
            ],
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF352A32),
            shadows: const [Shadow(color: Colors.white, blurRadius: 3)],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
    }
    final painter = _lyricPainter!;
    final clip = _visibleBounds(canvas);
    // 每次只在最宽的可见落脚点上排一句，短平台不挤字。
    Rect? target;
    for (final area in _lyricAreas) {
      if (!area.overlaps(clip) || area.height < 20) continue;
      final visible = area.intersect(clip);
      if (visible.height < 20 || visible.width < painter.width * .82 + 24) {
        continue;
      }
      if (target == null || visible.width > target.width) target = visible;
    }
    if (target == null) return;
    final scale = math.min(1.0, (target.width - 24) / painter.width);
    canvas.save();
    canvas.translate(
      target.center.dx - painter.width * scale / 2,
      target.center.dy - painter.height * scale / 2,
    );
    canvas.scale(scale);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  void onRemove() {
    _removed = true;
    _lyricPainter?.dispose();
    for (final painter in _sceneLabels.values) {
      painter.dispose();
    }
    _sceneLabels.clear();
    _picture?.dispose();
    _picture = null;
    _soilPaint.shader?.dispose();
    _depthShade.shader?.dispose();
    _pitPaint.shader?.dispose();
    super.onRemove();
  }

  void _rebuildPicture() {
    _picture?.dispose();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _drawTerrain(canvas);
    if (_theme == null) _drawScenery(canvas);
    _picture = recorder.endRecording();
  }

  Rect _withCameraScenery(Rect span) {
    if (!extendCameraEdges) return span;
    // Frame outside the playable bounds at the course ends without adding
    // collision tiles. The authored platform map and collectibles stay put.
    return Rect.fromLTRB(
      span.left < .5 ? -_edgeScenery : span.left,
      span.top,
      span.right > mapWidth - .5 ? mapWidth + _edgeScenery : span.right,
      span.bottom,
    );
  }

  List<Rect> _makeFloorSpans() {
    final tiles =
        solids
            .where(
              (tile) => tile.isGround && (tile.rect.top - groundY).abs() < .5,
            )
            .map((tile) => tile.rect)
            .toList()
          ..sort((a, b) => a.left.compareTo(b.left));
    if (tiles.isEmpty) return const [];
    final spans = <Rect>[];
    var current = tiles.first;
    for (final next in tiles.skip(1)) {
      if (next.left <= current.right + .5) {
        current = current.expandToInclude(next);
      } else {
        spans.add(current);
        current = next;
      }
    }
    spans.add(current);
    return spans.map(_withCameraScenery).toList(growable: false);
  }

  void _drawUnderground(Canvas canvas) {
    final clip = _visibleBounds(canvas);
    if (clip.isEmpty) return;
    final top = groundY - GameConstants.tileSize;
    final bottom = clip.bottom;
    if (bottom <= top || _floorSpans.isEmpty) return;
    final left = math
        .max(extendCameraEdges ? -_edgeScenery : 0, clip.left)
        .toDouble();
    final right = math.min(
      extendCameraEdges ? mapWidth + _edgeScenery : mapWidth,
      clip.right,
    );
    if (right <= left) return;
    canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), _pitPaint);
    final soilTop = groundY + GameConstants.tileSize;
    if (bottom <= soilTop) return;
    for (final span in _floorSpans) {
      if (span.right <= left) continue;
      if (span.left >= right) break;
      final rect = Rect.fromLTRB(
        math.max(left, span.left),
        math.max(soilTop, clip.top),
        math.min(right, span.right),
        bottom,
      );
      canvas.drawRect(rect, _soilPaint);
      canvas.drawRect(rect, _depthShade);
    }
  }

  @override
  void render(Canvas canvas) {
    _drawUnderground(canvas);
    final pic = _picture;
    if (pic != null) {
      canvas.drawPicture(pic);
      if (enableSyncedLyrics) _drawLiveLyrics(canvas);
      return;
    }
    _drawTerrain(canvas);
    if (_theme == null) _drawScenery(canvas);
    if (enableSyncedLyrics) _drawLiveLyrics(canvas);
  }

  void _drawTerrain(Canvas canvas) {
    if (isSongDepth && worldIndex == DawnDepthCourse.world) {
      DawnDepthArt.drawPressRoom(canvas);
    }
    if (isSongDepth && worldIndex == 1) {
      WhiteDepthArt.drawStable(canvas);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 0)) {
      DawnArt.drawMorning(canvas, groundY - GameConstants.tileSize, _edgeScenery);
    } else if (worldIndex == 4 &&
        sceneSeed == GameConstants.sceneSeedFor(4, 1)) {
      DawnAlarmArt.drawCourtyard(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 4 &&
        sceneSeed == GameConstants.sceneSeedFor(4, 2)) {
      DawnTideArt.drawPier(
        canvas,
        groundY - GameConstants.tileSize,
        _edgeScenery,
        mapWidth,
      );
    } else if (worldIndex == 4 &&
        sceneSeed == GameConstants.sceneSeedFor(4, 3)) {
      DawnSunArt.drawConservatory(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 &&
        sceneSeed == GameConstants.sceneSeedFor(1, 1)) {
      WhiteManeCaveArt.drawCave(
        canvas,
        groundY - GameConstants.tileSize,
        _edgeScenery,
      );
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 2)) {
      WhiteReinArt.drawPasture(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 3)) {
      WhiteSaddleArt.drawPass(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 4)) {
      WhiteRiverArt.drawFord(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 5)) {
      WhiteSpiralArt.drawSpiral(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 6)) {
      DawnSlipArt.drawShore(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 6)) {
      WhiteSilverArt.drawLiftShafts(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 7)) {
      WhiteHoopArt.drawRing(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 8)) {
      DawnSandArt.drawSandworks(canvas, groundY - GameConstants.tileSize);
    }
    if (isSongDepth && worldIndex == 0) {
      SuyanDepthEavesArt.draw(canvas);
    } else if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 8)) {
      PalePhotoArt.drawGallery(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 9)) {
      SuyanBellArt.drawGallery(canvas, groundY - GameConstants.tileSize);
    } else if (!isSongDepth && worldIndex == 0 &&
        sceneSeed == GameConstants.sceneSeedFor(0, 10)) {
      SuyanHeartGardenArt.drawGarden(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 8)) {
      WhiteMeadowArt.drawValley(canvas, groundY - GameConstants.tileSize);
      WhiteMeadowArt.drawCrosswind(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 9)) {
      DawnCrownArt.drawTerrace(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 9)) {
      WhiteSnowArt.drawAscent(canvas, groundY - GameConstants.tileSize);
    }
    if (!isSongDepth && worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 10)) {
      final floor = groundY - GameConstants.tileSize;
      DawnFinaleArt.drawPromenade(canvas, floor);
      DawnFinaleArt.drawBalcony(canvas, floor);
    }
    if (!isSongDepth && worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 10)) {
      WhiteFinaleArt.drawCourtyard(canvas, groundY - GameConstants.tileSize);
    }
    _drawLyricLandmarks(canvas);
    if (isSongDepth && worldIndex == 2) WhoDepthEchoArt.draw(canvas);
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 0)) {
      _drawFirstLoveOpening(canvas);
    } else if (worldIndex == 0 &&
        sceneSeed == GameConstants.sceneSeedFor(0, 1)) {
      SuyanBayArt.drawWaterfront(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 1 &&
        sceneSeed == GameConstants.sceneSeedFor(1, 0)) {
      WhiteHorseArt.drawPasses(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 0)) {
      ReflectionArt.drawTowers(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 1)) {
      ReflectionFountainArt.drawFountain(
        canvas,
        groundY - GameConstants.tileSize,
      );
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 2)) {
      MistRailArt.drawScenery(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 7)) {
      QuestionStormArt.drawCanopy(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 8)) {
      PairedMirrorArt.drawBanks(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 9)) {
      NamelessTowerArt.drawTower(canvas, groundY - GameConstants.tileSize);
    } else if (!isSongDepth && worldIndex == 2 &&
        sceneSeed == GameConstants.sceneSeedFor(2, 10)) {
      AnswerCourtArt.drawCourt(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 5 &&
        sceneSeed == GameConstants.sceneSeedFor(5, 0)) {
      LostLanternArt.drawTrail(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 1)) {
      LostTurnArt.drawCourse(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 2)) {
      LostSeamArt.drawScenery(canvas, groundY - GameConstants.tileSize);
    }
    if (isSongDepth && worldIndex == 5) {
      LostDepthServiceArt.draw(canvas);
    }
    if (!isSongDepth && worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 10)) {
      LostLastYardArt.draw(canvas, groundY - GameConstants.tileSize, mapWidth / 2);
    }
    if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 9)) {
      LostRoofReturnArt.draw(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 8)) {
      LostWayfinderArt.drawApproach(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 6)) {
      EchoHallArt.drawChamber(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 5 && sceneSeed == GameConstants.sceneSeedFor(5, 7)) {
      LostMazeArt.drawAisles(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 0)) {
      QuietGardenArt.drawOpening(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 3 &&
        sceneSeed == GameConstants.sceneSeedFor(3, 1)) {
      QuietStepsArt.draw(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 2)) {
      QuietCloudArt.drawSky(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 2)) {
      SuyanSlopeArt.drawSlope(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 3)) {
      QuietMoonBridgeArt.drawShore(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 3)) {
      SuyanVeilArt.drawBank(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 4)) {
      QuietFireflyArt.drawMarsh(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 4)) {
      SuyanDewArt.drawChamber(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 6)) {
      SuyanLightBridgeArt.drawBridge(canvas, groundY - GameConstants.tileSize);
    }
    if (isSongDepth && worldIndex == 3) {
      QuietDepthGardenArt.draw(canvas);
    }
    if (!isSongDepth && worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 10)) {
      QuietThroneArt.draw(canvas, groundY - GameConstants.tileSize, mapWidth / 2);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 9)) {
      QuietStarVaultArt.approach(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 8)) {
      QuietWhisperArt.drawApproach(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 7)) {
      QuietNapArt.drawOverlook(canvas, groundY - GameConstants.tileSize);
    }
    final rows = <(double, bool, bool), List<Rect>>{};
    for (final tile in solids) {
      (rows[(tile.rect.top, tile.isGround, tile.isDuckCeiling)] ??= []).add(
        tile.rect,
      );
    }
    for (final entry in rows.entries) {
      final (_, ground, duck) = entry.key;
      final row = entry.value..sort((a, b) => a.left.compareTo(b.left));
      var span = row.first;
      void drawSpan() {
        if (ground) {
          _drawGround(canvas, _withCameraScenery(span));
        } else {
          _drawPlatformCluster(canvas, span, duckCeiling: duck);
        }
      }

      for (final next in row.skip(1)) {
        if (next.left <= span.right + .5 && next.bottom == span.bottom) {
          span = span.expandToInclude(next);
        } else {
          drawSpan();
          span = next;
        }
      }
      drawSpan();
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 4)) {
      DawnDewArt.drawOrchard(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 5)) {
      QuietHallArt.drawHall(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 5)) {
      DawnDikeArt.drawDike(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 5)) {
      SuyanCanyonArt.drawCanyon(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 3 && sceneSeed == GameConstants.sceneSeedFor(3, 6)) {
      QuietCometArt.drawRidge(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 7)) {
      DawnBeaconArt.drawTower(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 0 && sceneSeed == GameConstants.sceneSeedFor(0, 7)) {
      SuyanFlowerFieldArt.drawField(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 8)) {
      DawnSandArt.drawTrim(canvas, groundY - GameConstants.tileSize);
      DawnSandArt.drawChamberMasonry(canvas, groundY - GameConstants.tileSize);
    } else if (!isSongDepth && worldIndex == 4 && sceneSeed == GameConstants.sceneSeedFor(4, 10)) {
      DawnFinaleArt.drawFlagstones(canvas, groundY - GameConstants.tileSize);
    }
    if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 8)) {
      WhiteMeadowArt.drawGrassTrim(canvas, groundY - GameConstants.tileSize);
    } else if (worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 9)) {
      WhiteSnowArt.drawSnowline(canvas, groundY - GameConstants.tileSize);
    } else if (!isSongDepth && worldIndex == 1 && sceneSeed == GameConstants.sceneSeedFor(1, 10)) {
      WhiteFinaleArt.drawHorseTracks(canvas, groundY - GameConstants.tileSize);
    }
  }

  /// 素颜首关的路标和背景。沿用同一个静态 Picture，既不参与碰撞也不增加逐帧绘制。
  void _drawFirstLoveOpening(Canvas canvas) {
    const tile = GameConstants.tileSize;
    final floor = groundY - tile;
    final trim = Paint()
      ..color = const Color(0x9c6b4e64)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final amber = Paint()..color = const Color(0x67f9cead);

    // 灯光只照亮椅背，玩家从前面自由经过。
    canvas.save();
    canvas.translate(ChristmasBench.centerX, floor);
    _drawBench(canvas);
    _drawLamp(canvas);
    _drawWreath(canvas);
    _drawChristmasTree(canvas);
    canvas.restore();

    // 淡灰紫雨线留在背景里，地面缺口、檐台和实体仍保持高对比。
    final rain = Paint()
      ..color = const Color(0x5f8597bd)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 24; i++) {
      final x = 33 * tile + 47.0 * i;
      final y = floor - 101 - ((i * 43) % 115);
      canvas.drawLine(Offset(x, y), Offset(x - 13, y + 26), rain);
      if (i.isEven) {
        canvas.drawLine(Offset(x + 16, y + 50), Offset(x + 9, y + 65), rain);
      }
    }

    // 金粉色舞池灯和地面反光只标记这组跳台的轮廓。
    final beam = Paint()..color = const Color(0x22f2b293);
    for (final col in [83, 90, 97]) {
      final x = (col + .5) * tile;
      final y = floor - 270;
      canvas.drawPath(
        Path()
          ..moveTo(x - 7, y)
          ..lineTo(x - 65, floor - 5)
          ..lineTo(x + 65, floor - 5)
          ..lineTo(x + 7, y)
          ..close(),
        beam,
      );
      canvas.drawLine(Offset(x - 16, y), Offset(x + 16, y), trim);
      canvas.drawCircle(Offset(x, y + 6), 9, amber);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, floor - 4), width: 106, height: 13),
        amber,
      );
    }

    _drawStreetSigns(canvas, floor, trim);
  }

  void _timber(Canvas canvas, Rect rect, Color color, double radius) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  void _drawBench(Canvas canvas) {
    final iron = Paint()..color = const Color(0xff3d3444);
    final pin = Paint()..color = const Color(0xffffda98);
    final trim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(
      const Rect.fromLTWH(-81, -8, 177, 11),
      Paint()..color = const Color(0x5239384e),
    );
    for (final x in [-45.0, 45.0]) {
      _timber(canvas, Rect.fromLTWH(x - 2.5, -67, 5, 65), iron.color, 2);
      _timber(canvas, Rect.fromLTWH(x - 8, -7, 16, 7), iron.color, 2.5);
      canvas.drawPath(
        Path()
          ..moveTo(x, -19)
          ..relativeQuadraticBezierTo(17 * x.sign, -18, 11 * x.sign, -24)
          ..relativeLineTo(-10 * x.sign, 1),
        trim
          ..color = iron.color
          ..strokeWidth = 4,
      );
    }
    for (var i = 0; i < 3; i++) {
      final y = -64 + i * 11.0;
      _timber(
        canvas,
        Rect.fromLTWH(-56, y, 112, 10),
        const Color(0xff794438),
        2,
      );
      _timber(
        canvas,
        Rect.fromLTWH(-56, y, 112, 7),
        const Color(0xffba6f4c),
        2,
      );
      _timber(
        canvas,
        Rect.fromLTWH(-55, y, 110, 1.6),
        const Color(0xffffc688),
        1,
      );
      for (final x in [-45.0, 45.0]) {
        canvas.drawCircle(Offset(x, y + 4), 1.5, pin);
      }
    }
    _timber(canvas, const Rect.fromLTWH(-63, -31, 126, 9), iron.color, 3);
    _timber(
      canvas,
      const Rect.fromLTWH(-63, -32, 126, 5),
      const Color(0xffdf996b),
      2,
    );
  }

  // 椅子左边是带陶盆的小冷杉，树尖与车窗回忆里的星星呼应。
  void _drawChristmasTree(Canvas canvas) {
    canvas.save();
    const base = ChristmasBench.treeBase;
    canvas.translate(base.dx, base.dy);
    _timber(canvas, const Rect.fromLTWH(-13, -18, 26, 18), const Color(0xff884640), 3);
    _timber(canvas, const Rect.fromLTWH(-15, -19, 30, 5), const Color(0xffca7960), 2);
    final branch = Path()
      ..moveTo(0, -39)
      ..quadraticBezierTo(-13, -13, -30, -3)
      ..quadraticBezierTo(-27, -1, -18, -2)
      ..lineTo(-20, 2)
      ..quadraticBezierTo(-10, 2, -5, -1)
      ..lineTo(0, 3)
      ..lineTo(5, -1)
      ..quadraticBezierTo(10, 2, 20, 2)
      ..lineTo(18, -2)
      ..quadraticBezierTo(27, -1, 30, -3)
      ..quadraticBezierTo(13, -13, 0, -39);
    final ink = Paint();
    const greens = [0xff133e37, 0xff195044, 0xff285e4b, 0xff34715b];
    for (var i = 0; i < greens.length; i++) {
      canvas.save();
      canvas.translate(0, -17 - 13.0 * i);
      canvas.scale(1 - i * .17, 1 - i * .08);
      canvas.drawPath(branch, ink..color = Color(greens[i]));
      for (var j = -2; j <= 2; j++) {
        final point = Offset(8.0 * j, -5 - .88 * j * j + (i.isEven ? j : -j));
        final red = (j + i) % 3 == 0;
        ink.color = red ? const Color(0xffc5413d) : const Color(0x62ffc356);
        canvas.drawCircle(point, red ? 2.9 : 4.6, ink);
        if (!red) canvas.drawCircle(point, 2.2, ink..color = const Color(0xffffefbd));
      }
      canvas.restore();
    }
    const tip = ChristmasBench.treeTip;
    final star = Path()..addPolygon([
      for (var i = 0; i < 10; i++)
        tip + Offset.fromDirection(math.pi * (i / 5 - .5), i.isEven ? 9 : 4.2),
    ], true);
    canvas.drawCircle(tip, 11, ink..color = const Color(0x45ffe295));
    canvas.drawPath(star, ink..color = const Color(0xffffdc88));
    canvas.restore();
  }

  // 花环只固定在长椅旁的那盏灯上，随街景一同录进静态画面。
  void _drawWreath(Canvas canvas) {
    canvas.save();
    canvas.translate(75, -90);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = const Color(0xff163f39);
    canvas.drawCircle(Offset.zero, 15, ink);
    ink.style = PaintingStyle.fill;
    for (var i = 0; i < 18; i++) {
      canvas.rotate(math.pi / 9);
      for (final side in [-1, 1]) {
        canvas.save();
        canvas.translate(0, -15);
        canvas.rotate(side * .67);
        ink.color = side == 1
            ? const Color(0xff286253)
            : const Color(0xff52795e);
        canvas.drawOval(const Rect.fromLTWH(-2, -2.5, 12, 5), ink);
        canvas.restore();
      }
      if (i % 3 == 1) {
        ink.color = const Color(0xffb5333f);
        canvas.drawCircle(const Offset(0, -16), 3, ink);
      }
      ink.color = const Color(0xffffdf92);
      canvas.drawCircle(const Offset(-1, -14), i.isEven ? 1.45 : .7, ink);
    }
    final ribbon = Path()
      ..moveTo(0, 13)
      ..cubicTo(12, 3, 14, 21, 3, 16)
      ..lineTo(9, 24)
      ..lineTo(5, 23)
      ..lineTo(4, 26)
      ..lineTo(0, 15)
      ..close();
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      canvas.drawPath(ribbon, ink..color = const Color(0xffb72740));
      canvas.restore();
    }
    canvas.drawCircle(const Offset(0, 14), 2.6, ink..color = const Color(0xffffc676));
    canvas.restore();
  }

  void _drawLamp(Canvas canvas) {
    final iron = Paint()..color = const Color(0xff3d3444);
    final pin = Paint()..color = const Color(0xffffda98);
    final post = Paint()..color = const Color(0xff695164);
    _timber(canvas, const Rect.fromLTWH(72, -131, 6, 131), iron.color, 2);
    _timber(canvas, const Rect.fromLTWH(69, -34, 12, 30), post.color, 3);
    _timber(canvas, const Rect.fromLTWH(65, -8, 20, 8), iron.color, 2);
    for (final y in [-123.0, -117.0, -39.0, -32.0]) {
      _timber(canvas, Rect.fromLTWH(68, y, 14, 3), pin.color, 1.5);
    }
    final glow = ui.Gradient.radial(const Offset(75, -143), 48, const [
      Color(0xccfffcb4),
      Color(0x00ffde91),
    ]);
    canvas.drawCircle(const Offset(75, -143), 48, Paint()..shader = glow);
    glow.dispose();
    canvas.drawPath(
      Path()
        ..moveTo(61, -154)
        ..lineTo(89, -154)
        ..lineTo(84, -127)
        ..lineTo(66, -127)
        ..close(),
      iron,
    );
    canvas.drawPath(
      Path()
        ..moveTo(65, -151)
        ..lineTo(85, -151)
        ..lineTo(81, -131)
        ..lineTo(69, -131)
        ..close(),
      pin,
    );
    canvas.drawOval(
      const Rect.fromLTWH(71, -149, 8, 17),
      Paint()..color = const Color(0xfffff8da),
    );
    canvas.drawPath(
      Path()
        ..moveTo(57, -154)
        ..lineTo(75, -168)
        ..lineTo(93, -154)
        ..close(),
      post,
    );
    canvas.drawCircle(const Offset(75, -168), 3.4, iron);
    _timber(canvas, const Rect.fromLTWH(57, -156, 36, 3.5), iron.color, 1.5);
  }

  void _drawStreetSigns(Canvas canvas, double floor, Paint trim) {
    const tile = GameConstants.tileSize;
    // 路标在分岔前给动作提示，在分岔后把视线引回同一个检查点。
    for (final (column, height, title, hint) in [
      (42, 225, '雨中逛街', '上台绕过 · 下方蹲行'),
      (56, 173, '两路相接', '向右回到路面'),
      (81, 184, '舞池灯下', '可走地面，也可踩移动台'),
      (110, 170, '回头一看', '跳过缺口，终点就在前面'),
    ]) {
      final center = Offset((column + .5) * tile, floor - height);
      final badge = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 222, height: 54),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        badge.shift(const Offset(0, 3)),
        Paint()..color = const Color(0x40442f3d),
      );
      canvas.drawRRect(badge, Paint()..color = const Color(0xf8fff1d9));
      canvas.drawRRect(
        badge.deflate(3),
        trim
          ..color = const Color(0xffc98a65)
          ..strokeWidth = 1.35,
      );
      _songText(
        canvas,
        title,
        center.translate(0, -11),
        18,
        const Color(0xff693547),
      );
      _songText(
        canvas,
        hint,
        center.translate(0, 13),
        15,
        const Color(0xff793e4b),
      );
    }
  }

  void _drawLyricLandmarks(Canvas canvas) {
    final chapter = lyricChapter;
    if (chapter == null) return;
    final ink = Paint()
      ..color = palette.groundDark.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final light = Paint()..color = palette.accent.withValues(alpha: 0.35);
    for (var i = 0; i < scenes.length; i++) {
      final scene = scenes[i];
      final x = (scene.x + scene.width / 2) * GameConstants.tileSize;
      final y = groundY - 95;
      canvas.save();
      canvas.translate(x, y);
      if (_theme != null) {
        // 章节插画仅在剧情路径的起点出现，避开跑道和跳跃提示。
        if (scene.lyricRoute != null) {
          canvas.translate(0, -82);
          canvas.scale(.65);
          _drawChapterStory(canvas, chapter, scene.mirrored);
        }
        canvas.restore();
        continue;
      }
      if (scene.lyricRoute != null) {
        _drawWorldSetPiece(canvas);
        _drawChapterStory(canvas, chapter, scene.mirrored);
      }
      // 建筑远景只参与绘制，不改变实体碰撞或可通过路线。
      final distant = Paint()
        ..color = palette.groundDark.withValues(alpha: 0.12);
      final glow = Paint()..color = palette.accent.withValues(alpha: 0.18);
      final variant = _sceneValue(sceneSeed, i, 29);
      for (var j = 0; j < 5; j++) {
        final dx = -160.0 + j * 75 + ((variant + j * 37) % 24);
        final height = 36.0 + ((variant + j * 53) % 62);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(dx, -height, 48, height),
            const Radius.circular(8),
          ),
          distant,
        );
        canvas.drawCircle(Offset(dx + 24, -height + 14), 3, glow);
      }
      switch (chapter.landmark) {
        case LyricLandmark.street:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-65, -150, 130, 145),
              const Radius.circular(8),
            ),
            light,
          );
          canvas.drawRect(const Rect.fromLTWH(-58, -142, 116, 137), ink);
          for (final dx in [-36.0, 12.0]) {
            canvas.drawRect(Rect.fromLTWH(dx, -120, 27, 35), ink);
            canvas.drawLine(Offset(dx, -102), Offset(dx + 27, -102), ink);
          }
          canvas.drawRect(const Rect.fromLTWH(-16, -62, 32, 57), ink);
        case LyricLandmark.gate:
          final centers = scene.lyricRoute == null
              ? [0.0]
              : [-120.0, 0.0, 120.0];
          for (final center in centers) {
            final path = Path()
              ..moveTo(center - 45, 0)
              ..lineTo(center - 45, -120)
              ..quadraticBezierTo(center, -175, center + 45, -120)
              ..lineTo(center + 45, 0);
            canvas.drawPath(path, ink..strokeWidth = 10);
            canvas.drawLine(
              Offset(center - 55, -118),
              Offset(center + 55, -118),
              ink,
            );
            canvas.drawCircle(Offset(center, -145), 10, light);
          }
          ink.strokeWidth = 6;
        case LyricLandmark.mirror:
          canvas.drawOval(const Rect.fromLTWH(-50, -160, 100, 130), light);
          canvas.drawOval(const Rect.fromLTWH(-50, -160, 100, 130), ink);
          canvas.drawLine(const Offset(-28, -120), const Offset(-5, -144), ink);
          canvas.drawLine(const Offset(-20, -105), const Offset(5, -130), ink);
          canvas.drawLine(const Offset(0, -30), const Offset(0, 0), ink);
        case LyricLandmark.heartbeat:
          final heart = Path()
            ..moveTo(0, -50)
            ..cubicTo(-120, -115, -44, -185, 0, -138)
            ..cubicTo(44, -185, 120, -115, 0, -50)
            ..close();
          canvas.drawPath(heart, light);
          canvas.drawPath(heart, ink);
          final pulse = Path()
            ..moveTo(-48, -102)
            ..lineTo(-20, -102)
            ..lineTo(-10, -120)
            ..lineTo(0, -82)
            ..lineTo(10, -105)
            ..lineTo(48, -105);
          canvas.drawPath(pulse, ink);
        case LyricLandmark.clock:
          canvas.drawCircle(const Offset(0, -105), 55, light);
          canvas.drawCircle(const Offset(0, -105), 55, ink);
          canvas.drawLine(const Offset(0, -105), const Offset(0, -140), ink);
          canvas.drawLine(const Offset(0, -105), const Offset(29, -86), ink);
          canvas.drawLine(const Offset(0, -50), const Offset(0, 0), ink);
        case LyricLandmark.streetlight:
          canvas.drawLine(const Offset(0, 0), const Offset(0, -152), ink);
          canvas.drawLine(const Offset(0, -152), const Offset(42, -152), ink);
          canvas.drawCircle(const Offset(42, -142), 15, light);
          canvas.drawLine(const Offset(25, -142), const Offset(59, -142), ink);
      }
      if (scene.lyricRoute case final name?) {
        _songText(canvas, name, const Offset(0, -198), 18, palette.groundDark);
        _songText(
          canvas,
          chapter.name,
          const Offset(0, -221),
          12,
          palette.groundDark.withValues(alpha: 0.75),
        );
      }
      canvas.restore();
    }
  }

  void _drawChapterStory(Canvas canvas, LyricChapter chapter, bool mirrored) {
    final song = LyricWorld.chapters.indexWhere(
      (chapters) => chapters.any((item) => item.name == chapter.name),
    );
    if (song < 0) return;
    final phase = LyricWorld.chapters[song].indexWhere(
      (item) => item.name == chapter.name,
    );
    final line = Paint()
      ..color = palette.groundDark.withValues(alpha: 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = palette.accent.withValues(alpha: 0.55);
    canvas.save();
    if (mirrored) canvas.scale(-1, 1);
    canvas.translate(-115, -30);
    switch (song) {
      case 0:
        // 旧街的信箱、雨伞与相片，对应相遇、雨中和回望。
        if (phase == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-15, -46, 30, 36),
              const Radius.circular(5),
            ),
            fill,
          );
          canvas.drawLine(const Offset(-10, -36), const Offset(10, -36), line);
          canvas.drawLine(const Offset(0, -10), const Offset(0, 0), line);
        } else if (phase == 1) {
          canvas.drawPath(
            Path()
              ..moveTo(-30, -26)
              ..quadraticBezierTo(0, -65, 30, -26),
            line,
          );
          canvas.drawLine(const Offset(0, -45), const Offset(0, -7), line);
          canvas.drawArc(
            const Rect.fromLTWH(0, -13, 12, 12),
            0,
            math.pi,
            false,
            line,
          );
          for (final x in [-40.0, -25.0, 24.0, 40.0]) {
            canvas.drawLine(Offset(x, -60), Offset(x - 4, -50), line);
          }
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-25, -65, 50, 55),
              const Radius.circular(4),
            ),
            line,
          );
          canvas.drawCircle(const Offset(-8, -46), 6, fill);
          canvas.drawPath(
            Path()
              ..moveTo(-20, -20)
              ..lineTo(-5, -35)
              ..lineTo(4, -27)
              ..lineTo(13, -38)
              ..lineTo(21, -20),
            line,
          );
        }
      case 1:
        // 驿旗、三关与归处的灯。
        if (phase == 0) {
          canvas.drawLine(const Offset(-12, 0), const Offset(-12, -70), line);
          canvas.drawPath(
            Path()
              ..moveTo(-12, -68)
              ..lineTo(26, -59)
              ..lineTo(-12, -48)
              ..close(),
            fill,
          );
        } else if (phase == 1) {
          for (final x in [-36.0, 0.0, 36.0]) {
            canvas.drawPath(
              Path()
                ..moveTo(x - 12, 0)
                ..lineTo(x - 12, -40)
                ..quadraticBezierTo(x, -56, x + 12, -40)
                ..lineTo(x + 12, 0),
              line,
            );
          }
        } else {
          canvas.drawLine(const Offset(0, 0), const Offset(0, -58), line);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-13, -70, 26, 24),
              const Radius.circular(5),
            ),
            fill,
          );
          canvas.drawCircle(const Offset(0, -58), 5, line);
        }
      case 2:
        // 两面镜子从相对、拉远到交叠。
        final distance = [12.0, 28.0, 5.0][phase];
        for (final x in [-distance, distance]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, -42), width: 28, height: 46),
            line,
          );
          canvas.drawLine(Offset(x - 6, -40), Offset(x + 4, -51), line);
          canvas.drawLine(Offset(x, -19), Offset(x, 0), line);
        }
      case 3:
        // 花蕾、并肩的花与相连的花冠。
        for (var i = 0; i <= phase; i++) {
          final x = (i - phase / 2) * 25;
          canvas.drawLine(Offset(x, 0), Offset(x, -36), line);
          for (var petal = 0; petal < 5; petal++) {
            final a = petal * math.pi * 2 / 5;
            canvas.drawCircle(
              Offset(x + math.cos(a) * 8, -40 + math.sin(a) * 8),
              5,
              fill,
            );
          }
          canvas.drawCircle(Offset(x, -40), 3, line);
        }
      case 4:
        // 清晨闹钟、街巷窗户与留在长椅上的回忆。
        if (phase == 0) {
          canvas.drawCircle(const Offset(0, -39), 23, line);
          canvas.drawLine(const Offset(0, -39), const Offset(-10, -48), line);
          canvas.drawLine(const Offset(0, -39), const Offset(14, -32), line);
          canvas.drawCircle(const Offset(-17, -60), 7, fill);
          canvas.drawCircle(const Offset(17, -60), 7, fill);
        } else if (phase == 1) {
          for (final x in [-20.0, 12.0]) {
            canvas.drawRect(Rect.fromLTWH(x, -64, 24, 38), line);
            canvas.drawLine(Offset(x + 12, -64), Offset(x + 12, -26), line);
            canvas.drawLine(Offset(x, -45), Offset(x + 24, -45), line);
          }
        } else {
          canvas.drawLine(const Offset(-35, -25), const Offset(35, -25), line);
          canvas.drawLine(const Offset(-30, -39), const Offset(30, -39), line);
          canvas.drawLine(const Offset(-25, -39), const Offset(-25, 0), line);
          canvas.drawLine(const Offset(25, -39), const Offset(25, 0), line);
          canvas.drawCircle(const Offset(0, -49), 8, fill);
        }
      case 5:
        // 夜路的方向牌、岔路和远方灯火。
        if (phase < 2) {
          canvas.drawLine(const Offset(0, 0), const Offset(0, -70), line);
          for (var i = 0; i <= phase; i++) {
            final y = -62.0 + i * 22;
            final sign = Path()
              ..moveTo(-27, y)
              ..lineTo(18, y)
              ..lineTo(29, y + 7)
              ..lineTo(18, y + 14)
              ..lineTo(-27, y + 14)
              ..close();
            canvas.save();
            if (i == 1) canvas.scale(-1, 1);
            canvas.drawPath(sign, fill);
            canvas.drawPath(sign, line);
            canvas.restore();
          }
        } else {
          for (final x in [-28.0, 0.0, 28.0]) {
            canvas.drawLine(
              Offset(x, 0),
              Offset(x, -45 - (x == 0 ? 14 : 0)),
              line,
            );
            canvas.drawCircle(Offset(x, -49 - (x == 0 ? 14 : 0)), 8, fill);
          }
        }
    }
    canvas.restore();
  }

  void _drawWorldSetPiece(Canvas canvas) {
    final silhouette = Paint()
      ..color = palette.groundDark.withValues(alpha: 0.18);
    final accent = Paint()..color = palette.accent.withValues(alpha: 0.32);
    final line = Paint()
      ..color = palette.groundDark.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    switch (palette.name) {
      case '奶油草地':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-150, -175, 300, 175),
            const Radius.circular(8),
          ),
          silhouette,
        );
        for (final x in [-105.0, -35.0, 35.0, 105.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 20, -145, 40, 52),
              const Radius.circular(18),
            ),
            accent,
          );
          canvas.drawLine(Offset(x, -142), Offset(x, -96), line);
        }
      case '草莓甜点':
        for (final x in [-120.0, 0.0, 120.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - 38, 0)
              ..lineTo(x - 38, -135)
              ..quadraticBezierTo(x, -185, x + 38, -135)
              ..lineTo(x + 38, 0),
            line,
          );
          canvas.drawPath(
            Path()
              ..moveTo(x - 40, -142)
              ..lineTo(x, -168)
              ..lineTo(x + 40, -142)
              ..close(),
            accent,
          );
        }
      case '薄荷汽水':
        for (final x in [-90.0, 90.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, -110), width: 105, height: 150),
            silhouette,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, -110), width: 105, height: 150),
            line,
          );
          canvas.drawLine(Offset(x - 20, -100), Offset(x + 15, -140), line);
        }
      case '香芋星空':
        for (final x in [-125.0, 0.0, 125.0]) {
          canvas.drawLine(Offset(x, 0), Offset(x, -160), line);
          canvas.drawCircle(Offset(x, -160), 26, accent);
          canvas.drawLine(Offset(x - 12, -160), Offset(x + 12, -160), line);
          canvas.drawLine(Offset(x, -172), Offset(x, -148), line);
        }
      case '柠檬沙滩':
        for (var i = 0; i < 5; i++) {
          final x = -145.0 + i * 62;
          final h = 90.0 + (i % 3) * 35;
          canvas.drawRect(Rect.fromLTWH(x, -h, 50, h), silhouette);
          for (var row = 0; row < 3; row++) {
            canvas.drawRect(
              Rect.fromLTWH(x + 10, -h + 18 + row * 20, 8, 10),
              accent,
            );
            canvas.drawRect(
              Rect.fromLTWH(x + 30, -h + 18 + row * 20, 8, 10),
              accent,
            );
          }
        }
      case '玫瑰城堡':
        canvas.drawRect(const Rect.fromLTWH(-110, -130, 220, 130), silhouette);
        for (final x in [-100.0, 100.0]) {
          canvas.drawRect(Rect.fromLTWH(x - 26, -175, 52, 175), silhouette);
          canvas.drawPath(
            Path()
              ..moveTo(x - 34, -175)
              ..lineTo(x, -220)
              ..lineTo(x + 34, -175)
              ..close(),
            accent,
          );
        }
      case '蓝莓峡谷':
        canvas.drawPath(
          Path()
            ..moveTo(-170, 0)
            ..lineTo(-100, -180)
            ..lineTo(-20, -45)
            ..lineTo(55, -210)
            ..lineTo(170, 0)
            ..close(),
          silhouette,
        );
        canvas.drawPath(
          Path()
            ..moveTo(-115, -145)
            ..lineTo(-100, -180)
            ..lineTo(-75, -138)
            ..moveTo(35, -160)
            ..lineTo(55, -210)
            ..lineTo(85, -155),
          line,
        );
      case '焦糖矿山':
        for (final x in [-95.0, 95.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - 65, 0)
              ..lineTo(x - 65, -150)
              ..lineTo(x + 65, -150)
              ..lineTo(x + 65, 0),
            line,
          );
          canvas.drawLine(Offset(x - 65, -150), Offset(x + 65, 0), line);
          canvas.drawLine(Offset(x + 65, -150), Offset(x - 65, 0), line);
        }
      case '蜜月彩虹':
        for (var i = 0; i < 4; i++) {
          canvas.drawArc(
            Rect.fromCenter(
              center: const Offset(0, 0),
              width: 300 - i * 25,
              height: 300 - i * 25,
            ),
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = [
                palette.accent,
                MacaronColors.rose,
                MacaronColors.lemon,
                MacaronColors.sky,
              ][i].withValues(alpha: 0.28)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 10,
          );
        }
    }
  }

  void _drawGround(Canvas canvas, Rect r) {
    final lower = r.bottom > groundY + .5;
    if (lower) canvas.drawRect(r, _soilPaint);
    final theme = _theme;
    if (theme != null &&
        (r.top == groundY || r.bottom == groundY) &&
        SongWalkway.paint(canvas, r, theme, lower: lower)) {
      final rim = Paint()..color = theme.dark;
      if (!lower) {
        for (final x in [r.left, r.right - 3]) {
          canvas.drawRect(Rect.fromLTWH(x, r.top, 3, r.height), rim);
          canvas.drawRect(
            Rect.fromLTWH(x, r.top, 3, 12),
            Paint()..color = const Color(0xffffe4a6),
          );
        }
      }
      return;
    }
    if (!lower) _drawGlazedGround(canvas, r);
  }

  void _drawGlazedGround(Canvas canvas, Rect r) {
    final accent = _theme?.light ?? palette.ground;
    final glaze = Color.lerp(accent, Colors.white, .67)!;
    final shader = ui.Gradient.linear(
      r.topCenter,
      r.bottomCenter,
      [glaze, Color.lerp(accent, Colors.white, .42)!, accent, _base, _base],
      const [0, .16, .19, .92, 1],
    );
    canvas.drawRect(r, Paint()..shader = shader);
    shader.dispose();
    canvas.drawRect(
      Rect.fromLTWH(r.left, r.top, r.width, 2),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(r.left, r.top + 10, r.width, 2),
      Paint()..color = _base.withValues(alpha: .42),
    );
    // 沿跑道压出一圈糖霜。一次录入地形缓存，在坑口处收边。
    final trim = Path();
    final beads = Path();
    for (var x = r.left; x + 24 <= r.right + .1; x += 24) {
      trim.moveTo(x, r.top + 8);
      trim.relativeQuadraticBezierTo(12, 13, 24, 0);
      trim.close();
      beads.addOval(
        Rect.fromCircle(center: Offset(x + 12, r.top + 19), radius: 1.5),
      );
    }
    canvas.drawPath(trim, Paint()..color = glaze);
    canvas.drawPath(
      beads,
      Paint()..color = Colors.white.withValues(alpha: .55),
    );
    // 明确标记坑边，不跨过间隙。
    final edge = Paint()
      ..color = const Color(0xbffffbea)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final x in [r.left + 3, r.right - 3]) {
      canvas.drawLine(Offset(x, r.top + 3), Offset(x, r.top + 16), edge);
    }
  }

  void _drawPlatformCluster(Canvas canvas, Rect r, {bool duckCeiling = false}) {
    if (_theme case final theme?) {
      canvas.save();
      canvas.translate(r.left, r.top);
      final kind = duckCeiling ? Landing.passage : Landing.roof;
      SongLanding(
        canvas,
        theme,
        r.width,
        kind,
        drop: _pillarHeight(r),
        variant: (r.left / GameConstants.tileSize).round(),
      ).draw();
      canvas.restore();
      return;
    }
    _drawUnscoredBlock(canvas, r, duckCeiling);
  }

  double _pillarHeight(Rect roof) {
    const tile = GameConstants.tileSize;
    final drop = groundY - tile - roof.top;
    if (roof.width < 3 * tile || drop < 3 * tile || drop > 5 * tile) return 0;
    final grounded = _floorSpans.any(
      (span) => span.left <= roof.left && span.right >= roof.right,
    );
    return grounded ? drop : 0;
  }

  void _drawUnscoredBlock(Canvas canvas, Rect r, bool duckCeiling) {
    final accent = _theme?.light ?? palette.ground;
    final rim = duckCeiling ? const Color(0xffd87b4f) : _base;
    final radius = Radius.circular(
      duckCeiling ? 6 : math.min(r.height * .32, 14),
    );
    final rrect = RRect.fromRectAndRadius(r, radius);
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      Paint()..color = rim.withValues(alpha: .56),
    );
    final shader = ui.Gradient.linear(
      r.topCenter,
      r.bottomCenter,
      [
        Colors.white,
        Color.lerp(accent, const Color(0xffffedf0), .66)!,
        Color.lerp(accent, const Color(0xffffdae4), .39)!,
        accent,
        rim,
      ],
      const [0, .14, .63, .86, 1],
    );
    canvas.drawRRect(rrect, Paint()..shader = shader);
    shader.dispose();
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = rim,
    );
    canvas.drawLine(
      Offset(r.left + radius.x, r.top + 2.5),
      Offset(r.right - radius.x, r.top + 2.5),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.55
        ..strokeCap = StrokeCap.round,
    );
    if (!duckCeiling) {
      _drawFilling(canvas, r, rim, accent);
      return;
    }
    final marker = Paint()
      ..color = palette.accent.withValues(alpha: 0.76)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var x = r.left + 14; x < r.right - 6; x += 24) {
      canvas.drawLine(
        Offset(x, r.bottom - 3),
        Offset(x + 8, r.bottom - 3),
        marker,
      );
    }
  }

  void _drawFilling(Canvas canvas, Rect r, Color rim, Color accent) {
    // 一层浅色夹心，上下壳保留完整的落脚边界。
    final filling = RRect.fromRectAndRadius(
      Rect.fromLTWH(r.left + 1, r.center.dy - 1.5, r.width - 2, 5),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      filling.shift(const Offset(0, 1.6)),
      Paint()..color = rim.withValues(alpha: .38),
    );
    canvas.drawRRect(
      filling,
      Paint()..color = Color.lerp(accent, const Color(0xffffe3ed), .75)!,
    );
    canvas.drawRRect(
      filling.deflate(1.5),
      Paint()..color = const Color(0x93fff8f5),
    );
    final glaze = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(r.left + 9, r.top + 9),
      Offset(r.left + 16, r.top + 9),
      glaze,
    );
    canvas.drawCircle(Offset(r.left + 21, r.top + 9), 1.4, glaze);
  }

  // 雨街的实心落脚点沿用店铺雨篷的轮廓。缝线只画在瓦片内，顶边始终连贯。
  void _drawScenery(Canvas canvas) {
    switch (palette.name) {
      case '奶油草地':
        _drawMeadowSet(canvas);
      case '草莓甜点':
        _alongGround(canvas, 176, _drawStrawberry);
      case '薄荷汽水':
        _alongGround(canvas, 188, _drawSodaCup);
      case '香芋星空':
        _alongGround(canvas, 210, _drawTaroLantern);
      case '柠檬沙滩':
        _alongGround(canvas, 200, _drawBeachUmbrella);
      case '玫瑰城堡':
        _alongGround(canvas, 280, _drawCastleBeat);
      case '蓝莓峡谷':
        _alongGround(canvas, 168, _drawBlueberryCluster);
      case '焦糖矿山':
        _alongGround(canvas, 196, _drawCaramelCrystal);
      case '蜜月彩虹':
        _alongGround(canvas, 260, _drawRainbowArch);
      default:
        _drawSharedScenery(canvas);
    }
    _drawSongSet(canvas);
  }

  /// 每个世界配的歌的意象，作为远景装饰叠在原有布景上（不参与碰撞）。
  /// 素颜 → 晨雾；身骑白马 → 路灯与马蹄铁；谁 → 云里的问号；
  /// 静悄悄 → 月牙与“zZ”；5点20AM → 指着 5:20 的闹钟；Lost → 岔路指示牌。
  void _drawSongSet(Canvas canvas) {
    final (double spacing, void Function(Canvas, double) draw)? set =
        switch (palette.name) {
          '奶油草地' || '蜜月彩虹' => (420.0, _drawMorningMist),
          '草莓甜点' || '焦糖矿山' => (330.0, _drawHorseshoeLamp),
          '薄荷汽水' => (400.0, _drawCloudQuestion),
          '香芋星空' => (430.0, _drawCrescentSleep),
          '柠檬沙滩' => (520.0, _drawDawnClock),
          '玫瑰城堡' || '蓝莓峡谷' => (460.0, _drawForkSign),
          _ => null,
        };
    if (set == null) {
      return;
    }
    for (var x = 210.0; x < mapWidth - 100; x += set.$1) {
      final jitter = (_sceneValue(sceneSeed, x.round(), 9) % 61) - 30.0;
      set.$2(canvas, x + jitter);
    }
    if (groundY > 700) {
      _drawSkySong(canvas);
    }
  }

  /// 有天空层的关卡：高处再挂一些这首歌的意象（飘在云层里，不参与碰撞）。
  void _drawSkySong(Canvas canvas) {
    // 下面的装饰函数都以 groundY 为基准，把它们整体抬到天空层中部。
    canvas.save();
    canvas.translate(0, -(groundY - 430));
    for (var x = 340.0; x < mapWidth - 100; x += 520) {
      final jitter = (_sceneValue(sceneSeed, x.round(), 11) % 101) - 50.0;
      final px = x + jitter;
      switch (palette.name) {
        case '草莓甜点' || '焦糖矿山':
          // 空中的马蹄铁
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(px, groundY - 120),
              width: 70,
              height: 70,
            ),
            math.pi * 0.15,
            math.pi * 1.7,
            false,
            Paint()
              ..color = const Color(0xFFB8B0C8).withValues(alpha: 0.85)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 9
              ..strokeCap = StrokeCap.round,
          );
        case '薄荷汽水':
          _drawCloudQuestion(canvas, px);
        case '香芋星空' || '玫瑰城堡' || '蓝莓峡谷':
          _drawCrescentSleep(canvas, px);
          canvas.drawCircle(
            Offset(px + 110, groundY - 210),
            3.5,
            Paint()..color = Colors.white.withValues(alpha: 0.8),
          );
          canvas.drawCircle(
            Offset(px - 90, groundY - 130),
            2.5,
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
        case '柠檬沙滩':
          // 初升的太阳：半圆加射线
          final c = Offset(px, groundY - 120);
          canvas.drawCircle(
            c,
            34,
            Paint()..color = const Color(0xFFFFE08A).withValues(alpha: 0.8),
          );
          for (var i = 0; i < 9; i++) {
            final a = math.pi * (1 + i / 8);
            canvas.drawLine(
              c + Offset(math.cos(a), math.sin(a)) * 44,
              c + Offset(math.cos(a), math.sin(a)) * 62,
              Paint()
                ..color = const Color(0xFFFFD36B).withValues(alpha: 0.8)
                ..strokeWidth = 5
                ..strokeCap = StrokeCap.round,
            );
          }
        default:
          _drawMorningMist(canvas, px);
      }
    }
    canvas.restore();
  }

  void _songText(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color c,
  ) {
    final tp = _sceneLabels.putIfAbsent((text, size, c), () {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: MacaronColors.fontFamily,
            fontFamilyFallback: MacaronColors.fontFallback,
            fontSize: size,
            fontWeight: FontWeight.w900,
            color: c,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawMorningMist(Canvas canvas, double x) {
    final mist = Paint()..color = Colors.white.withValues(alpha: 0.38);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY - 96), width: 260, height: 36),
      mist,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + 70, groundY - 74),
        width: 200,
        height: 28,
      ),
      mist,
    );
    canvas.drawCircle(
      Offset(x - 60, groundY - 150),
      16,
      Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.55),
    );
  }

  void _drawHorseshoeLamp(Canvas canvas, double x) {
    final pole = Paint()
      ..color = const Color(0xFF8A7A8F)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, groundY), Offset(x, groundY - 110), pole);
    canvas.drawCircle(
      Offset(x, groundY - 118),
      16,
      Paint()..color = const Color(0xFFFFE9A8).withValues(alpha: 0.6),
    );
    canvas.drawCircle(
      Offset(x, groundY - 118),
      7,
      Paint()..color = const Color(0xFFFFD86B),
    );
    // 马蹄铁：开口朝下的粗弧。
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(x + 34, groundY - 56),
        width: 30,
        height: 30,
      ),
      math.pi * 0.15,
      math.pi * 1.7,
      false,
      Paint()
        ..color = const Color(0xFFB8B0C8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawCloudQuestion(Canvas canvas, double x) {
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.7);
    final c = Offset(x, groundY - 150);
    canvas.drawCircle(c, 30, cloud);
    canvas.drawCircle(c + const Offset(-30, 8), 22, cloud);
    canvas.drawCircle(c + const Offset(30, 8), 22, cloud);
    _songText(canvas, '?', c + const Offset(0, 2), 34, palette.groundDark);
  }

  void _drawCrescentSleep(Canvas canvas, double x) {
    final c = Offset(x, groundY - 170);
    canvas.drawCircle(c, 20, Paint()..color = const Color(0xFFFFF3C4));
    canvas.drawCircle(
      c + const Offset(9, -4),
      18,
      Paint()..color = palette.skyTop,
    );
    _songText(
      canvas,
      'zZ',
      c + const Offset(34, -18),
      15,
      const Color(0xCCE8DDFF),
    );
    _songText(
      canvas,
      'z',
      c + const Offset(52, -34),
      11,
      const Color(0x99E8DDFF),
    );
  }

  void _drawDawnClock(Canvas canvas, double x) {
    final c = Offset(x, groundY - 88);
    canvas.drawLine(
      Offset(x - 14, groundY),
      c + const Offset(-10, 24),
      Paint()
        ..color = const Color(0xFFB07A5A)
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(x + 14, groundY),
      c + const Offset(10, 24),
      Paint()
        ..color = const Color(0xFFB07A5A)
        ..strokeWidth = 4,
    );
    canvas.drawCircle(c, 26, Paint()..color = const Color(0xFFFFF8E8));
    canvas.drawCircle(
      c,
      26,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final hand = Paint()
      ..color = const Color(0xFF6B4F4F)
      ..strokeCap = StrokeCap.round;
    // 5:20：时针指向 5 点偏一点（约 160°），分针指向 4（120°）。
    final hour = (5 + 20 / 60) * math.pi / 6 - math.pi / 2;
    final minute = 20 * math.pi / 30 - math.pi / 2;
    canvas.drawLine(
      c,
      c + Offset(math.cos(hour), math.sin(hour)) * 13,
      hand..strokeWidth = 4,
    );
    canvas.drawLine(
      c,
      c + Offset(math.cos(minute), math.sin(minute)) * 20,
      hand..strokeWidth = 2.5,
    );
  }

  void _drawForkSign(Canvas canvas, double x) {
    final post = Paint()
      ..color = const Color(0xFF9A7B8F)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, groundY), Offset(x, groundY - 120), post);
    final boards = [(-1.0, -104.0), (1.0, -84.0), (-1.0, -64.0)];
    for (final (dir, dy) in boards) {
      final y = groundY + dy;
      final path = Path()
        ..moveTo(x, y - 9)
        ..lineTo(x + dir * 38, y - 9)
        ..lineTo(x + dir * 50, y)
        ..lineTo(x + dir * 38, y + 9)
        ..lineTo(x, y + 9)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = palette.accent.withValues(alpha: 0.9),
      );
    }
  }

  void _alongGround(
    Canvas canvas,
    double spacing,
    void Function(Canvas canvas, double x) draw,
  ) {
    for (var x = 90.0; x < mapWidth - 40; x += spacing) {
      final jitter = (_sceneValue(sceneSeed, x.round(), 4) % 21) - 10.0;
      draw(canvas, x + jitter);
    }
  }

  void _drawSharedScenery(Canvas canvas) {
    final sectionWidth = mapWidth / 4;
    final bush = Paint()..color = palette.groundDark;
    final pipeColor = Color.lerp(palette.ground, palette.accent, 0.45)!;
    for (var section = 0; section < 4; section++) {
      final center =
          sectionWidth * (section + 0.5) +
          (_sceneValue(sceneSeed, section, 1) % 81 - 40) * 1.4;
      switch (_sceneValue(sceneSeed, section, 2) % 6) {
        case 0:
          _drawBush(canvas, Offset(center - 170, groundY - 4), bush);
          _drawMacaronPipe(canvas, Offset(center - 22, groundY), pipeColor);
          _drawBush(canvas, Offset(center + 150, groundY - 4), bush);
          break;
        case 1:
          _drawCupcake(canvas, Offset(center, groundY - 2));
          _drawCupcake(canvas, Offset(center + 210, groundY - 2));
          break;
        case 2:
          _drawLollipop(canvas, Offset(center - 120, groundY - 4));
          _drawLollipop(canvas, Offset(center + 120, groundY - 4));
          break;
        case 3:
          _drawCandyCastle(canvas, center);
          break;
        case 4:
          _drawFlowerGarden(canvas, center);
          break;
        case 5:
          _drawRibbonGate(canvas, center);
          break;
      }
    }
  }

  void _drawMeadowSet(Canvas canvas) {
    final hill = Paint()..color = const Color(0xFFD8F8E4);
    for (var i = 0; i < 6; i++) {
      final x = mapWidth * (i + 0.5) / 6;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, groundY - 18),
          width: 220,
          height: 70,
        ),
        hill,
      );
    }
    final spacing = 168.0;
    for (var x = 80.0; x < mapWidth - 40; x += spacing) {
      final jitter = (_sceneValue(sceneSeed, x.round(), 4) % 21) - 10;
      _drawFlowerGarden(canvas, x + jitter);
    }
  }

  void _drawFlowerGarden(Canvas canvas, double centerX) {
    final stem = Paint()
      ..color = const Color(0xFF579A6C)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final colors = [
      MacaronColors.rose,
      MacaronColors.lemon,
      MacaronColors.lilac,
    ];
    for (var i = 0; i < 5; i++) {
      final x = centerX - 92 + i * 46.0;
      final height = 32.0 + (i % 3) * 11;
      final flower = Offset(x, groundY - height);
      canvas.drawLine(Offset(x, groundY - 4), flower, stem);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - 6, groundY - height * 0.45),
          width: 13,
          height: 6,
        ),
        Paint()..color = MacaronColors.mint,
      );
      for (var petal = 0; petal < 5; petal++) {
        final angle = petal * 1.256;
        canvas.drawCircle(
          flower + Offset(math.cos(angle) * 7, math.sin(angle) * 7),
          5,
          Paint()..color = colors[i % colors.length],
        );
      }
      canvas.drawCircle(flower, 3.3, Paint()..color = const Color(0xFFFFF1B8));
    }
  }

  void _drawRibbonGate(Canvas canvas, double centerX) {
    final path = Path()
      ..moveTo(centerX - 64, groundY)
      ..quadraticBezierTo(centerX - 64, groundY - 112, centerX, groundY - 112)
      ..quadraticBezierTo(centerX + 64, groundY - 112, centerX + 64, groundY);
    canvas.drawPath(
      path,
      Paint()
        ..color = palette.accent.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (final side in [-1.0, 1.0]) {
      final x = centerX + side * 64;
      canvas.drawCircle(
        Offset(x, groundY - 8),
        10,
        Paint()..color = palette.ground,
      );
    }
  }

  void _drawCandyCastle(Canvas canvas, double centerX) {
    final icing = Paint()..color = palette.accent.withValues(alpha: 0.88);
    final trim = Paint()..color = palette.ground.withValues(alpha: 0.95);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 46, groundY - 58, 92, 58),
        const Radius.circular(8),
      ),
      icing,
    );
    for (final side in [-1.0, 1.0]) {
      final towerX = centerX + side * 42 - 15;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(towerX, groundY - 84, 30, 84),
          const Radius.circular(7),
        ),
        icing,
      );
      canvas.drawPath(
        Path()
          ..moveTo(towerX - 3, groundY - 82)
          ..lineTo(towerX + 15, groundY - 106)
          ..lineTo(towerX + 33, groundY - 82)
          ..close(),
        trim,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(towerX + 9, groundY - 58, 12, 19),
          const Radius.circular(6),
        ),
        trim,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 11, groundY - 30, 22, 30),
        const Radius.circular(11),
      ),
      trim,
    );
  }

  void _drawCupcake(Canvas canvas, Offset base) {
    final wrapper = Paint()..color = palette.accent;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - 22, base.dy - 26)
        ..lineTo(base.dx + 22, base.dy - 26)
        ..lineTo(base.dx + 16, base.dy - 3)
        ..lineTo(base.dx - 16, base.dy - 3)
        ..close(),
      wrapper,
    );
    final icing = Paint()..color = palette.ground.withValues(alpha: 0.95);
    canvas.drawCircle(Offset(base.dx - 10, base.dy - 31), 14, icing);
    canvas.drawCircle(Offset(base.dx + 8, base.dy - 34), 17, icing);
    canvas.drawCircle(Offset(base.dx + 21, base.dy - 26), 11, icing);
    canvas.drawCircle(
      Offset(base.dx + 3, base.dy - 40),
      4,
      Paint()..color = MacaronColors.rose,
    );
  }

  void _drawLollipop(Canvas canvas, Offset base) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - 2, base.dy - 42, 4, 42),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
    final candy = Offset(base.dx, base.dy - 52);
    canvas.drawCircle(candy, 18, Paint()..color = palette.accent);
    canvas.drawCircle(
      candy,
      11,
      Paint()
        ..color = palette.ground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      candy + const Offset(-5, -6),
      3,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  void _drawBush(Canvas canvas, Offset base, Paint paint) {
    canvas.drawCircle(Offset(base.dx - 10, base.dy - 8), 12, paint);
    canvas.drawCircle(Offset(base.dx + 8, base.dy - 10), 14, paint);
    canvas.drawCircle(Offset(base.dx + 22, base.dy - 6), 10, paint);
  }

  void _drawMacaronPipe(Canvas canvas, Offset base, Color color) {
    const w = 44.0;
    const h = 64.0;
    final body = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx, base.dy - h, w, h),
        const Radius.circular(8),
      ),
      body,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - 4, base.dy - h - 8, w + 8, 14),
        const Radius.circular(6),
      ),
      body,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(base.dx + w / 2, base.dy - h + 12),
        width: 18,
        height: 10,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  void _drawStrawberry(Canvas canvas, double x) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY - 22), width: 28, height: 34),
      Paint()..color = const Color(0xFFE23D5C),
    );
    canvas.drawPath(
      Path()
        ..moveTo(x, groundY - 42)
        ..lineTo(x - 12, groundY - 30)
        ..lineTo(x + 12, groundY - 30)
        ..close(),
      Paint()..color = const Color(0xFF3E9A62),
    );
    final seed = Paint()..color = const Color(0xFFFFE6A7);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(x - 6 + (i % 3) * 6, groundY - 28 + (i ~/ 3) * 8),
        1.4,
        seed,
      );
    }
  }

  void _drawSodaCup(Canvas canvas, double x) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 16, groundY - 52, 32, 52),
        const Radius.circular(8),
      ),
      Paint()..color = palette.ground.withValues(alpha: 0.95),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY - 52), width: 36, height: 12),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );
    canvas.drawLine(
      Offset(x + 6, groundY - 48),
      Offset(x + 14, groundY - 78),
      Paint()
        ..color = palette.accent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final bubble = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(x - 4, groundY - 36), 3, bubble);
    canvas.drawCircle(Offset(x + 5, groundY - 24), 2.2, bubble);
  }

  void _drawTaroLantern(Canvas canvas, double x) {
    canvas.drawLine(
      Offset(x, groundY - 4),
      Offset(x, groundY - 70),
      Paint()
        ..color = palette.groundDark
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY - 86), width: 22, height: 28),
      Paint()..color = const Color(0xFFFFF1B8),
    );
    final star = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final sx = x + 40;
    final sy = groundY - 124;
    canvas.drawLine(Offset(sx - 6, sy), Offset(sx + 6, sy), star);
    canvas.drawLine(Offset(sx, sy - 6), Offset(sx, sy + 6), star);
  }

  void _drawBeachUmbrella(Canvas canvas, double x) {
    canvas.drawLine(
      Offset(x, groundY),
      Offset(x, groundY - 64),
      Paint()
        ..color = palette.groundDark
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(x - 36, groundY - 52)
        ..quadraticBezierTo(x, groundY - 90, x + 36, groundY - 52)
        ..close(),
      Paint()..color = palette.accent,
    );
  }

  void _drawCastleBeat(Canvas canvas, double x) {
    _drawRibbonGate(canvas, x);
    _drawFlowerGarden(canvas, x + 96);
  }

  void _drawBlueberryCluster(Canvas canvas, double x) {
    final berry = Paint()..color = const Color(0xFF3D4E9A);
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.45);
    for (final o in [
      Offset(x - 10, groundY - 12),
      Offset(x + 8, groundY - 14),
      Offset(x, groundY - 26),
    ]) {
      canvas.drawCircle(o, 10, berry);
      canvas.drawCircle(o + const Offset(-3, -3), 2, shine);
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, groundY - 38), width: 14, height: 6),
      Paint()..color = const Color(0xFF6FCB9A),
    );
  }

  void _drawCaramelCrystal(Canvas canvas, double x) {
    canvas.drawPath(
      Path()
        ..moveTo(x, groundY - 58)
        ..lineTo(x + 14, groundY - 18)
        ..lineTo(x, groundY - 8)
        ..lineTo(x - 14, groundY - 18)
        ..close(),
      Paint()..color = const Color(0xFFFFE6A7),
    );
    canvas.drawLine(
      Offset(x - 4, groundY - 42),
      Offset(x + 2, groundY - 22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawRainbowArch(Canvas canvas, double x) {
    const colors = <Color>[
      MacaronColors.rose,
      MacaronColors.lemon,
      MacaronColors.mint,
      MacaronColors.sky,
      MacaronColors.lilac,
    ];
    for (var i = 0; i < colors.length; i++) {
      final inset = i * 7.0;
      canvas.drawPath(
        Path()
          ..moveTo(x - 70 + inset, groundY)
          ..quadraticBezierTo(x, groundY - 96 + inset, x + 70 - inset, groundY),
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}
