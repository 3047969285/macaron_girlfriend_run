/// 《身骑白马》歌曲深处：第4层右边退入空位，回拨落到原第6层。
abstract final class WhiteDepthCourse {
  static const world = 1;
  static const returnPath = (
    entryRow: 21,
    entryRight: 62,
    catchRow: 31,
    candyColumn: 59,
  );

  /// 原口香糖位已在可选方向，只把会强制撞到的两件抬离走线。
  static const bonus = (gum: (47, 9), plane: (60, 18), superman: (57, 28));

  static String? cue(int column, double row) {
    if (row > 4.9 && row <= 6.15 && column >= 12 && column <= 18) {
      return '跳过木柱，往右下走';
    }
    if (row > 19.9 && row <= returnPath.entryRow + .15) {
      if (column >= 58 && column <= 62) return '右边落下，过台底再向左';
      if (column >= 47 && column <= 55) return '向左下楼，右边也有小路';
    }
    return null;
  }
}
