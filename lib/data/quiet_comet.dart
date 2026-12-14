/// 「流星滑道」是副歌 B 的快节奏路段。跑过高处的星砂能借惯性一跃跨过
/// 宽口；若不用星砂，池岸仍用普通跑跳到达同一面旗帜。
abstract final class QuietComet {
  static const marker = '{';
  static const track = (left: 94, right: 111, rise: 5);
  static const ledge = (left: 123, right: 142, rise: 5);
  static const heart = 130;
  static const gaps = [(28, 1), (51, 2), (76, 1), (148, 2), (184, 1), (210, 2)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, tile) in [
      (10, 4, 4, 'U'),
      (16, 3, 4, 'O'),
      (21, 4, 4, 'X'),
      (42, 6, 3, 'U'),
      (82, 10, 2, 'U'),
      (track.left, track.right - track.left, track.rise, marker),
      (ledge.left, 15, ledge.rise, 'U'),
      (138, 4, ledge.rise, 'X'),
      (145, 4, 6, 'I'),
      (154, 6, 2, 'U'),
      (173, 4, 5, 'X'),
      (177, 4, 7, 'U'),
      (188, 6, 3, 'O'),
      (198, 5, 5, 'U'),
      (216, 6, 3, 'U'),
      (232, 4, 6, 'I'),
      (237, 5, 5, 'X'),
      (248, 6, 2, 'O'),
      (256, 5, 7, 'U'),
      (277, 5, 3, 'D'),
      (284, 6, 2, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, tile);
    }
    for (final (x, rise, tile) in [
      (17, 4, 'N'),
      (22, 0, 'K'),
      (36, 0, 'E'),
      (45, 0, 'K'),
      (55, 0, 'K'),
      (69, 0, 'T'),
      (73, 0, 'K'),
      (86, 2, 'C'),
      (96, track.rise, 'C'),
      (100, track.rise, 'C'),
      (108, track.rise, 'C'),
      (heart, ledge.rise, 'H'),
      (136, ledge.rise, 'W'),
      (142, 0, 'K'),
      (156, 0, 'K'),
      (162, 0, 'G'),
      (178, 7, 'S'),
      (180, 0, 'K'),
      (193, 0, 'R'),
      (200, 6, 'V'),
      (204, 0, 'K'),
      (218, 0, 'K'),
      (225, 0, 'Y'),
      (238, 0, 'K'),
      (252, 0, 'K'),
      (264, 0, 'J'),
      (270, 0, 'K'),
      (283, 0, 'K'),
      (291, 0, 'K'),
    ]) {
      grid[g - rise][x] = tile;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
