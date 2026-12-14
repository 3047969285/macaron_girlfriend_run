/// 《5点20AM》第三关「晨潮平台」：清晨码头，退路不是另一座高架桥。
abstract final class DawnTideCourse {
  static const trigger = 50;
  static const waveOrigin = 83;
  static const signalColumn = 57;
  static const shoreEnd = 54;

  /// 左闭右开：实地挡浪板背后，两侧仍能看到迎面过来的浪头。
  static const breakwater = (left: 65, right: 68);

  static void build(List<List<String>> grid) {
    final g = grid.length - 3;
    for (final x in [25, 47, 95, 119, 144, 178, 208, 225, 241]) {
      grid[g][x] = 'K';
    }
    grid[g - 2].fillRange(6, 14, 'U');
    grid[g - 3][8] = 'N';
    grid[g - 2].fillRange(15, 20, 'D');
    grid[g - 2][34] = '?';
    grid[g][29] = 'E';

    // 大段连续的岸板，别把迎面浪变成再次叠加的跳坑或搬运台。
    // 走挡板后可安全看浪过去；跳过浪头则顺带拿三颗脱离地面的时间标记。
    grid[g - 2].fillRange(55, 59, 'X');
    grid[g - 4].fillRange(65, 67, '=');
    for (final (x, rise) in [(68, 4), (71, 5), (74, 3)]) {
      grid[g - rise][x] = 'C';
    }
    grid[g - 5].fillRange(95, 101, 'X');
    grid[g][105] = 'Y';

    // 出了迎潮段是鱼市里原有的 X→U→O 三拍，然后接换肩与抬头。
    grid[g - 3].fillRange(122, 125, 'X');
    grid[g - 3].fillRange(127, 130, 'U');
    grid[g - 3].fillRange(133, 135, 'O');
    grid[g][128] = 'J';
    grid[g - 2].fillRange(137, 145, 'U');
    grid[g - 3][140] = 'S';
    grid[g][150] = 'A';
    grid[g - 2].fillRange(165, 170, 'U');
    grid[g - 3][168] = 'W';
    grid[g][172] = 'L';
    grid[g - 4].fillRange(183, 186, 'I');
    grid[g - 2].fillRange(179, 183, 'U');

    grid[g][199] = 'T';
    grid[g][214] = 'G';
    grid[g - 2].fillRange(221, 229, 'U');
    grid[g - 3][222] = 'V';
    grid[g][238] = 'H';
    for (final (x, length) in [
      (39, 1),
      (89, 2),
      (116, 1),
      (155, 2),
      (191, 1),
      (234, 2),
    ]) {
      grid[g + 1].fillRange(x, x + length, ' ');
      grid[g + 2].fillRange(x, x + length, ' ');
      grid[g - 3][x] = 'C';
    }
    for (final x in [
      5,
      9,
      13,
      16,
      19,
      22,
      27,
      33,
      35,
      42,
      45,
      48,
      51,
      57,
      62,
      66,
      73,
      80,
      84,
      87,
      93,
      98,
      102,
      110,
      114,
      123,
      126,
      130,
      135,
      138,
      142,
      147,
      152,
      158,
      161,
      165,
      169,
      176,
      180,
      184,
      188,
      194,
      197,
      203,
      206,
      210,
      216,
      219,
      223,
      227,
      230,
      240,
      244,
    ]) {
      if (grid[g][x] == ' ') grid[g][x] = 'C';
    }
  }
}
