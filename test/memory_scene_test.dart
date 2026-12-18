import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/memory_stage.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

import 'support/memory_run.dart';

void main() {
  for (final (size, minimum) in [
    (const Size(568, 260), 19.0),
    (const Size(678, 466), 22.0),
    (const Size(844, 390), 22.0),
  ]) {
    testWidgets('素颜的照片、独白和两个选择在手机上可直接读完 $size', (t) => _read(t, size, minimum));
  }
  for (final size in [const Size(568, 260), const Size(844, 390)]) {
    testWidgets('翻连拍和按快门，轻微滑动不翻页，键盘也能操作 $size', (t) => _readPrints(t, size));
  }
  testWidgets('禁止空白调查、连续按键和自动翻页，退出仍可留下', _inspect);
  testWidgets('强制选择，在转屏和放大时保留页码与键盘操作', _choice);
  testWidgets('身骑白马的车票、选择及答复都可重听，不会自动翻页', _tickets);
  for (final size in [
    const Size(568, 260),
    const Size(390, 844),
    const Size(1624, 998),
  ]) {
    testWidgets('大字与安全区内可完整点完调查、支线和选项 $size', (t) => _touch(t, size));
  }
}

Future<void> _show(
  WidgetTester t,
  Size size,
  MemorySequence seq,
  ValueChanged<bool?> done, {
  bool still = false,
  bool withVoice = false,
  double scale = 1.7,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.view.padding = const FakeViewPadding(left: 22, right: 12, bottom: 8);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetPadding);
  await t.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: still,
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: GameViewport(
        showHint: false,
        child: MemoryScene(
          key: ObjectKey(seq),
          sequence: seq,
          runner: withVoice ? seq.runner : null,
          onDone: done,
          onExit: () => fail('不应自动离开'),
        ),
      ),
    ),
  );
  await t.pump();
}

Future<void> _turn(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 1100));
  expect(t.takeException(), isNull);
}

