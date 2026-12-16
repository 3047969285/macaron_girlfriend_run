import 'dart:math' as math;

/// 关内与回看使用相同的中文折行规则。留半个字的余量给标点和字距。
double storyLineWidth(String text, double available, double characterWidth) {
  if (available <= 0 || characterWidth <= 0) return 0;
  final count = text.runes.length;
  final lines = (count * characterWidth / available).ceil();
  if (lines <= 1) return available;
  final units = (count / lines).ceil() + .55;
  return math.min(available, units * characterWidth);
}

/// 同一张故事卡供跑动、暂停和结算阅读，插画由所在关卡决定。
class RunCard {
  const RunCard({
    required this.speaker,
    required this.text,
    required this.world,
    required this.level,
    this.answer = false,
    this.part = 1,
    this.parts = 1,
  });

  final String speaker;
  final String text;
  final int world;
  final int level;
  final bool answer;
  final int part;
  final int parts;
}
