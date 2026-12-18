import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/last_bus.dart';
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
    this.role = PlayerRole.lumei,
    bool recognized = false,
  }) : _partner = PartnerStory(
         Partner.of(role),
         world,
         level,
         firstChoice: firstChoice,
         previous: previous,
         recognized: recognized,
       );

  final PlayerRole role;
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

  late final replaying =
      lastRead == path && (_partner.recognized || !_partner.shouldUnveil);
  bool get shouldUnveil => !replaying && _partner.shouldUnveil;

  late bool _met = replaying;
  bool get canConverse => _met && !replaying;
  bool _visited = false;
  late bool _sealed = replaying;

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

  // 进关即可取得下一幕的准确录音路径。预取不会推进进度或提前选择答案。
  late final _meeting = MemorySequence(
    world,
    level,
    MemoryKind.encounter,
    _encounter(),
    runner: role,
  );
  late final _visit = MemorySequence(world, level, MemoryKind.neighbor, [
    if (!replaying) ...SideStory.onRoad(world, level),
    RunCard('我', _choice!.prompt, choice: _choice, portrait: _partner.face),
  ], runner: role);
  late final _closing = MemorySequence(
    world,
    level,
    MemoryKind.letter,
    _letter(),
    runner: role,
  );

  MemorySequence? get upcoming {
    if (!_met) return _meeting;
    if (!_visited && _choice != null) return _visit;
    if (!_sealed && _last) return _closing;
    return null;
  }

  MemorySequence? take({required bool won}) {
    final sequence = upcoming;
    switch (sequence?.kind) {
      case MemoryKind.encounter:
        _met = true;
      case MemoryKind.neighbor:
        _visited = true;
      case MemoryKind.letter:
        if (!won) return null;
        _sealed = true;
      case null:
        return null;
    }
    return sequence;
  }

  List<RunCard> _encounter() {
    final scene = MemoryMoment.at(world, level, who: _partner.who);
    if (level == 0) {
      // 首张相片的题字和已有配音一起翻出，所有玩家都能读到。
      return [
        RunCard(
          world == 5 ? '今晚 · 取照片前' : '我',
          _chapter.pages.first,
          inspect: scene.action,
        ),
        RunCard('那一天', _chapter.pages[1], illustration: 1),
        RunCard('记得', scene.thought, illustration: 2),
        if (world == 0)
          RunCard('照片背后', StoryEcho.forStage(world, level)!, illustration: 2),
        if (shouldUnveil) ..._partner.meet(),
      ];
    }
    final before = MemoryChoice.at(world, level - 1, who: _partner.who);
    final trace = previous == null ? null : before?.pick(previous!).trace;
    final conversation = _partner.meet();
    return [
      RunCard(
        '我',
        '${_story.opening}${_story.discovery}',
        inspect: scene.action,
        image: switch ((world, level)) {
          (5, 1) => MemoryPrint.umbrella,
          (5, 3) => MemoryPrint.fold,
          (5, 5) => MemoryPrint.firstFrame,
          (5, 6) => MemoryPrint.burst,
          (5, 7) => MemoryPrint.departure,
          _ => null,
        },
      ),
      if (trace != null) RunCard('后来', trace),
      if (_finale && shouldUnveil) ...conversation,
      if (_finale) ...LastBus.unfold(_partner.who),
      RunCard('记得', scene.thought, image: _afterInspection),
      if (!_finale || !shouldUnveil) ...conversation,
    ];
  }

  MemoryPrint? get _afterInspection => switch ((world, level)) {
    (5, 3) => MemoryPrint.openTicket,
    (5, 5 || 6) => MemoryPrint.firstFrame,
    (5, 7) => MemoryPrint.umbrella,
    _ => null,
  };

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
        image: MemoryPrint.stepCloser,
      ),
    RunCard(
      '我',
      _story.ending,
      illustration: 0,
      image: _finale ? MemoryPrint.portrait : null,
    ),
    if (!_finale) LastBus.clue(world, _partner.who),
    if (_finale) _partner.epilogue,
    for (final (i, page) in _chapter.replyPages.indexed)
      RunCard('你的回信', page, illustration: i + 1),
    if (_finale) RunCard('一周后', _nextFriday),
  ];

  // 又一次改约。把上周没说出口的话，落在这一周具体做的事上。
  String get _nextFriday => _partner.who.line((
    lady: '五点半，她先说会晚一点，又问穿哪件。我回，“白的。我等你到了，再叫他们做第二杯。”',
    man: '五点四十，他说得晚半小时。排练室里，我把早就收好的舞鞋又穿上了。还够跳两遍。',
    otter: '六点不到，小蓝打来电话。“今天得晚半小时。你先吃。”我说，“行。你那碗，我让老板晚点下。”',
  ));
}
