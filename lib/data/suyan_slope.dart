/// 《素颜》第三关「素净坡」。山脚还是旧街，坡边停着一辆做纸风车的小车。
/// 从坡上推一下才滚；站上车再去高坡看风车，走街道也能到同一面旗。
abstract final class SuyanSlope {
  static const cartColumn = 65;
  static const cartLength = 3;
  static const cartRise = 3;
  static const cartTravel = 8;
  static const railStart = 57;
  static const railEnd = 77;
  static const ridgeStart = 79;
  static const ridgeEnd = 87;
  static const ridgeRise = 7;
  static const gaps = [(25, 1), (44, 2), (93, 1), (119, 1), (133, 2), (161, 1)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [20, 40, 53, 63, 89, 101, 113, 128, 166]) {
      grid[g][x] = 'K';
    }
    for (final (x, enemy) in [
      (34, 'E'),
      (50, 'T'),
      (83, 'L'),
      (124, 'R'),
      (145, 'J'),
      (154, 'Y'),
    ]) {
      grid[g][x] = enemy;
    }
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }

    // 风车棚门口的节拍仍为 UXO，下方连续，不把初见的三种台混进沟口。
    grid[g - 3].fillRange(7, 10, 'U');
    grid[g - 3].fillRange(12, 15, 'X');
    grid[g - 3].fillRange(17, 19, 'O');
    grid[g - 4].fillRange(110, 113, 'I');
    grid[g - 2].fillRange(103, 108, 'D');

    grid[g - 1].fillRange(railStart, railEnd, 'U');
    grid[g + 1 - cartRise].fillRange(cartColumn, cartColumn + cartLength, '>');
    grid[g + 1 - cartRise][cartColumn + cartTravel] = '<';
    grid[g + 1 - ridgeRise].fillRange(ridgeStart, ridgeEnd, 'U');
    grid[g - 4].fillRange(87, 91, 'X');
    for (final (x, n, rise) in const [
      (93, 3, 3),
      (99, 4, 3),
      (137, 5, 2),
      (151, 5, 5),
      (165, 5, 3),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, 'U');
    }

    for (final (x, rise, marker) in const [
      (18, 4, 'N'),
      (82, ridgeRise, 'H'),
      (85, ridgeRise, 'W'),
      (138, 2, 'S'),
      (110, 7, 'V'),
      (95, 0, 'H'),
      (141, 0, 'H'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (final (x, rise) in [
      (58, 2),
      (63, 2),
      (69, 2),
      (75, 2),
      (80, 7),
      (83, 7),
      (86, 7),
      (98, 3),
      (102, 3),
    ]) {
      if (grid[g - rise][x] == ' ') grid[g - rise][x] = 'C';
    }
    for (final x in [
      5,
      9,
      14,
      18,
      24,
      26,
      29,
      37,
      41,
      43,
      46,
      48,
      52,
      56,
      59,
      62,
      65,
      69,
      72,
      76,
      81,
      84,
      87,
      92,
      94,
      98,
      102,
      104,
      106,
      108,
      114,
      118,
      120,
      125,
      129,
      132,
      135,
      139,
      143,
      148,
      152,
      156,
      160,
      162,
      165,
      169,
      171,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
