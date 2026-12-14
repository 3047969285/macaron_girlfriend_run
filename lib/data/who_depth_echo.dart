/// 《谁》深处：反向回到原缺口，松开方向落进回声井，再沿左侧落回第三层。
abstract final class WhoDepthEcho {
  static const row = 14;
  static const left = 42;
  static const right = 46;
  static const heart = 43;
  static const mouth = (left: 44, right: 48);

  static void place(List<List<String>> grid) {
    grid[row].fillRange(left, right, '=');
    grid[row - 1][heart] = 'H';
  }
}
