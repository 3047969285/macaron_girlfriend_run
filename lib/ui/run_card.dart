import 'package:macaron_girlfriend_run/ui/memory_choice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';

enum MemoryKind { encounter, neighbor, letter }

/// 一幕里的物件、对话或选择。调查和选择都需要玩家明确操作。
class RunCard {
  const RunCard(
    this.speaker,
    this.text, {
    this.inspect,
    this.choice,
    this.illustration,
    this.portrait,
  });

  final String speaker;
  final String text;
  final String? inspect;
  final MemoryChoice? choice;
  final int? illustration;
  final PartnerFrame? portrait;
}

class MemorySequence {
  const MemorySequence(this.world, this.level, this.kind, this.cards);
  final int world;
  final int level;
  final MemoryKind kind;
  final List<RunCard> cards;
}
