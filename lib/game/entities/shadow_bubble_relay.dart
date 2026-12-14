import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/entities/entities.dart';
import 'package:macaron_girlfriend_run/game/render/shadow_bubble_art.dart';

/// 只在「影子气泡」记住半秒内的脚步。影子沿刚才走过的轨迹进框，
/// 不是把真实人物挪到新路上；只给有形的一路补单向碰撞。
class ShadowBubbleRelay extends PositionComponent {
  ShadowBubbleRelay(Vector2 origin) : super(position: origin, priority: 9);

  static const delay = .52;
  static const _capacity = 192;
  static const _tile = GameConstants.tileSize;
  final _x = Float64List(_capacity);
  final _y = Float64List(_capacity);
  final _time = Float64List(_capacity);
  final _decks = <(StagePlatform, bool)>[];
  int _first = 0;
  int _last = 0;
  int _count = 0;
  double _clock = 0;
  Offset? _footprints;
  bool? _high;

  void addDeck(StagePlatform platform, {required bool high}) {
    _decks.add((platform, high));
    platform.solid = false;
  }

  void reset() {
    _count = _first = _last = 0;
    _clock = 0;
    _footprints = null;
    _high = null;
    for (final (platform, _) in _decks) {
      platform.solid = false;
    }
  }

  /// 返回 true 只表示这一帧确实亮了一条新线路，音效与碰撞同时生效。
  bool advance(Vector2 feet, double dt) {
    final x = feet.x - position.x;
    final y = feet.y - position.y;
    if (x < -12 * _tile || x > 40 * _tile || dt <= 0) {
      _count = _first = _last = 0;
      _footprints = null;
      return false;
    }
    _clock += dt;
    _last = (_last + 1) % _capacity;
    if (_count == 0) _first = _last;
    if (_count == _capacity) {
      _first = (_first + 1) % _capacity;
    } else {
      _count++;
    }
    _x[_last] = x;
    _y[_last] = y;
    _time[_last] = _clock;
    final target = _clock - delay;
    if (_time[_first] > target) return false;
    var next = (_first + 1) % _capacity;
    while (_count >= 2 && _time[next] <= target) {
      _first = next;
      next = (_first + 1) % _capacity;
      _count--;
    }
    if (_count < 2) return false;
    final fraction = (target - _time[_first]) / (_time[next] - _time[_first]);
    final echo = Offset(
      _x[_first] + (_x[next] - _x[_first]) * fraction,
      _y[_first] + (_y[next] - _y[_first]) * fraction,
    );
    final was = _footprints;
    _footprints = echo;
    if (was == null || was.dx >= 0 || echo.dx < 0) return false;
    final heightAtGate =
        was.dy + (echo.dy - was.dy) * -was.dx / (echo.dx - was.dx);
    final high = heightAtGate < -1.42 * _tile;
    if (high == _high) return false;
    _high = high;
    for (final (platform, upper) in _decks) {
      platform.solid = high == upper;
    }
    return true;
  }

  @override
  void render(Canvas canvas) {
    ShadowBubbleArt.drawRelay(canvas, echo: _footprints, high: _high);
  }
}
