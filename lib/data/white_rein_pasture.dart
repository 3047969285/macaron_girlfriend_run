/// 《身骑白马》第三关「缰绳弹跳」。场内只靠普通摇杆左右与原有弹簧。
abstract final class WhiteReinPasture {
  static const spring = (col: 73, rise: 3);
  static const back = (start: 62, end: 69, rise: 9, heart: 65);
  static const forward = (start: 79, end: 86, rise: 6);

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [22, 39, 62, 89, 107, 131, 151, 172, 189]) {
      grid[g][x] = 'K';
    }

    // 驯练场入口先是一段可掉落的草垛和一座上行饲料台，地面有直接入口。
    grid[g - 2].fillRange(4, 10, 'X');
    grid[g - 3][6] = 'N';
    grid[g - 4].fillRange(14, 17, 'I');
    grid[g - 5].fillRange(19, 23, '=');
    grid[g - 6].fillRange(24, 28, 'X');
    grid[g][28] = 'E';
    grid[g][46] = 'Y';
    grid[g - 4][51] = '?';
    grid[g - 2].fillRange(52, 56, 'O');

    // 上鞍凳踩原弹簧：向前落到矮鞍台，反向能上更高的草棚取心。
    // 草棚比普通跳可及处更高；两边掉回地面都没有强制掉命。
    grid[g + 1 - spring.rise].fillRange(68, 77, 'U');
    grid[g - spring.rise][spring.col] = 'S';
    grid[g + 1 - back.rise].fillRange(back.start, back.end, 'U');
    grid[g - back.rise][back.heart] = 'H';
    grid[g + 1 - forward.rise].fillRange(forward.start, forward.end, 'X');
    grid[g - forward.rise][81] = 'C';
    grid[g - forward.rise][83] = 'C';
    grid[g - forward.rise][85] = 'C';
    grid[g - 3][86] = 'C';
    grid[g].fillRange(86, 91, 'X');
    grid[g][96] = 'L';

    // 三短拍在驯练场后，和前面的掉头练习分开。
    grid[g - 5].fillRange(109, 114, '=');
    grid[g - 3].fillRange(118, 121, 'X');
    grid[g - 3].fillRange(123, 125, 'O');
    grid[g - 3].fillRange(129, 132, 'U');
    grid[g][126] = 'G';
    grid[g][138] = 'J';
    grid[g - 2].fillRange(142, 146, 'U');
    grid[g - 3][143] = 'W';
    grid[g][160] = 'A';
    grid[g][168] = 'T';
    grid[g - 2].fillRange(154, 160, 'U');
    grid[g - 3][157] = 'V';
    grid[g - 2].fillRange(176, 181, 'D');

    for (final (x, length) in [
      (35, 1),
      (56, 2),
      (104, 1),
      (147, 2),
      (187, 1),
    ]) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
      grid[g - 3][x] = 'C';
    }
    for (final x in [
      7,
      9,
      12,
      14,
      17,
      20,
      24,
      26,
      31,
      34,
      37,
      41,
      44,
      49,
      52,
      54,
      59,
      64,
      67,
      70,
      74,
      76,
      79,
      82,
      85,
      88,
      92,
      94,
      98,
      101,
      109,
      112,
      117,
      120,
      125,
      128,
      133,
      136,
      141,
      145,
      150,
      153,
      155,
      162,
      165,
      170,
      175,
      178,
      184,
      186,
      190,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
