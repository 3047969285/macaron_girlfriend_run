import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';

class DanceButton extends StatelessWidget {
  const DanceButton({
    super.key,
    required this.prompt,
    required this.keyboard,
    required this.onTap,
  });

  final ValueListenable<DancePrompt> prompt;
  final bool keyboard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DancePrompt>(
    valueListenable: prompt,
    builder: (_, state, _) {
      final passive =
          state.cue == DanceCue.collect || state.cue == DanceCue.rain;
      return Semantics(
        button: !passive,
        label: passive ? null : '跳舞，爱心亮起再按两次',
        child: GestureDetector(
          behavior: passive
              ? HitTestBehavior.deferToChild
              : HitTestBehavior.opaque,
          onTap: passive ? null : onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              widthFactor: 1,
              child: _badge(state, keyboard && !passive),
            ),
          ),
        ),
      );
    },
  );

  Widget _badge(DancePrompt state, bool shortcut) {
    final (text, hearts) = switch (state.cue) {
      DanceCue.idle => ('跳舞', 0),
      DanceCue.stopFirst => ('停稳再试', 0),
      DanceCue.step => ('等心亮', 1),
      DanceCue.turn => ('等心亮', 2),
      DanceCue.again => ('再按', 1),
      DanceCue.finish => ('再按', 2),
      DanceCue.bow => ('双蝶伴飞', 3),
      DanceCue.collect => ('收集 ${state.found}/3  ·  ${state.seconds}s', 0),
      DanceCue.rain => ('花雨来了', 3),
    };
    final ready = state.cue == DanceCue.again || state.cue == DanceCue.finish;
    final light = ready || hearts == 3;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: light ? const Color(0xffffdfac) : const Color(0xe1322136),
        border: Border.all(
          color: light ? Colors.white : const Color(0xffe194ae),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hearts == 0)
              const Icon(Icons.star_rounded, color: Color(0xffffd392), size: 15)
            else
              for (var i = 0; i < 3; i++)
                _heart(
                  filled: i < hearts,
                  next: ready && i == hearts,
                  light: light,
                ),
            const SizedBox(width: 5),
            Text(
              shortcut ? 'H  $text' : text,
              style: TextStyle(
                color: light ? const Color(0xff561835) : Colors.white,
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heart({
    required bool filled,
    required bool next,
    required bool light,
  }) {
    final color = filled
        ? (light ? const Color(0xffb02f58) : const Color(0xffff93b4))
        : (next ? Colors.white : Colors.white30);
    return Icon(Icons.favorite_rounded, color: color, size: 12);
  }
}

const bloomButtonKey = ValueKey('cast-bloom');

/// K 键与触屏共用倒计时。按钮只负责显示，冷却和命中都用游戏时钟。
class BloomButton extends StatelessWidget {
  const BloomButton({
    super.key,
    required this.cooldown,
    required this.onTap,
    this.keyboard = false,
  });

  final ValueListenable<double> cooldown;
  final VoidCallback onTap;
  final bool keyboard;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: cooldown,
    builder: (_, left, _) {
      final ready = left <= 0;
      final label = ready ? LoveNames.bloom : '${left.ceil()}s';
      final text = Text(
        keyboard ? 'K   $label' : label,
        style: TextStyle(
          fontSize: keyboard
              ? 13
              : ready
              ? 11
              : 15,
          height: 1.12,
          fontWeight: FontWeight.w700,
          color: const Color(0xfffff6e9),
        ),
      );
      return Semantics(
        button: true,
        enabled: ready,
        label: ready
            ? LoveNames.bloom
            : '${LoveNames.bloom}冷却中，剩余${left.ceil()}秒',
        excludeSemantics: true,
        child: GestureDetector(
          key: bloomButtonKey,
          behavior: HitTestBehavior.opaque,
          onTap: ready ? onTap : null,
          child: keyboard ? _keyboardBadge(text, ready) : _touchKey(text, left),
        ),
      );
    },
  );

  Widget _keyboardBadge(Text text, bool ready) => SizedBox(
    width: 118,
    height: 44,
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: ready ? const Color(0xe463384d) : const Color(0xda2d2838),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xb9ffd9ae)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.filter_vintage,
              size: 15,
              color: Color(0xffffd8ac),
            ),
            const SizedBox(width: 6),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: text)),
          ],
        ),
      ),
    ),
  );

  Widget _touchKey(Text text, double left) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: left <= 0 ? const Color(0xd065354e) : const Color(0xb4242232),
      border: Border.all(color: const Color(0x88ffe9d7)),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: CircularProgressIndicator(
              value: (1 - left / LovePower.cooldownSeconds).clamp(0, 1),
              color: const Color(0xffffd5a1),
              strokeWidth: 2,
            ),
          ),
        ),
        FractionallySizedBox(
          widthFactor: .765,
          heightFactor: .74,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.filter_vintage,
                  color: Color(0xffffdebd),
                  size: 18,
                ),
                const SizedBox(height: 2),
                text,
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
