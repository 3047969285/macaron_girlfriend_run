/// 《身骑白马》第七关「银蹄高台」：副歌 B 用上下交接把纵跳送到高台。
abstract final class WhiteSilverCourse {
  static const first = (left: 56, right: 64, rise: 2);
  static const next = (left: 64, right: 73, rise: 5);
  static const ledge = (left: 73, right: 83, rise: 9);
  static const clearSections = [
    (16, 24),
    (42, 88),
    (125, 146),
    (155, 172),
    (181, 214),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [18, 36, 52, 86, 111, 137, 162, 188, 211, 239, 251]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(6, 13, 'U');
    grid[g - 3][9] = 'N';
    grid[g - 2].fillRange(18, 23, 'D');
    grid[g][29] = 'E';
    grid[g - 5].fillRange(36, 42, 'X');
    grid[g + 1 - first.rise].fillRange(first.left, first.right, 'i');
    grid[g + 1 - next.rise].fillRange(next.left, next.right, 'i');
    grid[g + 1 - ledge.rise].fillRange(ledge.left, ledge.right, 'U');
    grid[g - ledge.rise][78] = 'H';
    grid[g - ledge.rise][81] = 'C';
    grid[g - 6].fillRange(91, 97, 'I');
    grid[g - 3].fillRange(105, 109, 'X');
    grid[g - 3].fillRange(110, 112, 'O');
    grid[g - 3].fillRange(116, 122, 'U');
    grid[g][116] = 'G';
    grid[g - 5].fillRange(129, 136, 'O');
    grid[g - 4].fillRange(143, 149, 'U');
    grid[g - 5][145] = 'W';
    grid[g - 2].fillRange(153, 159, 'U');
    grid[g - 3][156] = 'S';
    grid[g - 7][157] = 'A';
    grid[g - 5].fillRange(171, 178, 'I');
    grid[g - 6].fillRange(182, 188, 'X');
    grid[g][198] = 'T';
    grid[g - 4].fillRange(201, 210, 'U');
    grid[g - 5][205] = 'V';
    grid[g - 5].fillRange(216, 223, 'I');
    grid[g][225] = 'Y';
    grid[g - 5].fillRange(230, 237, 'X');
    grid[g - 2].fillRange(241, 248, 'U');
    grid[g - 5].fillRange(249, 256, 'O');
    for (final (x, n) in [
      (43, 2),
      (101, 1),
      (123, 1),
      (167, 2),
      (190, 1),
      (236, 2),
      (250, 1),
    ]) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
