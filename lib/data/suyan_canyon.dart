/// 「淡妆峡谷」为《素颜》的间奏：溪边有正常跑道，喜欢探索可从峡口入内，
/// 沿两面有浅色纹路的岩壁反跳，在高处遇见风中的约定。
abstract final class SuyanCanyon {
  static const wallMarker = '^';
  static const extraRows = 4;
  static const leftWall = (col: 101, top: 13, bottom: 5);
  static const rightWall = (col: 108, top: 10, bottom: 4);
  static const overlook = (left: 109, right: 124, rise: 12);
  static const heart = 115;
  static const gaps = [
    (31, 2),
    (53, 1),
    (77, 2),
    (129, 1),
    (151, 2),
    (179, 1),
    (202, 2),
    (218, 1),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, length, rise, marker) in [
      (9, 4, 4, 'U'),
      (15, 3, 4, 'X'),
      (20, 3, 4, 'O'),
      (45, 5, 3, 'U'),
      (58, 5, 2, 'U'),
      (65, 6, 3, 'D'),
      (83, 6, 5, 'I'),
      (94, 5, 2, 'U'),
      (103, 4, 3, 'U'),
      (overlook.left, overlook.right - overlook.left, overlook.rise, 'U'),
      (124, 7, 6, 'U'),
      (138, 7, 5, 'X'),
      (157, 4, 2, 'U'),
      (165, 6, 5, 'U'),
      (185, 5, 3, 'O'),
      (193, 5, 6, 'U'),
      (207, 5, 2, 'U'),
      (221, 5, 5, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + length, marker);
    }
    for (final wall in [leftWall, rightWall]) {
      for (var r = wall.bottom; r <= wall.top; r++) {
        grid[g + 1 - r][wall.col] = '=';
      }
    }
    // 实体使用普通石砖，内侧两个标记表示可反跳的路线，不另加看不见的砖。
    grid[g - 5][leftWall.col + 1] = wallMarker;
    grid[g - 5][rightWall.col - 1] = wallMarker;
    for (final (x, rise, marker) in [
      (12, 4, 'N'),
      (24, 0, 'K'),
      (41, 0, 'E'),
      (48, 0, 'K'),
      (61, 0, 'K'),
      (83, 0, 'K'),
      (89, 0, 'T'),
      (95, 0, 'K'),
      (104, 3, 'C'),
      (107, 3, 'C'),
      (111, overlook.rise, 'C'),
      (heart, overlook.rise, 'H'),
      (120, overlook.rise, 'W'),
      (123, 0, 'K'),
      (134, 0, 'K'),
      (141, 6, 'V'),
      (146, 0, 'G'),
      (158, 0, 'K'),
      (168, 5, 'S'),
      (173, 0, 'R'),
      (185, 0, 'K'),
      (194, 0, 'Y'),
      (208, 0, 'K'),
      (213, 0, 'J'),
      (224, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
