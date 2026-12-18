import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/theme/macaron_colors.dart';

/// 高刷帧率适配（Android 可切换；iOS 跟随系统 ProMotion）
class FpsBootstrap {
  FpsBootstrap._();

  /// 只有 Android 原生能切刷新率。测试可用 debugDefaultTargetPlatformOverride 覆盖。
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// 按存档档位尽量拉高刷新率
  static Future<void> applyFromSave() async {
    final mode = SaveService.instance.fpsMode;
    await applyMode(mode);
  }

  static Future<void> applyMode(int mode) async {
    if (!isSupported) return;
    try {
      final modes = await FlutterDisplayMode.supported;
      if (modes.isEmpty) {
        return;
      }
      late final DisplayMode pick;
      switch (mode) {
        case 1:
          pick = _closest(modes, 60);
          break;
        case 2:
          pick = _closest(modes, 90);
          break;
        case 3:
          pick = _closest(modes, 120);
          break;
        default:
          pick = modes.reduce((a, b) => a.refreshRate >= b.refreshRate ? a : b);
      }
      await FlutterDisplayMode.setPreferredMode(pick);
    } catch (_) {}
  }

  static DisplayMode _closest(List<DisplayMode> modes, double target) {
    return modes.reduce((a, b) {
      final da = (a.refreshRate - target).abs();
      final db = (b.refreshRate - target).abs();
      return da <= db ? a : b;
    });
  }
}

/// 虚拟轮盘与跳跃、技能键。
///
/// 左下角摇杆推到底自动奔跑，右下角是跳跃键，其他操作沿弧线排列。
class TouchControls extends StatefulWidget {
  const TouchControls({
    super.key,
    required this.onLeft,
    required this.onRight,
    required this.onRun,
    required this.onJumpHeld,
    this.onDuck,
    this.onInteract,
    this.onSkill,
    this.onCycleSkill,
    this.bloomButton,
    this.onVertical,
    this.onShoot,
    this.skillCooldown = 0,
    this.skillTint = MacaronColors.lilac,
    this.skillLabel = '冲刺',
    this.scale = 1,
    this.compact = false,
  });

  final ValueChanged<bool> onLeft;
  final ValueChanged<bool> onRight;
  final ValueChanged<bool> onRun;
  final ValueChanged<bool> onJumpHeld;
  final ValueChanged<bool>? onDuck;
  final VoidCallback? onInteract;
  final VoidCallback? onSkill;

  /// 非空时，在技能键旁显示文字为「换」的小按钮，点按调用它。
  final VoidCallback? onCycleSkill;
  final Widget? bloomButton;

  /// 摇杆上推 / 下拉：-1 / 1 / 0。飞机飞行时控制升降。
  final ValueChanged<int>? onVertical;
  final ValueChanged<bool>? onShoot;
  final double skillCooldown;
  final Color skillTint;
  final String skillLabel;
  final double scale;
  final bool compact;

  @override
  State<TouchControls> createState() => _TouchControlsState();
}

class _TouchControlsState extends State<TouchControls> {
  static const _wheelSize = 104.0;
  static const _side = 10.0;
  static const _bottom = 8.0;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final safe = pad.deflateSize(MediaQuery.sizeOf(context));
    final compact = widget.compact && safe.height < 460;
    final preferred = widget.scale * (compact ? .86 : 1);
    final maxByWidth = (safe.width - 2 * _side) / 385;
    final maxByHeight = safe.height * (compact ? .32 : .38) / _wheelSize;
    final ceiling = math.min(maxByWidth, maxByHeight).clamp(.6, 1.25);
    final scale = preferred.clamp(.6, ceiling);
    final height = math.min(
      safe.height,
      math.max(132.0, 208 * scale) + _bottom,
    );

