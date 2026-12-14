/// 「静夜王座」沿用原扑击 Boss。中庭不设夹脚洞或低顶；两翼石台
/// 只是落脚点，走地面能打，跳上两翼也能借高度落到头顶。
abstract final class QuietThroneArena {
  static const wings = [
    (start: -12, end: -8, rise: 3),
    (start: -7, end: -4, rise: 4),
    (start: 5, end: 8, rise: 3),
    (start: 9, end: 13, rise: 5),
  ];

  static void build(List<List<String>> grid) {
    final mid = grid.first.length ~/ 2;
    final g = grid.length - 3;
    for (var y = g - 7; y <= g; y++) {
      grid[y].fillRange(mid - 15, mid + 16, ' ');
    }
    grid[g + 1].fillRange(mid - 15, mid + 16, '#');
    grid[g + 2].fillRange(mid - 15, mid + 16, '#');
    for (final wing in wings) {
      grid[g + 1 - wing.rise].fillRange(mid + wing.start, mid + wing.end, '=');
    }
    for (final (offset, rise, marker) in const [
      (-14, 0, 'K'),
      (-11, 3, 'N'),
      (-10, 3, 'C'),
      (-6, 4, 'C'),
      (0, 0, 'B'),
      (6, 3, 'C'),
      (10, 5, 'C'),
      (11, 5, 'H'),
    ]) {
      grid[g - rise][mid + offset] = marker;
    }
  }
}
