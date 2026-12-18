import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/letter_bird.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';
import 'package:macaron_girlfriend_run/ui/run_story.dart';

void main() {
  for (final hz in [30, 60, 120]) {
    test('走过一段再等，给相册让出字幕，同一段路只回应一次 $hz Hz', () {
      var heard = 0;
      final walk = WalkingPace()..remember(0, '回头', () => heard++);
      void wait(int frames, {bool blocked = false}) {
        for (var frame = 0; frame < frames; frame++) {
          walk.advance(
            80,
            1 / hz,
            walking: true,
            waiting: true,
            blocked: blocked,
          );
        }
      }

      wait(2 * hz, blocked: true);
      wait(hz);
      expect(walk.replyAge, isNull);
      wait(hz ~/ 2);
      expect(walk.line, isNull);
      wait(hz);
      expect(walk.line, '回头');
      expect(heard, 1);
      wait(10 * hz);
      expect(walk.line, isNull);
      wait(3 * hz);
      expect(heard, 1);
    });
  }

  test('跳跃、复活和瞬移不误触发，落地走回去才有回应', () {
    final walk = WalkingPace()..remember(0, '走慢点', () {});
    void step(double x, {bool ground = true}) => walk.advance(
      x,
      1 / 60,
      walking: ground,
      waiting: false,
      blocked: false,
    );
    step(81, ground: false);
    step(40);
    expect(walk.replyAge, isNull);
    step(120);
    walk.resetPosition();
    step(1);
    step(672);
    step(632);
    expect(walk.replyAge, isNull);
    step(713);
    step(678);
    expect(walk.replyAge, isNull);
    step(677);
    expect(walk.replyAge, 0);
  });

  group('车票与合照', _reunion);
}

void _reunion() {
  for (final (runner, clue, answer) in [
    (PlayerRole.lumei, '橘猫', '抱回家养'),
    (PlayerRole.girlfriend, '鞋带', '鞋带也没松'),
    (PlayerRole.boyfriend, '相机', '镜头盖'),
  ]) {
    test('车票从六章串起十分钟，药店前的细节在重拍前揭开 $runner', () {
      const hints = [
        MemoryPrint.fold,
        MemoryPrint.map,
        MemoryPrint.timetable,
        MemoryPrint.pharmacy,
        MemoryPrint.watch,
      ];
      for (final (w, hint) in hints.indexed) {
        final book = RunStory(w, 10, role: runner, recognized: true);
        book.take(won: false);
        final scene = book.take(won: true)!;
        final item = scene.cards.singleWhere((c) => c.image == hint);
        if (w == 3) expect(item.text, contains(clue));
        expect(scene.runner, runner);
      }
      final end = RunStory(5, 10, role: runner, recognized: true);
      final text = end.take(won: false)!.cards.map((c) => c.text).join();
      expect(text, contains('提前十分钟'));
      expect(text, contains('舍不得你走'));
      expect(text, contains(answer));
      final finalPages = end.take(won: true)!.cards;
      expect(finalPages.first.image, MemoryPrint.stepCloser);
      expect(finalPages[1].image, MemoryPrint.portrait);
      expect(finalPages.last.speaker, '一周后');
    });
  }
}
