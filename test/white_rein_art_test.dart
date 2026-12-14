import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/enemy_kind.dart';
import 'package:macaron_girlfriend_run/data/white_rein_pasture.dart';
import 'package:macaron_girlfriend_run/game/render/white_rein_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('两块鞍毯只在分岔搭载，复用同一幅静态绘图', () {
    const back = WhiteReinPasture.back;
    const front = WhiteReinPasture.forward;
    expect(WhiteReinArt.deckAt(back.start), isNotNull);
    expect(WhiteReinArt.deckAt(front.start), isNotNull);
    expect(
      WhiteReinArt.deckAt(back.start),
      same(WhiteReinArt.deckAt(back.start)),
    );
    expect(
      WhiteReinArt.deckAt(front.start),
      isNot(same(WhiteReinArt.deckAt(back.start))),
    );
    expect(WhiteReinArt.deckAt(WhiteReinPasture.spring.col), isNull);
    final recorder = PictureRecorder();
    WhiteReinArt.drawPasture(Canvas(recorder), 1248);
    recorder.endRecording().dispose();
  });

  test('草卷、木马与鞍毯甲只替换本关，缩壳及腾空状态仍可分辨', () async {
    const sizes = {
      EnemyKind.roller: Size(46, 46),
      EnemyKind.hopper: Size(42, 36),
      EnemyKind.shell: Size(48, 40),
    };
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const span = 64;
    for (final kind in EnemyKind.values) {
      expect(WhiteReinArt.applies(1, 2, kind), sizes.containsKey(kind));
      expect(WhiteReinArt.applies(1, 1, kind), isFalse);
      expect(WhiteReinArt.applies(2, 2, kind), isFalse);
    }
    for (final (column, kind) in sizes.keys.indexed) {
      for (var i = 0; i < 6; i++) {
        canvas.save();
        canvas.translate(column * span + 32, i * span + 55);
        WhiteReinArt.drawFoalYardEnemy(
          canvas,
          kind: kind,
          hitSize: sizes[kind]!,
          phase: i == 1 ? 1.1 : 0,
          distance: i == 1 ? 10 : 0,
          warning: i == 2,
          airborne: i == 3,
          guarding: i == 4 && kind == EnemyKind.shell,
          hp: i == 5 ? 1 : 2,
        );
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    final width = span * sizes.length;
    final image = await picture.toImage(width, span * 6);
    final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    picture.dispose();

    for (final (column, kind) in sizes.keys.indexed) {
      final size = sizes[kind]!;
      final clip = Rect.fromLTWH(
        32 - size.width / 2,
        55 - size.height,
        size.width,
        size.height,
      );
      var visible = 0;
      final diff = List.filled(6, 0);
      for (var y = 0; y < span; y++) {
        for (var x = 0; x < span; x++) {
          final i = y * width + column * span + x;
          final rest = bytes.getUint32(i * 4);
          if (rest & 255 != 0) visible++;
          for (var f = 1; f < 6; f++) {
            final pixel = bytes.getUint32((i + width * span * f) * 4);
            if (pixel != rest) diff[f]++;
            if ((pixel | rest) & 255 != 0 &&
                !clip.contains(Offset(x.toDouble(), y.toDouble()))) {
              fail('$kind 状态 $f 超出原命中区');
            }
          }
        }
      }
      expect(visible, greaterThan(395));
      expect(diff[1], greaterThan(35));
      expect(diff[2], greaterThan(170));
      if (kind == EnemyKind.hopper) expect(diff[3], greaterThan(90));
      if (kind == EnemyKind.shell) {
        expect(diff[4], greaterThan(400));
        expect(diff[5], greaterThan(33));
      }
    }
  });
}
