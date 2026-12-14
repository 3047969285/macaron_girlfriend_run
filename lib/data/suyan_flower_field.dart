/// 《素颜》的第二次副歌「花影田」：从花架跃到高处，或沿花影蹲行。
/// 只有明确的花影会挡住守卫的视线，不会挡住已经发出的攻击。
abstract final class SuyanFlowerField {
  static const shadowMarker = 'c';
  static const shadows = [(91, 99), (106, 113)];
  static const watcher = 116;
  static const heart = 125;
  static const gaps = [
    (28, 1),
    (56, 2),
    (79, 1),
    (136, 2),
    (164, 1),
    (197, 2),
    (227, 1),
    (246, 2),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, type) in const [
      (9, 4, 4, 'U'),
      (15, 3, 4, 'X'),
      (20, 4, 4, 'O'),
      (42, 5, 5, 'X'),
      (62, 5, 3, 'I'),
      (85, 11, 2, 'U'),
      (99, 10, 5, 'U'),
      (111, 7, 5, 'X'),
      (120, 13, 6, 'U'),
      (133, 4, 2, 'U'),
      (156, 5, 3, 'D'),
      (170, 4, 5, 'U'),
      (183, 5, 2, 'I'),
      (196, 5, 6, 'O'),
      (204, 5, 6, 'U'),
      (218, 5, 5, 'X'),
      (232, 6, 3, 'U'),
      (253, 7, 2, 'I'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, type);
    }
    for (final (left, right) in shadows) {
      grid[g].fillRange(left, right, shadowMarker);
    }
    for (final (x, rise, type) in const [
      (16, 4, 'N'),
      (22, 0, 'K'),
      (38, 0, 'E'),
      (47, 0, 'K'),
      (62, 0, 'K'),
      (68, 0, 'T'),
      (74, 0, 'K'),
      (85, 0, 'K'),
      (90, 2, 'C'),
      (101, 5, 'C'),
      (112, 5, 'C'),
      (123, 6, 'C'),
      (watcher, 0, 'E'),
      (128, 0, 'K'),
      (heart, 6, 'H'),
      (130, 6, 'W'),
      (142, 0, 'K'),
      (147, 0, 'G'),
      (152, 0, 'K'),
      (166, 0, 'K'),
      (177, 0, 'R'),
      (184, 0, 'K'),
      (206, 7, 'V'),
      (211, 0, 'Y'),
      (218, 6, 'S'),
      (222, 0, 'K'),
      (231, 0, 'K'),
      (239, 0, 'J'),
      (254, 0, 'K'),
    ]) {
      grid[g - rise][x] = type;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
