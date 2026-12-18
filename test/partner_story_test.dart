import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/memory_scene.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/partner_paths.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _cast = {
  PlayerRole.lumei: Partner.otter,
  PlayerRole.girlfriend: Partner.man,
  PlayerRole.boyfriend: Partner.lady,
};

void main() {
  test('loopy 先追查空位，第二关带来回声，画面暂不揭晓对象', () {
    final story = RunStory(0, 0, role: PlayerRole.lumei);
    final first = _cards(story);
    expect(first, hasLength(4));
    expect(first.last.speaker, '照片背后');
    expect(first[2].text, allOf(contains('手机亮了'), contains('百分之十')));
    final choice = _cards(story);
    expect(choice, hasLength(2));
    expect(choice.last.choice, isNotNull);
    for (final branch in [false, true]) {
      final bay = _cards(RunStory(0, 1, previous: branch, firstChoice: branch));
      expect(bay[1].text, choice.last.choice!.pick(branch).trace);
      for (final card in [...first, ...choice, ...bay]) {
        expect(card.portrait, isNull);
        expect(card.text, isNot(contains(Partner.otter.nickname)));
      }
    }
  });
  test('十八个路口各接两条有独立对白的路，依次覆盖六十关', _paths);
  test('第一次和最后一次决定合成四种尾声，旧存档保留自己的结局', _endings);
  test('旧存档只归当前角色，角色和篇章隔离，清除覆盖所有分支', _migration);
  for (final role in _cast.keys) {
    test('第三或第四关出现蒙面人，相隔三关后凭信物认出 $role', () => _timeline(role));
    test('旧档跳关先见蒙面人，再次相见不必重认，重玩初遇不剧透 $role', () => _catchUp(role));
    testWidgets('窄屏揭面不会误触，只展示对应对象 $role', (t) => _show(t, role));
  }
}

List<RunCard> _cards(RunStory deck) =>
    deck.take(won: false)!.cards;

void _timeline(PlayerRole role) {
  for (final second in [false, true]) {
    var encounters = 0;
    final arrival = second ? 3 : 2;
    final reveal = arrival + 3;
    for (var g = 0; g < 66; g++) {
      final deck = RunStory(
        g ~/ 11,
        g % 11,
        role: role,
        recognized: encounters > 0,
        firstChoice: g == 0 ? null : second,
        previous: g % 11 == 0 ? null : second,
      );
      if (g == reveal || g == arrival) expect(deck.nextMark, .49);
      final cards = _cards(deck);
      expect(deck.shouldUnveil, g == reveal);
      final neighbor = deck.take(won: false);
      var unveiled = false;
      for (final card in [...cards, ...?neighbor?.cards]) {
        final frame = card.portrait;
        if (g < arrival || (g >= 55 && g < 63)) expect(frame, isNull);
        if (frame == null) continue;
        expect(frame.who, _cast[role]);
        expect(frame.hidden, encounters == 0);
        if (frame.hidden) {
          expect(card.text, isNot(contains(frame.who.nickname)));
        }
        if (frame.pose == PartnerPose.unveil) {
          expect(card.inspect, frame.who.action);
          encounters++;
          unveiled = true;
        }
        if (frame.pose == PartnerPose.revealed) {
          expect(unveiled, isTrue);
          expect(card.speaker, frame.who.nickname);
        }
      }
      expect(unveiled, deck.shouldUnveil);
      if (g == arrival) expect(cards.last.portrait?.pose, PartnerPose.masked);
    }
    expect(encounters, 1);
  }
}

void _paths() {
  final written = <String>{};
  for (var w = 0; w < 6; w++) {
    int? last;
    for (var l = 0; l < 11; l++) {
      final expected = w == 2 && l == 10 ? 4 : last;
      expect(MemoryChoice.priorFork(l, world: w), expected);
      if (MemoryChoice.at(w, l) != null) last = l;
      for (final who in Partner.values) {
        expect(PartnerPaths.answer(who, w, l, null), isNull);
        if (l == 0) continue;
        for (final alt in [false, true]) {
          // 揭面当场另有对白，换一条初遇路线核对日常分支。
          final first = w == 0 && (l == 5 || l == 6) ? l == 5 : alt;
          final role = PlayerRole.values.singleWhere(
            (r) => Partner.of(r) == who,
          );
          final story = RunStory(
            w,
            l,
            role: role,
            firstChoice: first,
            previous: alt,
            recognized: true,
          );
          final card = _cards(story).last;
          final line = PartnerPaths.answer(who, w, l, alt)!;
          expect(card.text, line);
          expect(
            card.speaker,
            card.portrait?.speaker ?? (w == 5 && l != 4 ? '后来你说' : '回信'),
          );
          expect(line.runes.length, inInclusiveRange(5, 42), reason: line);
          expect(written.add(line), isTrue, reason: line);
        }
      }
    }
  }
  expect(written, hasLength(360));
}

