import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart'
    show CameraComponent, PositionComponent, Vector2;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/render/street_weather.dart';

/// 镜头只在一幅完整原画内缓慢平移。地图高度、天空层和深井都不改变放大倍数。
class WorldBackdrop extends PositionComponent {
  WorldBackdrop({
    required this.worldIndex,
    required this.mapWidth,
    required this.mapHeight,
  }) : super(priority: -30);

  final int worldIndex;
  final double mapWidth;
  final double mapHeight;
  final _paint = Paint()..filterQuality = FilterQuality.high;
  final _detail = Paint();
  late final _weather = StreetWeather(SongWorldTheme.forWorld(worldIndex));
  double _goal = 0;
  double _color = 0;

  void develop(double fraction) {
    if (_goal < 1 && fraction >= 1) _weather.illuminate();
    _goal = fraction.clamp(0.0, 1.0);
  }

  @override
  void update(double dt) {
    _color += (_goal - _color) * (1 - math.exp(-dt * 4));
    _weather.update(dt);
  }

  static Future<ui.FragmentProgram>? _program;
  ui.FragmentShader? _shader;

  Future<void> _prepareDetail() async {
    try {
      final program = await (_program ??= ui.FragmentProgram.fromAsset(
        'shaders/postcard.frag',
      ));
      if (_stream == null || _shader != null) return;
      _shader = program.fragmentShader();
      _attachSampler();
    } catch (error) {
      // 原生端也可能不支持运行时着色器。原画仍用高质量采样。
      debugPrint('Landscape shader unavailable: ${error.runtimeType}');
    }
  }

  void _attachSampler() {
    final image = _frame?.image;
    final shader = _shader;
    if (image == null || shader == null) return;
    shader
      ..setImageSampler(0, image, filterQuality: FilterQuality.low)
      ..setFloat(4, 1 / image.width)
      ..setFloat(5, 1 / image.height);
    _detail.shader = shader;
  }

  ImageProvider? _source;
  ImageStream? _stream;
  ImageInfo? _frame;
  late final _listener = ImageStreamListener(
    (frame, _) {
      _frame?.dispose();
      _frame = frame;
      _attachSampler();
    },
    onError: (Object error, StackTrace? stack) {
      // 失去网络或解码失败时仍能在游戏原有的渐变天空上游玩。
      debugPrint('Failed to load landscape: $error');
    },
  );

  // 进入全屏时用实际游戏区域重新选择解码尺寸，等新照片就绪后再换掉旧帧。
  void _selectPhoto(Size logical) {
    final game = findGame();
    final ratio =
        WidgetsBinding
            .instance
            .platformDispatcher
            .implicitView
            ?.devicePixelRatio ??
        1;
    final source = game is MacaronGame
        ? playLandscape(worldIndex, game.levelIndex, logical * ratio)
        : songLandscape(worldIndex);
    if (source == _source) return;
    _source = source;
    _stream?.removeListener(_listener);
    _stream = source.resolve(ImageConfiguration.empty)..addListener(_listener);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isMounted) _selectPhoto(Size(size.x, size.y));
  }

  @override
  void onMount() {
    super.onMount();
    final size = findGame()?.size;
    _selectPhoto(size == null ? Size.zero : Size(size.x, size.y));
    // 浏览器可能编译成功却只输出黑色，捕获异常无法兜底。
    // 网页直接采样原图，显影仍按相同的饱和度和色温过渡。
    if (!kIsWeb) unawaited(_prepareDetail());
  }

  @override
  void onRemove() {
    _stream?.removeListener(_listener);
    _stream = null;
    _source = null;
    _detail.shader = null;
    _shader?.dispose();
    _shader = null;
    _frame?.dispose();
    _frame = null;
    super.onRemove();
  }

  @visibleForTesting
  static Rect sourceFor(Size image, Rect view, Size map) {
    final scale = math.max(
      view.width / image.width,
      view.height / image.height,
    );
    // 按原画等比铺满，长边余量用于视差，短边不再额外放大。
    final w = math.min(image.width, view.width / scale);
    final h = math.min(image.height, view.height / scale);
    final x = (view.left / math.max(1.0, map.width - view.width)).clamp(
      0.0,
      1.0,
    );
    final y = (view.top / math.max(1.0, map.height - view.height)).clamp(
      0.0,
      1.0,
    );
    return Rect.fromLTWH(
      (image.width - w) * (.08 + .84 * x),
      (image.height - h) * (.34 + .32 * y),
      w,
      h,
    );
  }

  int _lastTint = -1;

  void _updatePhotoTint() {
    final step = (_color * 32).round();
    if (_lastTint == step) return;
    _lastTint = step;
    final t = step / 32;
    final saturation = .84 + .19 * t;
    final grey = 1 - saturation;
    final red = .955 + .075 * t;
    final green = .977 + .033 * t;
    final blue = 1 - .015 * t;
    final r = grey * .2126;
    final g = grey * .7152;
    final b = grey * .0722;
    // 先按亮度混合灰度，再分别调整三色通道，保持透明度。
    _paint.colorFilter = ColorFilter.matrix(<double>[
      (r + saturation) * red,
      g * red,
      b * red,
      0,
      0,
      r * green,
      (g + saturation) * green,
      b * green,
      0,
      0,
      r * blue,
      g * blue,
      (b + saturation) * blue,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  @override
  void render(Canvas canvas) {
    final ui.Image? image = _frame?.image;
    if (image == null) return;
    final view =
        CameraComponent.currentCamera?.visibleWorldRect ??
        canvas.getLocalClipBounds();
    if (view.isEmpty || !view.isFinite) return;
    final src = sourceFor(
      Size(image.width.toDouble(), image.height.toDouble()),
      view,
      Size(mapWidth, mapHeight),
    );
    final shader = _shader;
    if (shader == null || _detail.shader == null) {
      _updatePhotoTint();
      canvas.drawImageRect(image, src, view, _paint);
    } else {
      shader
        ..setFloat(0, src.left / image.width)
        ..setFloat(1, src.top / image.height)
        ..setFloat(2, src.width / image.width / view.width)
        ..setFloat(3, src.height / image.height / view.height)
        ..setFloat(6, _color);
      canvas.save();
      canvas.translate(view.left, view.top);
      canvas.drawRect(Offset.zero & view.size, _detail);
      canvas.restore();
    }
    _weather.paint(canvas, view, _color);
  }
}
