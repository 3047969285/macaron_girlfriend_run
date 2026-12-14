/// 《静悄悄》主歌 B 的「无声回廊」。空木地板传脚步，跑过会惊动纸蛾；
/// 从廊梁抄近路可以不惊动它，在花格窗边再落回池岸。
abstract final class QuietHall {
  static const boardMarker = '}';
  static const boards = (left: 104, right: 113);
  static const roost = 116;
  static const balcony = (left: 118, right: 131, rise: 6);
  static const heart = 124;
  static const gaps = [
    (29, 1),
    (56, 2),
    (80, 1),
    (135, 2),
    (165, 1),
    (193, 2),
    (222, 1),
    (256, 2),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, length, rise, marker) in [
      (10, 4, 4, 'U'),
      (16, 3, 4, 'O'),
      (21, 4, 4, 'X'),
      (46, 5, 3, 'U'),
      (61, 6, 3, 'D'),
      (76, 3, 5, 'I'),
      (88, 6, 2, 'U'),
      (94, 8, 3, 'U'),
      (104, 10, 5, 'U'),
      (balcony.left, balcony.right - balcony.left, balcony.rise, 'U'),
      (153, 5, 5, 'U'),
      (172, 4, 3, 'X'),
      (181, 8, 2, 'U'),
      (203, 4, 6, 'U'),
      (214, 5, 5, 'X'),
      (238, 5, 3, 'U'),
      (246, 6, 5, 'O'),
      (269, 6, 4, 'I'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + length, marker);
    }
    grid[g].fillRange(boards.left, boards.right, boardMarker);
    for (final (x, rise, marker) in [
      (17, 4, 'N'),
      (20, 0, 'K'),
      (40, 0, 'E'),
      (48, 0, 'K'),
      (73, 0, 'T'),
      (84, 0, 'K'),
      (90, 2, 'C'),
      (109, 5, 'C'),
      (heart, balcony.rise, 'H'),
      (128, balcony.rise, 'W'),
      (126, 0, 'K'),
      (140, 0, 'K'),
      (148, 0, 'G'),
      (154, 5, 'S'),
      (161, 0, 'K'),
      (174, 0, 'R'),
      (184, 0, 'K'),
      (199, 0, 'Y'),
      (205, 7, 'V'),
      (214, 0, 'K'),
      (231, 0, 'J'),
      (242, 0, 'K'),
      (266, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