Future<void> _read(WidgetTester t, Size size, double minimum) async {
  final story = RunStory(0, 0);
  for (final _ in [0, 1]) {
    final sequence = story.take(won: false)!;
    await _show(t, size, sequence, (_) {}, scale: 1);
    await _turn(t);
    for (final card in sequence.cards) {
      final body = find.text(card.text);
      final font = t.widget<Text>(body).style!.fontSize!;
      expect(font, greaterThanOrEqualTo(minimum));
      final scroll = Scrollable.of(t.element(body));
      expect(scroll.position.maxScrollExtent, 0, reason: card.text);
      if (card.choice case final choice?) {
        for (final answer in [choice.first, choice.second]) {
          final label = find.text(answer.action);
          expect(
            t.widget<Text>(label).style!.fontSize,
            greaterThanOrEqualTo(17),
          );
          expect(
            find.ancestor(of: label, matching: find.byType(FittedBox)),
            findsNothing,
          );
        }
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await _turn(t);
      }
    }
  }
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _inspect(WidgetTester t) async {
  final first = RunStory(0, 0).take(won: false)!;
  await _show(t, const Size(844, 390), first, (_) => fail('不应自动完成'));
  final relic = find.byKey(const ValueKey('memory.relic'));
  await t.tap(relic);
  await t.pump(const Duration(seconds: 14));
  await t.tapAt(const Offset(100, 160));
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await _turn(t);
  expect(relic, findsOneWidget);
  await t.sendKeyDownEvent(LogicalKeyboardKey.space);
  await _turn(t);
  await t.sendKeyRepeatEvent(LogicalKeyboardKey.space);
  await t.sendKeyUpEvent(LogicalKeyboardKey.space);
  await _turn(t);
  expect(find.text(StoryChapter.chapters[0].pages[1]), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await _turn(t);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await t.tap(find.text('留下来'));
  await _turn(t);
  expect(t.widget<MemoryStage>(find.byType(MemoryStage)).index, 1);
  await t.sendKeyEvent(LogicalKeyboardKey.enter);
  await t.sendKeyEvent(LogicalKeyboardKey.enter);
  await _turn(t);
  expect(t.widget<MemoryStage>(find.byType(MemoryStage)).index, 2);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _tickets(WidgetTester t) async {
  final story = RunStory(1, 4)..take(won: false);
  final seq = story.take(won: false)!;
  final done = <bool?>[];
  await _show(t, const Size(844, 390), seq, done.add, withVoice: true);
  final control = find.byKey(const ValueKey('memory.voice'));
  await _turn(t);
  expect(find.textContaining('末班车开走了'), findsOneWidget);
  expect(control, findsOneWidget);
  await t.tap(control);
  await _turn(t);
  expect(find.text(seq.cards.first.text), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await _turn(t);
  expect(find.text(seq.cards.last.text), findsOneWidget);
  expect(control, findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.digit1);
  await _turn(t);
  expect(find.text(seq.cards.last.choice!.first.answer), findsOneWidget);
  expect(control, findsOneWidget);
  expect(done, isEmpty);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  expect(done, [false]);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _choice(WidgetTester t) async {
  final deck = RunStory(5, 0)..take(won: false);
  final seq = deck.take(won: false)!;
  final answered = <bool?>[];
  await _show(t, const Size(568, 260), seq, answered.add);
  await _turn(t);
  for (var i = 0; i < seq.cards.length - 1; i++) {
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await _turn(t);
  }
  expect(find.text(seq.cards.last.text), findsOneWidget);
  t.view.physicalSize = const Size(390, 844);
  await _turn(t);
  await t.tapAt(const Offset(150, 300));
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await _turn(t);
  expect(find.text(seq.cards.last.text), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.digit2);
  await _turn(t);
  expect(find.text(seq.cards.last.choice!.second.answer), findsOneWidget);
  expect(answered, isEmpty);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  expect(answered, [true]);
  await t.pumpWidget(const SizedBox.shrink());
}

Future<void> _touch(WidgetTester t, Size size) async {
  for (final level in [0, 4, 8]) {
    final deck = RunStory(2, level);
    for (final branch in [null, false]) {
      final seq = deck.take(won: false)!;
      final answers = <bool?>[];
      final shown = ValueNotifier(true);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.fromLTRB(22, 0, 12, 10),
              disableAnimations: true,
              textScaler: const TextScaler.linear(1.7),
            ),
            child: child!,
          ),
          home: GameViewport(
            showHint: false,
            child: ValueListenableBuilder<bool>(
              valueListenable: shown,
              builder: (_, active, _) => active
                  ? MemoryScene(
                      sequence: seq,
                      onDone: (v) {
                        answers.add(v);
                        shown.value = false;
                      },
                      onExit: () => fail('不应退出'),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );
      final seen = await readMemories(t);
      expect(answers, [branch]);
      expect(seen.first, seq.cards.first.text);
      if (branch != null) {
        expect(seen.last, seq.cards.last.choice!.first.answer);
      }
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      shown.dispose();
    }
  }
}

Future<void> _readPrints(WidgetTester t, Size size) async {
  final seq = RunStory(5, 6, recognized: true).take(won: false)!;
  await _show(t, size, seq, (_) {}, scale: 1);
  await _turn(t);
  final picture = find.byKey(const ValueKey('memory.relic'));
  final w = t.getSize(picture).width;
  int page() => t.widget<MemoryStage>(find.byType(MemoryStage)).index;
  await t.drag(picture, Offset(w * .28, 0));
  await _turn(t);
  expect(page(), 0);
  await t.drag(picture, Offset(-w * .8, 0));
  await _turn(t);
  expect(page(), 1);
  final book = RunStory(5, 10, recognized: true);
  book.take(won: false);
  final end = book.take(won: true)!;
  await _show(t, size, end, (_) {}, still: true, scale: 1);
  await _turn(t);
  await t.sendKeyEvent(LogicalKeyboardKey.keyE);
  await _turn(t);
  expect(page(), 1);
  expect(find.text(end.cards[1].text), findsOneWidget);
  // 首次按快门时浏览器会开解码计时器。把这段虚拟时间留在本用例里。
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 4));
}
