/// 《5点20AM》第四关「日出跳台」：副歌升起，沿温室的向日镜点亮晨光。
abstract final class DawnSunCourse {
  /// 列坐标与镜线离地高度；中间一面必须把跳跃按得更久。
  static const mirrors = [(60, 112.0), (77, 216.0), (93, 141.0)];
  static const mirrorHalfWidth = 61.0;
  static const completionSeconds = 3.0;

  /// 玻璃花房保留真实跳弧，其余场地仍可用常规场景填充。
  static const clearSections = [
    (12, 19),
    (40, 101),
    (131, 154),
    (208, 219),
    (229, 250),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [20, 36, 50, 100, 127, 149, 179, 202, 231, 253]) {
      grid[g][x] = 'K';
    }

    // 进街经过早餐棚，下方可以蹲，棚上另有选拿的种子。
    grid[g - 2].fillRange(6, 12, 'U');
    grid[g - 3][10] = 'N';
    grid[g - 2].fillRange(13, 18, 'D');
    grid[g][29] = 'E';
    grid[g - 5].fillRange(33, 38, '=');

    // 玻璃长廊的取光是跳跃选择。跑道一直贯通，三面镜线不触发伤害。
    grid[g - 6].fillRange(64, 71, '=');
    grid[g - 7].fillRange(80, 86, 'X');
    grid[g - 6].fillRange(97, 101, '=');
    grid[g - 4][103] = 'H';
    grid[g - 3].fillRange(106, 111, 'X');
    grid[g - 3].fillRange(112, 116, 'U');
    grid[g - 3].fillRange(118, 121, 'O');

    // 花园田垄与访客：地面跑、台间跳，以及热气球投影下的上下穿行。
    grid[g][123] = 'G';
    grid[g - 4].fillRange(133, 138, 'U');
    grid[g - 1].fillRange(140, 145, 'U');
    grid[g - 2].fillRange(147, 152, 'U');
    grid[g - 3][149] = 'W';
    grid[g][159] = 'A';
    grid[g - 5].fillRange(165, 173, 'X');
    grid[g - 2].fillRange(172, 177, 'U');
    grid[g - 3][174] = 'S';
    grid[g - 2].fillRange(187, 191, 'U');
    grid[g][195] = 'T';
    grid[g - 6].fillRange(209, 217, 'I');
    grid[g - 6].fillRange(218, 221, '=');
    grid[g - 4].fillRange(220, 226, 'U');
    grid[g - 5][223] = 'V';
    grid[g][238] = 'R';
    grid[g - 5].fillRange(244, 249, '=');
    grid[g - 2].fillRange(250, 258, 'U');

    for (final (left, width) in [
      (43, 2),
      (135, 1),
      (183, 2),
      (215, 2),
      (250, 1),
    ]) {
      grid[g + 1].fillRange(left, left + width, ' ');
      grid[g + 2].fillRange(left, left + width, ' ');
      grid[g - 3][left] = 'C';
    }
    for (final x in [
      5,
      8,
      13,
      16,
      19,
      24,
      34,
      37,
      40,
      46,
      51,
      55,
      64,
      68,
      72,
      82,
      86,
      96,
      102,
      106,
      110,
      114,
      118,
      129,
      132,
      139,
      143,
      147,
      155,
      162,
      167,
      171,
      176,
      181,
      187,
      191,
      197,
      200,
      205,
      210,
      219,
      224,
      227,
      233,
      243,
      246,
      255,
      260,
      262,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
