/// 《谁》高潮「无名高塔」。断阶之间没有隐形砖，三只悬住客可用原踩怪反弹接力。
abstract final class NamelessTower {
  static const steps = [
    (col: 23, rise: 4),
    (col: 26, rise: 5),
    (col: 29, rise: 6),
  ];
  static const entry = (left: 17, right: 21, rise: 2);
  static const roof = (left: 32, right: 40, rise: 7);
  static const clear = [
    (3, 43),
    (48, 63),
    (76, 87),
    (103, 120),
    (148, 166),
    (192, 207),
    (229, 241),
    (267, 281),
    (308, 323),
  ];

  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      15,
      20,
      33,
      45,
      64,
      85,
      103,
      129,
      150,
      169,
      189,
      211,
      237,
      257,
      284,
      303,
      322,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (51, 'L'),
      (79, 'G'),
      (112, 'J'),
      (156, 'R'),
      (182, 'T'),
      (218, 'A'),
      (260, 'L'),
      (299, 'Y'),
      (315, 'J'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (36, 2),
      (60, 1),
      (70, 2),
      (91, 2),
      (99, 1),
      (122, 2),
      (145, 1),
      (164, 2),
      (172, 1),
      (193, 2),
      (203, 1),
      (228, 2),
      (247, 2),
      (273, 2),
      (286, 1),
      (327, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (5, 3, 3, 'O'),
      (9, 3, 3, 'X'),
      (13, 3, 3, 'U'),
      (entry.left, entry.rise - 1, entry.right - entry.left, 'U'),
      (roof.left, roof.rise - 1, roof.right - roof.left, 'U'),
      (43, 5, 4, 'X'),
      (58, 5, 5, 'U'),
      (65, 1, 3, 'X'),
      (74, 5, 4, 'O'),
      (86, 6, 4, 'I'),
      (93, 1, 4, 'X'),
      (104, 5, 4, '='),
      (119, 6, 4, 'U'),
      (130, 2, 6, 'D'),
      (140, 6, 4, 'O'),
      (151, 4, 4, 'U'),
      (166, 5, 4, 'X'),
      (175, 5, 4, 'O'),
      (187, 6, 6, 'U'),
      (202, 5, 4, 'I'),
      (209, 2, 5, 'X'),
      (223, 6, 4, 'U'),
      (231, 4, 4, 'X'),
      (241, 5, 4, 'O'),
      (252, 6, 4, 'U'),
      (264, 5, 5, 'X'),
      (276, 1, 5, 'U'),
      (290, 6, 5, 'O'),
      (303, 5, 5, 'U'),
      (319, 6, 4, 'X'),
      (331, 5, 5, 'I'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    for (final (col: col, rise: rise) in steps) {
      map[g - rise][col] = 'E';
      map[g + 1 - rise][col] = 'x';
    }
    map[g - 7][36] = 'H';
    map[g - 6][76] = 'N';
    map[g - 5][154] = 'W';
    map[g - 6][291] = 'V';
    map[g - 6][245] = 'S';
    for (var x = 5; x < map.first.length - 4; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
