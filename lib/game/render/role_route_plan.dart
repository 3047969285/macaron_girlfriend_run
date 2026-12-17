import 'dart:ui';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/render/story_trail.dart';

/// 一条支路有三处落点。纵向关在原有平台上找回信物，保留下落口。
class RoleRoutePlan {
  RoleRoutePlan(this.level, this.role);

  final LevelData level;
  final PlayerRole role;
  static const _tile = GameConstants.tileSize;
  late final _floor = level.height - 2;
  late final _letters = StorySites.forLevel(level);
  int get spacing => role == PlayerRole.lumei ? 3 : 4;
  int get _length => spacing * 2 + 2;

  /// 同一首歌里的两次相遇分别在前半程与后半程。每处都要有上得去的
  /// 起跳台和回到原路的地面，绕开接信点、问号砖、移动机关和终点。
  List<List<Offset>> decks() {
    if (level.levelIndex == GameConstants.depthLevelIndex) return [];
    final trails = <List<Offset>>[];
    final boss = level.levelIndex == GameConstants.levelsPerWorld - 1;
    final limit = boss ? level.width ~/ 2 : level.width - 14;
    final mid = (level.width * .56).round();
    for (var x = 14; x + _length < limit; x++) {
      final base = _fits(x, 6) ? 6 : 7;
      if (base == 7 && !_fits(x, 7)) continue;
      trails.add([
        for (var i = 0; i < 3; i++)
          Offset((x + i * spacing) * _tile, (_floor - base - _rise(i)) * _tile),
      ]);
      if (trails.length == 2 || x > mid - 20) break;
      x = mid;
    }
    return trails;
  }

  double _rise(int i) {
    final shift = (level.worldIndex + level.levelIndex) % 3 * .16;
    return shift +
        switch (role) {
          PlayerRole.boyfriend => 0.0,
          PlayerRole.girlfriend => i * 1.0,
          PlayerRole.lumei => (2 - i) * .2,
        };
  }

  bool _fits(int x, int base) {
    final end = x + _length;
    for (final site in _letters) {
      final col = site.dx / _tile;
      if (col >= x - 2 && col <= end + 2) return false;
    }
    var ledge = false;
    for (var col = x - 3; col <= x + 1; col++) {
      for (var rise = base - 3; rise <= 4; rise++) {
        if ('U=X'.contains(level.tileAt(col, _floor - rise))) ledge = true;
      }
    }
    if (!ledge) return false;
    for (var col = end; col < end + 3; col++) {
      if (level.tileAt(col, _floor) != '#') return false;
    }
    final ceiling = base + (role == PlayerRole.girlfriend ? 5 : 3);
    for (var col = x - 1; col < end; col++) {
      for (var rise = base - 1; rise <= ceiling; rise++) {
        final cell = level.tileAt(col, _floor - rise);
        if (cell != ' ' && !(cell == 'C' && rise == base - 1)) return false;
      }
    }
    return true;
  }

  /// 密集机关或没有净空时，物件只占用原平台上方的空格，不改变脚下碰撞。
  List<Offset> keepsakes() {
    final vertical = level.levelIndex == GameConstants.depthLevelIndex;
    final candidates = <Offset>[];
    for (var y = 4; y <= _floor; y++) {
      if (!vertical && y < _floor - 4) continue;
      for (var x = 6; x < level.width - 8; x++) {
        if (!_clear(x, y)) continue;
        final at = Offset((x + .5) * _tile, y * _tile - 68);
        if (!vertical && _letters.any((s) => (s.dx - at.dx).abs() < 120)) {
          continue;
        }
        candidates.add(at);
      }
    }
    final result = <Offset>[];
    for (var i = 0; i < 3 && candidates.isNotEmpty; i++) {
      final target = vertical
          ? Offset((.25 + role.index * .23) * level.width, 6 + i * 10)
          : Offset(
              (.13 + .09 * i + role.index * .022) * level.width,
              _floor - 4,
            );
      final pick = _nearest(candidates, target * _tile);
      result.add(pick);
      candidates.removeWhere((at) => (at - pick).distanceSquared < 180 * 180);
    }
    return result;
  }

  bool _clear(int x, int y) {
    final support = level.tileAt(x, y);
    if (support != '=' && support != '#') return false;
    if (level.tileAt(x - 1, y) != support ||
        level.tileAt(x + 1, y) != support) {
      return false;
    }
    return level.tileAt(x, y - 1) == ' ' && level.tileAt(x, y - 2) == ' ';
  }

  Offset _nearest(List<Offset> options, Offset target) {
    var best = options.first;
    var distance = double.infinity;
    for (final location in options) {
      final gap = location - target;
      final d = gap.dx.abs() + gap.dy.abs() * 4;
      if (d < distance) {
        best = location;
        distance = d;
      }
    }
    return best;
  }
}
