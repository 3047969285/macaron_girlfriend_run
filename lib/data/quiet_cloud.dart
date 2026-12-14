/// 《静悄悄》第三关「屏息浮岛」。先跳后发花弹才能打到悬浮的种子；
/// 不是开路钥匙，地面通向同一面旗，种子只会在高支路长出一块弹垫。
abstract final class QuietCloud {
  static const seedColumn = 63;
  static const seedRowOffset = 5;
  static const seedRise = seedRowOffset + .5;
  static const springColumn = 69;
  static const springRise = 2;
  static const islandStart = 73;
  static const islandEnd = 87;
  static const islandRise = 7;
  static const gaps = [
    (44, 2),
    (86, 2),
    (123, 1),
    (169, 2),
    (197, 1),
    (216, 1),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [21, 42, 52, 66, 91, 99, 119, 142, 165, 192, 220]) {
      grid[g][x] = 'K';
    }
    for (final (x, type) in [
      (35, 'E'),
      (105, 'T'),
      (132, 'R'),
      (155, 'L'),
      (180, 'Y'),
      (207, 'J'),
    ]) {
      grid[g][x] = type;
    }
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    grid[g - 2].fillRange(113, 118, 'D');
    grid[g - 4].fillRange(140, 143, 'I');
    grid[g - seedRowOffset][seedColumn] = '@';
    grid[g - springRise][springColumn] = '&';

    // 主旋律保留一组低处练习台，不贪走这组也能看见前面的夜庭。
    for (final (x, width, rise, tile) in const [
      (14, 4, 4, 'U'),
      (20, 3, 4, 'O'),
      (26, 4, 4, 'X'),
      (68, 5, springRise, 'U'),
      (islandStart, islandEnd - islandStart, islandRise, 'U'),
      (89, 4, 5, 'X'),
      (90, 5, 2, 'X'),
      (94, 6, 3, 'U'),
      (160, 4, 5, 'O'),
      (171, 5, 3, 'U'),
      (182, 6, 3, 'U'),
      (221, 5, 3, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + width, tile);
    }
    for (final (x, rise, type) in const [
      (18, 4, 'N'),
      (82, islandRise, 'W'),
      (85, islandRise, 'H'),
      (174, 4, 'V'),
      (185, 3, 'S'),
      (129, 0, 'H'),
      (199, 0, 'H'),
    ]) {
      grid[g - rise][x] = type;
    }
    for (final (x, rise) in [
      (74, 7),
      (77, 7),
      (79, 7),
      (83, 7),
      (86, 7),
      (90, 6),
      (93, 5),
      (96, 3),
      (98, 3),
    ]) {
      if (grid[g - rise][x] == ' ') grid[g - rise][x] = 'C';
    }

    for (final x in [
      5,
      9,
      13,
      19,
      24,
      29,
      33,
      39,
      43,
      46,
      49,
      53,
      56,
      60,
      64,
      68,
      72,
      75,
      80,
      84,
      88,
      93,
      96,
      101,
      109,
      113,
      115,
      117,
      121,
      124,
      128,
      136,
      140,
      145,
      149,
      151,
      158,
      162,
      168,
      172,
      175,
      179,
      184,
      189,
      194,
      198,
      201,
      205,
      211,
      215,
      217,
      222,
      225,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
