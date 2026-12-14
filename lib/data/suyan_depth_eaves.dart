/// 《素颜》深处的浅粉雨檐。第一层正常走落仍落在原第二层内侧。
abstract final class SuyanDepthEaves {
  static const left = 38;
  static const right = 41;
  static const row = 8;
  static const heart = 39;
  static const heartRow = row - 3;

  static void place(List<List<String>> grid) {
    grid[row].fillRange(left, right, '=');
    grid[heartRow][heart] = 'H';
  }
}
