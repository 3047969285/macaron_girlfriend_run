/// 《素颜》的最后一段回到老街。屋面可绕到 Boss 对侧；地面仍可直接起跳。
abstract final class SuyanHeartGarden {
  static const bossColumn = 160;
  static const roofStart = 150;
  static const roofEnd = 164;
  static const flowerbed = 166;

  static void place(List<List<String>> grid) {
    final ground = grid.length - 3;
    final roof = grid[ground - 3];
    for (var column = roofStart; column < roofEnd; column++) {
      if (roof[column] == ' ') roof[column] = '=';
    }
    roof.fillRange(roofEnd, flowerbed + 2, ' ');
    grid[ground][flowerbed] = '#';
    // 回到旧街后改成一重一轻两道障碍，离开车点不用连续冲撞重怪。
    if (grid[ground][239] == 'R') grid[ground][239] = 'E';
  }
}
