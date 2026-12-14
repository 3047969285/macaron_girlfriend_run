import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/home_page.dart';

void main() {
  testWidgets('玩法说明的中文标题和正文继承内置字体，并使用矢量图标', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: MacaronColors.theme, home: const HowToPlayPage()),
    );

    for (final matcher in [
      find.text('本关目标'),
      find.textContaining('限时内跑到旗杆通关'),
      find.textContaining('触控：推动摇杆移动'),
      find.text('检查点与敌人'),
    ]) {
      expect(matcher, findsOneWidget);
      final element = tester.element(matcher);
      final text = tester.widget<Text>(matcher);
      final style = DefaultTextStyle.of(element).style.merge(text.style);
      expect(style.fontFamily, MacaronColors.fontFamily);
      expect(style.fontFamilyFallback, MacaronColors.fontFallback);
    }
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    expect(find.byIcon(Icons.sports_esports_outlined), findsOneWidget);
  });
}
