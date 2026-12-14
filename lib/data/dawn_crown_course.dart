/// 《5点20AM》第十关「黎明之巅」：去右侧登台，沿日轮刻度逆向跳回。
abstract final class DawnCrownCourse {
  static const ledge = (left: 61, right: 69, rise: 6);
  static const marker = ')';
  static const clearSections = [
    (12, 24),
    (45, 88),
    (94, 121),
    (139, 167),
    (190, 211),
    (230, 258),
    (273, 293),
    (339, 369),
  ];

  static bool supports(double vx, bool alreadyStanding) =>
      alreadyStanding || vx < -22;

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final k in [24, 46, 88, 114, 142, 175, 211, 246, 275, 304, 330, 370]) {
      grid[g][k] = 'K';
    }
    grid[g - 1].fillRange(5, 13, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(14, 20, 'D');
    grid[g][32] = 'E';
    grid[g - 5].fillRange(36, 44, '=');
    grid[g - 2].fillRange(53, 64, 'U');
    grid[g - 3].fillRange(69, 80, '=');
    grid[g + 1 - ledge.rise].fillRange(ledge.left, ledge.right, marker);
    grid[g - ledge.rise][67] = 'H';
    grid[g - ledge.rise][66] = 'C';
    grid[g - 3].fillRange(96, 100, 'X');
    grid[g - 3].fillRange(101, 106, 'U');
    grid[g - 3].fillRange(107, 112, 'O');
    grid[g - 7].fillRange(108, 117, '=');
    grid[g][131] = 'G';
    grid[g - 5].fillRange(147, 160, 'U');
    grid[g - 6][154] = 'W';
    grid[g - 6].fillRange(165, 173, 'I');
    grid[g - 7][182] = 'A';
    grid[g - 2].fillRange(198, 206, 'U');
    grid[g - 3][201] = 'S';
    grid[g - 6].fillRange(216, 225, '=');
    grid[g][225] = 'T';
    grid[g - 5].fillRange(235, 246, 'U');
    grid[g - 6][238] = 'V';
    grid[g - 5].fillRange(249, 255, 'X');
    grid[g - 5].fillRange(270, 278, 'O');
    grid[g - 4].fillRange(284, 293, 'U');
    grid[g - 5].fillRange(296, 303, '=');
    grid[g - 6][300] = 'J';
    grid[g - 7][340] = 'L';
    grid[g][260] = 'Y';
    grid[g - 7].fillRange(304, 311, 'I');
    grid[g - 5].fillRange(318, 324, 'O');
    grid[g - 6].fillRange(337, 343, '=');
    grid[g - 5].fillRange(348, 354, 'X');
    grid[g - 2].fillRange(359, 366, 'U');

    for (final (start, width) in [
      (42, 1),
      (91, 2),
      (121, 1),
      (176, 2),
      (209, 1),
      (265, 2),
      (326, 1),
      (368, 1),
    ]) {
      for (final row in [g + 1, g + 2]) {
        grid[row].fillRange(start, start + width, ' ');
      }
    }
    for (var x = 4; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
