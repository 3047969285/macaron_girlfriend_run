import 'dart:math' as math;

import 'package:macaron_girlfriend_run/ui/letter_story.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/side_story.dart';
import 'package:macaron_girlfriend_run/ui/story_echo.dart';

/// 一局内只向前读。每组的第一张由跑动触发，后面的卡片按阅读时间接上。
class RunStory {
  RunStory(this.world, this.level, LetterStory story) {
    _add(0, '我', story.opening);
    _add(.35, '我', story.discovery);
    if (story.memory case final text?) _add(.20, '那一天', text);
    if (RoadDialogue.forStage(world, level) case final pair?) {
      _add(.28, '我', pair.mine, part: 1, parts: 2);
      _add(.28, '你', pair.yours, part: 2, parts: 2, answer: true);
    }
    for (final card in SideStory.onRoad(world, level)) {
      _script.add((at: .52, card: card));
    }
    _add(.82, '我', story.ending);
    if (StoryEcho.forStage(world, level) case final text?) {
      _echo = RunCard(
        world: world,
        level: level,
        speaker: '来信',
        text: text,
        answer: true,
      );
    }
  }

  final int world, level;
  final _script = <({double at, RunCard card})>[];
  final _read = <RunCard>[];
  RunCard? _echo;
  int _next = 0;
  bool _caught = false;
  bool _heard = false;
  bool _found = false;
  double _furthest = 0;
  double? _elapsed;
  bool _visible = false;
  double _age = 0;

  bool get hasRead => _read.isNotEmpty;
  List<RunCard> get history => List.unmodifiable(_read);

  /// 速通时从没读完的一组开头接着读，避免一进回看就只见回答。
  int get resumeIndex {
    if (_read.isEmpty || _next == _script.length) return 0;
    final last = _read.last;
    return last.part == last.parts ? _read.length : _read.length - last.part;
  }

  /// 过关时补上跑得太快而没读完的卡片，没接到的私信仍然保密。
  List<RunCard> complete({required bool caught}) {
    final cards = [..._read, for (final beat in _script.skip(_next)) beat.card];
    if (caught && !_heard && _echo != null) {
      // 保留暂停回看里的顺序。冲线时还没拆的信放在当前一组读完后。
      var at = math.max(1, _read.length);
      final last = cards[at - 1];
      at += last.parts - last.part;
      cards.insert(at, _echo!);
    }
    return cards;
  }

  void _add(
    double at,
    String speaker,
    String text, {
    int part = 1,
    int parts = 1,
    bool answer = false,
  }) {
    final card = RunCard(
      world: world,
      level: level,
      text: text,
      speaker: speaker,
      answer: answer,
      part: part,
      parts: parts,
    );
    _script.add((at: at, card: card));
  }

  RunCard? read({
    required double elapsed,
    required bool visible,
    required double fraction,
    required bool found,
    required bool caught,
    required bool bossAlive,
  }) {
    if (_visible && visible && _elapsed != null) {
      _age += math.max(0, elapsed - _elapsed!);
    }
    _visible = visible;
    _elapsed = elapsed;
    _furthest = math.max(_furthest, fraction);
    _found |= found || caught;
    _caught |= caught;
    if (!visible) return null;
    if (_read.isEmpty) return _show(_script[_next++].card);

    final last = _read.last;
    // 一问一答和连续三幕之间不插入可选私信。
    if (_caught &&
        !_heard &&
        _echo != null &&
        last.part == last.parts &&
        _age >= 2.4) {
      _heard = true;
      return _show(_echo!);
    }
    final duration = _next == 1 && last == _script.first.card
        ? 4.0
        : (last.text.runes.length * .16 + .48).clamp(2.65, 3.9);
    if (_age < duration) return last;
    if (_next == _script.length) return null;
    if (_next == _script.length - 1 && bossAlive) return null;
    final beat = _script[_next];
    final earlyDiscovery = _next == 1 && _found;
    if (!earlyDiscovery && _furthest < beat.at) return null;
    if (_next == 1 && _age < 4.4 && last == _script.first.card) return null;
    _next++;
    return _show(beat.card);
  }

  RunCard _show(RunCard card) {
    _age = 0;
    _read.add(card);
    return card;
  }
}
