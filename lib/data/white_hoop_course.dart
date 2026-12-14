/// 《身骑白马》第八关「追风环」：桥段里绕一道风轮，右上弧接回归路。
abstract final class WhiteHoopCourse {
  static const deck = (left: 58, right: 64, rise: 2);
  static const rim = (left: 73, right: 84, rise: 7);
  static const horizontal = 8.0;
  static const vertical = 3.0;
  static const clearSections = [
    (15, 23),
    (48, 88),
    (117, 140),
    (160, 176),
    (207, 244),
    (247, 270),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [19, 39, 52, 94, 121, 148, 178, 205, 231, 253, 271]) {
      grid[g][x] = 'K';
    }
    grid[g - 1].fillRange(6, 14, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(16, 22, 'D');
    grid[g][31] = 'E';
    grid[g - 5].fillRange(39, 45, 'I');
    grid[g + 1 - deck.rise].fillRange(deck.left, deck.right, 'k');
    grid[g + 1 - rim.rise].fillRange(rim.left, rim.right, 'U');
    grid[g - rim.rise][78] = 'H';
    grid[g - rim.rise][76] = 'C';
    grid[g - rim.rise][81] = 'C';

    grid[g - 2].fillRange(91, 99, 'I');
    grid[g - 3].fillRange(107, 111, 'X');
    grid[g - 3].fillRange(112, 114, 'O');
    grid[g - 3].fillRange(118, 123, 'U');
    grid[g][117] = 'G';
    grid[g - 4].fillRange(129, 136, 'U');
    grid[g - 5][134] = 'W';
    grid[g - 2].fillRange(142, 148, 'U');
    grid[g - 3][145] = 'S';
    grid[g - 7][155] = 'A';
    grid[g - 4].fillRange(160, 169, 'O');
    grid[g - 5].fillRange(180, 189, '=');
    grid[g][199] = 'T';
    grid[g - 5].fillRange(209, 220, 'U');
    grid[g - 6][215] = 'V';
    grid[g - 6].fillRange(225, 232, 'X');
    grid[g][234] = 'Y';
    grid[g - 5].fillRange(244, 251, 'X');
    grid[g - 5].fillRange(256, 263, 'I');
    grid[g - 4].fillRange(270, 276, 'O');

    for (final (x, length) in [
      (43, 2),
      (100, 1),
      (168, 2),
      (194, 1),
      (242, 2),
      (265, 1),
    ]) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
