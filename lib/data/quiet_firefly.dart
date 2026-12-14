/// 「萤火平台」是《静悄悄》的间奏：池边照常跑，芦苇上方两团萤火
/// 轮流发亮。亮起时叶面托住脚，颜色变暖时提示即将熄灭。
abstract final class QuietFirefly {
  static const amber = ':';
  static const jade = ';';
  static const launch = (left: 119, right: 128, rise: 2);
  static const first = (left: 132, right: 139, rise: 4, marker: amber);
  static const second = (left: 144, right: 150, rise: 4, marker: jade);
  static const shelter = (left: 154, right: 166, rise: 6);
  static const heart = 160;

  static const gaps = [
    (32, 2),
    (63, 1),
    (89, 2),
    (108, 1),
    (169, 2),
    (202, 1),
    (236, 2),
    (254, 1),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, marker) in [
      (9, 4, 4, 'U'),
      (15, 3, 4, 'O'),
      (20, 4, 4, 'X'),
      (45, 5, 2, 'U'),
      (74, 4, 5, 'U'),
      (95, 6, 3, 'D'),
      (103, 3, 3, 'X'),
      (114, 4, 1, 'U'),
      (launch.left, launch.right - launch.left, launch.rise, 'U'),
      (first.left, first.right - first.left, first.rise, first.marker),
      (second.left, second.right - second.left, second.rise, second.marker),
      (shelter.left, shelter.right - shelter.left, shelter.rise, 'U'),
      (178, 6, 2, 'U'),
      (185, 4, 5, 'X'),
      (209, 6, 3, 'U'),
      (221, 5, 5, 'U'),
      (226, 3, 3, 'O'),
      (243, 5, 5, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, marker);
    }
    for (final (x, rise, marker) in [
      (16, 4, 'N'),
      (24, 0, 'K'),
      (44, 0, 'E'),
      (58, 0, 'K'),
      (71, 0, 'T'),
      (75, 6, 'V'),
      (84, 0, 'K'),
      (94, 0, 'K'),
      (103, 0, 'H'),
      (112, 0, 'K'),
      (136, 0, 'K'),
      (165, 0, 'K'),
      (122, launch.rise, 'C'),
      (134, first.rise, 'C'),
      (137, first.rise, 'C'),
      (147, second.rise, 'C'),
      (156, shelter.rise, 'C'),
      (heart, shelter.rise, 'H'),
      (163, shelter.rise, 'W'),
      (184, 0, 'R'),
      (193, 0, 'K'),
      (214, 0, 'Y'),
      (222, 5, 'S'),
      (229, 0, 'K'),
      (244, 0, 'J'),
      (260, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
