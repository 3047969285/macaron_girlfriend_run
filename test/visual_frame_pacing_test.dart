import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/game/visual_frame_pacing.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ProbeGame extends FlameGame with VisualFramePacing {
  _ProbeGame(this.renderFrameLimit);

  @override
  final int renderFrameLimit;
  int paintCount = 0;
  int updateCount = 0;
  double elapsedSeconds = 0;

  @override
  void update(double dt) {
    super.update(dt);
    updateCount++;
    elapsedSeconds += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    paintCount++;
  }
}

void main() {
  test('集成帧时钟：各档位每秒重绘次数接近目标且不超过供帧', () {
    for (final variant in [
      (limit: 120, supplied: 120, expected: 120),
      (limit: 120, supplied: 144, expected: 120),
      (limit: 120, supplied: 60, expected: 60),
      (limit: 60, supplied: 120, expected: 60),
      (limit: 60, supplied: 144, expected: 60),
      (limit: 60, supplied: 90, expected: 60),
      (limit: 60, supplied: 60, expected: 60),
      (limit: 60, supplied: 45, expected: 45),
      (limit: 30, supplied: 60, expected: 30),
    ]) {
      final cadence = RenderCadence(variant.limit)..shouldPaint(0);
      var painted = 0;
      for (var i = 0; i < variant.supplied * 5; i++) {
        final jitter = i.isEven ? -.0004 : .0004;
        if (cadence.shouldPaint(1 / variant.supplied + jitter)) painted++;
      }
      expect(painted, closeTo(5 * variant.expected, 1), reason: '$variant');
    }
  });

  test('恢复与长间隔重绘只画一次，不补后台欠帧', () {
    final cadence = RenderCadence(30);
    expect(cadence.shouldPaint(0), isTrue);
    expect(cadence.shouldPaint(1 / 60), isFalse);
    expect(cadence.shouldPaint(0.9), isTrue);
    expect(cadence.shouldPaint(1 / 60), isFalse);
    expect(cadence.shouldPaint(1 / 60), isTrue);
  });

  testWidgets('实际 Flame 层显示上限，不改变输入与物理所在的 update 次数和 dt', (tester) async {
    for (final cap in [0, 120, 60, 30]) {
      final game = _ProbeGame(cap);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GameWidget(game: game),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      game.updateCount = game.paintCount = 0;
      game.elapsedSeconds = 0;
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(microseconds: 8333));
      }
      expect(game.updateCount, 120, reason: 'cap $cap');
      expect(game.elapsedSeconds, closeTo(0.99996, .00001), reason: 'cap $cap');
      expect(
        game.paintCount,
        closeTo(cap == 0 ? 120 : cap, 1),
        reason: 'cap $cap',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  test('网页帧率独立保存，旧存档和无效值自动跟随浏览器', () async {
    SharedPreferences.setMockInitialValues({'fps_mode': 3});
    final save = SaveService.instance;
    await save.init();
    expect(save.webFrameLimit, 0);
    for (final cap in [30, 60, 120]) {
      await save.setWebFrameLimit(cap);
      await save.init();
      expect(save.webFrameLimit, cap);
      expect(save.fpsMode, 3);
    }
    await save.setWebFrameLimit(90);
    expect(save.webFrameLimit, 0);
  });
}
