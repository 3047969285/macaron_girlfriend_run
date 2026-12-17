import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/level_postcard.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';

void main() {
  testWidgets('照片显示结尾和可选回信，窄屏也能切到下一关', _postcard);
}

Future<void> _postcard(WidgetTester t) async {
  final story = LetterStory.forStage(0, 1)!;
  const reply = '你也找到了那把黄伞。';
  var taps = 0;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  for (final size in const [Size(900, 500), Size(568, 240), Size(384, 234)]) {
    t.view.physicalSize = size;
    await t.pumpWidget(
      MaterialApp(
        home: LevelPostcard(
          world: 0,
          level: 1,
          totalCoins: 64,
          result: const LevelResult(
            cleared: true,
            score: 11230,
            coins: 50,
            stars: 2,
            kills: 7,
            timeLeft: 128,
          ),
          reply: reply,
          message: '一张新照片',
          starTips: '加油',
          select: MacaronDialogAction(label: '选关', onPressed: (_) {}),
          next: MacaronDialogAction(
            label: '下一关',
            primary: true,
            onPressed: (_) => taps++,
          ),
        ),
      ),
    );
    await t.pump();
    expect(find.text(story.ending), findsOneWidget);
    expect(find.text(reply), findsOneWidget);
    expect(find.text('11230'), findsOneWidget);
    expect(find.text('选关').hitTestable(), findsOneWidget);
    await t.tap(find.text('下一关'));
    expect(t.takeException(), isNull);
  }
  expect(taps, 3);
}
