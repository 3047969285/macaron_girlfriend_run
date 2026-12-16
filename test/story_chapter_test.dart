import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

void main() {
  test('每首主线歌曲有三页开场和一封回信，依次对应插画中的物件', () {
    const chapters = StoryChapter.chapters;
    const details = ['合照', '白围巾', '车窗', '花架', '闹钟', '便利店'];
    expect(chapters, hasLength(SongProfile.songs.length));
    expect(chapters, hasLength(details.length));
    final titles = <String>{};
    final lines = <String>{};
    for (final (world, chapter) in chapters.indexed) {
      expect(titles.add(chapter.title), isTrue);
      expect(chapter.title.runes.length, inInclusiveRange(1, 8));
      expect(chapter.pages, hasLength(3));
      expect(chapter.pages.first, contains(details[world]));
      for (final page in chapter.pages) {
        expect(page.runes.length, inInclusiveRange(35, 58), reason: page);
        final sentences = RegExp('[。！？]').allMatches(page);
        expect(sentences.length, inInclusiveRange(2, 3), reason: page);
        expect(page, contains('我'));
      }
      expect(chapter.reply.runes.length, inInclusiveRange(60, 88));
      expect(chapter.reply, allOf(contains('我'), contains('你')));
      for (final text in [chapter.title, ...chapter.pages, chapter.reply]) {
        expect(lines.add(text), isTrue, reason: text);
        expect(text, isNot(matches(RegExp(r'[:：;；\r\n]'))));
      }
    }
  });

  test('周年约会从遗失的合照出发，回信里的第二张照片在结尾回到相册', () {
    const chapters = StoryChapter.chapters;
    final opening = chapters.first.pages;
    expect(opening.first, contains('恋爱一周年'));
    expect(
      opening[1],
      allOf(contains('六颗马卡龙'), contains('纸鸟'), contains('六首歌')),
    );
    expect(opening.last, contains('黄伞'));
    expect(chapters.first.reply, contains('两张'));
    expect(chapters.last.reply, allOf(contains('两张合照'), contains('相册')));
  });
}
