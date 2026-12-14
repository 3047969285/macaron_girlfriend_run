/// 《谁》第四关「影子气泡」：项目的副歌 A 是高低交错的泡泡。
/// 跑过镜框留下贴地的影子，跳过则留下跃起的影子；后者不是改跑速，
/// 而是让半秒之后的真实脚步触发对应一层气泡。
abstract final class ShadowBubbleCourse {
  static const relay = 60.5;
  static const highMarker = 'u';
  static const lowMarker = 'v';
  static const highDeck = (75, 92, 3);
  static const lowDecks = [(77, 82, 0), (85, 92, 1)];
  static const echoGaps = [(76, 78), (81, 83), (87, 89), (92, 94)];
  static const clearSections = [
    (10, 26),
    (26, 35),
    (41, 51),
    (50, 98),
    (102, 116),
    (130, 143),
    (154, 165),
    (182, 199),
    (207, 226),
  ];
  static const enemies = [
    (29, 'J'),
    (46, 'G'),
    (107, 'R'),
    (141, 'L'),
    (159, 'Y'),
    (187, 'T'),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      13,
      23,
      38,
      53,
      96,
      116,
      128,
      145,
      169,
      182,
      202,
      215,
      224,
    ]) {
      grid[g][x] = 'K';
    }
    for (final (x, marker) in enemies) {
      grid[g][x] = marker;
    }

    for (final (start, stop) in [
      ...echoGaps,
      (35, 37),
      (120, 121),
      (149, 151),
      (199, 201),
      (219, 221),
    ]) {
      grid[g + 1].fillRange(start, stop, ' ');
      grid[g + 2].fillRange(start, stop, ' ');
    }

    // 起手是松开脚与气泡高度的节拍提示。低路仍可直接绕过去。
    grid[g - 3].fillRange(10, 13, 'O');
    grid[g - 3].fillRange(16, 20, 'X');
    grid[g - 3].fillRange(21, 25, 'U');
    grid[g - 4][22] = 'S';
    grid[g - 4][23] = 'N';
    grid[g - 1].fillRange(38, 42, 'X');
    grid[g - 2].fillRange(43, 47, 'U');
    grid[g - 4].fillRange(48, 51, 'X');

    // 经过镜框后上一脚才显影。高处少一次跳、能拿发射器；低处两
    // 次踩泡泡，拿到心再跳上右岸。下方石阶是慢速回退路线。
    grid[g - 2].fillRange(68, 74, 'U');
    grid[g - highDeck.$3].fillRange(highDeck.$1, highDeck.$2, highMarker);
    for (final (start, stop, rise) in lowDecks) {
      grid[g - rise].fillRange(start, stop, lowMarker);
    }
    grid[g - 4][90] = 'W';
    grid[g - 2][89] = 'H';
    for (final x in [77, 81, 85, 91]) {
      grid[g - 4][x] = 'C';
    }

    grid[g - 2].fillRange(116, 120, 'U');
    grid[g - 4].fillRange(121, 125, 'X');
    grid[g - 2].fillRange(130, 134, 'D');
    grid[g - 4].fillRange(137, 142, 'X');
    grid[g - 1].fillRange(148, 153, 'X');
    grid[g - 4].fillRange(155, 158, 'U');
    grid[g - 4].fillRange(160, 163, 'O');
    grid[g - 1].fillRange(173, 178, 'U');
    grid[g - 2][175] = 'V';
    grid[g - 2].fillRange(191, 196, 'U');
    grid[g - 5].fillRange(196, 201, 'X');
    grid[g - 4].fillRange(210, 214, 'U');
    grid[g - 2].fillRange(214, 218, 'U');
    grid[g - 2].fillRange(221, 226, 'X');

    for (final x in [
      5,
      8,
      11,
      14,
      18,
      20,
      24,
      27,
      32,
      34,
      40,
      43,
      48,
      51,
      55,
      57,
      67,
      70,
      73,
      75,
      95,
      98,
      101,
      105,
      110,
      113,
      118,
      123,
      126,
      129,
      132,
      136,
      140,
      143,
      147,
      155,
      157,
      163,
      166,
      170,
      174,
      179,
      183,
      190,
      194,
      197,
      203,
      207,
      210,
      213,
      217,
      222,
      225,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
