/// 「微光桥」把《素颜》主歌二的温暖回忆放在桥下。握住灯环沿绳移动，
/// 在窗边松手可落入小露台；浅溪岸的跑道仍然独立。
abstract final class SuyanLightBridge {
  static const railMarker = '[';
  static const rail = (left: 93, right: 117, rise: 9);
  static const porch = (left: 84, right: 93, rise: 3);
  static const balcony = (left: 110, right: 125, rise: 6);
  static const heart = 115;
  static const gaps = [
    (29, 2),
    (53, 1),
    (75, 2),
    (132, 2),
    (157, 1),
    (185, 2),
    (216, 1),
    (234, 2),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, tile) in [
      (9, 3, 4, 'U'),
      (14, 3, 4, 'X'),
      (19, 4, 4, 'O'),
      (42, 6, 3, 'U'),
      (60, 4, 5, 'X'),
      (79, 5, 1, 'U'),
      (porch.left, porch.right - porch.left, porch.rise, 'U'),
      (rail.left, rail.right - rail.left, rail.rise, railMarker),
      (balcony.left, balcony.right - balcony.left, balcony.rise, 'U'),
      (126, 4, 5, 'O'),
      (139, 6, 3, 'D'),
      (150, 5, 7, 'I'),
      (164, 6, 2, 'U'),
      (175, 5, 6, 'U'),
      (192, 5, 5, 'X'),
      (200, 9, 3, 'O'),
      (220, 7, 5, 'U'),
      (239, 6, 3, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, tile);
    }
    for (final (x, rise, marker) in [
      (15, 4, 'N'),
      (24, 0, 'K'),
      (38, 0, 'E'),
      (47, 0, 'K'),
      (61, 0, 'K'),
      (66, 0, 'T'),
      (71, 0, 'K'),
      (81, 1, 'C'),
      (88, porch.rise, 'C'),
      (112, balcony.rise, 'C'),
      (heart, balcony.rise, 'H'),
      (122, balcony.rise, 'W'),
      (116, 0, 'K'),
      (128, 0, 'K'),
      (138, 0, 'K'),
      (149, 0, 'K'),
      (152, 7, 'S'),
      (163, 0, 'G'),
      (170, 0, 'K'),
      (177, 7, 'V'),
      (179, 0, 'R'),
      (189, 0, 'K'),
      (201, 0, 'Y'),
      (211, 0, 'K'),
      (225, 0, 'J'),
      (230, 0, 'K'),
      (241, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
