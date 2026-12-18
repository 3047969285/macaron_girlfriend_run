import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

const _motifs = {
  PlayerRole.boyfriend: ('两杯奶茶', '信'),
  PlayerRole.girlfriend: ('店员', '花瓣'),
  PlayerRole.lumei: ('百分之十', '手机'),
};

void main() {
  test('原照和录音决定揭面时如何认出对方，一周后再遇改约有不同回应', _callbacks);
  test('从每一首歌的第一张卡到最后的回信都沿用本局两人的经历', _chapters);
  test('每关调查信物都会想起本局角色自己的经历，六首歌里有各自的告白', _memories);
  test('所有选择的即时回答和下关的回忆都对应当时的角色和方向', _decisions);
  test('揭面前的选择不剧透姓名，旧进度没有做过的选择不会补写', _oldSave);
  test('每位恋人回应最初的约定，最后一步决定各自的四种合照', _endings);
}

List<RunCard> _read(RunStory story) =>
    story.take(won: false, caught: false)!.cards;

void _memories() {
  final seen = <String>{};
  for (final role in PlayerRole.values) {
    final memories = <String>[];
    for (var w = 0; w < SongProfile.songs.length; w++) {
      for (var l = 0; l < GameConstants.levelsPerWorld; l++) {
        final cards = _read(RunStory(w, l, role: role, recognized: true));
        final line = cards.singleWhere((c) => c.speaker == '记得').text;
        expect(line.runes.length, inInclusiveRange(12, 54));
        expect(seen.add(line), isTrue, reason: line);
        memories.add(line);
        final who = Partner.of(role);
        for (final other in Partner.values.where((v) => v != who)) {
          expect(line, isNot(contains(other.nickname)));
        }
      }
    }
    expect(memories.first, contains(_motifs[role]!.$1));
    expect(memories.join(), contains('恋语花散'));
    expect(memories.last, contains(_motifs[role]!.$2));
  }
  expect(seen, hasLength(SongProfile.storyLevels * PlayerRole.values.length));
}

void _decisions() {
  final replies = <String>{};
  final echoes = <String>{};
  for (final role in PlayerRole.values) {
    for (var world = 0; world < SongProfile.songs.length; world++) {
      for (final fork in [0, 4, 8]) {
        final story = RunStory(world, fork, role: role, recognized: true);
        _read(story);
        final card = _read(story).last;
        expect(
          card.portrait?.who,
          (world == 0 && fork == 0) || (world == 5 && fork < 8)
              ? null
              : Partner.of(role),
        );
        for (final branch in [false, true]) {
          final path = card.choice!.pick(branch);
          expect(replies.add(path.answer), isTrue, reason: path.answer);
          expect(echoes.add(path.trace), isTrue, reason: path.trace);
          final next = RunStory(
            world,
            fork + 1,
            role: role,
            previous: branch,
            recognized: true,
          );
          final trace = _read(next).singleWhere((c) => c.speaker == '后来');
          expect(trace.text, path.trace);
        }
      }
    }
  }
  expect(replies, hasLength(108));
  expect(echoes, hasLength(108));
}

void _oldSave() {
  for (final who in Partner.values) {
    final choice = MemoryChoice.at(0, 0, who: who)!;
    for (final path in [choice.first, choice.second]) {
      expect(path.answer, isNot(contains(who.nickname)));
      expect(path.trace, isNot(contains(who.nickname)));
    }
    expect(MemoryChoice.at(-1, 0, who: who), isNull);
    expect(MemoryChoice.at(6, 0, who: who), isNull);
    expect(MemoryChoice.at(0, 1, who: who), isNull);
  }
  for (final role in PlayerRole.values) {
    final scene = _read(RunStory(2, 5, role: role));
    expect(scene.any((card) => card.speaker == '后来'), isFalse);
  }
}

void _endings() {
  final endings = <String>{};
  final promises = <String>{};
  final shutters = <String>{};
  for (final role in PlayerRole.values) {
    for (final first in [true, false, null]) {
      for (final last in [true, false]) {
        final story = RunStory(
          5,
          10,
          role: role,
          firstChoice: first,
          previous: last,
          recognized: true,
        );
        _read(story);
        final mail = story.take(won: true, caught: false)!.cards;
        if (first != null) {
          expect(mail.first.text, contains(first ? '闹钟' : '原照'));
          promises.add(mail.first.text);
        }
        shutters.add(mail.singleWhere((c) => c.inspect == '按下快门').text);
        final lastShot = mail.singleWhere(
          (c) => c.portrait?.pose == PartnerPose.together,
        );
        expect(lastShot.portrait!.who, Partner.of(role));
        expect(lastShot.text.contains('明年'), first == null);
        endings.add(lastShot.text);
      }
    }
  }
  expect(promises, hasLength(6));
  expect(shutters, hasLength(3));
  expect(endings, hasLength(15));
}

void _chapters() {
  final written = <String>{};
  for (final role in PlayerRole.values) {
    for (var w = 0; w < SongProfile.songs.length; w++) {
      final chapter = StoryChapter.forPartner(w, Partner.of(role));
      final first = _read(RunStory(w, 0, role: role, recognized: true));
      expect(first.take(3).map((card) => card.text), chapter.pages);
      for (final page in chapter.pages) {
        expect(page.runes.length, inInclusiveRange(12, 55), reason: page);
        if (w > 0 || page == chapter.pages.last) {
          expect(written.add(page), isTrue, reason: page);
        }
      }
      final last = RunStory(
        w,
        GameConstants.levelsPerWorld - 1,
        role: role,
        recognized: true,
      );
      _read(last);
      final letter = last.take(won: true, caught: false)!.cards;
      final reply = letter.where((c) => c.speaker == '你的回信');
      expect(reply.map((c) => c.text).join(), chapter.reply);
      expect(chapter.replyPages, hasLength(2));
      for (final page in chapter.replyPages) {
        expect(page.runes.length, inInclusiveRange(8, 55), reason: page);
      }
      expect(written.add(chapter.reply), isTrue, reason: chapter.reply);
    }
  }
  // 取照片的前两幕相同。从主角的第三页起，三段感情各有下文。
  expect(written, hasLength(66));
}

void _callbacks() {
  final after = <String>{};
  for (final role in PlayerRole.values) {
    for (final song in [true, false]) {
      final first = RunStory(0, song ? 6 : 5, role: role, firstChoice: song);
      final reveal = _read(
        first,
      ).singleWhere((c) => c.portrait?.pose == PartnerPose.unveil);
      expect(reveal.text, matches(song ? RegExp('哼|歌|拍子') : RegExp('照片|手机')));
    }
    final last = RunStory(5, 10, role: role, recognized: true);
    _read(last);
    final c = last.take(won: true, caught: false)!.cards.last;
    expect(c.speaker, '一周后');
    expect(c.text.runes.length, lessThanOrEqualTo(55));
    expect(after.add(c.text), isTrue);
  }
}
