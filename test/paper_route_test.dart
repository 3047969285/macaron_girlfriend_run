import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/ui/paper_route.dart';

void main() {
  for (var world = 0; world < 6; world++) {
    for (var level = 0; level < 11; level++) {
      test('纸鸟 ${world + 1}-${level + 1} 沿水面绕开墨团，取回两半心', () {
        for (final hz in [30, 60, 120]) {
          final route = PaperRoute(world, level);
          addTearDown(route.dispose);
          // 在出发点停留不同时间，避开依赖某个墨团初始相位的解法。
          for (var frame = 0; frame < hz ~/ 2; frame++) {
            route.advance(1 / 60);
          }
          expect(route.bird, route.path.first);
          _connectHearts(route);
          route.launch();
          _finish(route, hz);
          expect(route.paired, isTrue, reason: '$hz Hz');
          expect(_inkTouched(route), isFalse, reason: '$hz Hz');
        }
      });
    }
  }

  test('晨雾小径画线可同时取回两颗半心和三颗星', _perfect);
  test('第一颗心后按空格翻面，无需预画路线即可躲开墨团', _flip);
  test('撞墨只扣掉一个半心，继续飞仍然能收到后面的半心', _collision);
  test('反向擦除保留起点，密集采样与越界输入不会无限累积', _erase);
  test('途中接管、反转后重置，起点、漂移和操纵状态均还原', _reset);
  test('终点冻结飞行轨迹和分数，重新飞行从空白路线开始', _finished);
  test('六首歌各有对应提示，素颜仍按原速飞行', _tips);
  test('白马中段比起跑快，飞回终点的总时长不变', _gallop);
  test('倒影可摘星，半心仍要让纸鸟亲自取回', _reflectedStar);
  test('静悄悄贴水飞行可吸引星光，远离水面时星光不追随', _attraction);
  test('五点二十翻面减速，到时和重置后均恢复原速', _slowMotion);
  test('迷失玫瑰撞墨优先消耗星光，没有星才失去半心', _protection);
}

// 依次经过两半心，中间停留在水面高度，避开上下两侧的墨迹。
void _connectHearts(PaperRoute route) {
  final left = route.marks.singleWhere((m) => m.kind == MarkKind.leftHeart);
  final right = route.marks.singleWhere((m) => m.kind == MarkKind.rightHeart);
  route.draw(left.at);
  route.draw(const Offset(.38, .50));
  route.draw(const Offset(.65, .50));
  route.draw(right.at);
}

bool _inkTouched(PaperRoute route) =>
    route.marks.any((m) => m.kind == MarkKind.ink && m.taken);

void _finish(PaperRoute route, int hz) {
  final limit = (route.duration * hz).ceil() + 2;
  for (var i = 0; i < limit && !route.finished; i++) {
    route.advance(1 / hz);
  }
  expect(route.finished, isTrue, reason: '$hz Hz');
  expect(route.flying, isFalse);
  expect(route.bird.dx, closeTo(.96, 1e-8));
  expect(route.trail.length, inInclusiveRange(1, 36));
}

void _perfect() {
  for (final hz in [20, 30, 59, 120]) {
    final route = PaperRoute(0, 0);
    addTearDown(route.dispose);
    final prizes = route.marks.where((m) => m.kind != MarkKind.ink).toList()
      ..sort((a, b) => a.at.dx.compareTo(b.at.dx));
    for (final mark in prizes) {
      route.draw(mark.at);
    }
    route.launch();
    _finish(route, hz);
    expect(route.clock, closeTo(route.duration, 1 / hz + 1e-8));
    expect(_inkTouched(route), isFalse);
    expect(route.stars, 3);
    expect(route.hearts, 2);
    expect(route.perfect, isTrue);
  }
}

