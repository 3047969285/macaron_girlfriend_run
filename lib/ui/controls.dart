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
  static const double _wheelSize = 104;

  /// 最大的跳跃键：中心距右下角的横向 / 纵向距离和直径。
  static const double _runRx = 52;
  static const double _runBy = 52;
  static const double _runSize = 88;

  /// 其余按钮围着跳跃键的弧线半径。
  static const double _arcRadius = 114;
  static const double _baseWidth = 385;
  static const double _baseHeight = 200;

  /// 轮盘推到底时奔跑。
  bool _wheelRun = false;
  bool _runSent = false;

  void _syncRun() {
    final run = _wheelRun;
    if (run != _runSent) {
      _runSent = run;
      widget.onRun(run);
    }
  }

  @override
  void dispose() {
    if (_runSent) {
      widget.onRun(false);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final available = width - pad.left - pad.right - 16;
    final maxScale = (available / _baseWidth).clamp(0.6, 1.25);
    final compact = widget.compact && MediaQuery.sizeOf(context).height < 460;
    final preferred = compact ? widget.scale * .86 : widget.scale;
    final s = preferred.clamp(0.6, maxScale).toDouble();
    const side = 10.0, bottom = 8.0;
    final rightPad = side + pad.right;
    final bottomPad = bottom + pad.bottom;
    final wheelHeight = (_baseHeight + 8) * s + bottom;

    // 以屏幕右下角为原点量中心点（向左 rx，向上 by），统一放置圆形按钮。
    Widget place(double rx, double by, double size, Widget child) {
      return Positioned(
        right: rightPad + (rx - size / 2) * s,
        bottom: bottomPad + (by - size / 2) * s,
        width: size * s,
        height: size * s,
        child: child,
      );
    }

    // 在以跳跃键为圆心的弧线上放按钮：角度从正左（0°）逆时针往正上方（90°）数。
    Widget arc(double degrees, double size, Widget child) {
      final a = degrees * math.pi / 180;
      return place(
        _runRx + _arcRadius * math.cos(a),
        _runBy + _arcRadius * math.sin(a),
        size,
        child,
      );
    }

    final hasCycle = widget.onCycleSkill != null && widget.onSkill != null;
    // 触控区到右侧按钮群之前为止，至少容得下一个轮盘。
    final wheelAreaWidth = math.max(
      _wheelSize * s + 2 * side,
      math.min(width * 0.4, width - _baseWidth * s - 4) - pad.left,
    );
    final children = <Widget>[
      // 左半边整块都是摇杆触控区（浮动圆心），手指不必精确落在小圆上。
      Positioned(
        left: pad.left,
        bottom: pad.bottom,
        width: wheelAreaWidth,
        height: wheelHeight,
        child: _MoveWheel(
          diameter: _wheelSize * s,
          homeLeft: side,
          homeBottom: bottom,
          onLeft: widget.onLeft,
          onRight: widget.onRight,
          onFull: (full) {
            _wheelRun = full;
            _syncRun();
          },
          onVertical: widget.onVertical ?? (_) {},
          onInteract: widget.onInteract,
        ),
      ),
      // 王者荣耀式排布：跳跃键在右下角正中，其余按钮沿弧线围着它——
      // 蹲在左边靠下，闪冲在斜上方。
      place(
        _runRx,
        _runBy,
        _runSize,
        _RoundHold(
          label: '跳',
          compact: compact,
          onChanged: widget.onJumpHeld,
          onInteract: widget.onInteract,
          fill: Color.lerp(widget.skillTint, Colors.white, .36)!,
          size: _runSize * s,
        ),
      ),
      if (widget.onDuck != null)
        arc(
          5,
          54,
          _RoundHold(
            label: '蹲',
            compact: compact,
            onChanged: widget.onDuck!,
            onInteract: widget.onInteract,
            fill: MacaronColors.lilac,
            size: 54 * s,
          ),
        ),
      if (widget.onSkill != null)
        arc(
          40,
          58,
          _SkillButton(
            onPressed: widget.onSkill!,
            onInteract: widget.onInteract,
            cooldown: widget.skillCooldown,
            label: widget.skillLabel,
            compact: compact,
            tint: widget.skillTint,
            size: 58 * s,
          ),
        ),
      // 射击和“换”放在外圈，不挤占拇指最常用的那一圈。
      if (widget.onShoot != null)
        place(
          224,
          58,
          48,
          _RoundHold(
            label: '射击',
            compact: compact,
            onChanged: widget.onShoot!,
            onInteract: widget.onInteract,
            fill: MacaronColors.rose,
            size: 48 * s,
          ),
        ),
      if (hasCycle)
        place(
          214,
          122,
          30,
          _CycleButton(
            onCycle: widget.onCycleSkill!,
            onInteract: widget.onInteract,
            size: 30 * s,
          ),
        ),
    ];

    return SizedBox(
      width: double.infinity,
      height: wheelHeight + pad.bottom,
      child: Stack(children: children),
    );
  }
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
  bool _down = false;

  void _set(bool v) {
    if (_down == v) {
      return;
    }
    setState(() => _down = v);
    if (v) {
      widget.onInteract?.call();
    }
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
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
