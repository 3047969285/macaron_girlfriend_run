/// 《5点20AM》歌曲深处：使用原地形，在晓报机房侧台借旧弹垫找高处的腕表。
abstract final class DawnDepthCourse {
  static const world = 4;
  static const side = (row: 11, left: 55, spring: 59, upperRow: 4);

  /// 旧顶板仍是实体，送报窗奖励在顶板下，落回原侧台。
  static const delivery = (column: 61, row: 5);

  /// 三个原变身从会踩到的路线上移到现有侧架和净空。
  static const bonus = (gum: (21, 13), plane: (56, 18), superman: (19, 28));

  static String? cue(int column, double row) {
    if (row > 4.8 && row <= 6.15 && column >= 14 && column <= 23) {
      return '跳过中间空口，再往下走';
    }
    if (row > 9.7 && row <= 11.15) {
      if (column >= 55 && column <= 62) return '踩跑鞋，往右拿腕表';
      if (column >= 36 && column <= 51) return '向左下楼，或跳去右边小台';
    }
    return null;
  }
}
