/// 《静悄悄·歌曲深处》保留原八层路线。第三层的右端伸出一间花室，
/// 正常向左下探不会遇到矮檐；想进花室才用原蹲键。
abstract final class QuietDepthGarden {
  static const shelfRow = 16;
  static const first = 44;
  static const eavesEnd = 47;
  static const alcoveEnd = 51;
  static const heart = 49;

  static void attach(List<List<String>> grid) {
    final platform = grid[shelfRow];
    final eaves = grid[shelfRow - 2];
    final pocket = grid[shelfRow - 1];
    platform.fillRange(first, alcoveEnd + 1, '=');
    eaves.fillRange(first, eavesEnd, 'D');
    eaves[alcoveEnd] = '=';
    pocket[alcoveEnd] = '=';
    pocket[heart - 1] = 'C';
    pocket[heart] = 'H';
  }
}
