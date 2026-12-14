/// 《5点20AM》第二关「闹钟弹跳」。坐标独立于首关，也不随音乐播放位置变化。
abstract final class DawnAlarmCourse {
  static const alarmColumn = 61;
  static const crossingStart = 68;
  static const gapStarts = [
    crossingStart,
    crossingStart + 7,
    crossingStart + 14,
  ];
  static const crossingTiles = 16;

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [31, 57, 88, 113, 143, 172, 192, 209, 225]) {
      grid[g][x] = 'K';
    }
    // 开门前的钟表铺，顶一下问号匣，或把力气留给热身赛道。
    grid[g - 2].fillRange(7, 15, 'U');
    grid[g - 3][9] = 'N';
    grid[g - 2][27] = '?';
    grid[g - 3][27] = 'C';
    grid[g - 2].fillRange(35, 40, '=');
    grid[g - 3][37] = 'C';
    grid[g][alarmColumn] = '!';
    grid[g][18] = 'E';
    grid[g][47] = 'T';

    // 下砸叫醒闹钟则铺开低桥，不用下砸也能沿三组标记逐一跳过三个断口。
    // 不在桥线上放强制道具或敌人；不把收齐空中标记设为通关条件。
    for (final x in gapStarts) {
      for (var i = x; i < x + 2; i++) {
        grid[g + 1][i] = grid[g + 2][i] = ' ';
      }
      grid[g - 3][x] = 'C';
    }

    // 离开桥，先穿工作台低廊，再用起跳躲报时震波、跨过装配沟。
    grid[g - 2].fillRange(100, 105, 'D');
    grid[g][122] = 'J';
    grid[g - 2].fillRange(130, 138, 'U');
    grid[g - 3][131] = 'W';
    grid[g - 3][136] = 'S';
    grid[g - 2].fillRange(137, 144, 'X');
    grid[g][153] = 'A';
    // 最后是重新走起来的 X → U → O 钟摆：从街上路过，或三连跳到暖窗。
    grid[g - 3].fillRange(160, 163, 'X');
    grid[g - 3].fillRange(165, 169, 'U');
    grid[g - 3].fillRange(171, 173, 'O');
    grid[g - 4][162] = 'H';
    grid[g - 4][166] = 'C';
    grid[g][180] = 'L';
    for (final x in [193, 222]) {
      grid[g + 1][x] = grid[g + 2][x] = ' ';
      grid[g - 3][x] = 'C';
    }
    grid[g][202] = 'G';
    grid[g - 2].fillRange(211, 220, 'U');
    grid[g - 3][214] = 'V';

    for (final x in [
      5,
      8,
      11,
      14,
      23,
      26,
      32,
      36,
      40,
      44,
      52,
      55,
      58,
      62,
      85,
      91,
      94,
      98,
      101,
      103,
      106,
      109,
      116,
      119,
      128,
      134,
      139,
      144,
      147,
      149,
      156,
      159,
      162,
      165,
      170,
      174,
      177,
      185,
      189,
      197,
      207,
      215,
      218,
      224,
      228,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
