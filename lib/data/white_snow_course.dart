/// 《身骑白马》第十关「踏雪之巅」：借雪隼落在雪铃上铺开冰桥。
abstract final class WhiteSnowCourse {
  static const falconColumn = 70;
  static const bellLeft = 65.5;
  static const bellRight = 70.65;
  static const falconRise = 5;
  static const marker = ']';
  static const clearSections = [
    (12, 24),
    (49, 96),
    (101, 129),
    (152, 161),
    (178, 200),
    (224, 241),
    (271, 283),
    (309, 320),
  ];

  static bool onBell(double x) => x >= bellLeft && x <= bellRight;

  static bool hitsBell(double x, double lock) => onBell(x) && onBell(lock);

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final k in [24, 43, 87, 112, 146, 172, 201, 228, 256, 289, 311]) {
      grid[g][k] = 'K';
    }
    grid[g - 1].fillRange(6, 13, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(14, 20, 'D');
    grid[g][32] = 'E';
    grid[g - 5].fillRange(45, 51, '=');
    grid[g - 2].fillRange(54, 67, 'U');
    grid[g - 4].fillRange(66, 73, 'U');
    grid[g - falconRise][falconColumn] = 'A';
    grid[g - 5].fillRange(73, 85, marker);
    grid[g - 5].fillRange(85, 94, 'U');
    grid[g - 6][89] = 'H';
    grid[g - 6][91] = 'C';
    grid[g - 3].fillRange(98, 102, 'X');
    grid[g - 3].fillRange(103, 107, 'O');
    grid[g - 3].fillRange(109, 114, 'U');
    grid[g - 6].fillRange(118, 127, 'U');
    grid[g - 7][123] = 'W';
    grid[g][136] = 'G';
    grid[g - 6].fillRange(143, 149, 'X');
    grid[g - 5].fillRange(152, 163, 'U');
    grid[g - 2].fillRange(165, 173, 'U');
    grid[g - 3][170] = 'S';
    grid[g - 6].fillRange(176, 184, 'I');
    grid[g][193] = 'T';
    grid[g - 6].fillRange(213, 222, 'I');
    grid[g - 5].fillRange(226, 239, 'U');
    grid[g - 6][232] = 'V';
    grid[g][251] = 'Y';
    grid[g - 6].fillRange(256, 266, '=');
    grid[g - 7][261] = 'J';
    grid[g - 6].fillRange(269, 276, 'X');
    grid[g - 5].fillRange(279, 285, 'O');
    grid[g - 6].fillRange(294, 301, '=');
    grid[g - 7][300] = 'L';
    grid[g - 2].fillRange(309, 316, 'U');

    for (final (start, width) in [
      (41, 1),
      (94, 2),
      (128, 1),
      (166, 1),
      (183, 2),
      (216, 1),
      (245, 1),
      (274, 2),
      (305, 1),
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
