import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/ui/letter_caption.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/level_postcard.dart';
import 'package:macaron_girlfriend_run/ui/macaron_dialogs.dart';

void main() {
  testWidgets('开场读完再揭晓，暂停、复活与加时都不会重播', _readOnce);
  testWidgets('错过糖果也能在三成半处看到信，退回去不会丢失', _distance);
  testWidgets('字幕在短屏可折行，放大字体时仍不挡触控', _captionSizes);
  testWidgets('照片显示结尾和可选回信，窄屏也能切到下一关', _postcard);
}

MacaronGame _game() =>
    MacaronGame(worldIndex: 0, levelIndex: 0, role: PlayerRole.lumei)
      ..timeLeft = 100
      ..level = const LevelData(
        worldIndex: 0,
        levelIndex: 0,
        title: '晨雾小径',
        rows: ['....................'],
        difficulty: 0,
      )
      ..player = GirlfriendPlayer(role: PlayerRole.lumei)
      ..levelReady = true;

Future<void> _read(
  WidgetTester t,
  MacaronGame game, {
  double width = 248,
  LetterStory? story,
}) async {
  await t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: LetterCaption(
              story: story ?? LetterStory.forStage(0, 0)!,
              game: game,
            ),
          ),
        ),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 440));
}

Future<void> _readOnce(WidgetTester t) async {
  final game = _game()..levelReady = false;
  final story = LetterStory.forStage(0, 0)!;
  await _read(t, game);
  expect(find.text(story.opening), findsNothing);
  await _read(t, game..levelReady = true);
  expect(find.text(story.opening), findsOneWidget);
  game.collected = 3;
  await _read(t, game..timeLeft -= 2);
  expect(find.text(story.opening), findsOneWidget);
  expect(find.text(story.discovery), findsNothing);
  await _read(t, game..userPaused = true);
  await t.pump(const Duration(seconds: 9));
  expect(find.text(story.opening), findsNothing);
  await _read(t, game..userPaused = false);
  await _read(t, game..timeLeft -= 2);
  expect(find.text(story.opening), findsNothing);
  await _read(t, game..timeLeft -= 1);
  expect(find.text(story.discovery), findsOneWidget);
  await _read(t, game..timeLeft -= 4);
  expect(find.text(story.discovery), findsNothing);
  game.player.dead = true;
  await _read(t, game);
  game.player.dead = false;
  await _read(t, game..timeLeft += 9);
  expect(find.text(story.opening), findsNothing);
  expect(find.text(story.discovery), findsNothing);
}

Future<void> _distance(WidgetTester t) async {
  final game = _game();
  final story = LetterStory.forStage(0, 0)!;
  final point = game.level.width * GameConstants.tileSize * .35;
  await _read(t, game);
  game.player.x = point - 1;
  await _read(t, game..timeLeft -= 6);
  expect(find.text(story.discovery), findsNothing);
  game.player.x = point;
  await _read(t, game..timeLeft -= 1);
  expect(find.text(story.discovery), findsOneWidget);
  game.player.x = 0;
  await _read(t, game..timeLeft -= 2);
  expect(find.text(story.discovery), findsOneWidget);
  await _read(t, game..timeLeft -= 2);
  expect(find.text(story.discovery), findsNothing);
}

Future<void> _captionSizes(WidgetTester t) async {
  t.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final story = LetterStory.forStage(0, 10)!;
  for (final width in [178.0, 248.0, 285.0, 560.0, 745.0]) {
    final game = _game()..collected = 3;
    await _read(t, game, width: width, story: story);
    await _read(t, game..timeLeft -= 5, width: width, story: story);
    final caption = find.byType(LetterCaption);
    expect(find.text(story.discovery), findsOneWidget);
    expect(find.text(story.discovery).hitTestable(), findsNothing);
    final limit = width < 600 ? 56.0 : 76.0;
    expect(t.getSize(caption).height, lessThanOrEqualTo(limit));
    expect(t.takeException(), isNull);
  }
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