void _flip() {
  final route = PaperRoute(0, 0);
  addTearDown(route.dispose);
  route.launch();
  for (var i = 0; i < 120 && route.bird.dx < .33; i++) {
    route.advance(1 / 30);
  }
  expect(route.hearts, 1);
  expect(route.path, hasLength(1));
  final before = route.bird;
  route.flip();
  route.advance(1 / 30);
  expect(route.bird.dy, greaterThan(before.dy));
  expect(route.bird.dy, lessThan(1 - before.dy));
  _finish(route, 30);
  expect(_inkTouched(route), isFalse);
  expect(route.hearts, 2);
  expect(route.bird.dy, closeTo(1 - before.dy, .001));
}

void _collision() {
  final route = PaperRoute(0, 0);
  addTearDown(route.dispose);
  route.draw(const Offset(.29, .3));
  route.draw(const Offset(.42, .26));
  route.draw(const Offset(.74, .7));
  route.launch();
  var highest = 0;
  for (var i = 0; i < 240 && !route.hurt; i++) {
    route.advance(1 / 60);
    if (route.hearts > highest) highest = route.hearts;
  }
  expect(highest, 1);
  expect(_inkTouched(route), isTrue);
  expect(route.hurt, isTrue);
  expect(route.flash, 1);
  expect(route.hearts, 0);
  route.advance(1 / 60);
  expect(route.flash, lessThan(1));
  _finish(route, 60);
  expect(route.hearts, 1);
  expect(route.paired, isFalse);
  expect(route.hurt, isFalse);
}

void _erase() {
  final route = PaperRoute(0, 0);
  addTearDown(route.dispose);
  final start = route.bird;
  for (var i = 1; i < 500; i++) {
    route.draw(Offset(start.dx + i * .0041, i.isEven ? 8 : -9));
  }
  expect(route.path.length, inInclusiveRange(200, 223));
  expect(route.path.last.dx, .96);
  for (var i = 1; i < route.path.length; i++) {
    final prev = route.path[i - 1];
    final curr = route.path[i];
    expect(curr.dx - prev.dx, greaterThanOrEqualTo(.004));
    expect(curr.dy, isIn([.1, .9]));
  }
  route.draw(const Offset(.24, .61));
  expect(route.path.first, start);
  expect(route.path.last, const Offset(.24, .61));
  expect(route.path.every((p) => p.dx <= .24), isTrue);
  route.draw(const Offset(-.1, .15));
  expect(route.path, [start]);
  route.draw(const Offset(.072, .48));
  expect(route.path, [start]);
}

void _reset() {
  final route = PaperRoute(5, 10);
  addTearDown(route.dispose);
  final start = route.bird;
  _connectHearts(route);
  route.launch();
  for (var i = 0; i < 84; i++) {
    route.advance(1 / 60);
  }
  expect(route.hearts, 1);
  expect(route.trail, isNotEmpty);
  route.draw(const Offset(.5, .82));
  route.flip();
  route.steer(1);
  route.advance(1 / 30);
  route.reset();
  expect(route.path, [start]);
  expect(route.bird, start);
  expect(route.trail, isEmpty);
  expect(route.clock, 0);
  expect(route.flash, 0);
  expect(route.hearts, 0);
  expect(route.stars, 0);
  expect(route.hurt || route.finished || route.flying, isFalse);
  expect(route.marks.every((m) => m.at == m.home && !m.taken), isTrue);
  _connectHearts(route);
  route.launch();
  _finish(route, 60);
  expect(route.paired, isTrue);
  expect(_inkTouched(route), isFalse);
}

void _finished() {
  final route = PaperRoute(0, 0);
  addTearDown(route.dispose);
  _connectHearts(route);
  route.launch();
  _finish(route, 60);
  final end = (route.clock, route.bird, route.hearts, route.stars);
  final path = List<Offset>.of(route.path);
  final trail = List<Offset>.of(route.trail);
  route.launch();
  route.flip();
  route.draw(const Offset(.9, .1));
  route.advance(.5);
  expect((route.clock, route.bird, route.hearts, route.stars), end);
  expect(route.path, path);
  expect(route.trail, trail);
  expect(route.flying, isFalse);
  route.reset();
  expect(route.finished, isFalse);
  expect(route.path, [route.bird]);
  expect(route.trail, isEmpty);
  expect(route.hearts, 0);
  route.launch();
  route.advance(1 / 60);
  expect(route.bird.dx, greaterThan(route.path.first.dx));
}

