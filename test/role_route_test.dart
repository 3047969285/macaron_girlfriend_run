import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/render/role_route.dart';
import 'package:macaron_girlfriend_run/game/render/role_route_plan.dart';
import 'package:macaron_girlfriend_run/game/render/story_trail.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tile = GameConstants.tileSize;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'sound_on': false,
      'music_on': false,
      'haptic_on': false,
    });
    await SaveService.instance.init();
  });
  test('所有地图的三条支路都有落点，不占接信位、顶砖、关底和下落口', _layouts);
  testWidgets('从支路中段经过时不拦住主路，踏上第一处才开启同组落点', _entrance);
  testWidgets('踏上纸翼后平台载人前行，暂停、下穿和离场都保留原路', _sail);
  testWidgets('花瓣依次开放，反复踩和倒着走都不会重复计分', _flower);
  for (final hz in [30, 60, 120]) {
    testWidgets('噜妹慢跑连踩糖星停在第三颗上 $hz Hz', (t) => _hop(t, hz, false));
    testWidgets('噜妹快跑连踩糖星停在第三颗上 $hz Hz', (t) => _hop(t, hz, true));
  }
  testWidgets('纵向关沿已有台阶找信物，收齐一次不改糖果目标', _depth);
}

void _layouts() {
  for (var w = 0; w < GameConstants.worldCount; w++) {
    for (var l = 0; l <= GameConstants.depthLevelIndex; l++) {
      final data = LevelCatalog.load(w, l);
      final sites = StorySites.forLevel(data);
      final signatures = <String>{};
      for (final role in PlayerRole.values) {
        final plan = RoleRoutePlan(data, role);
        final routes = plan.decks();
        if (l == GameConstants.depthLevelIndex) expect(routes, isEmpty);
        if (routes.isEmpty) {
          final keepsakes = plan.keepsakes();
          expect(keepsakes, hasLength(3), reason: '$w/$l $role');
          for (final item in keepsakes) {
            final col = (item.dx / _tile).floor();
            final row = ((item.dy + 68) / _tile).round();
            expect(data.tileAt(col, row), anyOf('#', '='));
            expect(data.tileAt(col, row - 1), ' ');
            expect(data.tileAt(col, row - 2), ' ');
          }
          signatures.add(keepsakes.toString());
          continue;
        }
        signatures.add(routes.toString());
        for (final path in routes) {
          _safe(data, path, sites);
        }
      }
      expect(signatures.length, 3, reason: '$w/$l');
    }
  }
}

void _safe(LevelData data, List<Offset> path, List<Offset> letters) {
  expect(path, hasLength(3));
  final start = (path.first.dx / _tile).round();
  final end = (path.last.dx / _tile).round() + 2;
  expect(start, greaterThanOrEqualTo(14));
  expect(end, lessThan(data.width - 12));
  if (data.levelIndex == GameConstants.levelsPerWorld - 1) {
    expect(end, lessThan(data.width ~/ 2));
  }
  for (final site in letters) {
    expect(site.dx / _tile, isNot(inInclusiveRange(start - 2, end + 2)));
  }
  for (final site in path) {
    final left = (site.dx / _tile).round();
    final top = (site.dy / _tile).floor();
    for (var x = left; x < left + 2; x++) {
      for (var y = top - 2; y <= top; y++) {
        expect(data.tileAt(x, y), ' ');
      }
    }
  }
  for (var x = end; x < end + 3; x++) {
    expect(data.tileAt(x, data.height - 2), '#');
  }
}

Future<(RoleRoute, List<StagePlatform>)> _load(
  WidgetTester t,
  PlayerRole role, {
  int level = 0,
}) async {
  final g = MacaronGame(worldIndex: 0, levelIndex: level, role: role);
  await t.pumpWidget(GameWidget(game: g));
  await t.pump(const Duration(milliseconds: 120));
  g.pauseEngine();
  final original = g.stagePlatforms.length;
  final route = RoleRoute(g);
  g.world.add(route);
  _advance(g, 12);
  expect(route.isMounted, isTrue);
  final added = g.stagePlatforms.skip(original).toList();
  if (level == 0) expect(added.length, greaterThanOrEqualTo(3));
  return (route, added);
}

void _advance(MacaronGame game, int frames, {int hz = 60}) {
  for (var i = 0; i < frames; i++) {
    game.update(1 / hz);
  }
}

