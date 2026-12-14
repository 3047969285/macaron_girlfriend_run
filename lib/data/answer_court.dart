/// 《谁》「未说的答案」的终章：想从高处落踩，也可以沿原地面迎战。
abstract final class AnswerCourt {
  static const bossColumn = 178;
  static const deckMarker = '+';
  static const decks = [
    (left: 164, right: 168, rise: 2),
    (left: 171, right: 177, rise: 4),
  ];
  static const alcove = (left: 159, right: 162, rise: 4);
  static const heartColumn = 160;

  static void place(List<List<String>> grid) {
    final floor = grid.length - 2;
    for (final deck in [...decks, alcove]) {
      grid[floor - deck.rise - 1].fillRange(deck.left, deck.right, deckMarker);
    }
    grid[floor - alcove.rise - 2][heartColumn] = 'H';
  }
}
