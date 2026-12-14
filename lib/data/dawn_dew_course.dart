/// 《5点20AM》第五关「第一缕光」：间奏转暖，侧身越过一段低花架。
abstract final class DawnDewCourse {
  static const canopy = (start: 62, end: 68);
  static const overlook = (start: 65, end: 77);
  static const clearSections = [(13, 21), (43, 96), (125, 145), (151, 180), (208, 226)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [22, 42, 53, 93, 126, 154, 179, 207, 232, 268]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(6, 13, 'U');
    grid[g - 3][9] = 'N';
    grid[g][31] = 'E';
    // 从阶台翻上花架可取心；下方连续六片垂叶要求蹲过。
    grid[g - 1].fillRange(48, 53, 'U');
    grid[g - 3].fillRange(56, 61, 'X');
    grid[g - 3].fillRange(62, 67, 'U');
    grid[g - 3].fillRange(68, 70, 'O');
    grid[g - 4].fillRange(overlook.start, overlook.end, 'U');
    grid[g - 2].fillRange(canopy.start, canopy.end, 'D');
    grid[g][65] = 'C';
    grid[g - 5][73] = 'H';
    for (final x in [70, 72, 74, 76]) {
      grid[g - 5][x] = 'C';
    }
    grid[g - 2].fillRange(80, 88, 'U');
    grid[g - 5].fillRange(93, 99, '=');
    grid[g][103] = 'A';
    grid[g - 2].fillRange(111, 115, 'U');
    grid[g - 3][113] = 'S';
    grid[g - 6].fillRange(129, 136, 'X');
    grid[g - 4].fillRange(138, 144, 'U');
    grid[g - 5][140] = 'W';
    grid[g][149] = 'G';
    grid[g - 1].fillRange(160, 166, 'U');
    grid[g - 5].fillRange(170, 178, '=');
    grid[g][185] = 'T';
    grid[g - 6].fillRange(193, 200, 'X');
    grid[g - 4].fillRange(211, 222, 'U');
    grid[g - 5][216] = 'V';
    grid[g][228] = 'R';
    grid[g - 2].fillRange(239, 248, 'U');
    grid[g - 4].fillRange(254, 260, 'O');
    grid[g - 6].fillRange(269, 277, '=');
    for (final (x, n) in [
      (39, 1),
      (95, 2),
      (119, 2),
      (174, 2),
      (204, 1),
      (250, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        grid[row].fillRange(x, x + n, ' ');
      }
      grid[g - 3][x] = 'C';
    }
    for (var x = 4; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
