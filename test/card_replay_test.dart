import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/card_replay.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

const _cards = [
  RunCard(speaker: '我', text: '还记得我们第一次去车站吗？', world: 0, level: 0),
  RunCard(
    speaker: '两张车票',
    text: '我还记得。你在站台一路小跑，手里还拿着我们两个人的车票。',
    world: 2,
    level: 2,
    answer: true,
  ),
  RunCard(speaker: '我', text: '这一站，我们一起下车。', world: 5, level: 10),
];

void main() {
  test('中文长句均分行宽，不让最后一两个字单独换行', () {
    const text = '在我们拍合照的地方，老先生挪了挪椅子。';
    expect(storyLineWidth(text, 441, 25.6), inInclusiveRange(256, 281));
    expect(storyLineWidth(text, 550, 25.6), 550);
    expect(storyLineWidth(text, 0, 25.6), 0);
    expect(storyLineWidth(text, 148, 25.6), lessThanOrEqualTo(148));
  });
  testWidgets('只回放传入的片段，边界停在原页，空白与单张都能返回', _bounds);
  testWidgets('前后翻卡响应轻扫和按钮，停留不自动翻页', _paging);
  testWidgets('键盘逐张翻看，关卡按键不穿透，返回后恢复原界面', _keyboard);
  testWidgets('短屏大字可滚动，横竖切换与安全区不丢页码', _rotation);
  testWidgets('减少动画时新内容在下一帧可读', _reduced);
}

Future<void> _open(
  WidgetTester t, {
  List<RunCard> cards = _cards,
  int start = 0,
  List<LogicalKeyboardKey>? pressed,
  bool reduce = false,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: MacaronColors.theme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: child!,
      ),
      home: Focus(
        autofocus: true,
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent) pressed?.add(event.logicalKey);
          return KeyEventResult.handled;
        },
        child: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showCardReplay(context, cards, initialIndex: start),
                child: const Text('回看'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('回看'));
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String label) async {
  await t.tap(find.text(label).hitTestable());
  await t.pumpAndSettle();
}

Future<void> _bounds(WidgetTester t) async {
  await _open(t, cards: []);
  expect(find.text('回看').hitTestable(), findsOneWidget);
  await _open(t, cards: [_cards.first], start: 10);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await t.pumpAndSettle();
  expect(find.text('1 / 1'), findsOneWidget);
  expect(find.text(_cards.first.text), findsOneWidget);
  await _tap(t, '返回');
  await _open(t, start: -3);
  expect(find.text('1 / 3'), findsOneWidget);
  await _tap(t, '返回');
  await _open(t, start: 10);
  expect(find.text('3 / 3'), findsOneWidget);
  await _tap(t, '返回');
}

Future<void> _paging(WidgetTester t) async {
  await _open(t, start: 1);
  expect(find.text(_cards[1].speaker), findsOneWidget);
  await t.pump(const Duration(seconds: 20));
  expect(find.text('2 / 3'), findsOneWidget);
  await t.drag(find.text(_cards[1].text), const Offset(-130, 0));
  await t.pumpAndSettle();
  expect(find.text(_cards.last.text), findsOneWidget);
  await t.drag(find.text(_cards.last.text), const Offset(120, 0));
  await t.pumpAndSettle();
  await _tap(t, '上一张');
  expect(find.text(_cards.first.text), findsOneWidget);
  await _tap(t, '下一张');
  expect(find.text(_cards[1].text), findsOneWidget);
  await _tap(t, '返回');
  expect(find.text('回看').hitTestable(), findsOneWidget);
}

Future<void> _keyboard(WidgetTester t) async {
  final pressed = <LogicalKeyboardKey>[];
  await _open(t, pressed: pressed);
  for (final key in [
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.keyP,
    LogicalKeyboardKey.keyJ,
  ]) {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }
  expect(find.text('3 / 3'), findsOneWidget);
  expect(pressed, isEmpty);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await t.pumpAndSettle();
  expect(find.text('回看').hitTestable(), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.keyJ);
  expect(pressed, [LogicalKeyboardKey.keyJ]);
}

Future<void> _rotation(WidgetTester t) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(568, 240);
  t.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
  t.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPadding);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await _open(t, start: 1);
  final body = find.text(_cards[1].text);
  final y = t.getTopLeft(body).dy;
  await t.drag(find.byType(SingleChildScrollView), const Offset(0, -68));
  await t.pumpAndSettle();
  expect(t.getTopLeft(body).dy, lessThan(y));
  for (final label in ['上一张', '下一张', '返回']) {
    final box = t.getRect(find.text(label).hitTestable());
    expect(box.left, greaterThanOrEqualTo(47));
    expect(box.right, lessThanOrEqualTo(521));
    expect(box.bottom, lessThanOrEqualTo(219));
  }
  t.view.physicalSize = const Size(390, 844);
  t.view.padding = const FakeViewPadding(top: 59, bottom: 34);
  await t.pumpAndSettle();
  expect(find.text('2 / 3'), findsOneWidget);
  await t.drag(find.byType(SingleChildScrollView), const Offset(0, -118));
  await t.pumpAndSettle();
  expect(find.text(_cards.last.text), findsOneWidget);
  await _tap(t, '返回');
  expect(t.takeException(), isNull);
}

Future<void> _reduced(WidgetTester t) async {
  await _open(t, reduce: true);
  await t.tap(find.text('下一张'));
  await t.pump();
  expect(find.text(_cards[1].text), findsOneWidget);
  expect(find.text(_cards.first.text), findsNothing);
  await _tap(t, '返回');
}
