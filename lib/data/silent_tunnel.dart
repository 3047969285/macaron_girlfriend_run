/// 《谁》副歌 B「空白隧道」。把空旷里的爆发化成真实的近身穿膜。
abstract final class SilentTunnel {
  static const membrane = 80;
  static const stair = 66;
  static const roof = 72;
  static const clear = [
    (26, 36),
    (48, 58),
    (62, 101),
    (110, 123),
    (139, 165),
    (192, 211),
    (229, 243),
  ];

  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      15,
      30,
      48,
      68,
      99,
      127,
      143,
      164,
      186,
      207,
      231,
      254,
      278,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (26, 'L'),
      (58, 'Y'),
      (109, 'J'),
      (150, 'A'),
      (196, 'T'),
      (243, 'R'),
      (270, 'Y'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (36, 1),
      (50, 2),
      (122, 2),
      (138, 2),
      (173, 2),
      (212, 2),
      (226, 2),
      (257, 1),
      (279, 1),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (7, 3, 3, 'O'),
      (12, 3, 4, 'X'),
      (17, 3, 3, 'U'),
      (28, 6, 4, 'U'),
      (35, 4, 5, 'O'),
      (41, 1, 4, 'U'),
      (50, 5, 4, '='),
      (stair, 2, 4, 'U'),
      (roof, 5, 21, 'U'),
      (96, 2, 3, 'X'),
      (112, 1, 5, 'U'),
      (119, 5, 4, 'X'),
      (127, 2, 6, 'D'),
      (135, 6, 5, 'U'),
      (146, 6, 4, 'O'),
      (157, 4, 3, 'U'),
      (167, 1, 5, 'O'),
      (177, 5, 5, 'I'),
      (183, 6, 5, 'X'),
      (203, 2, 7, 'X'),
      (216, 5, 5, 'U'),
      (222, 1, 4, 'O'),
      (232, 5, 4, 'O'),
      (247, 1, 5, 'U'),
      (258, 5, 5, '='),
      (269, 4, 6, 'X'),
      (276, 5, 3, 'O'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    map[g][membrane] = 'e';
    map[g - 4][18] = 'S';
    map[g - 1][84] = 'H';
    map[g - 3][68] = 'N';
    map[g - 3][206] = 'W';
    map[g - 6][260] = 'V';
    for (var x = 5; x < map.first.length - 4; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
