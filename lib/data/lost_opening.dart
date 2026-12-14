import 'package:macaron_girlfriend_run/data/song_world_theme.dart';

/// 《Lost》迷途门廊。只有这张地图使用灯杆，另一座 Lost 世界沿用蓝雾入口。
abstract final class LostOpening {
  // (灯柱所在列, 站立面离街道的高度, 灯指向的实台列)。只标记糖线能抓住的砖。
  static const lights = [
    (12, 0, 15),
    (22, 3, 25),
    (110, 3, 107),
    (154, 0, 157),
  ];

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [44, 83, 98, 120, 138, 152, 182, 199, 217]) {
      grid[g][x] = 'K';
    }
    for (final (x, kind) in [
      (35, 'T'),
      (59, 'E'),
      (74, 'Y'),
      (130, 'R'),
      (170, 'L'),
      (192, 'J'),
    ]) {
      grid[g][x] = kind;
    }

    // 夜色里的路：抓第一盏灯，连续拾满一串，糖线立即接到第二盏。
    // 没对准仍能从街上越过埋伏；碎台不会封住地面出口。
    grid[g - 2].fillRange(15, 15 + SongWorldTheme.rewardInterval, '=');
    grid[g - 3].fillRange(15, 15 + SongWorldTheme.rewardInterval, 'C');
    grid[g - 5].fillRange(25, 30, '=');
    grid[g - 6][27] = 'C';
    grid[g - 2].fillRange(33, 39, 'X');
    grid[g - 3][36] = 'C';
    grid[g - 2].fillRange(49, 54, 'U');
    grid[g - 3][51] = 'S';
    grid[g - 6].fillRange(58, 65, 'U');
    grid[g - 7][60] = 'N';
    for (final x in [40, 42, 46, 48, 55, 57, 61, 63, 65, 78, 80, 85, 87]) {
      grid[g][x] = 'C';
    }

    // 游走与迷失：路过心形窗再跳上单向灯架，回头对准灯能拉回三格高的心房。
    // 拿心后直接朝右跑，落回原灯架。直行或掉下去都能继续，不要传送门。
    grid[g - 5].fillRange(103, 108, '=');
    grid[g - 6][104] = 'H';
    grid[g - 2].fillRange(109, 117, 'U');
    grid[g - 3].fillRange(109, 117, 'C');
    grid[g - 2].fillRange(136, 140, 'X');
    grid[g - 5].fillRange(141, 146, 'U');
    grid[g - 2].fillRange(144, 149, 'D');
    for (final x in [95, 101, 107, 118, 123, 125, 135, 142, 145, 147, 150]) {
      grid[g][x] = 'C';
    }

    // 远去的灯光：摆渡 O → 歇脚 U → 碎台 X，从巡逻的双壳上方掠过。
    grid[g - 2].fillRange(157, 162, '=');
    grid[g - 3][160] = 'W';
    grid[g - 3].fillRange(164, 166, 'O');
    grid[g - 3].fillRange(170, 173, 'U');
    grid[g - 3].fillRange(175, 179, 'X');
    for (final x in [164, 170, 172, 175, 177]) {
      grid[g - 4][x] = 'C';
    }
    grid[g - 2].fillRange(209, 213, 'U');
    grid[g - 3][210] = 'V';
    grid[g - 5].fillRange(213, 218, 'U');
    for (final x in [
      156,
      161,
      165,
      167,
      176,
      178,
      180,
      184,
      186,
      197,
      201,
      214,
      216,
      224,
      226,
    ]) {
      grid[g][x] = 'C';
    }
    for (final (start, length) in [(90, 2), (203, 2), (221, 1)]) {
      for (var x = start; x < start + length; x++) {
        grid[g + 1][x] = grid[g + 2][x] = ' ';
        grid[g - 2][x] = 'C';
      }
    }
  }
}
