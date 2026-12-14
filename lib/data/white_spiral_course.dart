/// 《身骑白马》第六关「长鞭螺旋」：主歌 B 绕着鞭杆折返上升。
abstract final class WhiteSpiralCourse {
  /// 依次右、左、右；活台之间以完整普通跳连接。
  static const treads = [(53, 59, 1), (59, 65, 4), (53, 59, 7), (61, 70, 9)];
  static const clearSections = [
    (17, 23),
    (41, 93),
    (101, 146),
    (151, 168),
    (185, 218),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [19, 40, 49, 94, 117, 145, 172, 198, 226, 240]) {
      grid[g][x] = 'K';
    }
    grid[g - 1].fillRange(7, 13, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(18, 23, 'D');
    grid[g][31] = 'E';
    grid[g - 5].fillRange(41, 47, 'O');
    for (final (left, right, rise) in treads) {
      grid[g - rise].fillRange(left, right, 'U');
    }
    grid[g - 10][66] = 'H';
    grid[g - 10][64] = 'C';
    grid[g - 10][68] = 'C';
    grid[g - 6].fillRange(73, 81, '=');
    grid[g - 5].fillRange(82, 88, 'O');
    grid[g - 4].fillRange(93, 99, 'I');
    grid[g - 3].fillRange(106, 110, 'X');
    grid[g - 3].fillRange(111, 113, 'O');
    grid[g - 3].fillRange(117, 122, 'U');
    grid[g][107] = 'G';
    grid[g - 6].fillRange(127, 134, 'X');
    grid[g - 4].fillRange(136, 144, 'U');
    grid[g - 5][140] = 'W';
    grid[g - 3][143] = 'S';
    grid[g - 2].fillRange(143, 147, 'U');
    grid[g - 6][155] = 'A';
    grid[g - 5].fillRange(162, 170, 'O');
    grid[g - 6].fillRange(174, 180, 'I');
    grid[g][182] = 'T';
    grid[g - 2].fillRange(188, 194, 'U');
    grid[g - 4].fillRange(192, 202, 'U');
    grid[g - 5][196] = 'V';
    grid[g][209] = 'Y';
    grid[g - 6].fillRange(215, 221, 'X');
    grid[g - 5].fillRange(227, 234, 'U');
    grid[g - 1].fillRange(237, 244, 'U');
    for (final (x, width) in [
      (44, 2),
      (124, 1),
      (166, 2),
      (220, 2),
      (236, 1),
    ]) {
      grid[g + 1].fillRange(x, x + width, ' ');
      grid[g + 2].fillRange(x, x + width, ' ');
    }
    for (var x = 4; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
