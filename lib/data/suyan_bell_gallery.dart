/// 《素颜》高潮「晨曦高塔」。钟摆越开走道时前进，沿上一层去见回忆。
abstract final class SuyanBellGallery {
  static const marker = '6';
  static const pendulums = [
    (col: 16, pivotRise: 5.2, length: 113.0, period: 3.3, phase: .51),
    (col: 30, pivotRise: 7.7, length: 105.0, period: 3.65, phase: 2.37),
  ];
  static const clear = [
    (3, 48),
    (50, 65),
    (74, 101),
    (110, 123),
    (139, 156),
    (171, 193),
    (224, 238),
    (260, 277),
  ];

  static void build(List<List<String>> map) {
    final g = map.length - 3;
    for (final x in [
      12,
      26,
      36,
      52,
      72,
      92,
      111,
      134,
      159,
      176,
      197,
      217,
      237,
      254,
      278,
      292,
    ]) {
      map[g][x] = 'K';
    }
    for (final (x, k) in [
      (57, 'G'),
      (83, 'T'),
      (118, 'J'),
      (155, 'R'),
      (186, 'L'),
      (210, 'Y'),
      (233, 'A'),
      (271, 'T'),
      (288, 'Y'),
    ]) {
      map[g][x] = k;
    }
    for (final (x, n) in [
      (22, 2),
      (33, 1),
      (45, 2),
      (66, 1),
      (75, 2),
      (96, 2),
      (105, 1),
      (124, 2),
      (145, 1),
      (163, 2),
      (171, 1),
      (194, 2),
      (219, 2),
      (244, 1),
      (257, 2),
      (281, 1),
      (295, 2),
    ]) {
      for (final row in [g + 1, g + 2]) {
        map[row].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (5, 3, 3, 'U'),
      (9, 3, 3, 'X'),
      (13, 3, 3, 'O'),
      (10, 1, 12, 'U'),
      (23, 4, 14, 'U'),
      (38, 7, 7, 'U'),
      (48, 5, 5, 'X'),
      (60, 6, 4, 'O'),
      (69, 4, 5, 'U'),
      (79, 6, 4, 'I'),
      (88, 5, 5, 'U'),
      (99, 6, 4, 'X'),
      (111, 2, 4, 'O'),
      (123, 5, 5, 'U'),
      (133, 2, 5, 'D'),
      (141, 6, 4, 'O'),
      (155, 5, 4, 'X'),
      (167, 4, 4, 'U'),
      (179, 5, 5, 'U'),
      (190, 1, 4, 'X'),
      (201, 6, 4, 'I'),
      (215, 5, 4, 'U'),
      (226, 6, 5, 'X'),
      (239, 5, 4, 'O'),
      (247, 4, 4, 'U'),
      (261, 1, 4, 'X'),
      (278, 6, 4, 'O'),
      (292, 4, 4, 'U'),
    ]) {
      map[g - y].fillRange(x, x + n, k);
    }
    for (final bell in pendulums) {
      map[g + 1 - bell.pivotRise.round()][bell.col] = marker;
    }
    map[g - 8][41] = 'H';
    map[g - 6][125] = 'N';
    map[g - 6][181] = 'W';
    map[g - 7][229] = 'V';
    map[g - 6][243] = 'S';
    for (var x = 6; x < map.first.length - 4; x += 3) {
      if (map[g][x] == ' ' && map[g + 1][x] == '#') map[g][x] = 'C';
    }
  }
}
