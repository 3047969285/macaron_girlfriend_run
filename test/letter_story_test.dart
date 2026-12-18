import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_names.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';

void main() {
  test('六首歌每关有独立的开场、发现与回信，短屏文案不换行', () {
    final lines = <String>{};
    for (var world = 0; world < SongProfile.songs.length; world++) {
      for (var level = 0; level < GameConstants.levelsPerWorld; level++) {
        final stage = LevelNames.of(world, level);
        final story = LetterStory.forStage(world, level);
        expect(story, isNotNull, reason: stage);
        for (final (line, limit) in [
          (story!.opening, 23),
          (story.discovery, 23),
          (story.ending, 31),
        ]) {
          final reason = '$stage · $line';
          expect(line.runes.length, inInclusiveRange(1, limit), reason: reason);
          expect(line, isNot(matches(RegExp(r'\s'))), reason: reason);
          expect(lines.add(line), isTrue, reason: reason);
        }
      }
    }
    expect(lines, hasLength(SongProfile.storyLevels * 3));
  });

  test('歌曲深处、旧地图和越界编号不回放其他关的信', () {
    for (var world = 0; world < GameConstants.worldCount; world++) {
      expect(LetterStory.forStage(world, -1), isNull);
      expect(
        LetterStory.forStage(world, GameConstants.depthLevelIndex),
        isNull,
      );
      if (world < SongProfile.songs.length) continue;
      for (var level = 0; level < GameConstants.levelsPerWorld; level++) {
        expect(LetterStory.forStage(world, level), isNull);
      }
    }
    expect(LetterStory.forStage(-1, 0), isNull);
    expect(LetterStory.forStage(GameConstants.worldCount, 0), isNull);
    expect(LetterStory.forStage(0, 999), isNull);
  });

  test('六点半的约定，从单人照到两个人都没看镜头的合照', () {
    final first = LetterStory.forStage(0, 0)!;
    final bay = LetterStory.forStage(0, 1)!;
    final last = LetterStory.forStage(5, 10)!;
    expect(first.opening, contains('六点半'));
    expect(first.discovery, contains('单人照'));
    expect(first.ending, contains(LevelNames.of(0, 1)));
    expect(bay.opening, contains('倒影'));
    expect(bay.discovery, contains('背面'));
    expect(last.discovery, contains('我听着'));
    expect(last.ending, allOf(contains('没看镜头'), contains('合照')));
  });
}
