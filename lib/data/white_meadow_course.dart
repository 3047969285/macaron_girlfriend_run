/// 《身骑白马》第九关「草原谷」：副歌 C 的末段奔驰，只有空中有两股反向草风。
abstract final class WhiteMeadowCourse {
  static const entry = 59;
  static const exit = 72;
  static const low = 170.0;
  static const divide = 304.0;
  static const high = 413.0;
  static const clearSections = [
    (15, 23),
    (43, 91),
    (114, 148),
    (170, 190),
    (215, 242),
  ];

  /// 返回空中位移的附加速率，不写回跑速；处于地面时这股风不参与模拟。
  static double crosswind(double column, double rise) {
    if (column < entry || column >= exit || rise < low || rise > high) return 0;
    return rise < divide ? 460 : -309;
  }

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [23, 38, 49, 89, 120, 141, 171, 198, 226, 253, 280, 294]) {
      grid[g][x] = 'K';
    }
    grid[g - 1].fillRange(6, 13, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(16, 22, 'D');
    grid[g][31] = 'E';
    grid[g - 5].fillRange(36, 43, '=');
    grid[g - 2].fillRange(53, 61, 'U');
    grid[g - 4].fillRange(68, 81, 'U');
    grid[g - 5][75] = 'H';
    grid[g - 5][72] = 'C';
    grid[g - 5][78] = 'C';
    grid[g - 6].fillRange(85, 91, 'X');
    grid[g - 4].fillRange(95, 101, 'I');
    grid[g - 3].fillRange(106, 110, 'X');
    grid[g - 3].fillRange(111, 113, 'O');
    grid[g - 3].fillRange(117, 122, 'U');
    grid[g][116] = 'G';
    grid[g - 5].fillRange(127, 137, 'U');
    grid[g - 6][134] = 'W';
    grid[g - 5].fillRange(145, 152, 'O');
    grid[g - 7][157] = 'A';
    grid[g - 6].fillRange(166, 175, 'X');
    grid[g - 2].fillRange(182, 190, 'U');
    grid[g - 3][185] = 'S';
    grid[g - 5].fillRange(196, 202, '=');
    grid[g][210] = 'T';
    grid[g - 5].fillRange(219, 229, 'U');
    grid[g - 6][223] = 'V';
    grid[g - 6].fillRange(233, 241, 'I');
    grid[g][246] = 'Y';
    grid[g - 5].fillRange(255, 263, 'X');
    grid[g - 5].fillRange(269, 278, 'O');
    grid[g - 2].fillRange(282, 289, 'U');

    for (final (x, width) in [
      (43, 2),
      (92, 1),
      (124, 1),
      (164, 2),
      (202, 1),
      (240, 1),
      (265, 2),
      (292, 1),
    ]) {
      grid[g + 1].fillRange(x, x + width, ' ');
      grid[g + 2].fillRange(x, x + width, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
