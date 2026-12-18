import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/memory_moment.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/partner_story.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

/// 每次落脚只讲一个场景。同一条路通关后，再跑只留能改变后文的选择。
class RunStory {
  RunStory(
    this.world,
    this.level, {
    this.previous,
    this.firstChoice,
    this.lastRead,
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
  final int world, level;
  final bool? previous, firstChoice;
  final int? lastRead;
  late final _chapter = StoryChapter.forPartner(world, _partner.who);
  late final _story = LetterStory.forStage(world, level)!;
  late final _choice = MemoryChoice.at(world, level, who: _partner.who);
  bool get _last => level == GameConstants.levelsPerWorld - 1;
  bool get _finale => _last && world == StoryChapter.chapters.length - 1;

  // 前一个岔路决定日常对白。第一关的选择还改变初遇、揭面和最终合照。
  int get path {
    int code(bool? answer) => answer == null
        ? 0
        : answer
        ? 2
        : 1;
    final affected = _partner.dependsOnFirstChoice || _finale;
    return code(previous) + (affected ? 3 * code(firstChoice) : 0);
  }

  late final _replay =
      lastRead == path && (_partner.recognized || !_partner.shouldUnveil);
  bool get shouldUnveil => !_replay && _partner.shouldUnveil;

  late bool _met = _replay;
  bool _visited = false;
  late bool _sealed = _replay;
  bool heard = false;

  double? get nextMark {
    if (!_met) {
      if (_choice != null) return .22 + level * .01;
      if (_last) return .26;
      if (_partner.firstAppearance || shouldUnveil) return .49;
      return .37 + (level % 3) * .035;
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
        if (!_replay) ...SideStory.onRoad(world, level),
        RunCard('我', _choice.prompt, choice: _choice, portrait: _partner.face),
      ]);
    }
    if (won && !_sealed && _last) {
      _sealed = true;
      return MemorySequence(world, level, MemoryKind.letter, _letter());
    }
    return null;
  }

  List<RunCard> _encounter(bool caught) {
    final scene = MemoryMoment.at(world, level, who: _partner.who);
    if (level == 0) {
      // 主动跳起来接住第一张合照，才会在相纸背面读到额外的题字。
      heard = world == 0 && caught;
      return [
        RunCard('我', _chapter.pages.first, inspect: scene.action),
        RunCard('那一天', _chapter.pages[1], illustration: 1),
        RunCard('记得', scene.thought, illustration: 2),
        if (heard)
          RunCard('照片背后', StoryEcho.forStage(world, level)!, illustration: 2),
        if (shouldUnveil) ..._partner.meet(),
      ];
    }
    final before = MemoryChoice.at(world, level - 1, who: _partner.who);
    final trace = previous == null ? null : before?.pick(previous!).trace;
    final conversation = _partner.meet();
    // 收到的纸条只占一个空拍。已有对白时让它留在关底的明信片上。
    heard = caught && conversation.isEmpty;
    return [
      RunCard(
        '我',
        '${_story.opening}${_story.discovery}',
        inspect: scene.action,
      ),
      if (trace != null) RunCard('后来', trace),
      RunCard('记得', scene.thought),
      ...conversation,
      if (heard) RunCard('纸鸟捎来的话', StoryEcho.forStage(world, level)!),
    ];
  }

  List<RunCard> _letter() => [
    if (_finale && firstChoice != null) _partner.anniversary(firstChoice!),
    if (_finale)
      RunCard(
        '我',
        _partner.who.line((
          lady: '你习惯地伸手来接相机。我把它交给老板，牵住你的手。这次只数到二，好吗？',
          man: '你又要往镜头外退。我把落花塞回你的掌心，牵你站到我身边。就在这儿，别动。',
          otter: '你还在找垫脚的小凳子。我往下蹲了蹲。快过来，这样就一样高了。',
        )),
        inspect: '按下快门',
      ),
    RunCard('我', _story.ending, illustration: 0),
    if (_finale) _partner.epilogue,
    for (final (i, page) in _chapter.replyPages.indexed)
      RunCard('你的回信', page, illustration: i + 1),
    if (_finale) RunCard('一周后', _nextFriday),
  ];

  // 又一次改约。把上周没说出口的话，落在这一周具体做的事上。
  String get _nextFriday => _partner.who.line((
    lady: '她发来两件衬衣的照片。这次我回，“白的。上次你穿白的，我都没好意思多看。”',
    man: '排练又拖堂了。五点四十，我先给他打了电话。他说，“那正好，教我上回没学会的那一步。”',
    otter: '六点不到，小蓝打来电话。“今天得晚半小时。你先吃。”我说，“行。你那碗，我让老板晚点下。”',
  ));
}
