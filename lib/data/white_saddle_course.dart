/// 《身骑白马》第四关「马鞍断桥」：副歌大跳跃不是再放一个弹簧，
/// 而是借原有的踩怪反弹接回断桥另一端。
abstract final class WhiteSaddleCourse {
  static const hangingFoal = 77;
  static const bridgeLeft = (start: 63, end: 69);
  static const bridgeRight = (start: 79, end: 89);
  static const clearSections = [(13, 21), (36, 90), (116, 128), (134, 165)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [22, 36, 49, 72, 91, 115, 139, 165, 193]) {
      grid[g][x] = 'K';
    }

    // 进关的马具摊后，沿一连串错高度的木板进入断桥上层；不需要技能。
    grid[g - 2].fillRange(6, 13, 'U');
    grid[g - 3][10] = 'N';
    grid[g - 2].fillRange(14, 20, 'D');
    grid[g][28] = 'E';
    grid[g - 2].fillRange(50, 59, 'U');
    grid[g - 4].fillRange(57, 65, 'U');
    grid[g - 5].fillRange(bridgeLeft.start, bridgeLeft.end, 'U');
    grid[g - 4].fillRange(bridgeRight.start, bridgeRight.end, 'U');
    // 马悬在断桥正中，不在玩家碰到马背之前用实心支撑截断落体。
    grid[g - 4][hangingFoal] = 'E';
    grid[g - 5][84] = 'H';
    for (final x in [81, 86, 88]) {
      grid[g - 5][x] = 'C';
    }

    // 同一座桥下是连通石滩，下层过去不会碰到马、不要求提高视角。
    grid[g - 2].fillRange(94, 99, 'U');
    grid[g][105] = 'G';
    grid[g - 3].fillRange(110, 113, 'X');
    grid[g - 3].fillRange(115, 117, 'O');
    grid[g - 3].fillRange(121, 124, 'U');
    grid[g - 6].fillRange(121, 129, 'X');
    grid[g][130] = 'A';

    // 越过崖底碎石后回到主街，第三处的木架、两只访客和地沟错开。
    grid[g - 1].fillRange(136, 140, 'U');
    grid[g - 2].fillRange(144, 150, 'U');
    grid[g - 4].fillRange(150, 154, 'U');
    grid[g - 5][151] = 'W';
    grid[g - 3][148] = 'S';
    grid[g][157] = 'Y';
    grid[g - 5].fillRange(166, 174, '=');
    grid[g - 2].fillRange(176, 180, 'U');
    grid[g][185] = 'T';
    grid[g - 4].fillRange(189, 197, 'U');
    grid[g - 5][193] = 'V';
    grid[g - 2].fillRange(199, 204, 'U');

    for (final (x, width) in [(39, 2), (96, 1), (141, 2), (173, 2), (201, 1)]) {
      grid[g + 1].fillRange(x, x + width, ' ');
      grid[g + 2].fillRange(x, x + width, ' ');
      if (grid[g - 4][x] == ' ') grid[g - 4][x] = 'C';
    }
    for (final x in [
      5,
      8,
      11,
      14,
      17,
      21,
      25,
      33,
      37,
      43,
      46,
      51,
      54,
      57,
      60,
      63,
      66,
      69,
      74,
      77,
      80,
      83,
      86,
      89,
      93,
      100,
      103,
      108,
      111,
      114,
      118,
      122,
      125,
      128,
      132,
      135,
      138,
      144,
      147,
      150,
      153,
      161,
      164,
      168,
      172,
      177,
      180,
      183,
      188,
      191,
      196,
      199,
      204,
      207,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
