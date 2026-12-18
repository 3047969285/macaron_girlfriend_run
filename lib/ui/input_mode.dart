import 'package:flutter/foundation.dart';
import 'package:macaron_girlfriend_run/ui/browser_insets_stub.dart'
    if (dart.library.js_interop) 'package:macaron_girlfriend_run/ui/browser_insets_web.dart';
import 'package:macaron_girlfriend_run/theme/runner_names.dart';

/// 输入模式：触屏显示虚拟按键，键盘显示技能条和按键说明。
enum InputMode { touch, keyboard }

/// 输入模式规则与操作说明的唯一来源。
class InputModeRules {
  InputModeRules._();

  /// 触屏优先的浏览器直接显示摇杆，按下实体键后仍能切回键盘。
  static InputMode initialFor(TargetPlatform platform) {
    if (browserPrefersTouch) return InputMode.touch;
    switch (platform) {
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return InputMode.keyboard;
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.fuchsia:
        return InputMode.touch;
    }
  }

  static const _dance = '心亮再按两次，6 秒收集 3 个看花雨';

  /// 触屏说明，每行一条。
  static const List<String> touchLines = [
    '推动摇杆移动，推到底加速，「蹲」下蹲',
    '按住跳更高，《素颜》跳到高处再按一次可二段跳',
    '右侧技能随歌曲变化，点「${LoveNames.bloom}」清屏',
    '停稳点「跳舞」，$_dance',
    '看头顶预警再出手',
  ];

  /// 键盘说明，每行一条，必须包含「F」快门与「Esc」暂停。
  static const List<String> keyboardLines = [
    'A/D 或方向键移动，Shift 跑，S 蹲',
    '空格 / W 跳，长按更高，《素颜》空中再按可二段跳',
    'J 歌曲技能 · K ${LoveNames.bloom} · F 快门',
    '停稳按 H 跳舞，$_dance',
    'Esc / P 暂停',
  ];

  /// 按模式返回上面两者之一。
  static List<String> linesFor(InputMode mode) =>
      mode == InputMode.touch ? touchLines : keyboardLines;
}