void _drop(MacaronGame game, StagePlatform step, {int hz = 60}) {
  game.player
    ..position.setValues(step.rect.center.dx, step.y - 3)
    ..velocity.setValues(game.rightPressed ? 255 : 0, 720)
    ..onGround = false;
  _advance(game, 1, hz: hz);
}

Future<void> _entrance(WidgetTester t) async {
  for (final role in PlayerRole.values) {
    final (route, steps) = await _load(t, role);
    final g = route.game;
    for (final (index, step) in steps.indexed) {
      if (index % 3 == 0) continue;
      _drop(g, step);
      expect(g.player.onGround, isFalse, reason: role.name);
      expect(g.player.y, greaterThan(step.y));
      expect(route.claimed, 0);
    }
    _drop(g, steps.first);
    _advance(g, 2);
    expect(steps[1].solid, isTrue);
    expect(steps[2].solid, role != PlayerRole.girlfriend);
    if (steps.length > 3) expect(steps[4].solid, isFalse);
    await t.pumpWidget(const SizedBox.shrink());
  }
}

Future<void> _sail(WidgetTester t) async {
  final (route, steps) = await _load(t, PlayerRole.boyfriend);
  final g = route.game;
  final original = g.stagePlatforms.length - steps.length;
  _drop(g, steps.first);
  expect(route.claimed, 1);
  final start = g.player.x;
  _advance(g, 20);
  expect(g.player.x, greaterThan(start + 28));
  final here = steps.first.x;
  g.setPaused(true);
  _advance(g, 60);
  expect(steps.first.x, here);
  g.setPaused(false);
  g.pauseEngine();
  _advance(g, 55);
  expect(steps.first.x - steps.first.origin.x, closeTo(2 * _tile, .01));
  expect(g.player.x - start, closeTo(2 * _tile, .1));
  g.downPressed = true;
  _advance(g, 12);
  expect(g.player.y, greaterThan(steps.first.y + 12));
  route.removeFromParent();
  _advance(g, 2);
  expect(g.stagePlatforms, hasLength(original));
  expect(g.stagePlatforms.any(steps.contains), isFalse);
}

Future<void> _flower(WidgetTester t) async {
  final (route, steps) = await _load(t, PlayerRole.girlfriend);
  final g = route.game;
  expect(steps[1].solid, isFalse);
  _drop(g, steps[1]);
  expect(route.claimed, 0);
  final score = g.score;
  for (var i = 0; i < 3; i++) {
    _drop(g, steps[i]);
    _advance(g, 5);
    expect(route.claimed, i + 1);
    if (i < 2) expect(steps[i + 1].solid, isTrue);
  }
  expect(g.score - score, 300);
  for (final step in steps.take(3).toList().reversed) {
    _drop(g, step);
  }
  expect(route.claimed, 3);
  expect(g.score - score, 300);
}

Future<void> _hop(WidgetTester t, int hz, bool run) async {
  final (route, steps) = await _load(t, PlayerRole.lumei);
  final g = route.game;
  g.runPressed = run;
  g.rightPressed = true;
  _drop(g, steps.first, hz: hz);
  expect(g.player.velocity.y, isNegative);
  for (var i = 0; i < 2 * hz && route.claimed < 3; i++) {
    g.update(1 / hz);
  }
  expect(route.claimed, 3);
  expect(g.player.y, closeTo(steps[2].y, .1));
  expect(g.player.onGround, isTrue);
  g.rightPressed = false;
  _drop(g, steps.first);
  expect(g.player.velocity.y, 0);
}

Future<void> _depth(WidgetTester t) async {
  final (route, steps) = await _load(
    t,
    PlayerRole.lumei,
    level: GameConstants.depthLevelIndex,
  );
  final g = route.game;
  expect(steps, isEmpty);
  final target = g.totalCoins;
  final score = g.score;
  final keepsakes = RoleRoutePlan(g.level, g.role).keepsakes();
  route.reduceMotion = true;
  for (final item in [...keepsakes, ...keepsakes]) {
    g.player.position.setValues(item.dx, item.dy + g.player.hitHeight * .5);
    route.update(1 / 60);
  }
  expect(g.totalCoins, target);
  expect(g.score - score, 300);
  expect(route.claimed, 3);
}
