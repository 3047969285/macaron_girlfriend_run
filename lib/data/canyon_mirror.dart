/// 《谁》主歌 B「回眸峡谷」。在镜前短暂回身使折台翻平，落点仍在右岸。
abstract final class CanyonMirror {
  static const gate = (75, 79);
  static const span = (79, 85);
  static const clear = [
    (25, 36),
    (61, 105),
    (108, 126),
    (153, 171),
    (179, 193),
    (218, 235),
  ];
  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      13,
      31,
      44,
      63,
      108,
      122,
      142,
      153,
      170,
      197,
      217,
      236,
      252,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (26, 'J'),
      (55, 'G'),
      (119, 'Y'),
      (165, 'R'),
      (190, 'L'),
      (226, 'T'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (36, 2),
      (66, 1),
      (76, 2),
      (89, 2),
      (102, 1),
      (146, 2),
      (177, 2),
      (210, 1),
      (245, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (8, 3, 3, 'O'),
      (13, 3, 3, 'X'),
      (18, 3, 4, 'U'),
      (32, 2, 4, 'X'),
      (48, 5, 4, 'O'),
      (61, 1, 4, 'U'),
      (67, 2, 8, 'U'),
      (span.$1, 4, span.$2 - span.$1, 'q'),
      (86, 6, 9, 'U'),
      (95, 4, 5, 'X'),
      (100, 1, 7, 'O'),
      (126, 4, 3, 'I'),
      (132, 2, 6, 'D'),
      (149, 1, 4, 'X'),
      (163, 5, 5, 'U'),
      (173, 2, 4, 'U'),
      (183, 4, 5, 'X'),
      (199, 1, 5, 'U'),
      (202, 4, 4, 'X'),
      (214, 1, 5, 'O'),
      (231, 1, 4, 'X'),
      (239, 4, 5, 'X'),
      (249, 4, 4, 'O'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    map[g - 4][20] = 'S';
    map[g - 2][62] = 'N';
    map[g - 7][91] = 'H';
    map[g - 5][204] = 'W';
    map[g - 5][240] = 'V';
    for (var x = 5; x < map.first.length - 3; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