    return SizedBox(
      width: double.infinity,
      height: height + pad.bottom,
      child: Stack(
        children: [
          _wheel(pad, safe.width, height, scale),
          ..._actions(pad, scale, compact),
        ],
      ),
    );
  }

  Widget _wheel(EdgeInsets pad, double width, double height, double scale) {
    final diameter = _wheelSize * scale;
    // 左手允许浮动落指，但不能抢到右侧最外圈按钮的触控。
    final reach = math.min(width * .4, width - 255 * scale - _side);
    return Positioned(
      left: pad.left,
      bottom: pad.bottom,
      width: math.max(diameter + 2 * _side, reach),
      height: height,
      child: _MoveWheel(
        diameter: diameter,
        homeLeft: _side,
        homeBottom: _bottom,
        onLeft: widget.onLeft,
        onRight: widget.onRight,
        onFull: widget.onRun,
        onVertical: widget.onVertical ?? (_) {},
        onInteract: widget.onInteract,
      ),
    );
  }

  List<Widget> _actions(EdgeInsets pad, double scale, bool compact) {
    final jump = math.max(64.0, 88 * scale);
    final duck = math.max(44.0, 54 * scale);
    final shoot = math.max(44.0, 48 * scale);
    final skill = math.max(46.0, 58 * scale);
    final jumpCenter = jump / 2 + 6;
    final duckX = jump + duck / 2 + 6 + 18 * scale;
    final shootX = duckX + (duck + shoot) / 2 + 5;
    // 矮屏把技能键放在蹲键上方，留出路标下沿和起跳点。
    final skillY = jumpCenter + 9 + (duck + skill) / 2;
    final skillX = duckX - 10 * scale;
    final bloomY = math.max(skillY, jumpCenter + (jump + skill) / 2 + 6);

    Widget place(double x, double y, double d, Widget child) => Positioned(
      right: pad.right + _side + x - d / 2,
      bottom: pad.bottom + _bottom + y - d / 2,
      width: d,
      height: d,
      child: child,
    );

    final tint = Color.lerp(widget.skillTint, Colors.white, .36)!;
    return [
      place(
        jumpCenter,
        jumpCenter,
        jump,
        _hold('跳', jump, compact, tint, widget.onJumpHeld),
      ),
      if (widget.onDuck case final action?)
        place(
          duckX,
          jumpCenter + 6,
          duck,
          _hold('蹲', duck, compact, MacaronColors.lilac, action),
        ),
      if (widget.onSkill != null)
        place(skillX, skillY, skill, _skill(skill, compact)),
      if (widget.bloomButton case final bloom?)
        place(jumpCenter, bloomY, skill, bloom),
      if (widget.onShoot case final action?)
        place(
          shootX,
          jumpCenter + 6,
          shoot,
          _hold('快门', shoot, compact, MacaronColors.rose, action),
        ),
      if (widget.onCycleSkill != null && widget.onSkill != null)
        place(
          shootX,
          skillY,
          44,
          _CycleButton(
            onCycle: widget.onCycleSkill!,
            onInteract: widget.onInteract,
            size: 44,
          ),
        ),
    ];
  }

  _RoundHold _hold(
    String label,
    double size,
    bool compact,
    Color fill,
    ValueChanged<bool> onChanged,
  ) => _RoundHold(
    label: label,
    compact: compact,
    onChanged: onChanged,
    onInteract: widget.onInteract,
    fill: fill,
    size: size,
  );

  Widget _skill(double size, bool compact) => _SkillButton(
    onPressed: widget.onSkill!,
    onInteract: widget.onInteract,
    cooldown: widget.skillCooldown,
    label: widget.skillLabel,
    compact: compact,
    tint: widget.skillTint,
    size: size,
  );
}

/// 摇杆圆盘的 key（测试用来找到圆盘本身）。
@visibleForTesting
const moveWheelKey = ValueKey<String>('move-wheel');

class _MoveWheel extends StatefulWidget {
  const _MoveWheel({
    required this.onLeft,
    required this.onRight,
    required this.onFull,
    required this.onVertical,
    required this.diameter,
    required this.homeLeft,
    required this.homeBottom,
    this.onInteract,
  });

  /// 轮盘直径，以及空闲时圆在触控区内的左 / 下边距。
  final double diameter;
  final double homeLeft;
  final double homeBottom;
  final ValueChanged<bool> onLeft;
  final ValueChanged<bool> onRight;

  /// 轮盘被推到底（接近最大行程）时为 true，用来触发奔跑。
  final ValueChanged<bool> onFull;

  /// 竖直方向：-1 上推、1 下拉、0 回中（飞行时用来控制升降）。
  final ValueChanged<int> onVertical;
  final VoidCallback? onInteract;

  @override
  State<_MoveWheel> createState() => _MoveWheelState();
}

class _MoveWheelState extends State<_MoveWheel> {
  /// 死区：偏移超过半径的这个比例才算方向，进入后再放宽一点防止抖动。
  static const double _engage = 0.28;
  static const double _release = 0.18;

  int? _pointer;
  int _dir = 0;
  Offset _knob = Offset.zero;

  /// 浮动摇杆：手指落下的位置就是圆心；没按时回到左下角的原位。
  Offset? _origin;

