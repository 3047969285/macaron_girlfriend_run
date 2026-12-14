/// 《5点20AM》第八关「灯塔之桥」：桥段里，灯柱指向真正可以纵跳的天井。
abstract final class DawnBeaconCourse {
  static const room = (left: 55, slot: 61, next: 64, right: 73);
  static const beam = 62.5;
  static const clearSections = [
    (14, 22),
    (40, 87),
    (125, 147),
    (197, 218),
    (245, 275),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [23, 39, 51, 89, 118, 146, 176, 210, 242, 267, 295, 326]) {
      grid[g][x] = 'K';
    }
    grid[g - 1].fillRange(6, 13, 'U');
    grid[g - 2][8] = 'N';
    grid[g - 2].fillRange(15, 20, 'D');
    grid[g][33] = 'E';
    // 两片实梁下都能走；由中间天井才能直接纵跳落到右侧观灯桥。
    grid[g - 3].fillRange(room.left, room.slot, '=');
    grid[g - 3].fillRange(room.next, room.right, '=');
    for (var y = g - 6; y < g - 3; y++) {
      grid[y][room.left] = '=';
      grid[y][room.right - 1] = '=';
    }
    grid[g - 4][68] = 'H';
    grid[g - 4][66] = 'C';
    grid[g - 4][70] = 'C';

    grid[g - 5].fillRange(87, 94, 'I');
    grid[g - 3].fillRange(101, 105, 'X');
    grid[g - 3].fillRange(106, 111, 'U');
    grid[g - 3].fillRange(112, 114, 'O');
    grid[g][115] = 'G';
    grid[g - 4].fillRange(127, 134, 'U');
    grid[g - 5][132] = 'W';
    grid[g - 6].fillRange(139, 145, 'X');
    grid[g - 5].fillRange(155, 162, 'I');
    grid[g - 7][174] = 'A';
    grid[g - 2].fillRange(183, 188, 'U');
    grid[g - 3][185] = 'S';
    grid[g - 6].fillRange(195, 201, 'I');
    grid[g][215] = 'T';
    grid[g - 5].fillRange(219, 228, 'U');
    grid[g - 6][224] = 'V';
    grid[g - 5].fillRange(234, 241, 'I');
    grid[g][252] = 'R';
    grid[g - 6].fillRange(264, 271, 'U');
    grid[g - 5].fillRange(279, 286, 'O');
    grid[g - 1].fillRange(293, 298, 'U');
    grid[g - 4].fillRange(304, 312, '=');
    grid[g - 6].fillRange(321, 332, '=');

    for (final (left, wide) in [
      (43, 2),
      (94, 1),
      (122, 2),
      (164, 1),
      (201, 1),
      (270, 2),
      (318, 2),
    ]) {
      grid[g + 1].fillRange(left, left + wide, ' ');
      grid[g + 2].fillRange(left, left + wide, ' ');
    }
    for (var x = 4; x < grid.first.length - 6; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
