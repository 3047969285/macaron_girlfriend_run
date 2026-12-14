/// 《5点20AM》第六关「早班高堤」：主歌 B 的通勤节奏，落脚节奏决定走法。
abstract final class DawnDikeCourse {
  static const first = 61;
  static const middle = 63;
  static const second = 65;
  static const shore = 67;
  static const clearSections = [
    (13, 19),
    (43, 95),
    (103, 151),
    (194, 222),
    (224, 270),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [21, 36, 52, 76, 106, 133, 158, 187, 215, 244, 269, 289]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(7, 13, 'U');
    grid[g - 3][9] = 'N';
    grid[g - 2].fillRange(14, 19, 'D');
    grid[g][16] = 'C';
    grid[g][29] = 'E';
    grid[g - 5].fillRange(34, 39, 'O');
    grid[g - 4].fillRange(44, 49, 'O');
    // 不动的中墩给两次短按落脚，也能在槽边长按越过两条槽。
    grid[g][middle] = 'H';
    grid[g - 6].fillRange(71, 78, 'U');
    grid[g - 4].fillRange(82, 87, 'I');
    grid[g - 4].fillRange(92, 100, 'U');
    grid[g - 3].fillRange(108, 112, 'X');
    grid[g - 3].fillRange(113, 118, 'U');
    grid[g - 3].fillRange(119, 121, 'O');
    grid[g - 6].fillRange(126, 134, 'X');
    grid[g - 4].fillRange(138, 145, 'U');
    grid[g - 5][143] = 'W';
    grid[g][149] = 'G';
    grid[g - 1].fillRange(161, 169, 'U');
    grid[g - 5].fillRange(175, 182, 'I');
    grid[g - 2].fillRange(188, 195, 'U');
    grid[g - 3][190] = 'S';
    grid[g - 6].fillRange(197, 204, '=');
    grid[g][208] = 'T';
    grid[g - 4].fillRange(216, 225, 'U');
    grid[g - 5][219] = 'V';
    grid[g][237] = 'R';
    grid[g - 5].fillRange(244, 252, 'O');
    grid[g - 6].fillRange(258, 266, 'X');
    grid[g - 1].fillRange(274, 280, 'U');
    grid[g - 6].fillRange(283, 293, 'I');
    for (final (x, length) in [
      (first, 2),
      (second, 2),
      (155, 1),
      (201, 2),
      (253, 1),
      (284, 2),
    ]) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
