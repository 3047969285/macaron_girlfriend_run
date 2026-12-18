import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

void main() {
  test('每首主线歌曲有三页回忆和一封回信，依次对应插画中的物件', () {
    const chapters = StoryChapter.chapters;
    const details = ['取照片', '白围巾', '车窗', '花架', '闹钟', '便利店'];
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
        expect(page.runes.length, inInclusiveRange(12, 55), reason: page);
        final sentences = RegExp('[。！？]').allMatches(page);
        expect(sentences.length, inInclusiveRange(1, 5), reason: page);
      }
      expect(chapter.replyPages, hasLength(2));
      expect(chapter.reply, allOf(contains('我'), contains('你')));
      for (final text in [chapter.title, ...chapter.pages, chapter.reply]) {
        expect(lines.add(text), isTrue, reason: text);
        expect(text, isNot(matches(RegExp(r'[:：;；\r]'))));
      }
    }
  });

  test('周年约会从遗失的合照出发，回信里的第二张照片在结尾回到相册', () {
    const chapters = StoryChapter.chapters;
    final opening = chapters.first.pages;
    expect(opening.first, allOf(contains('取照片那天'), contains('纸袋')));
    expect(
      opening[1],
      allOf(contains('上周你俩一起来的'), contains('照片上只有我'), contains('黄伞')),
    );
    expect(
      opening.last,
      allOf(
        contains('下班'),
        contains('第六首歌'),
        contains('电量只剩百分之十'),
        isNot(contains('糖星')),
      ),
    );
    expect(chapters.first.reply, contains('两张'));
    expect(
      chapters.last.reply,
      allOf(contains('两张合照'), contains('相册'), contains('对不起')),
    );
  });
}
