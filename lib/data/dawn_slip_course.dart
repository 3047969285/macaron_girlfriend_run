/// 《5点20AM》第七关「海风滑道」：副歌 B 的风沿海堤横吹，不把人托上天。
abstract final class DawnSlipCourse {
  static const deck = (left: 56, right: 72, rise: 1);
  static const ledge = (left: 73, right: 84, rise: 4);
  static const drift = 173.0;
  static const clearSections = [
    (16, 23),
    (41, 89),
    (135, 162),
    (198, 215),
    (256, 275),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [17, 38, 51, 89, 116, 142, 172, 198, 227, 257, 285, 310]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(6, 15, 'U');
    grid[g - 3][10] = 'N';
    grid[g - 2].fillRange(17, 22, 'D');
    grid[g][29] = 'E';
    grid[g - 4].fillRange(36, 42, '=');
    grid[g - deck.rise].fillRange(deck.left, deck.right, 'j');
    grid[g - ledge.rise].fillRange(ledge.left, ledge.right, 'U');
    grid[g - 5][80] = 'H';
    grid[g - 5][78] = 'C';
    grid[g - 5][82] = 'C';
    grid[g - 7].fillRange(95, 104, 'I');
    grid[g - 3].fillRange(110, 114, 'X');
    grid[g - 3].fillRange(115, 120, 'U');
    grid[g - 3].fillRange(121, 123, 'O');
    grid[g][109] = 'G';
    grid[g - 4].fillRange(136, 144, 'U');
    grid[g - 5][142] = 'W';
    grid[g - 6].fillRange(148, 155, 'X');
    grid[g - 5].fillRange(165, 174, 'I');
    grid[g - 6][181] = 'A';
    grid[g - 2].fillRange(186, 193, 'U');
    grid[g - 3][190] = 'S';
    grid[g - 5].fillRange(196, 204, 'O');
    grid[g][216] = 'T';
    grid[g - 4].fillRange(219, 229, 'U');
    grid[g - 5][225] = 'V';
    grid[g - 5].fillRange(237, 244, 'X');
    grid[g][249] = 'R';
    grid[g - 6].fillRange(261, 271, 'I');
    grid[g - 1].fillRange(278, 285, 'U');
    grid[g - 5].fillRange(297, 307, 'O');
    for (final (x, count) in [
      (43, 2),
      (94, 1),
      (130, 1),
      (159, 2),
      (203, 2),
      (273, 1),
      (301, 1),
    ]) {
      grid[g + 1].fillRange(x, x + count, ' ');
      grid[g + 2].fillRange(x, x + count, ' ');
    }
    for (var x = 4; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ' && grid[g + 1][x] == '#') grid[g][x] = 'C';
    }
  }
}
