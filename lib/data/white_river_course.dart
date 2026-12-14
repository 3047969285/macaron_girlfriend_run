/// 《身骑白马》第五关「云驹河流」。间奏的流水连接渡口与浅滩。
abstract final class WhiteRiverCourse {
  static const boat = (start: 58, end: 64, dock: 79);
  static const clearSections = [(19, 24), (40, 99), (130, 149), (175, 186)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [18, 37, 49, 98, 123, 148, 174, 201, 218]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(6, 14, 'U');
    grid[g - 3][9] = 'N';
    grid[g - 2].fillRange(19, 24, 'D');
    grid[g][32] = 'E';
    grid[g - 4].fillRange(44, 49, 'X');
    grid[g - 2].fillRange(boat.start, boat.end, '~');
    grid[g - 5].fillRange(85, 92, 'U');
    grid[g - 6][91] = 'H';
    for (final x in [86, 89]) {
      grid[g - 6][x] = 'C';
    }
    grid[g - 3].fillRange(103, 107, 'X');
    grid[g - 3].fillRange(108, 110, 'O');
    grid[g - 3].fillRange(114, 118, 'U');
    grid[g][107] = 'G';
    grid[g - 4].fillRange(127, 131, 'U');
    grid[g - 5][130] = 'W';
    grid[g - 2].fillRange(136, 144, 'U');
    grid[g - 3][140] = 'S';
    grid[g - 6][155] = 'A';
    grid[g - 5].fillRange(157, 164, 'I');
    grid[g - 6].fillRange(167, 172, 'O');
    grid[g][177] = 'T';
    grid[g - 2].fillRange(182, 186, 'U');

    grid[g - 4].fillRange(186, 195, 'U');
    grid[g - 5][188] = 'V';
    grid[g][197] = 'Y';
    grid[g - 5].fillRange(200, 205, 'O');

    grid[g - 6].fillRange(205, 211, 'I');
    grid[g - 1].fillRange(212, 219, 'U');
    for (final (x, n) in [(42, 2), (95, 2), (120, 1), (161, 2)]) {
      for (final row in [g + 1, g + 2]) {
        grid[row].fillRange(x, x + n, ' ');
      }
      grid[g - 4][x] = 'C';
    }
    for (var x = 4; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