  void _update(Offset local, double diameter) {
    final radius = diameter / 2;
    final delta = local - (_origin ?? local);
    final limit = radius * 0.55;
    final clamped = delta.distance > limit
        ? delta / delta.distance * limit
        : delta;
    final ratio = clamped.dx / radius;
    var dir = _dir;
    if (dir == 0) {
      if (ratio > _engage) {
        dir = 1;
      } else if (ratio < -_engage) {
        dir = -1;
      }
    } else if (dir == 1 && ratio < _release) {
      dir = ratio < -_engage ? -1 : 0;
    } else if (dir == -1 && ratio > -_release) {
      dir = ratio > _engage ? 1 : 0;
    }
    _setDir(dir);
    final vratio = clamped.dy / radius;
    var vdir = _vdir;
    if (vdir == 0) {
      vdir = vratio > _engage ? 1 : (vratio < -_engage ? -1 : 0);
    } else if (vdir == 1 && vratio < _release) {
      vdir = 0;
    } else if (vdir == -1 && vratio > -_release) {
      vdir = 0;
    }
    _setVDir(vdir);
    _setFull(clamped.dx.abs() >= limit * 0.9);
    setState(() => _knob = clamped);
  }

  int _vdir = 0;

  void _setVDir(int v) {
    if (v != _vdir) {
      _vdir = v;
      widget.onVertical(v);
    }
  }

  bool _full = false;

  void _setFull(bool value) {
    if (value != _full) {
      _full = value;
      widget.onFull(value);
    }
  }

  void _setDir(int dir) {
    if (dir == _dir) {
      return;
    }
    if (_dir == -1) {
      widget.onLeft(false);
    } else if (_dir == 1) {
      widget.onRight(false);
    }
    _dir = dir;
    if (dir == -1) {
      widget.onLeft(true);
    } else if (dir == 1) {
      widget.onRight(true);
    }
  }

  void _end() {
    _pointer = null;
    _origin = null;
    _setDir(0);
    _setVDir(0);
    _setFull(false);
    setState(() => _knob = Offset.zero);
  }

