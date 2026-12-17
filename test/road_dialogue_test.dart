import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/memory_moment.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

void main() {
  test('主线每关有两张可独立阅读的短句卡，不复用正篇、信物和回信', () {
    final lines = <String>{};
    final narration = <String>{};
    for (var world = 0; world < SongProfile.songs.length; world++) {
      final chapter = StoryChapter.chapters[world];
      narration.addAll([...chapter.pages, chapter.reply]);
      for (var level = 0; level < GameConstants.levelsPerWorld; level++) {
        final story = LetterStory.forStage(world, level)!;
        narration.addAll([
          story.opening,
          story.discovery,
          story.ending,
          MemoryMoment.at(world, level).thought,
          StoryEcho.forStage(world, level)!,
        ]);
        final pair = RoadDialogue.forStage(world, level)!;
        for (final line in [pair.mine, pair.yours]) {
          final scene = '$world-$level $line';
          expect(line.runes.length, inInclusiveRange(10, 21), reason: scene);
          expect(line, matches(RegExp(r'^[^“「\s][^\s]*[。！？]$')), reason: scene);
          expect(lines.add(line), isTrue, reason: scene);
        }
      }
    }
    expect(lines, hasLength(SongProfile.storyLevels * 2));
    expect(lines.intersection(narration), isEmpty);
  });

  test('首尾两人一起唱跑调的歌，老街上又听出了车站敲玻璃的习惯', () {
    final first = RoadDialogue.forStage(0, 0)!;
    final last = RoadDialogue.forStage(5, 10)!;
    expect(first.mine, contains('跑调'));
    expect(first.yours, contains('这么唱'));
    expect(last.mine, contains('唱不准'));
    expect(last.yours, contains('再陪我唱一遍'));
    expect(RoadDialogue.forStage(2, 0)!.mine, contains('敲玻璃'));
    expect(RoadDialogue.forStage(2, 0)!.yours, contains('第二下总是轻'));
    expect(RoadDialogue.forStage(5, 2)!.yours, contains('第二下那么轻'));
  });

  test('额外地图、歌曲深处和非法编号没有主线对白', () {
    for (var world = 0; world < GameConstants.worldCount; world++) {
      expect(RoadDialogue.forStage(world, -1), isNull);
      expect(
        RoadDialogue.forStage(world, GameConstants.depthLevelIndex),
        isNull,
      );
      if (world >= SongProfile.songs.length) {
        expect(RoadDialogue.forStage(world, 0), isNull);
      }
    }
    expect(RoadDialogue.forStage(-1, 0), isNull);
    expect(RoadDialogue.forStage(GameConstants.worldCount, 0), isNull);
    expect(RoadDialogue.forStage(0, 999), isNull);
  });
}