void _catchUp(PlayerRole role) {
  for (var level = 0; level < 8; level++) {
    final waiting = RunStory(5, level, role: role);
    expect(waiting.shouldUnveil, isFalse);
    expect(_cards(waiting).every((card) => card.portrait == null), isTrue);
  }
  expect(RunStory(5, 8, role: role).shouldUnveil, isTrue);
  final later = RunStory(4, 6, role: role);
  final cards = _cards(later);
  final poses = cards.map((c) => c.portrait?.pose).whereType<PartnerPose>();
  expect(poses, [
    PartnerPose.masked,
    PartnerPose.unveil,
    PartnerPose.revealed,
    PartnerPose.together,
  ]);
  expect(later.shouldUnveil, isTrue);
  final seen = RunStory(4, 6, role: role, recognized: true);
  expect(_cards(seen).any((c) => c.portrait?.hidden == true), isFalse);
  expect(seen.shouldUnveil, isFalse);
  final replay = RunStory(
    0,
    0,
    role: role,
    recognized: true,
    firstChoice: true,
  );
  expect(_cards(replay).every((c) => c.portrait == null), isTrue);
  final newVisit = RunStory(
    0,
    6,
    role: role,
    recognized: true,
    firstChoice: true,
  );
  expect(newVisit.shouldUnveil, isTrue);
}

void _endings() {
  final endings = <String>{};
  for (final photo in [true, false, null]) {
    for (final umbrella in [true, false, null]) {
      final deck = RunStory(
        5,
        10,
        firstChoice: photo,
        previous: umbrella,
        recognized: true,
      );
      _cards(deck);
      final mail = deck.take(won: true)!.cards;
      final ending = mail.singleWhere(
        (card) => card.portrait?.pose == PartnerPose.together,
      );
      expect(
        mail.indexOf(ending),
        greaterThan(mail.indexWhere((c) => c.inspect == '按下快门')),
      );
      if (photo == null || umbrella == null) {
        expect(ending.text, contains('明年'));
      }
      endings.add(ending.text);
    }
  }
  expect(endings, hasLength(5));
}

Future<void> _migration() async {
  SharedPreferences.setMockInitialValues({
    'player_role_v2': 'lumei',
    'album.v1.story.paths.v1': 'a---b',
    'album.v1.unlocked_level': 32,
  });
  final save = SaveService.instance;
  await save.init(slot: SaveSlot.album);
  expect(save.storyChoice(4), isTrue);
  expect(save.unlockedGlobalIndex, 32);
  await save.rememberFace(PlayerRole.lumei);
  await save.setPlayerRole(PlayerRole.girlfriend);
  await save.init(slot: SaveSlot.album);
  expect(save.storyChoice(4), isNull);
  expect(save.hasSeenFace(PlayerRole.girlfriend), isFalse);
  await save.keepStoryChoice(4, false);
  expect(save.storyChoice(4, role: PlayerRole.lumei), isTrue);
  expect(save.storyChoice(4), isFalse);
  await save.init();
  expect(save.hasSeenFace(PlayerRole.lumei), isFalse);
  await save.keepStoryChoice(4, true);
  await save.init(slot: SaveSlot.album);
  expect(save.hasSeenFace(PlayerRole.lumei), isTrue);
  await save.resetProgress();
  for (final role in PlayerRole.values) {
    expect(save.storyChoice(4, role: role), isNull);
    expect(save.hasSeenFace(role), isFalse);
  }
  await save.init();
  expect(save.storyChoice(4), isTrue);
}

Future<void> _turn(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 1250));
  expect(t.takeException(), isNull);
}

Future<void> _show(WidgetTester t, PlayerRole role) async {
  final who = _cast[role]!;
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(568, 260);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  final original = _cards(
    RunStory(0, 5, role: role, firstChoice: false, previous: false),
  );
  final cards = original
      .skipWhile((c) => c.portrait?.pose != PartnerPose.unveil)
      .toList();
  final scene = MemorySequence(0, 5, MemoryKind.encounter, cards);
  await t.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: role == PlayerRole.boyfriend,
          textScaler: const TextScaler.linear(1.5),
        ),
        child: child!,
      ),
      home: GameViewport(
        showHint: false,
        child: MemoryScene(
          sequence: scene,
          onDone: (_) => fail('不应提前结束'),
          onExit: () => fail('不应退出'),
        ),
      ),
    ),
  );
  await _turn(t);
  final btn = find.byKey(const ValueKey('memory.relic'));
  await t.tapAt(const Offset(40, 124));
  await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await t.drag(btn, const Offset(0, -60));
  await _turn(t);
  expect(find.text(who.action), findsOneWidget);
  if (role == PlayerRole.lumei) {
    await t.drag(btn, const Offset(0, 72));
  } else if (role == PlayerRole.boyfriend) {
    await t.tap(btn);
  } else {
    await t.sendKeyEvent(LogicalKeyboardKey.space);
  }
  await _turn(t);
  expect(find.text(who.nickname), findsOneWidget);
  expect(find.text(cards[1].text), findsOneWidget);
  await t.sendKeyEvent(LogicalKeyboardKey.space);
  await _turn(t);
  _checkPortraits(t, role);
  await t.pumpWidget(const SizedBox.shrink());
}

void _checkPortraits(WidgetTester t, PlayerRole role) {
  final who = _cast[role]!;
  final images = t.widgetList<Image>(find.byType(Image)).map((i) => i.image);
  expect(images, contains(AssetImage(who.asset(false))));
  expect(
    images.contains(const AssetImage(LumeiArt.asset)),
    role == PlayerRole.lumei,
  );
  for (final other in Partner.values.where((p) => p != who)) {
    expect(images, isNot(contains(AssetImage(other.asset(false)))));
  }
}
