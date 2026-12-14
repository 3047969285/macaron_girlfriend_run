/// 《5点20AM》第十一关「二十分灯塔」：贴海巡廊和靠海岸的原陷阱 Boss。
abstract final class DawnFinaleCourse {
  static const towerColumn = 196;
  static const ledgeMarker = '+';
  static const deck = (from: 187, to: 193, rise: 5);
  static const clearSections = [
    (12, 24),
    (42, 54),
    (123, 141),
    (175, 216),
    (247, 264),
    (333, 348),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final k in [
      24,
      53,
      78,
      106,
      140,
      168,
      182,
      215,
      247,
      277,
      316,
      346,
      379,
    ]) {
      grid[g][k] = 'K';
    }
    grid[g - 1].fillRange(5, 13, ledgeMarker);
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(14, 20, 'D');
    grid[g][32] = 'E';
    grid[g - 5].fillRange(39, 48, '=');
    grid[g - 5].fillRange(57, 67, '=');
    grid[g - 4].fillRange(69, 75, ledgeMarker);
    grid[g - 5][72] = 'V';
    grid[g - 6][99] = 'G';
    grid[g - 5].fillRange(93, 102, '=');
    grid[g - 4].fillRange(110, 118, ledgeMarker);
    grid[g - 5].fillRange(124, 132, '=');
    grid[g - 2].fillRange(138, 145, ledgeMarker);
    grid[g - 3][143] = 'S';
    grid[g - 5].fillRange(154, 163, ledgeMarker);
    grid[g - 6][159] = 'M';
    grid[g - 7][165] = 'A';

    grid[g - 2].fillRange(177, 183, ledgeMarker);
    grid[g - 3].fillRange(182, 188, ledgeMarker);
    grid[g - 4].fillRange(deck.from, deck.to, ledgeMarker);
    grid[g - 5][190] = 'C';
    grid[g][184] = 'W';
    grid[g][towerColumn] = 'B';
    grid[g - 4].fillRange(202, 212, ledgeMarker);
    grid[g - 5][209] = 'H';

    grid[g - 5].fillRange(224, 233, '=');
    grid[g][235] = 'T';
    grid[g - 5].fillRange(251, 261, ledgeMarker);
    grid[g - 5].fillRange(266, 274, '=');
    grid[g - 5].fillRange(283, 300, '=');
    grid[g - 6][296] = 'Y';
    grid[g - 5].fillRange(304, 313, '=');
    grid[g - 5].fillRange(322, 328, '=');
    grid[g - 6][325] = 'J';
    grid[g - 5].fillRange(340, 348, ledgeMarker);
    grid[g - 5].fillRange(350, 357, '=');
    grid[g - 4].fillRange(361, 368, '=');
    grid[g - 2].fillRange(370, 377, ledgeMarker);

    for (final (start, width) in [
      (43, 2),
      (89, 1),
      (121, 2),
      (149, 1),
      (226, 1),
      (266, 2),
      (308, 1),
      (337, 2),
      (365, 1),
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
