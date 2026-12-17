import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';

/// 人物、任务与玩法页共用的固定页头。正文在桌面保持适合阅读的宽度。
class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.title, this.summary, required this.children});
  final String title;
  final String? summary;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Keepsake.page,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 866),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 5, 24, 5),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: '返回',
                      icon: const Icon(CupertinoIcons.back, color: Keepsake.ink, size: 21),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        style: Keepsake.serif.copyWith(fontSize: 21, letterSpacing: 1.7),
                      ),
                    ),
                    if (summary case final label?)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Keepsake.rose,
                              letterSpacing: .6,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Keepsake.line),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: const TextStyle(height: 1.56, fontSize: 14, color: Keepsake.ink),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
