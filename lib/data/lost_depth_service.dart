/// 《Lost·歌曲深处》：第二层旧走道右端照常落回第三层。
/// 可选检修路要先跳过三格水面上窄台，再往外落到宽接台，
/// 由接台右边回到第四层。两段新台不占原来任一安全落脚点。
abstract final class LostDepthService {
  static const upperRow = 11;
  static const throat = (left: 47, right: 50);
  static const catchRow = 16;
  static const catcher = (left: 52, right: 59);
  static const heart = 55;

  static void attach(List<List<String>> grid) {
    grid[upperRow].fillRange(throat.left, throat.right, '=');
    grid[catchRow].fillRange(catcher.left, catcher.right, '=');
    grid[catchRow - 1][catcher.left + 1] = 'C';
    grid[catchRow - 1][heart] = 'H';
    grid[catchRow - 1][catcher.right - 2] = 'C';
  }
}
