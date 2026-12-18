import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';

enum MemoryKind { encounter, neighbor, letter }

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
    if (world != 0 || level != 0 || page < 0) return null;
    if (page >= cards.length && (answer == null || page != cards.length)) {
      return null;
    }
    const encounter = ['bag', 'print', 'wait', 'echo'];
    final take = switch (kind) {
      MemoryKind.encounter => page < encounter.length ? encounter[page] : null,
      MemoryKind.neighbor when answer != null && page == cards.length =>
        answer ? 'song' : 'picture',
      MemoryKind.neighbor => cards[page].choice == null ? 'seat' : 'question',
      MemoryKind.letter => null,
    };
    if (take == null) return null;
    return 'audio/suyan/${role.name}_$take.mp3';
  }
}
