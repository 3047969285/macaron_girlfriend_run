/// 《谁》的第二关「问号喷泉」。首关让双塔相望，这里让人先走过
/// 错开的喷泉，再回身接住它。俯冲的巡鸟既能预判躲开，也能远处截住。
class ReflectionFountain {
  ReflectionFountain._();

  static const heartColumn = 29;
  static const springColumn = 34;
  static const lookoutColumn = 65;
  static const enemies = [(73, 'A'), (96, 'T'), (168, 'R')];
  static const clearSections = [(24, 43), (61, 78), (91, 102), (145, 156)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [18, 44, 61, 83, 103, 124, 141, 158, 181]) {
      grid[g][x] = 'K';
    }
    for (final (x, marker) in enemies) {
      grid[g][x] = marker;
    }

    // 向前走过低处，再从右侧跳回水台，借喷泉反向登上错开的珍珠看台。
    // 奖励台超过一次地面跳跃的高度，但直行的玩家一直有地面可以走。
    grid[g - 2].fillRange(springColumn, springColumn + 6, 'U');
    grid[g - 4][springColumn] = 'S';
    grid[g - 6].fillRange(heartColumn - 2, heartColumn + 3, 'U');
    grid[g - 7][heartColumn] = 'H';
    for (final (x, rise) in [(27, 8), (28, 9), (29, 9), (30, 9), (31, 8)]) {
      grid[g - rise][x] = 'C';
    }

    // 窗下蹲行，过了柱廊再选择在矮台截住俯冲的巡鸟，或者留在地面
    // 跑出它的预警落点。两条路线不需要换玩法，也不会强制捡到道具。
    grid[g - 2].fillRange(53, 57, 'D');
    grid[g - 3][55] = 'N';
    grid[g].fillRange(64, 69, 'U');
    grid[g - 2][lookoutColumn] = 'W';

    // 暗处的喷泉侍从会留下黏泥；越过之后可以在地面跑，
    // 也可以跳上低檐，再接歌曲 O→X→U 的节拍挑选落点。
    grid[g - 2].fillRange(87, 93, 'U');
    grid[g - 3].fillRange(104, 106, 'O');
    grid[g - 3].fillRange(109, 112, 'X');
    grid[g - 3].fillRange(114, 117, 'U');
    grid[g - 2].fillRange(146, 151, 'U');
    grid[g - 3][148] = 'V';
    grid[g - 5].fillRange(151, 156, 'U');

    // 结尾单向岔台保留两条干路；不能靠一个大跳跳过所有危险区。
    grid[g - 2].fillRange(174, 177, 'X');
    for (final (x, length) in [(128, 2), (177, 1)]) {
      for (var i = x; i < x + length; i++) {
        grid[g + 1][i] = ' ';
        grid[g + 2][i] = ' ';
        grid[g - 2][i] = 'C';
      }
    }

    for (final x in [
      6,
      9,
      13,
      16,
      21,
      25,
      31,
      36,
      40,
      46,
      50,
      54,
      56,
      58,
      62,
      70,
      80,
      85,
      89,
      92,
      100,
      105,
      108,
      112,
      118,
      121,
      125,
      132,
      136,
      143,
      149,
      153,
      160,
      163,
      172,
      182,
      185,
      188,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
