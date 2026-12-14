/// 《身骑白马》「白鬃洞穴」沿归途收起驿道旗帜，换成可以从空中流畅闪冲的石洞。
abstract final class WhiteManeCave {
  static const entry = (start: 48, end: 55, rise: 3);
  static const ledge = (start: 55, end: 64, rise: 6);
  static const alcove = (start: 73, end: 82, rise: 6);
  static const buddyColumn = 76;

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [23, 45, 95, 115, 135, 157, 171]) {
      grid[g][x] = 'K';
    }

    // 短低口进洞，再跨倒下的石芽。石心上的问号匣给想停一下的人。
    grid[g - 2].fillRange(12, 17, 'D');
    grid[g][29] = 'E';
    grid[g - 2][35] = '?';
    grid[g - 2].fillRange(5, 9, 'U');

    // 主路线在洞底；沿石凳上镶白纹的高台，可在空中闪冲跨九格到伙伴洞。
    // 普通起跳跨不过这个间距，但在洞底落地还能向前；不加墙和关卡锁。
    for (final shelf in [entry, ledge, alcove]) {
      grid[g + 1 - shelf.rise].fillRange(shelf.start, shelf.end, 'U');
    }
    grid[g - alcove.rise][buddyColumn] = 'N';
    grid[g - alcove.rise][79] = 'C';
    grid[g - alcove.rise - 2][70] = 'C';
    grid[g - 4].fillRange(82, 87, 'X');
    grid[g][77] = 'T';

    // 出洞先看俯冲地点，再沿原曲 X→O→U 松肩。时而宽跳，时而短跳。
    grid[g][103] = 'A';
    grid[g - 2].fillRange(108, 113, 'U');
    grid[g - 3][110] = 'S';
    grid[g - 3].fillRange(119, 122, 'X');
    grid[g - 3].fillRange(124, 126, 'O');
    grid[g - 3].fillRange(129, 132, 'U');
    grid[g - 4][130] = 'W';
    grid[g][142] = 'L';
    grid[g - 2].fillRange(144, 148, 'U');
    grid[g - 2].fillRange(157, 162, 'U');
    grid[g - 3][157] = 'V';
    grid[g][163] = 'G';

    for (final (start, length) in [
      (39, 1),
      (65, 2),
      (88, 1),
      (150, 2),
      (168, 1),
    ]) {
      grid[g + 1].fillRange(start, start + length, ' ');
      grid[g + 2].fillRange(start, start + length, ' ');
      grid[g - 3][start] = 'C';
    }
    for (final x in [
      6,
      9,
      13,
      16,
      20,
      26,
      31,
      34,
      42,
      47,
      50,
      53,
      57,
      60,
      63,
      69,
      73,
      79,
      82,
      85,
      91,
      94,
      98,
      105,
      107,
      112,
      116,
      118,
      122,
      127,
      131,
      137,
      145,
      148,
      152,
      156,
      159,
      165,
      170,
      174,
    ]) {
      grid[g][x] = 'C';
    }
  }
}
