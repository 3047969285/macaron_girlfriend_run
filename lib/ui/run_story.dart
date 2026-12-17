import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/memory_moment.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/partner_story.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

/// 每一局独立推进。重生沿用同一份进度，越过触发区后在下一个落脚点开场。
class RunStory {
  RunStory(
    this.world,
    this.level, {
    this.previous,
    this.firstChoice,
    PlayerRole role = PlayerRole.lumei,
    bool recognized = false,
  }) : _partner = PartnerStory(
         Partner.of(role),
         world,
         level,
         firstChoice: firstChoice,
         previous: previous,
         recognized: recognized,
       );

  final PartnerStory _partner;
  bool get shouldUnveil => _partner.shouldUnveil;

  final int world, level;
  final bool? previous, firstChoice;
  late final _chapter = StoryChapter.chapters[world];
  late final _story = LetterStory.forStage(world, level)!;
  late final _choice = MemoryChoice.at(world, level);
  bool _met = false;
  bool _visited = false;
  bool _sealed = false;
  bool heard = false;

  double? get nextMark {
    if (!_met) {
      if (_choice != null) return .22 + level * .01;
      return level == GameConstants.levelsPerWorld - 1
          ? .26
          : .37 + (level % 3) * .035;
    }
    if (!_visited && _choice != null) return .68;
    return null;
  }

  MemorySequence? take({required bool won, required bool caught}) {
    if (!_met) {
      _met = true;
      return MemorySequence(
        world,
        level,
        MemoryKind.encounter,
        _encounter(caught),
      );
    }
    if (!_visited && _choice != null) {
      _visited = true;
      return MemorySequence(world, level, MemoryKind.neighbor, [
        ...SideStory.onRoad(world, level),
        if (caught && !heard) _whisper(),
        RunCard('我', _choice.prompt, choice: _choice, portrait: _partner.face),
      ]);
    }
    if (won && !_sealed && level == GameConstants.levelsPerWorld - 1) {
      _sealed = true;
      return MemorySequence(world, level, MemoryKind.letter, _letter(caught));
    }
    return null;
  }

  List<RunCard> _encounter(bool caught) {
    final scene = MemoryMoment.at(world, level);
    final pair = RoadDialogue.forStage(world, level)!;
    final before = MemoryChoice.at(world, level - 1);
    return [
      RunCard(
        '我',
        level == 0 ? _chapter.pages.first : _story.opening,
        inspect: scene.action,
      ),
      if (previous != null && before != null)
        RunCard('后来', before.pick(previous!).trace),
      if (level == 0) ...[
        RunCard('那一天', _chapter.pages[1], illustration: 1),
        RunCard('现在', _chapter.pages[2], illustration: 2),
      ] else
        RunCard('我', _story.discovery),
      RunCard('记得', scene.thought),
      ..._partner.meet(),
      if (caught) _whisper(),
      RunCard('我', pair.mine, portrait: _partner.face),
      RunCard(_partner.face.speaker, pair.yours, portrait: _partner.face),
    ];
  }

  RunCard _whisper() {
    heard = true;
    return RunCard('纸鸟捎来的话', StoryEcho.forStage(world, level)!);
  }

  List<RunCard> _letter(bool caught) {
    final split = _chapter.reply.indexOf('。', 18);
    final last = world == StoryChapter.chapters.length - 1;
    return [
      if (caught && !heard) _whisper(),
      if (last && firstChoice != null)
        RunCard(
          _partner.face.speaker,
          firstChoice!
              ? '还记得你录给我的那句歌吗？我把它设成了闹钟。每天早上，你唱第一句，我唱第二句。'
              : '你寄来的那张原照，我一直放在这里。你看，右边留得刚刚好，够我挨着你站。',
          portrait: _partner.face,
        ),
      if (last)
        const RunCard(
          '我',
          '你又要往镜头外面跑。我抓住你的袖子，把相机交给了纸鸟。这次，谁都不许松手。',
          inspect: '按下快门',
        ),
      RunCard('我', _story.ending, illustration: 0),
      if (last) _partner.epilogue,
      RunCard('你的回信', _chapter.reply.substring(0, split + 1), illustration: 1),
      RunCard('你的回信', _chapter.reply.substring(split + 1), illustration: 2),
    ];
  }
}
