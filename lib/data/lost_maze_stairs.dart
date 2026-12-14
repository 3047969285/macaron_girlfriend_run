/// 《Lost》副歌 B「迷宫高台」。踩过石梯守卫，松开它压住的逐级折梯。
abstract final class LostMazeStairs {
  static const sentry = 79;
  static const shoe = (left: 74, right: 83, rise: 2);
  static const folds = [
    (left: 83, right: 87, rise: 4),
    (left: 89, right: 93, rise: 6),
    (left: 95, right: 99, rise: 8),
    (left: 101, right: 106, rise: 10),
  ];
  static const clear = [
    (20, 35),
    (53, 69),
    (70, 119),
    (132, 150),
    (155, 184),
    (206, 225),
    (245, 262),
    (316, 332),
  ];

  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      17,
      34,
      56,
      66,
      73,
      113,
      135,
      158,
      182,
      208,
      229,
      261,
      277,
      308,
      338,
      345,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (24, 'R'),
      (61, 'T'),
      (124, 'J'),
      (165, 'Y'),
      (195, 'G'),
      (233, 'A'),
      (282, 'L'),
      (318, 'T'),
      (335, 'Y'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (36, 2),
      (48, 2),
      (69, 1),
      (91, 2),
      (106, 2),
      (133, 2),
      (154, 1),
      (178, 2),
      (202, 2),
      (221, 1),
      (241, 2),
      (268, 2),
      (291, 2),
      (299, 1),
      (327, 2),
      (351, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (7, 3, 3, 'O'),
      (12, 3, 3, 'U'),
      (17, 3, 3, 'X'),
      (20, 5, 4, '='),
      (30, 1, 4, 'O'),
      (40, 4, 4, 'X'),
      (52, 6, 5, 'U'),
      (65, 1, 3, 'X'),
      (shoe.left, shoe.rise - 1, shoe.right - shoe.left, 'U'),
      (107, 8, 5, 'U'),
      (114, 5, 5, 'X'),
      (127, 6, 3, '='),
      (141, 2, 6, 'D'),
      (149, 4, 4, 'O'),
      (157, 5, 4, 'U'),
      (170, 6, 5, 'U'),
      (184, 5, 3, 'X'),
      (191, 1, 5, 'O'),
      (205, 6, 4, '='),
      (212, 4, 5, 'U'),
      (225, 2, 5, 'X'),
      (237, 5, 5, 'U'),
      (246, 6, 6, 'O'),
      (256, 5, 5, 'X'),
      (270, 1, 4, 'U'),
      (278, 4, 4, 'O'),
      (294, 5, 5, '='),
      (301, 2, 5, 'X'),
      (313, 6, 5, 'U'),
      (325, 1, 5, 'O'),
      (338, 6, 5, 'X'),
      (344, 4, 5, 'U'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    for (final (left: x, right: _, rise: y) in folds) {
      map[g + 1 - y][x] = 'c';
    }
    map[g - shoe.rise][sentry] = 'E';
    map[g - 4][19] = 'S';
    map[g - 10][103] = 'H';
    map[g - 5][214] = 'N';
    map[g - 5][258] = 'W';
    map[g - 5][346] = 'V';
    for (var x = 5; x < map.first.length - 4; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
