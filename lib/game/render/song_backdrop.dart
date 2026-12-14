import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart' show CameraComponent, PositionComponent;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/world_art.dart';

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
  final _paint = Paint()..filterQuality = FilterQuality.low;
  ImageStream? _stream;
  ImageInfo? _frame;
  late final _listener = ImageStreamListener(
    (frame, _) {
      _frame?.dispose();
      _frame = frame;
    },
    onError: (Object error, StackTrace? stack) {
      // 失去网络或解码失败时仍能在游戏原有的渐变天空上游玩。
      debugPrint('Failed to load landscape: $error');
    },
  );

  @override
  void onMount() {
    super.onMount();
    _stream = songLandscape(worldIndex).resolve(ImageConfiguration.empty)
      ..addListener(_listener);
  }

  @override
  void onRemove() {
    _stream?.removeListener(_listener);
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
    // 给超宽屏也留一点视差空间，横向优先展示完整的地平线。
    final w = view.width / (scale * 1.04);
    final h = view.height / (scale * 1.04);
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
      (image.height - h) * (.12 + .68 * y),
      w,
      h,
    );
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
    canvas.drawImageRect(image, src, view, _paint);
  }
}
