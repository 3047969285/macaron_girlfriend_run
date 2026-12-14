/// Lost 副歌 A「雾中塔楼」。路过石门，或借悬空风柱登塔。
abstract final class FogTower {
  static const shaft = (76, 83);
  static const deck = (84, 96);
  static const towerRise = 9;
  static const clear = [
    (24, 39),
    (64, 107),
    (110, 138),
    (148, 164),
    (186, 199),
    (170, 181),
    (222, 246),
    (255, 266),
  ];
  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      16,
      30,
      51,
      66,
      107,
      119,
      140,
      162,
      184,
      211,
      242,
      257,
      273,
      291,
    ]) {
      grid[g][x] = 'K';
    }
    for (final (x, k) in [
      (25, 'J'),
      (57, 'G'),
      (116, 'Y'),
      (157, 'R'),
      (193, 'L'),
      (237, 'T'),
      (269, 'Y'),
    ]) {
      grid[g][x] = k;
    }
    for (final (x, n) in [
      (37, 2),
      (68, 1),
      (98, 2),
      (141, 2),
      (178, 2),
      (217, 1),
      (259, 2),
      (287, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        grid[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (8, 3, 3, 'O'),
      (13, 3, 3, 'U'),
      (18, 3, 4, 'X'),
      (34, 2, 3, 'U'),
      (42, 4, 4, 'O'),
      (47, 1, 4, 'X'),
      (60, 4, 5, 'U'),
      (72, 2, 10, 'U'),
      (deck.$1, towerRise, deck.$2 - deck.$1, 'U'),
      (96, 6, 4, 'U'),
      (101, 4, 5, 'X'),
      (127, 2, 5, 'D'),
      (146, 2, 4, 'U'),
      (154, 5, 4, 'O'),
      (165, 1, 5, 'X'),
      (172, 4, 5, 'U'),
      (183, 1, 4, 'U'),
      (200, 2, 5, 'U'),
      (207, 4, 5, 'X'),
      (220, 2, 5, 'U'),
      (229, 4, 4, 'X'),
      (250, 1, 5, 'O'),
      (264, 4, 5, 'U'),
      (276, 2, 5, 'X'),
      (289, 2, 6, 'U'),
    ]) {
      grid[g - y].fillRange(x, x + n, k);
    }
    grid[g - 7][76] = 'w';
    grid[g - 4][20] = 'S';
    grid[g - 2][48] = 'N';
    grid[g - towerRise - 1][90] = 'H';
    grid[g - 3][202] = 'W';
    grid[g - 5][266] = 'V';
    for (var x = 6; x < grid.first.length - 4; x += 3) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
