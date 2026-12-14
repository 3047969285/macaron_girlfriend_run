/// 《Lost》主歌 2「失落大厅」。踩中空旷大厅的钟壳，听见实际滚回来的回声。
abstract final class EchoHall {
  static const shell = 77;
  static const leftWall = 73;
  static const rightWall = 99;
  static const balcony = 70;
  static const gallery = 77;
  static const clear = [
    (20, 36),
    (55, 67),
    (69, 120),
    (150, 168),
    (194, 210),
    (213, 230),
    (239, 258),
    (287, 310),
  ];

  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      17,
      31,
      46,
      63,
      72,
      103,
      120,
      137,
      155,
      175,
      196,
      217,
      235,
      259,
      280,
      307,
      328,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (25, 'R'),
      (58, 'G'),
      (90, 'T'),
      (115, 'J'),
      (147, 'L'),
      (183, 'Y'),
      (222, 'A'),
      (270, 'T'),
      (312, 'Y'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (36, 2),
      (49, 1),
      (64, 2),
      (121, 2),
      (141, 2),
      (160, 2),
      (170, 1),
      (200, 2),
      (211, 2),
      (243, 1),
      (263, 2),
      (292, 2),
      (303, 1),
      (330, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (6, 3, 3, 'O'),
      (12, 3, 3, 'U'),
      (17, 3, 3, 'X'),
      (25, 5, 4, 'X'),
      (32, 1, 4, 'O'),
      (42, 4, 6, 'X'),
      (64, 5, 3, 'U'),
      (balcony, 2, 6, 'U'),
      (gallery, 5, 24, 'U'),
      (105, 5, 4, 'X'),
      (113, 5, 4, 'U'),
      (130, 2, 5, 'D'),
      (135, 5, 4, 'I'),
      (142, 5, 4, 'O'),
      (157, 6, 4, 'U'),
      (166, 2, 4, 'X'),
      (177, 5, 5, 'O'),
      (191, 1, 4, 'X'),
      (204, 4, 5, 'U'),
      (214, 7, 4, '='),
      (226, 5, 6, 'U'),
      (235, 1, 4, 'X'),
      (246, 6, 7, 'O'),
      (257, 1, 4, 'U'),
      (277, 4, 6, 'X'),
      (285, 2, 4, 'O'),
      (296, 6, 4, 'U'),
      (304, 5, 2, '='),
      (319, 1, 5, 'U'),
      (323, 5, 5, 'X'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    map[g][shell] = 'h';
    map[g - 4][18] = 'S';
    map[g - 1][96] = 'H';
    map[g - 7][158] = 'N';
    map[g - 5][246] = 'W';
    map[g - 5][279] = 'V';
    for (var x = 5; x < map.first.length - 4; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
