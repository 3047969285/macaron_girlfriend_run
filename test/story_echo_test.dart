import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

void main() {
  test('每关对应独立的回忆，不重复任何一关的正篇', () {
    final echoes = <String>{};
    final narration = <String>{};
    for (var world = 0; world < SongProfile.songs.length; world++) {
      for (var level = 0; level < GameConstants.levelsPerWorld; level++) {
        final story = LetterStory.forStage(world, level)!;
        narration.addAll([story.opening, story.discovery, story.ending]);
        final line = StoryEcho.forStage(world, level);
        final scene = '$world-$level $line';
        expect(line, isNotNull, reason: scene);
        expect(line!.runes.length, inInclusiveRange(10, 22), reason: scene);
        expect(line, matches(RegExp(r'^[^。！？\s]+[。！？]$')), reason: scene);
        expect(echoes.add(line), isTrue, reason: scene);
      }
    }
    expect(echoes, hasLength(SongProfile.storyLevels));
    expect(echoes.intersection(narration), isEmpty);
  });

  test('开场在歌里相约，重逢时回答花架下的合照之约', () {
    final first = StoryEcho.forStage(0, 0);
    final last = StoryEcho.forStage(
      SongProfile.songs.length - 1,
      GameConstants.levelsPerWorld - 1,
    );
    expect(first, allOf(contains('恋爱一周年'), contains('六首歌我都找齐了')));
    expect(last, contains('合照'));
  });

  test('白马线上的平安夜与第二张照片相互补全', () {
    const world = 1;
    const level = 4;
    final photo = LyricWorld.snapshotIndex(world, level);
    expect(LyricWorld.snapshots[photo], contains('车窗上画了棵树'));
    expect(StoryEcho.forStage(world, level), contains('补了颗星'));
  });

  test('越界、旧世界和歌曲深处没有额外回忆', () {
    for (var world = 0; world < GameConstants.worldCount; world++) {
      expect(StoryEcho.forStage(world, -1), isNull);
      expect(StoryEcho.forStage(world, GameConstants.depthLevelIndex), isNull);
      if (world >= SongProfile.songs.length) {
        expect(StoryEcho.forStage(world, 0), isNull);
      }
    }
    expect(StoryEcho.forStage(-1, 0), isNull);
    expect(StoryEcho.forStage(GameConstants.worldCount, 0), isNull);
    expect(StoryEcho.forStage(0, 999), isNull);
  });
}
