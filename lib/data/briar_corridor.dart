/// 《Lost》第四关原章节为「荆棘回廊 / 副歌前奏：荆棘逼近」。
/// 高廊用原发射器剪断两处不同高度的真藤门；脚下的旧拱桥完全独立。
abstract final class BriarCorridor {
  static const railFoot = (119, 133, 2);
  static const railCrown = (133, 155, 5);
  static const gates = [(128, 2), (143, 5)];
  static const clearSections = [
    (26, 50),
    (65, 80),
    (92, 107),
    (115, 158),
    (172, 185),
    (216, 227),
    (235, 252),
  ];
  static const gaps = [
    (30, 2),
    (64, 1),
    (111, 2),
    (133, 2),
    (155, 2),
    (193, 2),
    (231, 1),
    (265, 2),
  ];
  static const cast = [
    (42, 'J'),
    (75, 'Y'),
    (102, 'G'),
    (178, 'L'),
    (221, 'R'),
    (245, 'T'),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      24,
      35,
      54,
      68,
      85,
      107,
      114,
      161,
      168,
      189,
      207,
      228,
      236,
      255,
      270,
      277,
    ]) {
      grid[g][x] = 'K';
    }
    for (final (x, marker) in cast) {
      grid[g][x] = marker;
    }
    for (final (x, length) in gaps) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
      grid[g - 2][x] = 'C';
    }

    // O U X 是本歌原乐句。起手的屋檐和弹簧都可以从地面跳过。
    grid[g - 3].fillRange(8, 11, 'O');
    grid[g - 3].fillRange(13, 16, 'U');
    grid[g - 3].fillRange(18, 22, 'X');
    grid[g - 4][20] = 'S';
    grid[g - 2].fillRange(36, 40, 'U');
    grid[g - 5].fillRange(47, 52, 'X');
    grid[g - 2].fillRange(51, 56, 'U');
    grid[g - 3][53] = 'N';
    grid[g - 1].fillRange(60, 63, 'X');
    grid[g - 2].fillRange(69, 73, 'U');
    grid[g - 4].fillRange(80, 84, 'O');
    grid[g - 2].fillRange(88, 94, 'D');
    grid[g - 4].fillRange(104, 109, 'X');

    // 花窗不是背景：走上去先平射一个藤结，抬高站位再剪另一个。
    // 下方的两个两格缺口保持独立，带不带道具都能继续。
    for (final (left, right, rise) in [railFoot, railCrown]) {
      grid[g - rise].fillRange(left, right, 'U');
    }
    grid[g - 3][123] = 'W';
    for (final (x, rise) in gates) {
      grid[g - rise - 1][x] = 'b';
    }
    grid[g - 6][150] = 'H';

    grid[g - 4].fillRange(170, 175, 'X');
    grid[g - 4][166] = 'V';
    grid[g - 2].fillRange(194, 199, 'X');
    grid[g - 2].fillRange(200, 205, 'U');
    grid[g - 4].fillRange(205, 210, 'U');
    grid[g - 1].fillRange(213, 217, 'X');
    grid[g - 5].fillRange(223, 229, 'U');
    grid[g - 1].fillRange(234, 238, 'U');
    grid[g - 4].fillRange(249, 253, 'O');
    grid[g - 2].fillRange(257, 261, 'U');
    grid[g - 4].fillRange(261, 265, 'X');
    grid[g - 2].fillRange(268, 273, 'U');
    for (final x in [
      5,
      9,
      12,
      17,
      21,
      25,
      28,
      32,
      38,
      45,
      49,
      55,
      58,
      62,
      66,
      71,
      78,
      82,
      87,
      89,
      92,
      95,
      98,
      105,
      108,
      110,
      113,
      117,
      120,
      123,
      125,
      129,
      131,
      135,
      138,
      141,
      145,
      149,
      151,
      154,
      158,
      164,
      166,
      173,
      176,
      181,
      185,
      190,
      196,
      200,
      203,
      209,
      215,
      219,
      225,
      230,
      233,
      239,
      243,
      247,
      250,
      254,
      259,
      263,
      269,
      272,
      275,
      279,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
