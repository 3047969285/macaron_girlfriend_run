import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/controls.dart';

void main() {
  test('网页在原生长按菜单弹出前拦截游戏触点，保留键盘、无障碍和音频解锁', () {
    final html = File('web/index.html').readAsStringSync();
    final guard = html
        .split('<script id="game-touch-guard">')
        .last
        .split('</script>')
        .first;
    expect(guard, contains("'touchstart'"));
    expect(guard, contains('capture: true'));
    expect(guard, contains('passive: false'));
    expect(guard, contains('event.composedPath()'));
    expect(guard, contains('event.preventDefault()'));
    expect(guard, contains('flt-glass-pane'));
    expect(guard, contains('flt-semantics-host'));
    expect(guard, contains('isContentEditable'));
    expect(guard, isNot(contains('stopPropagation(')));
    expect(guard, isNot(contains("'touchend'")));
    expect(guard, isNot(contains("'pointerup'")));
    expect(html, contains('-webkit-touch-callout: none'));
  });

  testWidgets('横屏长按摇杆后仍能移动、双指跳跃和取消移动', _holdAndJump);
}

Future<void> _holdAndJump(WidgetTester t) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(844, 390);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  final runs = <bool>[];
  final jumps = <bool>[];
  final right = <bool>[];
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: TouchControls(
            compact: true,
            onLeft: (_) {},
            onRight: right.add,
            onRun: runs.add,
            onJumpHeld: jumps.add,
          ),
        ),
      ),
    ),
  );
  final wheel = await t.startGesture(
    t.getCenter(find.byKey(moveWheelKey)),
    pointer: 3,
  );
  await t.pump(const Duration(milliseconds: 1200));
  await wheel.moveBy(const Offset(45, 0));
  await t.pump(const Duration(seconds: 1));
  final jump = await t.startGesture(t.getCenter(find.text('跳')), pointer: 4);
  await jump.up();
  expect(jumps, [true, false]);
  expect(right, [true]);
  expect(runs, [true]);
  await wheel.cancel();
  expect(right, [true, false]);
  expect(runs, [true, false]);
}
