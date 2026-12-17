import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';
import 'package:macaron_girlfriend_run/ui/game_viewport.dart';

/// 马卡龙风格结果弹窗
Future<T?> showMacaronDialog<T>({
  required BuildContext context,
  required String title,
  required String body,
  required List<MacaronDialogAction> actions,
  bool landscape = false,
  bool celebration = false,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'dialog',
    barrierColor: const Color(0x8c122228),
    transitionDuration: Keepsake.motion(context, 215),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (ctx, _, __) {
      final dialog = SafeArea(
        child: Center(
          child: _DialogPanel(
            title: title,
            body: body,
            actions: actions,
            celebration: celebration,
          ),
        ),
      );
      return landscape ? GameViewport(showHint: false, child: dialog) : dialog;
    },
  );
}

class _DialogPanel extends StatelessWidget {
  const _DialogPanel({
    required this.title,
    required this.body,
    required this.actions,
    required this.celebration,
  });
  final String title, body;
  final List<MacaronDialogAction> actions;
  final bool celebration;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final verticalMargin = constraints.maxHeight < 480 ? 8.0 : 24.0;
        return Container(
          width: 410,
          constraints: BoxConstraints(maxHeight: constraints.maxHeight - verticalMargin * 2),
          margin: EdgeInsets.symmetric(horizontal: 24, vertical: verticalMargin),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
          decoration: BoxDecoration(
            color: Keepsake.page,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
            ],
          ),
          child: _contents(context),
        );
      },
    ),
  );

  Widget _contents(BuildContext ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: Keepsake.serif.copyWith(fontSize: 23, letterSpacing: 1.5),
      ),
      const SizedBox(height: 12),
      Flexible(
        child: SingleChildScrollView(
          child: celebration
              ? CelebrationBody(body: body)
              : Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.7, color: Keepsake.muted),
                ),
        ),
      ),
      const SizedBox(height: 18),
      if (actions.length == 2)
        Row(
          children: [
            Expanded(child: _action(ctx, actions.first)),
            const SizedBox(width: 12),
            Expanded(child: _action(ctx, actions.last)),
          ],
        )
      else
        for (final action in actions) _action(ctx, action),
    ],
  );

  Widget _action(BuildContext context, MacaronDialogAction action) => SizedBox(
    width: double.infinity,
    child: CupertinoButton(
      color: action.primary ? Keepsake.ink : const Color(0xffebe9e1),
      borderRadius: BorderRadius.circular(9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onPressed: () => action.onPressed(context),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          action.label,
          style: TextStyle(
            color: action.primary ? Colors.white : Keepsake.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class CelebrationBody extends StatefulWidget {
  const CelebrationBody({super.key, required this.body});
  final String body;
  @override
  State<CelebrationBody> createState() => _CelebrationBodyState();
}

class _CelebrationBodyState extends State<CelebrationBody> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..forward();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.body.split('\n');
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // 带上照片和回信时可能超过八行，最后一行也要完整显现。
        final elapsed = _controller.value * (lines.length < 8 ? 800 : lines.length * 100);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < lines.length; i++)
              Opacity(
                opacity: ((elapsed - i * 100) / 100).clamp(0.0, 1.0),
                child: Text(
                  lines[i].replaceAllMapped(RegExp(r'分数\s+(\d+)'), (m) {
                    final score = int.parse(m[1]!);
                    return '分数 ${(score * Curves.easeOutCubic.transform(_controller.value)).round()}';
                  }),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    height: 1.45,
                    color: MacaronColors.cocoa.withValues(alpha: 0.8),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 弹窗按钮
class MacaronDialogAction {
  const MacaronDialogAction({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final void Function(BuildContext dialogContext) onPressed;
  final bool primary;
}

Widget _achievementBanner(String icon, String title) => Material(
  color: Colors.transparent,
  child: Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(
        color: Keepsake.ink,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '成就解锁 · $title',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Keepsake.paper, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// 顶部成就 Toast
void showAchievementToast(
  BuildContext context,
  String title, {
  String icon = '🎀',
  bool landscape = false,
}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) {
      final toast = Builder(
        builder: (toastContext) => Stack(
          children: [
            Positioned(
              top: MediaQuery.paddingOf(toastContext).top + 16,
              left: 24,
              right: 24,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Keepsake.motion(toastContext, 280),
                curve: Curves.easeOutBack,
                builder: (_, t, child) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.translate(offset: Offset(0, (1 - t) * -16), child: child),
                ),
                child: _achievementBanner(icon, title),
              ),
            ),
          ],
        ),
      );
      final view = landscape ? GameViewport(showHint: false, child: toast) : toast;
      return IgnorePointer(child: view);
    },
  );
  overlay.insert(entry);
  Future<void>.delayed(const Duration(milliseconds: 2400), () {
    entry.remove();
  });
}
