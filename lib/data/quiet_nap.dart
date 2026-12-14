/// 《静悄悄》的桥段「安眠高台」：穿过山谷不必打扰睡云。登上窗台可以
/// 带一小团云去远处的星枕，到了枕边才领到奖励；台下是独立的池岸跑道。
abstract final class QuietNap {
  static const denMarker = 'g';
  static const pillowMarker = 'n';
  static const den = (col: 104, rise: 4);
  static const pillow = (col: 135, rise: 6);
  static const gaps = [
    (27, 1),
    (55, 2),
    (78, 1),
    (149, 2),
    (190, 1),
    (225, 2),
    (255, 1),
    (289, 2),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, tile) in [
      (9, 4, 4, 'U'),
      (15, 3, 4, 'O'),
      (20, 4, 4, 'X'),
      (45, 6, 3, 'O'),
      (57, 5, 6, 'I'),
      (83, 12, 2, 'U'),
      (98, 12, den.rise, '='),
      (112, 12, 5, 'U'),
      (128, 13, pillow.rise, 'U'),
      (142, 5, 3, 'I'),
      (164, 5, 5, 'X'),
      (176, 6, 3, 'D'),
      (199, 7, 3, 'U'),
      (209, 5, 6, 'X'),
      (234, 8, 6, 'I'),
      (251, 4, 3, 'U'),
      (266, 7, 5, 'U'),
      (283, 4, 6, 'X'),
      (297, 9, 2, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, tile);
    }
    for (final (x, rise, marker) in [
      (17, 4, 'N'),
      (22, 0, 'K'),
      (36, 0, 'E'),
      (46, 0, 'K'),
      (59, 6, 'C'),
      (64, 0, 'K'),
      (70, 0, 'T'),
      (75, 0, 'K'),
      (86, 0, 'K'),
      (88, 2, 'C'),
      (den.col, den.rise, denMarker),
      (119, 5, 'C'),
      (121, 0, 'K'),
      (pillow.col, pillow.rise, pillowMarker),
      (139, pillow.rise, 'W'),
      (147, 0, 'K'),
      (154, 0, 'K'),
      (165, 0, 'G'),
      (170, 0, 'K'),
      (184, 0, 'K'),
      (197, 0, 'R'),
      (205, 0, 'K'),
      (210, 7, 'V'),
      (214, 6, 'S'),
      (221, 0, 'K'),
      (232, 0, 'Y'),
      (243, 0, 'K'),
      (251, 0, 'K'),
      (266, 0, 'J'),
      (274, 0, 'K'),
      (296, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
