/// 《5点20AM》第九关「金色沙堡」：副歌 C，普通屋顶和砸开的堡内路线。
abstract final class DawnSandCourse {
  static const roof = (left: 63, right: 73, rise: 8);
  static const chamberRise = 4;
  static const clearSections = [
    (13, 21),
    (40, 90),
    (124, 157),
    (187, 226),
    (266, 293),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      24,
      38,
      48,
      88,
      115,
      144,
      174,
      198,
      225,
      250,
      275,
      302,
      330,
      347,
    ]) {
      grid[g][x] = 'K';
    }
    grid[g - 1].fillRange(6, 13, 'U');
    grid[g - 2][9] = 'N';
    grid[g - 2].fillRange(14, 19, 'D');
    grid[g][31] = 'E';
    grid[g - 5].fillRange(35, 41, '=');
    grid[g - 2].fillRange(48, 55, 'U');
    grid[g - 4].fillRange(55, 61, 'U');
    grid[g + 1 - roof.rise].fillRange(roof.left, roof.right, 'l');
    grid[g + 1 - chamberRise].fillRange(roof.left - 1, roof.right + 1, '=');
    for (var y = g + 1 - roof.rise; y < g + 1 - chamberRise; y++) {
      grid[y][roof.left - 1] = '=';
      grid[y][roof.right] = '=';
    }
    grid[g - chamberRise][67] = 'H';
    grid[g - chamberRise][66] = 'C';
    grid[g - chamberRise][69] = 'C';
    grid[g - roof.rise][71] = 'C';
    grid[g - 10].fillRange(69, 73, 'U');
    grid[g - 11][71] = 'W';

    grid[g - 5].fillRange(82, 88, 'X');
    grid[g - 4].fillRange(94, 101, 'I');
    grid[g - 3].fillRange(103, 107, 'X');
    grid[g - 3].fillRange(108, 113, 'U');
    grid[g - 3].fillRange(114, 116, 'O');
    grid[g][118] = 'G';
    grid[g - 2].fillRange(122, 129, 'U');
    grid[g - 8].fillRange(129, 139, 'I');
    grid[g - 7].fillRange(139, 145, 'U');
    grid[g - 6].fillRange(147, 156, 'X');
    grid[g - 7][159] = 'A';
    grid[g - 5].fillRange(165, 168, '=');
    grid[g - 4].fillRange(181, 189, '=');
    grid[g - 2].fillRange(197, 204, 'U');
    grid[g - 3][200] = 'S';
    grid[g][221] = 'T';
    grid[g - 5].fillRange(219, 230, 'U');
    grid[g - 6][225] = 'V';
    grid[g - 5].fillRange(237, 245, 'X');
    grid[g][250] = 'R';
    grid[g - 5].fillRange(263, 270, 'U');
    grid[g - 4].fillRange(278, 286, '=');
    grid[g - 6].fillRange(292, 301, 'I');
    grid[g - 6].fillRange(312, 321, 'X');
    grid[g - 2].fillRange(331, 339, 'O');
    grid[g - 1].fillRange(341, 348, 'U');

    for (final (x, width) in [
      (43, 2),
      (126, 2),
      (169, 2),
      (267, 2),
      (299, 1),
      (333, 1),
    ]) {
      grid[g + 1].fillRange(x, x + width, ' ');
      grid[g + 2].fillRange(x, x + width, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
