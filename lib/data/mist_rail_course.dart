/// 《谁》第三关「迷雾滑道」。在与开场水路分开的雾中栈道，
/// 观察一高一低的灯线：不遮住路线，用高度和节拍产生不同跑法。
abstract final class MistRailCourse {
  /// 列、宽度、低灯线（null 为逐轮在高与低之间换挡）。
  static const signals = [(27, 3, false), (32, 3, true), (122, 4, null)];
  static const clearSections = [(23, 37), (59, 74), (117, 129)];
  static const enemies = [(65, 'J'), (83, 'Y'), (104, 'L'), (145, 'T')];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [11, 23, 37, 58, 75, 95, 115, 130, 155, 174, 196]) {
      grid[g][x] = 'K';
    }
    for (final (x, marker) in enemies) {
      grid[g][x] = marker;
    }
    grid[g - 2].fillRange(14, 19, 'D');
    grid[g - 3][16] = 'N';
    // 两道同步灯线：高线可以蹲过、低线可以跳过；
    // 在区间边缘开糖盾，可以一次挡掉两道，不需要改跑动操作。
    grid[g - 5].fillRange(25, 29, 'U');
    grid[g - 5].fillRange(33, 37, 'X');
    grid[g - 3].fillRange(40, 42, 'O');
    grid[g - 3].fillRange(45, 48, 'X');
    grid[g - 3].fillRange(50, 53, 'U');
    grid[g - 4][51] = 'W';

    // 看见反光护甲、地面震波和冲刺线再选跳点；暂停在不受灯影响的遮雨檐下。
    grid[g - 1].fillRange(69, 73, 'U');
    grid[g - 4].fillRange(89, 92, 'I');
    grid[g - 2].fillRange(93, 98, 'U');
    grid[g - 5][90] = 'H';
    grid[g - 4].fillRange(110, 115, 'X');
    grid[g - 5].fillRange(119, 124, 'U');

    // 末段旋转雾灯会换高度，出口没有新的机关；可玩低线，不必开炮或坐车。
    grid[g - 2].fillRange(133, 138, 'U');
    grid[g - 6].fillRange(153, 159, 'X');
    grid[g - 2].fillRange(162, 167, 'U');
    grid[g - 4][164] = 'S';
    grid[g - 1].fillRange(170, 174, 'X');
    grid[g - 2].fillRange(178, 183, 'U');
    grid[g - 3][180] = 'V';
    grid[g - 4].fillRange(183, 189, 'U');
    grid[g - 6].fillRange(189, 193, 'X');
    // 一处窄栈缝，和雾灯区分开；地图从头到尾都没有换乘或水渡。
    grid[g + 1][199] = grid[g + 2][199] = ' ';
    grid[g - 2][199] = 'C';

    for (final x in [
      6,
      9,
      13,
      15,
      17,
      20,
      25,
      28,
      31,
      34,
      36,
      39,
      42,
      44,
      47,
      53,
      56,
      60,
      69,
      72,
      77,
      80,
      87,
      92,
      97,
      101,
      108,
      112,
      118,
      123,
      128,
      134,
      138,
      142,
      149,
      152,
      157,
      161,
      168,
      177,
      181,
      185,
      190,
      194,
      203,
      206,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
