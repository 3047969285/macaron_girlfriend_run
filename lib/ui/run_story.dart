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
  late final _chapter = StoryChapter.forPartner(world, _partner.who);
  late final _story = LetterStory.forStage(world, level)!;
  late final _choice = MemoryChoice.at(world, level, who: _partner.who);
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
    final scene = MemoryMoment.at(world, level, who: _partner.who);
    final pair = RoadDialogue.forStage(world, level)!;
    final before = MemoryChoice.at(world, level - 1, who: _partner.who);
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
      if (last && firstChoice != null) _partner.anniversary(firstChoice!),
      if (last)
        RunCard(
          '我',
          _partner.who.line((
            lady: '你习惯地伸手去接相机。我把它交给纸鸟，把你的手放回我手里。这一次，数到二就拍。',
            man: '你往镜头外退了一步。我把花瓣放回你的掌心，拉着你站到光里。纸鸟，准备好了吗？',
            otter: '你又要去垫脚了。我把两块糖收好，让纸鸟拿着相机。靠过来呀，我的肩膀给你。',
          )),
          inspect: '按下快门',
        ),
      RunCard('我', _story.ending, illustration: 0),
      if (last) _partner.epilogue,
      RunCard('你的回信', _chapter.reply.substring(0, split + 1), illustration: 1),
      RunCard('你的回信', _chapter.reply.substring(split + 1), illustration: 2),
    ];
  }
}
