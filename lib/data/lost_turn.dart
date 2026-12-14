/// 《Lost》第二关「回旋台阶」：一张折起的路图，上下两条路都找得到出口。
/// 只有踏进邮袋货台后蹲下，平台才会降到折页阁的低门前。
abstract final class LostTurn {
  static const liftStart = 67;
  static const liftEnd = 72;
  static const liftRise = 4;
  static const liftDrop = 2;
  static const hatch = (74, 80);
  static const shelfEnd = 81;
  static const rewardColumn = 77;
  static const gaps = [
    (26, 2),
    (90, 2),
    (111, 1),
    (148, 2),
    (188, 1),
    (209, 2),
    (231, 1),
  ];

  static void build(List<List<String>> grid) {
    final ground = grid.length - 3;
    for (final x in [20, 33, 49, 65, 83, 97, 116, 141, 176, 206, 238]) {
      grid[ground][x] = 'K';
    }
    for (final (x, enemy) in [
      (39, 'E'),
      (58, 'T'),
      (124, 'L'),
      (166, 'R'),
      (196, 'G'),
      (221, 'J'),
    ]) {
      grid[ground][x] = enemy;
    }
    for (final (x, length) in gaps) {
      grid[ground + 1].fillRange(x, x + length, ' ');
      grid[ground + 2].fillRange(x, x + length, ' ');
    }
    grid[ground - 2].fillRange(101, 106, 'D');

    // 这组三拍只是门前的旧铺板，和中央邮袋台的升降开关是两回事。
    grid[ground - 3].fillRange(16, 19, 'O');
    grid[ground - 3].fillRange(22, 25, 'U');
    grid[ground - 3].fillRange(28, 32, 'X');

    // 一次长跳登折页，再搭踩起的货台。站在车厢内持续蹲下会降低台面，
    // 从右边贴地爬过窄门；站回去它会升起，过关不必取得阁内的奖励。
    grid[ground - 1].fillRange(60, 65, 'U');
    grid[ground + 1 - liftRise].fillRange(liftStart, liftEnd, 'I');
    // 矮门比货台高一格；完全降下后即使松开蹲键也还有净空。
    grid[ground - liftRise].fillRange(hatch.$1, hatch.$2, '=');
    grid[ground - 1].fillRange(liftEnd, shelfEnd, 'U');
    grid[ground - 2][rewardColumn] = 'H';
    grid[ground - 2].fillRange(82, 87, 'U');
    grid[ground - 1].fillRange(89, 95, 'X');

    for (final (x, length, rise) in const [
      (111, 6, 3),
      (129, 3, 5),
      (151, 5, 3),
      (174, 6, 3),
      (184, 3, 6),
      (233, 6, 3),
    ]) {
      grid[ground + 1 - rise].fillRange(x, x + length, 'U');
    }
    for (final (x, rise, item) in const [
      (23, 4, 'N'),
      (86, 3, 'W'),
      (152, 3, 'S'),
      (177, 3, 'V'),
      (49, 1, 'H'),
      (144, 0, 'H'),
      (201, 0, 'H'),
    ]) {
      grid[ground - rise][x] = item;
    }
    for (final x in [
      5,
      9,
      13,
      19,
      23,
      25,
      29,
      35,
      43,
      47,
      53,
      56,
      63,
      68,
      71,
      74,
      78,
      81,
      85,
      89,
      93,
      99,
      102,
      104,
      106,
      109,
      113,
      118,
      121,
      130,
      135,
      139,
      146,
      150,
      154,
      158,
      163,
      170,
      172,
      182,
      187,
      189,
      193,
      198,
      203,
      207,
      212,
      216,
      219,
      226,
      229,
      232,
      236,
      240,
      243,
    ]) {
      if (grid[ground][x] == ' ') grid[ground][x] = 'C';
    }
  }
}
