/// 《素颜》第二关「清水湾」：岸边回望旧街，二段跳横过两岸，
/// 把相隔的两扇相片框变成真的可选路线。
class SuyanBay {
  SuyanBay._();

  static const jumpDock = 25;
  static const landingDock = 38;
  static const heartColumn = 41;
  static const clearSections = [(24, 46), (50, 61), (105, 116), (135, 149)];
  static const enemies = [(56, 'J'), (71, 'Y'), (141, 'G')];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [21, 48, 62, 79, 93, 106, 127, 150]) {
      grid[g][x] = 'K';
    }
    for (final (x, marker) in enemies) {
      grid[g][x] = marker;
    }

    // 开头三拍 UXO 保留原歌编排；想陪小芽散步，可以跳上最后一截摆渡台。
    grid[g - 3].fillRange(7, 10, 'U');
    grid[g - 3].fillRange(12, 15, 'X');
    grid[g - 3].fillRange(17, 19, 'O');
    grid[g - 4][18] = 'N';

    // 有过道，不强制拿奖励。全长跳也跨不到高四格的对岸，
    // 需要先跳，等快到弧顶才用「二段」，然后落到短暂会下沉的相片台。
    grid[g - 2].fillRange(jumpDock, jumpDock + 5, 'U');
    grid[g - 6].fillRange(landingDock, landingDock + 7, 'X');
    grid[g - 7][heartColumn] = 'H';
    for (final (x, rise) in [(27, 3), (31, 6), (36, 8), (39, 7), (43, 7)]) {
      grid[g - rise][x] = 'C';
    }

    // 汽水水獭拍出一道贴地涟漪；允许从高处进入，也留够岸边起跳空间。
    // 第二个巡逻点的纸船鱼先后做出朝向、折首和冲刺，不能当成同一种敌人。
    grid[g - 2].fillRange(84, 89, 'D');
    grid[g - 3][87] = 'W';
    grid[g - 1].fillRange(100, 105, 'U');
    grid[g - 3][102] = 'S';

    // 水纹一深一浅：跨第一道较宽缺口，接单向台稳住，再过第二道窄缝。
    grid[g - 2].fillRange(115, 119, 'U');
    grid[g - 5].fillRange(116, 121, 'X');
    for (final (x, width) in [(111, 2), (120, 1)]) {
      for (var i = x; i < x + width; i++) {
        grid[g + 1][i] = ' ';
        grid[g + 2][i] = ' ';
        grid[g - 2][i] = 'C';
      }
    }
    grid[g - 2].fillRange(129, 133, 'U');
    grid[g - 3][131] = 'V';
    for (final x in [
      5,
      9,
      14,
      19,
      23,
      28,
      32,
      36,
      42,
      45,
      51,
      60,
      64,
      67,
      74,
      77,
      81,
      85,
      87,
      90,
      95,
      99,
      105,
      109,
      115,
      118,
      123,
      129,
      135,
      138,
      145,
      148,
      152,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
