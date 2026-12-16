import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// 平板浏览器可能报告桌面系统。只有主指针为触屏才优先显示摇杆。
bool get browserPrefersTouch =>
    web.window.navigator.maxTouchPoints > 0 &&
    web.window.matchMedia('(pointer: coarse)').matches;

/// Web 端的 FlutterView 可能始终报告零边距。用两个不可见的探针分别
/// 观察相对的角，左右对调或浏览器工具栏收起时也能更新，不逐帧查询布局。
VoidCallback watchBrowserInsets(ValueChanged<EdgeInsets> onChange) {
  web.HTMLDivElement corner(String x, String y) {
    final probe = web.HTMLDivElement()
      ..style.cssText =
          'position:fixed;left:0;top:0;visibility:hidden;pointer-events:none;'
          'width:env(safe-area-inset-$x,0px);height:env(safe-area-inset-$y,0px)';
    web.document.body!.appendChild(probe);
    return probe;
  }

  final start = corner('left', 'top');
  final end = corner('right', 'bottom');
  void measure() {
    final a = start.getBoundingClientRect();
    final b = end.getBoundingClientRect();
    onChange(EdgeInsets.fromLTRB(a.width, a.height, b.width, b.height));
  }

  final observer = web.ResizeObserver(measure.toJS)
    ..observe(start)
    ..observe(end);
  measure();
  return () {
    observer.disconnect();
    start.remove();
    end.remove();
  };
}