void _tips() {
  final tips = <String>{};
  for (var world = 0; world < 6; world++) {
    final route = PaperRoute(world, 0);
    addTearDown(route.dispose);
    expect(route.trick, isNotEmpty);
    tips.add(route.trick);
    if (world == 0) {
      route.flip();
      route.advance(.05);
      expect(route.clock, .05);
      expect(route.bird.dx, closeTo(.07 + .89 * .05 / route.duration, 1e-8));
    }
  }
  expect(tips, hasLength(6));
}

void _gallop() {
  final route = PaperRoute(1, 0);
  addTearDown(route.dispose);
  route.launch();
  final start = route.bird.dx;
  final dt = route.duration / 200;
  for (var frame = 0; frame < 50; frame++) {
    route.advance(dt);
  }
  final quarter = route.bird.dx;
  for (var frame = 0; frame < 50; frame++) {
    route.advance(dt);
  }
  expect(route.bird.dx, closeTo(.07 + .89 * .5, 1e-8));
  expect(route.bird.dx - quarter, greaterThan(1.5 * (quarter - start)));
  _finish(route, 60);
  expect(route.clock, closeTo(route.duration, 1 / 60 + 1e-8));
}

void _flyUntil(PaperRoute route, double x) {
  final limit = (route.duration * 60).ceil() + 1;
  for (var i = 0; i < limit && route.bird.dx < x; i++) {
    route.advance(1 / 60);
  }
  expect(route.bird.dx, greaterThanOrEqualTo(x));
}

void _reflectedStar() {
  for (final world in [0, 2]) {
    final route = PaperRoute(world, 0);
    addTearDown(route.dispose);
    route.draw(const Offset(.10, .62));
    route.launch();
    _flyUntil(route, .35);
    expect(route.stars, world == 2 ? 1 : 0);
    expect(route.hearts, 0);
    expect(route.bird.dy, closeTo(.62, .001));
  }
}

void _attraction() {
  for (final altitude in [.5, .8]) {
    final route = PaperRoute(3, 0);
    addTearDown(route.dispose);
    route.draw(Offset(.10, altitude));
    route.launch();
    _flyUntil(route, .57);
    final middle = route.marks.singleWhere((m) => m.home.dx == .50);
    expect(middle.kind, MarkKind.star);
    // 中间的星自然漂移仍距水面至少 .105，超出普通拾取距离。
    expect(middle.taken, altitude == .5);
    expect(route.bird.dy, closeTo(altitude, .001));
  }
}

void _slowMotion() {
  for (final hz in [30, 59, 120]) {
    final route = PaperRoute(4, 0);
    addTearDown(route.dispose);
    route.flip();
    for (var i = 0; i < hz; i++) {
      route.advance(1 / hz);
    }
    // 首 .8 秒四成速，其余 .2 秒正常。跨帧的剩余时间也按原速计。
    expect(route.clock, closeTo(.52, 1e-8));
    expect(route.bird.dx, closeTo(.07 + .89 * .52 / route.duration, 1e-8));
    route.advance(.05);
    expect(route.clock, closeTo(.57, 1e-8));
    route.flip();
    route.advance(.05);
    expect(route.clock, closeTo(.59, 1e-8));
    route.reset();
    route.launch();
    route.advance(.05);
    expect(route.clock, .05);
  }
}

void _protection() {
  for (final collectStar in [true, false]) {
    final route = PaperRoute(5, 0);
    addTearDown(route.dispose);
    route.draw(Offset(.17, collectStar ? .62 : .88));
    route.draw(const Offset(.29, .7));
    route.draw(const Offset(.42, .8));
    route.launch();
    _flyUntil(route, .35);
    expect(route.hearts, 1);
    expect(route.stars, collectStar ? 1 : 0);
    _flyUntil(route, .45);
    expect(_inkTouched(route), isTrue);
    expect(route.hurt, !collectStar);
    expect(route.hearts, collectStar ? 1 : 0);
    expect(route.stars, 0);
  }
}
