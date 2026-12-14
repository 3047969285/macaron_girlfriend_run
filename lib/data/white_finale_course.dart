/// 《身骑白马》第十一关「白马城堡」：从雪后马厩归家，以原冲刺首领守住中庭。
abstract final class WhiteFinaleCourse {
  static const bossColumn = 169;
  static const tread = '|';
  static const saddle = (left: 154, right: 163, spring: 161, rise: 2);
  static const clearSections = [
    (13, 25),
    (58, 81),
    (101, 126),
    (147, 188),
    (207, 229),
    (257, 275),
    (300, 322),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final k in [24, 47, 85, 113, 151, 186, 211, 244, 274, 299, 331]) {
      grid[g][k] = 'K';
    }
    grid[g - 1].fillRange(7, 13, tread);
    grid[g - 2][10] = 'N';
    grid[g - 2].fillRange(14, 20, 'D');
    grid[g][32] = 'E';
    grid[g - 5].fillRange(37, 44, '=');
    grid[g - 5].fillRange(55, 64, '=');
    grid[g - 6][59] = 'G';
    grid[g - 5].fillRange(70, 79, tread);
    grid[g - 6][75] = 'V';
    grid[g - 5].fillRange(91, 99, '=');
    grid[g - 6][95] = 'A';
    grid[g - 5].fillRange(104, 113, tread);
    grid[g - 6][108] = 'M';
    grid[g - 4].fillRange(130, 140, '=');

    grid[g + 1 - saddle.rise].fillRange(saddle.left, saddle.right, tread);
    grid[g - saddle.rise][saddle.spring] = 'S';
    grid[g][157] = 'W';
    grid[g][bossColumn] = 'B';

    grid[g - 5].fillRange(190, 200, tread);
    grid[g - 6][195] = 'H';
    grid[g][193] = 'T';
    grid[g - 5].fillRange(221, 229, tread);
    grid[g - 5].fillRange(238, 248, '=');
    grid[g - 6][244] = 'Y';
    grid[g - 5].fillRange(254, 263, '=');
    grid[g - 6][256] = 'J';
    grid[g - 5].fillRange(270, 280, tread);
    grid[g - 5].fillRange(283, 290, '=');
    grid[g - 6][286] = 'L';
    grid[g - 5].fillRange(306, 315, tread);
    grid[g - 3].fillRange(321, 329, tread);

    for (final (start, width) in [
      (41, 2),
      (66, 1),
      (101, 2),
      (141, 1),
      (202, 1),
      (233, 2),
      (267, 1),
      (294, 2),
      (328, 1),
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
