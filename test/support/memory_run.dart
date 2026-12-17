import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/memory_stage.dart';

/// 按真实触屏目标读完本次相遇。收集看到的字句，方便核对先后关系和私信。
Future<List<String>> readMemories(
  WidgetTester tester, {
  bool other = false,
}) async {
  await tester.pump();
  await tester.pump();
  final seen = <String>[];
  final scene = find.byType(MemoryScene);
  for (var i = 0; i < 24 && scene.evaluate().isNotEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 1100));
    final card = tester.widget<MemoryStage>(find.byType(MemoryStage)).card;
    seen.add(card.text);
    final button = card.inspect != null
        ? 'relic'
        : card.choice != null
        ? (other ? 'path.2' : 'path.1')
        : 'next';
    final target = find.byKey(ValueKey('memory.$button')).hitTestable();
    expect(target, findsOneWidget);
    await tester.tap(target);
    await tester.pump();
  }
  expect(scene, findsNothing);
  return seen;
}
