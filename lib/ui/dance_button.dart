import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/game/render/heart_dance.dart';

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
