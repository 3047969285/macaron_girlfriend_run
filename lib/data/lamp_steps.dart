/// 《谁》间奏：路灯下独行。灯光照见背向来路的空中回廊。
abstract final class LampSteps {
  static const niche = (70, 79, 5);
  static const approach = (84, 91, 3);
  static const clear = [
    (27, 39),
    (58, 116),
    (132, 143),
    (168, 182),
    (216, 230),
  ];
  static void build(List<List<String>> rows) {
    final g = rows.length - 3;
    for (final x in [12, 29, 49, 60, 116, 129, 148, 164, 185, 209, 230, 241]) {
      rows[g][x] = 'K';
    }
    for (final (x, k) in [
      (24, 'J'),
      (44, 'G'),
      (124, 'R'),
      (153, 'Y'),
      (191, 'L'),
      (222, 'T'),
    ]) {
      rows[g][x] = k;
    }
    for (final (x, n) in [
      (33, 2),
      (53, 1),
      (94, 2),
      (102, 2),
      (110, 2),
      (144, 2),
      (176, 1),
      (236, 2),
    ]) {
      for (final dy in [1, 2]) {
        rows[g + dy].fillRange(x, x + n, ' ');
      }
    }
    for (final (x, y, n, k) in [
      (8, 3, 3, 'O'),
      (13, 3, 3, 'X'),
      (18, 3, 4, 'U'),
      (30, 2, 4, 'U'),
      (39, 4, 4, 'X'),
      (55, 1, 4, 'U'),
      (134, 2, 5, 'D'),
      (146, 5, 5, 'I'),
      (159, 2, 4, 'X'),
      (165, 4, 5, 'O'),
      (172, 2, 4, 'U'),
      (184, 1, 3, 'X'),
      (199, 2, 5, 'U'),
      (206, 4, 5, 'X'),
      (215, 1, 4, 'U'),
      (231, 4, 5, 'U'),
      (78, 1, 4, 'U'),
      (approach.$1, approach.$3, approach.$2 - approach.$1, 'a'),
      (niche.$1, niche.$3, niche.$2 - niche.$1, 'a'),
      (96, 2, 7, 'U'),
      (105, 1, 5, 'X'),
    ]) {
      rows[g - y].fillRange(x, x + n, k);
    }
    rows[g - 4][20] = 'S';
    rows[g - 3][56] = 'N';
    rows[g - 6][71] = 'H';
    rows[g - 7][70] = rows[g - 6][70] = '=';
    rows[g - 8].fillRange(70, 75, '=');
    rows[g - 3][202] = 'W';
    rows[g - 5][233] = 'V';
    for (var x = 5; x < rows.first.length - 4; x += 3) {
      if (rows[g][x] == ' ' && rows[g + 1][x] == '#') rows[g][x] = 'C';
    }
  }
}
