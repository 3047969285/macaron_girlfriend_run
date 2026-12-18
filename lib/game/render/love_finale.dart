import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/love_silk.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 暗场在场景上、平台下。题字在前景，始终给角色、字幕和触控键留出位置。
class LoveFinale extends Component {
  LoveFinale(this.power) : super(priority: 98);

  final LovePower power;
  static const _words = LoveNames.bloom;
  // 三段配音都在钢琴前奏后开口，第二个字和第三个字之间有短暂停顿。
  static const _beats = [.23, .58, 1.04, LovePower.bloomTime];
  final _letters = <TextPainter>[];
  final _wash = Paint();
  final _shade = Paint();
  final _fade = Paint();
  final _strand = Path();
  final _thread = Paint()..style = PaintingStyle.stroke;
  late final _silk = LoveSilk(power.game.role);

  bool get active =>
      power.stage == LoveStage.longing &&
      !power.game.player.dead &&
      !power.game.player.reachedGoal;


  double _ease(double value) {
    final t = value.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  double get _light => _ease(power.age * 4) * _ease((2.57 - power.age) * 2);

  void paintBackdrop(Canvas c, Rect view) {
    if (!active || view.isEmpty || !view.isFinite) return;
    _wash.shader ??= Gradient.radial(
      const Offset(0, -.22),
      1.32,
      const [
        Color(0xb81e2038),
        Color(0xa524233c),
        Color(0x8433243c),
        Color(0x3826233e),
      ],
      const [0, .36, .72, 1],
    );
    c.save();
    c.translate(view.center.dx, view.center.dy);
    c.scale(view.width * .5, view.height * .5);
    c.drawRect(
      const Rect.fromLTRB(-1, -1, 1, 1),
      _wash..color = LoveSilk.ivory.withValues(alpha: _light),
    );
    c.restore();
    if (power.age < .62) _summon(c, view);
  }

  // 施放时的两缕余光从角色出发，落在爱心交叉处，只在钢琴前奏中出现。
  void _summon(Canvas c, Rect view) {
    final p = power.game.player;
    final start = p.position.toOffset().translate(0, -p.hitHeight * .56);
    final end = Offset(view.center.dx, view.top + view.height * .71);
    final head = _ease(power.age / .33);
    final alpha = _ease(power.age * 12) * _ease((.62 - power.age) * 3);
    for (final side in const [-1.0, 1.0]) {
      final control = start.translate(
        side * view.height * .27,
        -view.height * .18,
      );
      final tip = Offset.lerp(start, control, head)!;
      final finish = Offset.lerp(tip, Offset.lerp(control, end, head)!, head)!;
      _strand.reset();
      _strand.moveTo(start.dx, start.dy);
      _strand.quadraticBezierTo(tip.dx, tip.dy, finish.dx, finish.dy);
      _thread
        ..strokeWidth = 5
        ..color = _silk.color.withValues(alpha: alpha * .24);
      c.drawPath(_strand, _thread);
      _thread
        ..strokeWidth = 1.6
        ..color = LoveSilk.ivory.withValues(alpha: alpha * .76);
      c.drawPath(_strand, _thread);
      _silk.glint(c, finish, 11, alpha);
    }
  }

  TextPainter _letter(String word) {
    return TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: word,
        style: const TextStyle(
          fontFamily: 'LetterSerif',
          fontFamilyFallback: MacaronColors.serifFallback,
          fontWeight: FontWeight.w800,
          fontSize: 58,
          height: 1.08,
          color: LoveSilk.ivory,
          shadows: [
            Shadow(
              color: Color(0x9a2a1f36),
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
            Shadow(color: Color(0x80352037), blurRadius: 14),
          ],
        ),
      ),
    )..layout();
  }

  @override
  void render(Canvas canvas) {
    if (!active) return;
    final view = power.game.camera.visibleWorldRect;
    if (!view.isFinite || view.isEmpty) return;
    if (_letters.isEmpty) {
      for (final word in _words.split('')) {
        _letters.add(_letter(word));
      }
    }
    final size = math.min(view.width / 1120, view.height / 590);
    // 手机近景中人物会占到画面下半部，题字抬到肩膀上方的右侧留白。
    final close = power.game.camera.viewfinder.zoom > 1;
    canvas.save();
    canvas.translate(
      view.left + view.width * (close ? .58 : .50),
      view.top + view.height * (close ? .435 : .53),
    );
    canvas.scale(close ? size * .87 : size);
    // 宽度只覆盖题字，在亮色平台前保留字的轮廓。
    _shade.shader ??= Gradient.radial(
      Offset.zero,
      1,
      const [Color(0x89301e33), Color(0x66291f35), Color(0x00291f35)],
      const [0, .5, 1],
    );
    canvas.save();
    canvas.scale(280, 88);
    canvas.drawCircle(
      Offset.zero,
      1,
      _shade..color = LoveSilk.ivory.withValues(alpha: _light),
    );
    canvas.restore();
    for (var i = 0; i < _letters.length; i++) {
      _reveal(canvas, i);
    }
    canvas.restore();
  }

  void _reveal(Canvas c, int i) {
    final t = power.age - _beats[i];
    if (t < 0) return;
    final appear = _ease(t * 4.3);
    final alpha = appear * _ease((2.54 - power.age) * 2.3);
    if (alpha < .005) return;
    final letter = _letters[i];
    c.save();
    c.translate((i - 1.5) * 91, (1 - appear) * 12 - 4);
    if (alpha < 1) {
      c.saveLayer(
        const Rect.fromLTWH(-58, -60, 116, 120),
        _fade..color = LoveSilk.ivory.withValues(alpha: alpha),
      );
    }
    letter.paint(c, Offset(-letter.width * .5, -letter.height * .5));
    if (alpha < 1) c.restore();
    c.restore();
  }

  @override
  void onRemove() {
    for (final letter in _letters) {
      letter.dispose();
    }
    _letters.clear();
    _shade.shader?.dispose();
    _wash.shader?.dispose();
    _silk.dispose();
    super.onRemove();
  }
}
