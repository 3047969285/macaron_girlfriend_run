import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/story_chapter.dart';

enum MemoryKind { encounter, neighbor, letter }

/// 用原文的 UTF-16 码元定位预录音轨，翻页、重玩和分支不会改变文件名。
String lineRecording(String folder, String speaker, String line) {
  var id = 0;
  for (final unit in line.codeUnits) {
    id = (id * 65599 + unit) & 0x7fffffff;
  }
  final key = id.toRadixString(16).padLeft(8, '0');
  return 'audio/$folder/${speaker}_$key.mp3';
}

enum MemoryPrint {
  fold,
  map,
  timetable,
  pharmacy,
  watch,
  openTicket,
  firstFrame,
  burst,
  departure,
  umbrella,
  stepCloser,
  portrait,
}

/// 一幕里的物件、对话或选择。调查和选择都需要玩家明确操作。
class RunCard {
  const RunCard(
    this.speaker,
    this.text, {
    this.inspect,
    this.choice,
    this.illustration,
    this.portrait,
    this.image,
  });

  final String speaker;
  final String text;
  final String? inspect;
  final MemoryChoice? choice;
  final int? illustration;
  final PartnerFrame? portrait;
  final MemoryPrint? image;
}

class MemorySequence {
  const MemorySequence(
    this.world,
    this.level,
    this.kind,
    this.cards, {
    this.runner = PlayerRole.lumei,
  });
  final PlayerRole runner;
  final int world;
  final int level;
  final MemoryKind kind;
  final List<RunCard> cards;

  /// 重玩可能只出现选择页，答复也会在选择后才追加，不能按固定页码选声。
  String? recording(PlayerRole role, int page, bool? answer) {
    if (world < 0 ||
        world >= StoryChapter.chapters.length ||
        level < 0 ||
        level >= GameConstants.levelsPerWorld ||
        page < 0 ||
        page > cards.length ||
        cards.isEmpty) {
      return null;
    }
    final reply = page == cards.length;
    final card = reply ? cards.last : cards[page];
    if (reply && (answer == null || card.choice == null)) return null;

    if (world != 0 || level != 0) {
      final line = reply ? card.choice!.pick(answer!).answer : card.text;
      final shared = kind == MemoryKind.neighbor && card.choice == null;
      return lineRecording('story', shared ? 'side' : role.name, line);
    }
    // 保留《素颜》第一关原有的分角色录音。
    const encounter = ['bag', 'print', 'wait', 'echo'];
    final take = switch (kind) {
      MemoryKind.encounter => page < encounter.length ? encounter[page] : null,
      MemoryKind.neighbor when reply => answer! ? 'song' : 'picture',
      MemoryKind.neighbor => card.choice == null ? 'seat' : 'question',
      MemoryKind.letter => null,
    };
    if (take == null) return null;
    return 'audio/suyan/${role.name}_$take.mp3';
  }
}
