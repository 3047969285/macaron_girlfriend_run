import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/browser_insets_stub.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/ui/browser_insets_web.dart';

/// 竖屏宿主内仍提供完整横屏坐标；同一棵子树跨尺寸变化保留游戏状态。
class GameViewport extends StatefulWidget {
  const GameViewport({
    super.key,
    required this.child,
    this.showHint = true,
    this.onGeometryChanged,
  });

  final Widget child;
  final bool showHint;
  final VoidCallback? onGeometryChanged;

  @override
  State<GameViewport> createState() => _GameViewportState();
}

class _GameViewportState extends State<GameViewport> {
  (Size, EdgeInsets)? _geometry;
  EdgeInsets _browserInsets = EdgeInsets.zero;
  VoidCallback? _stopWatching;

  @override
  void initState() {
    super.initState();
    // 只在最外层读取物理边距，游戏页内嵌的视口继承已旋转的边距。
    if (context.findAncestorWidgetOfExactType<GameViewport>() == null) {
      _stopWatching = watchBrowserInsets((insets) {
        if (mounted && insets != _browserInsets) {
          setState(() => _browserInsets = insets);
        }
      });
    }
  }

  @override
  void dispose() {
    _stopWatching?.call();
    super.dispose();
  }

  EdgeInsets _mergeInsets(EdgeInsets native, EdgeInsets browser) =>
      EdgeInsets.fromLTRB(
        math.max(native.left, browser.left),
        math.max(native.top, browser.top),
        math.max(native.right, browser.right),
        math.max(native.bottom, browser.bottom),
      );

  EdgeInsets _rotateInsets(EdgeInsets value) =>
      EdgeInsets.fromLTRB(value.top, value.right, value.bottom, value.left);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final portrait = constraints.maxWidth < constraints.maxHeight;
      var media = MediaQuery.of(context);
      if (_browserInsets != EdgeInsets.zero) {
        media = media.copyWith(
          viewPadding: _mergeInsets(media.viewPadding, _browserInsets),
          padding: _mergeInsets(
            media.padding,
            _browserInsets - media.viewInsets,
          ),
        );
      }
      final geometry = (constraints.biggest, media.padding);
      if (_geometry != geometry) {
        if (_geometry != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.onGeometryChanged?.call();
          });
        }
        _geometry = geometry;
      }
      final logicalMedia = portrait
          ? media.copyWith(
              size: Size(constraints.maxHeight, constraints.maxWidth),
              padding: _rotateInsets(media.padding),
              viewPadding: _rotateInsets(media.viewPadding),
              viewInsets: _rotateInsets(media.viewInsets),
            )
          : media;
      return Stack(
        fit: StackFit.expand,
        children: [
          RotatedBox(
            quarterTurns: portrait ? 1 : 0,
            child: MediaQuery(data: logicalMedia, child: widget.child),
          ),
          if (portrait && widget.showHint)
            Positioned(
              top: media.padding.top + 8,
              left: 0,
              right: 0,
              child: const _PortraitHint(),
            ),
        ],
      );
    },
  );
}

/// 竖屏提示：显示 4 秒后淡出，淡出后仍在树中但不拦截点击。
class _PortraitHint extends StatefulWidget {
  const _PortraitHint();

  @override
  State<_PortraitHint> createState() => _PortraitHintState();
}

class _PortraitHintState extends State<_PortraitHint> {
  static const _visibleDuration = Duration(seconds: 4);
  static const _fadeDuration = Duration(milliseconds: 300);

  late final Timer _fadeTimer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _fadeTimer = Timer(
      _visibleDuration,
      () => setState(() => _visible = false),
    );
  }

  @override
  void dispose() {
    _fadeTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: _fadeDuration,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: MacaronColors.cream.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Text(
              '横置手机或加宽窗口',
              style: TextStyle(fontSize: 11, color: MacaronColors.cocoa),
            ),
          ),
        ),
      ),
    ),
  );
}
