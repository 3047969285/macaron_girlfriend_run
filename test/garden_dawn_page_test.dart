import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/dawn_director_page.dart';
import 'package:macaron_girlfriend_run/ui/quiet_garden_page.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).first;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
}

void main() {
  testWidgets('夜庭：限量布置引来不同访客', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 670);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: QuietGardenPage()));

    await tapText(tester, '夜茉莉');
    await tapText(tester, '2号：留白');
    final jasmine = find.widgetWithText(OutlinedButton, '夜茉莉');
    expect(tester.widget<OutlinedButton>(jasmine).onPressed, isNull);
    await tapText(tester, '星灯');
    await tapText(tester, '坐一会儿，看看谁来');
    expect(find.textContaining('银翅蛾来了'), findsOneWidget);

    await tapText(tester, '1号：夜茉莉');
    await tapText(tester, '露水苔');
    await tapText(tester, '2号：星灯');
    await tapText(tester, '留白');
    await tapText(tester, '4号：留白');
    await tapText(tester, '星灯');
    await tapText(tester, '坐一会儿，看看谁来');
    expect(find.textContaining('露珠蜗牛来了'), findsOneWidget);
  });

  testWidgets('清晨：镜头重排会改变放飞和第一束光，成片可重放', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DawnDirectorPage()));

    for (final label in ['开窗', '放飞', '日出', '熄灯']) {
      await tapText(tester, label);
    }
    await tapText(tester, '放映时间轴');
    await tester.pump(const Duration(milliseconds: 1920));
    expect(find.textContaining('冷风吹动了纸角'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 5760));
    expect(find.textContaining('《迎光》'), findsOneWidget);
    await tapText(tester, '放映时间轴');
    await tester.pump(const Duration(milliseconds: 7680));
    expect(find.textContaining('《迎光》'), findsOneWidget);

    final remove = find.byTooltip('撤下开窗');
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pump();
    await tapText(tester, '开窗');
    await tapText(tester, '放映时间轴');
    await tester.pump(const Duration(milliseconds: 1920));
    expect(find.textContaining('没能飞出去'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 5760));
    expect(find.textContaining('《静物》'), findsOneWidget);
  });
}