  @override
  void dispose() {
    // 转屏或暂停会移除控件，旧指针的抬起事件可能晚一帧才送达。
    _pointer = null;
    if (_dir != 0) {
      _setDir(0);
    }
    if (_vdir != 0) {
      widget.onVertical(0);
    }
    if (_full) {
      widget.onFull(false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final area = constraints.biggest;
        final d = widget.diameter;
        final knobSize = d * 0.42;
        final home = Offset(
          widget.homeLeft + d / 2,
          area.height - widget.homeBottom - d / 2,
        );
        // 限制圆盘绘制范围，但按真实落指点计算位移，贴边轻触不会误跑。
        final origin = _origin;
        final center = origin == null
            ? home
            : Offset(
                origin.dx.clamp(d / 2, area.width - d / 2),
                origin.dy.clamp(d / 2, area.height - d / 2),
              );
        final size = Size(d, d);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_pointer != null) {
              return;
            }
            _pointer = event.pointer;
            _origin = event.localPosition;
            widget.onInteract?.call();
            _update(event.localPosition, d);
          },
          onPointerMove: (event) {
            if (event.pointer == _pointer) {
              _update(event.localPosition, d);
            }
          },
          onPointerUp: (event) {
            if (event.pointer == _pointer) {
              _end();
            }
          },
          onPointerCancel: (event) {
            if (event.pointer == _pointer) {
              _end();
            }
          },
          child: Stack(
            children: [
              Positioned(
                left: center.dx - d / 2,
                top: center.dy - d / 2,
                width: d,
                height: d,
                child: Stack(
                  key: moveWheelKey,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: _pointer == null ? 0.22 : 0.4,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 14,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: size.width * 0.1,
                      child: Icon(
                        CupertinoIcons.left_chevron,
                        size: size.width * 0.14,
                        color: MacaronColors.cocoa.withValues(
                          alpha: _dir == -1 ? 0.8 : 0.3,
                        ),
                      ),
                    ),
                    Positioned(
                      right: size.width * 0.1,
                      child: Icon(
                        CupertinoIcons.right_chevron,
                        size: size.width * 0.14,
                        color: MacaronColors.cocoa.withValues(
                          alpha: _dir == 1 ? 0.8 : 0.3,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: _knob,
                      child: Container(
                        width: knobSize,
                        height: knobSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.3, -0.4),
                            colors: [Color(0xFFFFFFFF), Color(0xFFFFD6E4)],
                          ),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 技能键旁的「换」按钮：点一下切换选中技能，复用 _RoundHold 的按压手感。
class _CycleButton extends StatelessWidget {
  const _CycleButton({
    required this.onCycle,
    required this.size,
    this.onInteract,
  });

  final VoidCallback onCycle;
  final VoidCallback? onInteract;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _RoundHold(
      label: '换',
      size: size,
      fill: MacaronColors.lemon,
      onInteract: onInteract,
      onChanged: (down) {
        if (down) {
          onCycle();
        }
      },
    );
  }
}

/// 手机按钮只托亮字底，让落点和爱心能从边缘透出来；命中区域不变。
BoxDecoration _actionFace(
  Color tint, {
  required bool compact,
  required bool down,
  bool skill = false,
}) {
  final (alpha, stroke, width, blur, offset) = switch ((skill, down)) {
    (true, _) => (.94, .9, 2.0, 12.0, 4.0),
    (_, true) => (1.0, .95, 2.5, 8.0, 3.0),
    _ => (.85, .65, 1.5, 16.0, 6.0),
  };
  return BoxDecoration(
    shape: BoxShape.circle,
    gradient: compact
        ? RadialGradient(
            colors: [
              Color.lerp(tint, Colors.white, .52)!.withValues(alpha: .84),
              tint.withValues(alpha: down ? .36 : .18),
            ],
            stops: const [.22, .78],
          )
        : null,
    color: compact ? null : tint.withValues(alpha: alpha),
    border: Border.all(
      color: Colors.white.withValues(alpha: stroke),
      width: width,
    ),
    boxShadow: [
      BoxShadow(
        color: const Color(0x18000000),
        blurRadius: blur,
        offset: Offset(0, offset),
      ),
    ],
  );
}

class _SkillButton extends StatefulWidget {
  const _SkillButton({
    required this.onPressed,
    required this.cooldown,
    required this.tint,
    required this.compact,
    required this.label,
    this.onInteract,
    required this.size,
  });

  final VoidCallback onPressed;
  final VoidCallback? onInteract;
  final double cooldown;
  final Color tint;
  final bool compact;
  final String label;
  final double size;

  @override
  State<_SkillButton> createState() => _SkillButtonState();
}

class _SkillButtonState extends State<_SkillButton> {
  int? _activePointer;

  @override
  void dispose() {
    _activePointer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = widget.cooldown.clamp(0.0, 1.0);
    final ready = ratio <= 0.001;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (_activePointer != null) return;
        setState(() => _activePointer = event.pointer);
        widget.onInteract?.call();
        widget.onPressed();
      },
      onPointerUp: (event) {
        if (_activePointer == event.pointer) {
          setState(() => _activePointer = null);
        }
      },
      onPointerCancel: (event) {
        if (_activePointer == event.pointer) {
          setState(() => _activePointer = null);
        }
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 80),
          scale: _activePointer != null ? 0.92 : 1,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: _actionFace(
              Color.lerp(widget.tint, Colors.white, .48)!,
              compact: widget.compact,
              down: _activePointer != null,
              skill: true,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: widget.size - 5,
                  height: widget.size - 5,
                  child: CircularProgressIndicator(
                    value: 1 - ratio,
                    strokeWidth: 3,
                    backgroundColor: MacaronColors.cocoa.withValues(
                      alpha: 0.12,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(widget.tint),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ready
                            ? CupertinoIcons.bolt_fill
                            : CupertinoIcons.hourglass,
                        size: 17,
                        color: MacaronColors.cocoa,
                      ),
                      Text(
                        widget.label,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: MacaronColors.cocoa,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundHold extends StatefulWidget {
  const _RoundHold({
    required this.onChanged,
    this.onInteract,
    required this.label,
    required this.fill,
    this.compact = false,
    this.size = 64,
  });

  final ValueChanged<bool> onChanged;
  final VoidCallback? onInteract;
  final String label;
  final Color fill;
  final bool compact;
  final double size;

  @override
  State<_RoundHold> createState() => _RoundHoldState();
}

class _RoundHoldState extends State<_RoundHold> {
  int? _activePointer;
  bool get _down => _activePointer != null;

  void _press(PointerDownEvent event) {
    if (_activePointer != null) return;
    setState(() => _activePointer = event.pointer);
    widget.onInteract?.call();
    widget.onChanged(true);
  }

  void _release(PointerEvent event) {
    if (!mounted || _activePointer != event.pointer) return;
    setState(() => _activePointer = null);
    widget.onChanged(false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _press,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        child: AnimatedScale(
          scale: _down ? 0.92 : 1,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: _actionFace(
              widget.fill,
              compact: widget.compact,
              down: _down,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: MacaronColors.cocoa,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
