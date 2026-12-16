import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/song_world_theme.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';

/// 纸鸟把玩家跑出的三个音带往终点。只跟随世界坐标，不占平台和碰撞位置。
class LetterBird extends PositionComponent {
  LetterBird(this.player, this.phrase, this.theme) : super(priority: 24);

  final GirlfriendPlayer player;
  final MemoryPhrase phrase;
  final SongWorldTheme theme;
  double _clock = 0;
  double _highlight = 0;
  int _shown = 0;
  final _fill = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 1.25
    ..color = const Color(0xff713e47);
  static final _letter = Path()
    ..moveTo(-14, -6)
    ..lineTo(13, -6)
    ..lineTo(13, 9)
    ..lineTo(-14, 9)
    ..close();
  static final _flap = Path()
    ..moveTo(-14, -6)
    ..lineTo(0, 3)
    ..lineTo(13, -6);
  static final _wing = Path()
    ..moveTo(-5, 1)
    ..cubicTo(-13, 1, -23, -6, -22, -16)
    ..quadraticBezierTo(-19, -13, -15, -12)
    ..quadraticBezierTo(-18, -16, -16, -20)
    ..quadraticBezierTo(-8, -15, -3, -5)
    ..close();

  @override
  void update(double dt) {
    if (phrase.count == 0) return;
    _clock += dt;
    final x = player.x + (player.facingRight ? -48 : 48);
    final y = player.y - player.hitHeight * .84 + 3 * math.sin(_clock * 4);
    final follow =
        _shown == 0 ||
            (x - position.x).abs() > 180 ||
            (y - position.y).abs() > 170
        ? 1.0
        : 1 - math.exp(-dt * 12);
    position.x += (x - position.x) * follow;
    position.y += (y - position.y) * follow;
    if (_shown != phrase.count) {
      _shown = phrase.count;
      _highlight = .48;
    }
    _highlight = math.max(0, _highlight - dt);
  }

  @override
  void render(Canvas canvas) {
    if (_shown == 0 || player.dead) return;
    canvas.save();
    if (!player.facingRight) canvas.scale(-1, 1);
    final lift = math.sin(_clock * 13);
    canvas.rotate(.09 * lift);
    canvas.save();
    canvas.rotate(.42 * lift);
    canvas.drawPath(_wing, _fill..color = const Color(0xfffff5d7));
    canvas.drawPath(_wing, _line);
    canvas.restore();
    canvas.drawPath(_letter, _fill..color = const Color(0xffffe2b2));
    canvas.drawPath(_letter, _line);
    canvas.drawPath(_flap, _fill..color = Colors.white);
    canvas.drawPath(_flap, _line);
    canvas.drawCircle(Offset.zero, 4, _fill..color = theme.dark);
    canvas.drawCircle(const Offset(-1, -1), 1.5, _fill..color = Colors.white);
    canvas.restore();
    for (var i = 0; i < _shown; i++) {
      final note = Offset((i - 1) * 10.0, phrase.highAt(i) ? -24 : -16);
      final r = i == _shown - 1 ? 3.2 + _highlight * 4 : 3.2;
      canvas.drawCircle(note, r + 1.3, _fill..color = theme.dark);
      canvas.drawCircle(note, r, _fill..color = const Color(0xffffdc72));
      canvas.drawCircle(
        note - const Offset(.75, .75),
        1.3,
        _fill..color = Colors.white,
      );
    }
  }
}
