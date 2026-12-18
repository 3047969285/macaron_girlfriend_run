import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/love_aura.dart';
import 'package:macaron_girlfriend_run/game/render/love_crescendo.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final size in const [Size(640, 360), Size(520, 390), Size(434, 200)]) {
    test('花开有信在 $size 的移动镜头里形成大心，保留题字空间', () => _framing(size));
  }
  test('先描边再铺满两翼花雨，结束、非法时间和空镜头不留残影', _timing);
  test('清屏时刻心形收拢，题字、角色和落点保留空间，三位角色各有光色', _bloom);
  test('舞台有立体光圈，三位跑者的舞步和独立翼形随时间变化', _flight);
}

Future<void> _framing(Size size) async {
  final fx = LoveCrescendo(PlayerRole.lumei);
  addTearDown(fx.dispose);
  final a = await _record(size, (c, view) => fx.paintFinale(c, view, 1.5));
  final b = await _record(
    size,
    (c, view) => fx.paintFinale(c, view, 1.5),
    offset: const Offset(2084, 438),
  );
  expect(Object.hashAll(a), Object.hashAll(b));
  final area = size.width * size.height;
  expect(_area(a, size), greaterThan(area * .045));
  const edges = [
    Rect.fromLTRB(.085, .24, .22, .54),
    Rect.fromLTRB(.78, .24, .915, .54),
    Rect.fromLTRB(.20, .08, .80, .22),
    Rect.fromLTRB(.42, .70, .58, .83),
  ];
  for (final edge in edges) {
    expect(
      _area(a, size, edge),
      greaterThan(area * .0017),
      reason: edge.toString(),
    );
  }
  const words = Rect.fromLTRB(.35, .38, .65, .5);
  expect(_area(a, size, words), lessThan(area * .0003));
}

Future<void> _timing() async {
  final fx = LoveCrescendo(PlayerRole.girlfriend);
  addTearDown(fx.dispose);
  const size = Size(640, 360);
  Future<Uint8List> at(double time) =>
      _record(size, (c, view) => fx.paintFinale(c, view, time));
  final begin = await at(.23);
  final mid = await at(1.04);
  final shower = await at(2.14);
  expect(_area(mid, size), greaterThan(_area(begin, size) * 2));
  for (final side in const [
    Rect.fromLTRB(0, 0, .12, 1),
    Rect.fromLTRB(.88, 0, 1, 1),
  ]) {
    expect(_area(shower, size, side), greaterThan(160));
  }
  final end = await _record(size, (canvas, view) {
    for (final t in [-1.0, 0.0, 2.55, double.infinity, double.nan]) {
      fx.paintFinale(canvas, view, t);
    }
    fx.paintFinale(canvas, Rect.zero, 1.5);
    fx.paintFinale(canvas, const Rect.fromLTRB(0, 0, double.infinity, 50), 1.5);
  });
  expect(end.any((byte) => byte != 0), isFalse);
}

Future<void> _bloom() async {
  const size = Size(844, 390);
  final variants = <int>{};
  for (final role in PlayerRole.values) {
    final fx = LoveCrescendo(role);
    addTearDown(fx.dispose);
    Future<Uint8List> draw(double t) =>
        _record(size, (c, view) => fx.paintFinale(c, view, t));
    final peak = await draw(LovePower.bloomTime);
    variants.add(Object.hashAll(peak));
    final area = size.width * size.height;
    expect(_area(peak, size), inInclusiveRange(area * .039, area * .11));
    const knot = Rect.fromLTRB(.455, .22, .545, .32);
    final before = await draw(LovePower.bloomTime - .48);
    expect(
      _area(peak, size, knot),
      greaterThan(_area(before, size, knot) + 280),
    );
    const words = Rect.fromLTRB(.36, .455, .64, .58);
    const path = Rect.fromLTRB(.24, .78, .8, .92);
    expect(_area(peak, size, words), lessThan(area * .0003));
    expect(_area(peak, size, path), lessThan(area * .0013));
  }
  expect(variants, hasLength(3));
}

Future<void> _flight() async {
  const size = Size(440, 260);
  final appearances = <int>{};
  for (final role in PlayerRole.values) {
    final g = MacaronGame(worldIndex: 0, levelIndex: 0, role: role);
    final power = LovePower(g);
    final fx = LoveAura(power);
    addTearDown(fx.dispose);
    Future<Uint8List> draw(LoveStage stage, double t) {
      power.motion = stage;
      power.motionAge = t;
      return _record(
        size,
        (c, view) => fx.paint(c, view.bottomCenter.translate(0, -42)),
      );
    }

    final rings = await draw(LoveStage.dance, .4);
    final wings = await draw(LoveStage.airborne, .55);
    for (final r in const [
      Rect.fromLTRB(.10, .69, .3, .95),
      Rect.fromLTRB(.7, .69, .9, .95),
    ]) {
      expect(_area(rings, size, r), greaterThan(230));
    }
    expect(
      _area(wings, size, const Rect.fromLTRB(0, 0, .26, .86)),
      greaterThan(450),
    );
    expect(
      _area(wings, size, const Rect.fromLTRB(.74, 0, 1, .86)),
      greaterThan(450),
    );
    appearances.add(Object.hashAll(wings));
    final invitation = await draw(LoveStage.dance, .03);
    expect(_area(invitation, size), greaterThan(1200));
    expect(
      Object.hashAll(await draw(LoveStage.dance, .8)),
      isNot(Object.hashAll(invitation)),
    );
    final early = await draw(LoveStage.airborne, .12);
    expect(_area(early, size), greaterThan(1200));
    final late = await draw(LoveStage.airborne, 1.54);
    expect(Object.hashAll(early), isNot(Object.hashAll(late)));
    final words = await draw(LoveStage.longing, .8);
    expect(_area(words, size), greaterThan(60));
    expect(_area(words, size, const Rect.fromLTRB(0, 0, .25, 1)), 0);
  }
  expect(appearances, hasLength(3));
}

Future<Uint8List> _record(
  Size size,
  void Function(Canvas, Rect) draw, {
  Offset offset = Offset.zero,
}) async {
  final recorder = PictureRecorder();
  final c = Canvas(recorder)..translate(-offset.dx, -offset.dy);
  final count = c.getSaveCount();
  final transform = c.getTransform();
  draw(c, offset & size);
  expect(c.getSaveCount(), count);
  expect(c.getTransform(), orderedEquals(transform));
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return Uint8List.sublistView(data!);
}

int _area(
  Uint8List image,
  Size size, [
  Rect rect = const Rect.fromLTRB(0, 0, 1, 1),
]) {
  var total = 0;
  final width = size.width.toInt();
  for (
    var y = (rect.top * size.height).floor();
    y < rect.bottom * size.height;
    y++
  ) {
    for (var x = (rect.left * width).floor(); x < rect.right * width; x++) {
      if (image[(y * width + x) * 4 + 3] > 96) total++;
    }
  }
  return total;
}
