/// 《Lost》第三关「断线平台」。就地急跳保存高线，或让脚下断台
/// 真正落下，从断线中找回下面的旧路。没有新的按键、渡船或升降控制。
abstract final class LostSeam {
  static const seam = (70, 77);
  static const upper = (81, 88);
  static const niche = (70, 81);
  static const heartColumn = 74;
  static const clearSections = [(52, 96), (101, 112), (164, 180), (202, 220), (232, 246)];
  static const gaps = [(29, 1), (146, 2), (193, 1), (231, 2), (255, 1)];
  static const enemies = [
    (38, 'Y'),
    (107, 'L'),
    (138, 'R'),
    (173, 'J'),
    (212, 'T'),
    (243, 'G'),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [
      22,
      33,
      48,
      96,
      115,
      128,
      152,
      164,
      185,
      201,
      222,
      237,
      250,
    ]) {
      grid[g][x] = 'K';
    }
    for (final (x, enemy) in enemies) {
      grid[g][x] = enemy;
    }
    for (final (x, length) in gaps) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
      grid[g - 2][x] = 'C';
    }

    // 三拍旧栈板 O→U→X 还在，但不再将摆渡或升降当成关卡主机制。
    grid[g - 3].fillRange(7, 10, 'O');
    grid[g - 3].fillRange(12, 15, 'U');
    grid[g - 3].fillRange(17, 21, 'X');
    grid[g - 4][19] = 'N';

    // 从错位的两段索架上到同一组碎台。接住后立刻起跳去高架；
    // 脚下留一会儿，掉下的是整段索面，人物沿缺口进旧路。
    grid[g - 2].fillRange(53, 60, 'U');
    grid[g - 4].fillRange(62, 68, 'U');
    grid[g - 6].fillRange(seam.$1, seam.$2, 'X');
    grid[g - 7].fillRange(upper.$1, upper.$2, 'U');
    grid[g - 8][84] = 'W';
    grid[g - 2].fillRange(niche.$1, niche.$2, '=');
    for (var dy = 3; dy <= 5; dy++) {
      grid[g - dy][niche.$1] = '=';
    }
    for (var dy = 5; dy <= 7; dy++) {
      grid[g - dy][niche.$2 - 1] = '=';
    }
    grid[g - 3][heartColumn] = 'H';
    grid[g - 3][77] = 'C';
    grid[g - 7][72] = 'C';

    // 断索之外保留真正的地面：三个坡台、转角掩体和一次轻弹射，
    // 不用取得心或枪也能走向下一盏远灯。
    grid[g - 2].fillRange(119, 124, 'D');
    grid[g - 4].fillRange(130, 133, 'I');
    grid[g - 2].fillRange(143, 146, 'U');
    grid[g - 2].fillRange(153, 159, 'U');
    grid[g - 4][156] = 'S';
    grid[g - 5].fillRange(159, 163, 'X');
    grid[g - 1].fillRange(180, 184, 'U');
    grid[g - 4].fillRange(190, 198, 'X');
    grid[g - 2].fillRange(203, 209, 'U');
    grid[g - 3][205] = 'V';
    grid[g - 5].fillRange(215, 221, 'U');
    grid[g - 1].fillRange(223, 228, 'X');
    grid[g - 1].fillRange(234, 237, 'U');
    grid[g - 5].fillRange(250, 255, 'U');
    for (final x in [
      5,
      9,
      13,
      16,
      20,
      24,
      27,
      31,
      35,
      41,
      45,
      51,
      55,
      59,
      63,
      68,
      72,
      76,
      80,
      85,
      89,
      93,
      98,
      101,
      110,
      113,
      118,
      121,
      123,
      125,
      131,
      136,
      142,
      145,
      149,
      156,
      160,
      166,
      170,
      177,
      182,
      187,
      191,
      196,
      199,
      207,
      210,
      216,
      220,
      224,
      229,
      234,
      240,
      247,
      252,
      258,
      261,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
