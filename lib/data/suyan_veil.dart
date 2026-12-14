/// 「白纱河堤」：副歌前奏的河岸与白纱。石滩一直能走，堤栏上的
/// 白纱标出上层气流区；普通跳跃起飞，按住才借风，松手就回到石滩。
abstract final class SuyanVeil {
  static const launchStart = 57;
  static const launchEnd = 64;
  static const windStart = 64;
  static const windEnd = 83;
  static const windTop = 8.0;
  static const windBottom = 3.25;
  static const terraceStart = 80;
  static const terraceEnd = 92;
  static const terraceRise = 5;
  static const gaps = [(27, 1), (45, 2), (98, 2), (141, 1), (172, 2)];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final (x, n) in gaps) {
      grid[g + 1].fillRange(x, x + n, ' ');
      grid[g + 2].fillRange(x, x + n, ' ');
    }
    for (final (x, n, rise, tile) in const [
      (8, 3, 4, 'U'),
      (13, 3, 4, 'X'),
      (18, 3, 4, 'O'),
      (37, 4, 5, 'U'),
      (51, 4, 1, 'U'),
      (launchStart, launchEnd - launchStart, 2, 'U'),
      (terraceStart, terraceEnd - terraceStart, terraceRise, 'U'),
      (92, 4, 3, 'X'),
      (116, 4, 3, 'D'),
      (125, 6, 6, 'U'),
      (132, 3, 6, 'I'),
      (152, 7, 5, 'U'),
      (159, 3, 2, 'X'),
      (182, 5, 3, 'U'),
    ]) {
      grid[g + 1 - rise].fillRange(x, x + n, tile);
    }
    grid[g - 5][windStart] = '%';
    for (final (x, rise, marker) in const [
      (19, 4, 'N'),
      (22, 0, 'K'),
      (120, 0, 'K'),
      (153, 0, 'K'),
      (33, 0, 'E'),
      (53, 1, 'C'),
      (60, 2, 'C'),
      (73, 0, 'K'),
      (81, terraceRise, 'C'),
      (85, terraceRise, 'H'),
      (90, terraceRise, 'W'),
      (109, 0, 'G'),
      (105, 0, 'K'),
      (129, 6, 'V'),
      (147, 0, 'R'),
      (153, 5, 'S'),
      (162, 0, 'Y'),
      (180, 0, 'J'),
      (188, 0, 'K'),
    ]) {
      grid[g - rise][x] = marker;
    }
    for (var x = 5; x < grid.first.length - 5; x += 4) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
