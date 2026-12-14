/// 《静悄悄》第二关「轻声台阶」。水边矮路一次只看下一块落脚点，
/// 台上一路跟着纸鹊和风铃渐渐爬高；两路走的是同一段悄悄心动。
abstract final class QuietSteps {
  static const streamGaps = [(53, 2), (62, 1), (71, 2), (85, 2), (95, 1)];
  static const reedArch = (76, 81);
  static const stairTreads = [
    (50, 4, 2),
    (56, 5, 5),
    (64, 6, 6),
    (72, 4, 7),
    (79, 5, 6),
    (87, 5, 5),
    (94, 5, 3),
  ];

  static void build(List<List<String>> grid) {
    final ground = grid.length - 3;
    for (final x in [30, 47, 66, 102, 123, 146, 166, 192]) {
      grid[ground][x] = 'K';
    }
    for (final (x, enemy) in [
      (40, 'E'),
      (114, 'L'),
      (137, 'T'),
      (161, 'G'),
      (187, 'J'),
    ]) {
      grid[ground][x] = enemy;
    }
    for (final (x, length) in [...streamGaps, (154, 1), (173, 2)]) {
      grid[ground + 1].fillRange(x, x + length, ' ');
      grid[ground + 2].fillRange(x, x + length, ' ');
    }
    grid[ground - 2].fillRange(reedArch.$1, reedArch.$2, 'D');

    // 歌曲约定的 U、O、X 只出现在岸边，是开场的小休息台，不跨水、不运送主线。
    for (final (x, length, rise, tile) in const [
      (14, 5, 2, 'U'),
      (22, 4, 3, 'U'),
      (28, 4, 4, 'U'),
      (34, 2, 4, 'O'),
      (40, 4, 4, 'X'),
      (107, 4, 3, 'U'),
      (129, 6, 5, 'U'),
      (193, 5, 3, 'U'),
    ]) {
      grid[ground + 1 - rise].fillRange(x, x + length, tile);
    }
    for (final (x, length, rise) in stairTreads) {
      grid[ground + 1 - rise].fillRange(x, x + length, 'U');
      // 单粒花标注踏板中心，方向由实际落脚点提示，而不是用箭头盖住路。
      grid[ground - rise][x + length ~/ 2] = 'C';
    }

    for (final (x, rise, item) in const [
      (45, 0, 'H'),
      (66, 6, 'W'),
      (80, 6, 'H'),
      (99, 0, 'H'),
      (108, 3, 'N'),
      (109, 3, 'S'),
      (132, 5, 'V'),
      (149, 0, 'H'),
    ]) {
      grid[ground - rise][x] = item;
    }
    for (final x in [
      6,
      10,
      19,
      27,
      33,
      37,
      44,
      49,
      51,
      52,
      55,
      59,
      61,
      63,
      69,
      71,
      74,
      77,
      79,
      82,
      83,
      86,
      91,
      94,
      96,
      100,
      105,
      111,
      118,
      127,
      131,
      139,
      143,
      150,
      153,
      155,
      159,
      164,
      168,
      172,
      175,
      178,
      184,
      187,
      192,
      198,
      201,
      204,
      206,
    ]) {
      if (grid[ground][x] == ' ') grid[ground][x] = 'C';
    }
  }
}
