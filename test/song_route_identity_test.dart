import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/level_catalog.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';

/// 比较玩家遇到的地形动作，而不是行列哈希。去掉装饰、敌人、道具、
/// 水平间距、连续重复的相同操作与天空岛；换颜色、补金币、加长走廊不算新关。
/// @ 是云种、& 是弹垫，} 是奔跑才触发遭遇的响板。% 是按跳借风的白纱位置。
List<String> _route(LevelData map) {
  final g = map.height - 3;
  final route = <String>[];
  for (var x = 1; x < map.width - 1; x++) {
    final terrain = <String>[];
    if (map.tileAt(x, g - 8) == '[' && map.tileAt(x - 1, g - 8) != '[') {
      terrain.add('[high');
    }
    if (map.tileAt(x, g + 1) == ' ' && map.tileAt(x - 1, g + 1) == '#') {
      terrain.add('gap');
    }
    for (var y = g; y >= g - 7; y--) {
      final t = map.tileAt(x, y);
      if (!'D=SUXOI?@&><~lkji*uvb%wa:;m}qfp^{eh[zgncdyortx)s]Z6'.contains(t) ||
          map.tileAt(x - 1, y) == t) {
        continue;
      }
      final band = g - y <= 2
          ? 'low'
          : g - y <= 4
          ? 'mid'
          : 'high';
      terrain.add('${t == "?" ? "=" : t}:$band');
    }
    for (final t in terrain) {
      if (route.isEmpty || route.last != t) route.add(t);
    }
  }
  return route;
}

/// 归一化编辑距离：增删一段、替换一种操作各记一次。
double _distance(List<String> a, List<String> b) {
  final row = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 0; i < a.length; i++) {
    int old = row[0];
    row[0] = i + 1;
    for (var j = 0; j < b.length; j++) {
      final north = row[j + 1];
      row[j + 1] = math.min(
        old + (a[i] == b[j] ? 0 : 1),
        math.min(row[j], north) + 1,
      );
      old = north;
    }
  }
  return row.last / math.max(1, math.max(a.length, b.length));
}

void main() {
  test('手作关卡的动作序列不能靠平移、改怪物或拉长旧地图过关', () {
    final maps = {
      for (var w = 0; w < SongProfile.songs.length; w++)
        for (var l = 0; l < GameConstants.levelsPerWorld; l++)
          (w, l): _route(LevelCatalog.loadBase(w, l)),
    };
    for (final chapter in [
      ...List.generate(6, (world) => (world, 0)),
      (0, 1),
      (0, 2),
      (0, 3),
      (0, 4),
      (0, 5),
      (0, 6),
      (0, 7),
      (0, 8),
      (0, 9),
      (1, 1),
      (2, 1),
      (2, 2),
      (2, 3),
      (2, 4),
      (2, 5),
      (2, 6),
      (2, 7),
      (2, 8),
      (2, 9),
      (3, 1),
      (3, 2),
      (3, 3),
      (3, 4),
      (3, 5),
      (3, 6),
      (3, 7),
      (3, 8),
      (3, 9),
      (4, 1),
      (5, 1),
      (4, 2),
      (4, 3),
      (4, 4),
      (4, 5),
      (4, 6),
      (4, 7),
      (4, 8),
      (4, 9),
      (1, 2),
      (1, 3),
      (1, 4),
      (1, 5),
      (1, 6),
      (1, 7),
      (1, 8),
      (1, 9),
      (5, 2),
      (5, 3),
      (5, 4),
      (5, 5),
      (5, 6),
      (5, 7),
      (5, 8),
      (5, 9),
    ]) {
      final route = maps[chapter]!;
      final nearest = [
        for (final map in maps.entries)
          if (map.key != chapter) (_distance(route, map.value), map.key),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      expect(
        nearest.first.$1,
        greaterThanOrEqualTo(.50),
        reason: '$chapter 与 ${nearest.first.$2} 的地形操作过于接近',
      );
    }
  });
}
