import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';

void main() {
  test('each song puts its own platform phrase into playable maps', () {
    final phrases = <String>{};
    for (var world = 0; world < 9; world++) {
      final phrase = SongProfile.of(world).platformPhrase;
      if (world < 6) expect(phrases.add(phrase), isTrue);
      for (var level = 0; level < 10; level++) {
        final map = LevelCatalog.loadBase(world, level);
        final row = map.rows[map.height - 6];
        final columns = RegExp(r'U+|X+|O+').allMatches(row).toList();
        expect(
          columns.map((column) => row[column.start]).join(),
          phrase,
          reason: 'world $world level $level',
        );
        if (world < 6) {
          expect(columns[1].start - columns[0].start, lessThanOrEqualTo(6));
          expect(columns[2].start - columns[1].start, lessThanOrEqualTo(6));
        }
      }
    }
  });
}
