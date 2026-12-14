/// 《素颜》副歌「露珠高台」：沿莲叶向上，在露珠膜上蹲下可穿进露珠。
/// 膜下有承接小室和返回出口；不去高台，岸边仍有整条独立路线。
abstract final class SuyanDew {
  static const marker = 'm';
  static const membrane = (left: 93, right: 105, rise: 7);
  static const chamber = (left: 92, right: 106, rise: 3);
  static const heart = 97;
  static const gaps = [
    (27, 1),
    (52, 2),
    (68, 1),
    (125, 2),
    (152, 1),
    (177, 2),
    (198, 1),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, tile) in [
      (8, 3, 4, 'U'),
      (13, 3, 4, 'X'),
      (18, 3, 4, 'O'),
      (40, 5, 5, 'U'),
      (60, 5, 2, 'U'),
      (73, 7, 2, 'U'),
      (81, 8, 5, 'U'),
      (membrane.left, membrane.right - membrane.left, membrane.rise, marker),
      (chamber.left, chamber.right - chamber.left, chamber.rise, '='),
      (99, 4, 5, 'U'),
      (110, 8, 5, 'U'),
      (118, 4, 3, 'O'),
      (133, 5, 3, 'D'),
      (142, 5, 2, 'U'),
      (165, 6, 5, 'X'),
      (183, 5, 2, 'U'),
      (191, 5, 6, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, tile);
    }
    for (final side in [chamber.left, chamber.right - 1]) {
      for (var rise = 4; rise <= 6; rise++) {
        grid[g + 1 - rise][side] = '=';
      }
    }
    for (final (x, rise, marker) in [
      (20, 0, 'K'),
      (19, 4, 'N'),
      (37, 0, 'E'),
      (46, 0, 'K'),
      (61, 0, 'T'),
      (65, 0, 'K'),
      (77, 2, 'C'),
      (85, 5, 'C'),
      (94, membrane.rise, 'C'),
      (100, membrane.rise, 'C'),
      (heart, chamber.rise, 'H'),
      (98, chamber.rise, 'C'),
      (103, chamber.rise, 'W'),
      (110, 0, 'K'),
      (121, 0, 'K'),
      (130, 0, 'K'),
      (142, 2, 'C'),
      (145, 0, 'R'),
      (159, 0, 'Y'),
      (169, 6, 'V'),
      (185, 2, 'S'),
      (188, 0, 'K'),
      (192, 0, 'J'),
      (202, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
