/// 《静悄悄》第四关「月影断桥」。桥还没有完全接上：脚落在一块月石上，
/// 前面的月影才变成踏实的落点。沿岸一直走也有另一条通往旗帜的路。
abstract final class QuietMoonBridge {
  static const echoes = [
    (55, 6, 2), // 岸上的浅色引路石
    (62, 4, 4), (68, 5, 7), (75, 5, 5), (82, 5, 8),
    (90, 6, 3), // 接住回到对岸的玩家
    (98, 5, 5), // 亮起的观景小台，靠近蟹时可以跳上去而不用与它交手
  ];
  static const bridgeHeart = 84;
  static const gaps = [
    (30, 1),
    (86, 2),
    (107, 1),
    (139, 2),
    (164, 1),
    (196, 2),
    (222, 1),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      17,
      33,
      47,
      65,
      81,
      94,
      116,
      132,
      150,
      169,
      188,
      217,
      231,
    ]) {
      grid[g][x] = 'K';
    }
    for (final (x, enemy) in [
      (38, 'E'),
      (53, 'T'),
      (101, 'L'),
      (153, 'Y'),
      (178, 'R'),
      (207, 'J'),
    ]) {
      grid[g][x] = enemy;
    }
    for (final (x, length) in gaps) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
    }
    grid[g - 2].fillRange(118, 123, 'D');
    for (final (x, w, rise, type) in const [
      (13, 4, 4, 'U'),
      (19, 3, 4, 'O'),
      (25, 4, 4, 'X'),
      (124, 7, 3, 'U'),
      (142, 5, 2, 'U'),
      (148, 4, 3, 'X'),
      (171, 6, 3, 'U'),
      (181, 6, 5, 'U'),
      (233, 7, 3, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + w, type);
    }
    for (final (x, w, rise) in echoes) {
      grid[g + 1 - rise].fillRange(x, x + w, '*');
      grid[g - rise][x + 1] = 'C';
    }
    for (final (x, rise, item) in const [
      (20, 4, 'N'),
      (bridgeHeart, 8, 'H'),
      (85, 8, 'W'),
      (174, 3, 'S'),
      (184, 6, 'V'),
      (112, 0, 'H'),
      (191, 0, 'H'),
    ]) {
      grid[g - rise][x] = item;
    }
    for (final x in [
      6,
      10,
      14,
      18,
      22,
      27,
      29,
      31,
      36,
      41,
      45,
      49,
      55,
      57,
      61,
      67,
      71,
      74,
      79,
      84,
      89,
      92,
      97,
      103,
      106,
      108,
      113,
      117,
      120,
      122,
      125,
      129,
      134,
      136,
      138,
      141,
      146,
      148,
      157,
      160,
      163,
      165,
      170,
      173,
      181,
      184,
      190,
      195,
      198,
      203,
      209,
      212,
      216,
      219,
      221,
      223,
      227,
      234,
      241,
      243,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
