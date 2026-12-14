import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

enum LumeiAction { idle, stride, jump, land, turn, brake }

class LumeiPose {
  const LumeiPose(this.action, [this.progress = 0, this.motion = 1]);

  final LumeiAction action;
  final double progress;
  final double motion;
}

/// 从真实位移和脚底接触取样。不会反过来写入速度、朝向或碰撞盒。
class LumeiAnimator {
  double _strideDistance = 0;
  double _runAge = 0;
  double _airTime = 0;
  double _landing = 0;
  double _turning = 0;
  double _braking = 0;
  bool? _right;
  bool _moved = false;

  static const _strideLength = 87.0;
  static const _landingDuration = .19;
  static const _turnDuration = .15;
  static const _brakeDuration = .16;

  void advance({
    required double dt,
    required double distance,
    required bool grounded,
    required bool running,
    required bool facingRight,
  }) {
    _landing = math.max(0, _landing - dt);
    _turning = math.max(0, _turning - dt);
    _braking = math.max(0, _braking - dt);
    final moved = grounded && running && distance.abs() > .15;
    if (!grounded) {
      _airTime += dt;
      _landing = _braking = _turning = 0;
    } else {
      if (_airTime > .055) _landing = _landingDuration;
      _airTime = 0;
      if (_right != null && _right != facingRight) {
        _turning = _turnDuration;
      } else if (!moved && _moved && _landing == 0) {
        _braking = _brakeDuration;
      }
    }
    if (moved) {
      _strideDistance = (_strideDistance + distance.abs()) % _strideLength;
      _runAge = math.min(.09, _runAge + dt);
      _braking = 0;
    } else {
      _runAge = 0;
    }
    _moved = moved;
    _right = facingRight;
  }

  LumeiPose pose({
    required bool grounded,
    required double velocityY,
    required bool stride,
  }) {
    if (!grounded) {
      // 速度由向上过渡至向下；越过最高点时不切换、重头播另一帧。
      return LumeiPose(LumeiAction.jump, (0.5 + velocityY / 1320).clamp(0, 1));
    }
    if (_landing > 0 || _airTime > .055) {
      return LumeiPose(
        LumeiAction.land,
        _landing > 0 ? 1 - _landing / _landingDuration : 0,
      );
    }
    if (_turning > 0) {
      return LumeiPose(LumeiAction.turn, 1 - _turning / _turnDuration);
    }
    if (_braking > 0) {
      return LumeiPose(LumeiAction.brake, 1 - _braking / _brakeDuration);
    }
    if (stride && _moved) {
      return LumeiPose(
        LumeiAction.stride,
        _strideDistance / _strideLength,
        _runAge / .09,
      );
    }
    return const LumeiPose(LumeiAction.idle);
  }
}

/// 抱爱心版噜妹。原点仍为脚底，贴图不改变碰撞范围。
class LumeiArt {
  LumeiArt._();

  static const double height = 91;
  static const asset = 'assets/character/lumei_heart.webp';
  static ui.Image? _portrait;
  static Future<void>? _loading;
  static final _portraitPaint = Paint()..filterQuality = FilterQuality.medium;
  static const _textureWidth = 389.0;
  static const _textureHeight = 512.0;
  static const _footX = _textureWidth * .585;
  static const _scale = height / _textureHeight;
  static Paint? _meshPaint;
  static final _rig = _LumeiRig();

  static Future<void> preload() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        _portrait = image;
        _meshPaint = Paint()
          ..shader = ui.ImageShader(
            image,
            TileMode.clamp,
            TileMode.clamp,
            Float64List(16)
              ..[0] = 1
              ..[5] = 1
              ..[10] = 1
              ..[15] = 1,
            filterQuality: FilterQuality.low,
          );
      } finally {
        codec.dispose();
      }
    } catch (_) {
      // 保留矢量备选，不让贴图加载失败阻断游戏。
      _loading = null;
    }
  }

  static final _edge = Paint()
    ..color = const Color(0xff673b32)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  static final _fur = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-17, -84),
      const Offset(25, -6),
      const [Color(0xffefc494), Color(0xffc28158), Color(0xffa4604d)],
      const [0, .62, 1],
    );
  static final _face = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-15, -79),
      const Offset(28, -30),
      const [Color(0xffffd5a2), Color(0xffdc9e70), Color(0xffc48062)],
      const [0, .62, 1],
    );
  static final _cream = Paint()..color = const Color(0xfff9cd9d);
  static final _nose = Paint()..color = const Color(0xff613730);
  static final _paw = Paint()..color = const Color(0xffaa6953);
  static final _bow = Paint()..color = const Color(0xffd9496d);
  static final _bowLight = Paint()..color = const Color(0xffffa1af);
  static final _blush = Paint()..color = const Color(0xffe97e80);
  static final _shine = Paint()..color = const Color(0xffffecca);
  static final _rim = Paint()
    ..color = const Color(0xcffff1da)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  static final _body = Path()
    ..moveTo(-33, -17)
    ..cubicTo(-45, -26, -40, -51, -22, -55)
    ..cubicTo(-9, -59, 16, -58, 26, -46)
    ..cubicTo(36, -32, 29, -13, 17, -10)
    ..cubicTo(0, -6, -21, -8, -33, -17)
    ..close();
  static final _head = Path()
    ..moveTo(-9, -63)
    ..cubicTo(-7, -79, 11, -81, 23, -72)
    ..cubicTo(28, -69, 29, -63, 36, -62)
    ..cubicTo(44, -62, 46, -48, 41, -41)
    ..cubicTo(37, -35, 26, -34, 14, -37)
    ..cubicTo(0, -36, -14, -44, -13, -54)
    ..close();
  static final _muzzle = Path()
    ..moveTo(20, -57)
    ..cubicTo(25, -64, 37, -63, 42, -56)
    ..cubicTo(47, -46, 37, -38, 26, -40)
    ..cubicTo(17, -41, 13, -50, 20, -57)
    ..close();
  static final _bowShape = Path()
    ..moveTo(-2, -80)
    ..cubicTo(-7, -87, -17, -92, -22, -87)
    ..cubicTo(-27, -82, -22, -72, -13, -74)
    ..lineTo(-2, -78)
    ..cubicTo(3, -84, 9, -94, 15, -89)
    ..cubicTo(21, -87, 18, -74, 10, -74)
    ..close();

  static void draw(
    Canvas canvas, {
    required LumeiPose pose,
    required bool blink,
  }) {
    final portrait = _portrait;
    if (portrait != null) {
      // 原画鼻尖和心在左、尾巴在右。仅在贴图内部翻成统一的“朝右”骨架，
      // 外层的面对方向仍负责道具、马和技能，画面摄像机也不读这个翻转。
      canvas.save();
      canvas.scale(-_scale, _scale);
      canvas.translate(-_footX, -_textureHeight);
      final paint = _meshPaint;
      if (paint != null && pose.action != LumeiAction.idle) {
        canvas.drawVertices(_rig.frame(pose), BlendMode.srcOver, paint);
      } else {
        canvas.drawImage(portrait, Offset.zero, _portraitPaint);
      }
      canvas.restore();
      return;
    }
    final step = pose.action == LumeiAction.stride
        ? math.sin(pose.progress * math.pi * 2) * 7
        : (pose.action == LumeiAction.jump ? 3.0 : 0.0);
    void foot(double x, double offset, double y) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x + offset, y, 17, 16),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, _paw);
      canvas.drawRRect(r, _edge);
    }

    foot(-24, -step, -18);
    foot(10, step, -18);
    canvas.drawPath(_body, _fur);
    canvas.drawPath(_body, _edge);
    foot(-24, step, -15);
    foot(13, -step, -15);

    final ear = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-13, -80, 15, 17),
      const Radius.circular(6),
    );
    canvas.drawRRect(ear, _paw);
    canvas.drawRRect(ear, _edge);
    canvas.drawPath(_head, _face);
    canvas.drawPath(_head, _edge);
    canvas.drawPath(_muzzle, _cream);
    canvas.drawOval(const Rect.fromLTWH(32, -56, 9, 5), _nose);
    canvas.drawOval(const Rect.fromLTWH(7, -52, 10, 4), _blush);
    if (blink) {
      canvas.drawLine(const Offset(12, -60), const Offset(17, -60), _edge);
    } else {
      canvas.drawOval(const Rect.fromLTWH(12, -64, 5, 7), _nose);
      canvas.drawCircle(const Offset(15, -62), 1, _shine);
    }
    canvas.drawLine(const Offset(35, -48), const Offset(38, -47), _edge);
    canvas.drawPath(_bowShape, _bow);
    canvas.drawPath(_bowShape, _edge);
    canvas.drawCircle(const Offset(-2, -80), 4.8, _bowLight);
    canvas.drawCircle(const Offset(-2, -80), 4.8, _edge);
    canvas.drawLine(const Offset(-17, -85), const Offset(-12, -83), _rim);
    canvas.drawLine(const Offset(10, -86), const Offset(12, -84), _rim);
  }
}

/// 连续网格保持原贴图的脸、手和爱心轮廓。脚、胸和尾用各自的形变权重，
/// 不裁割图片产生缝，也不在每个浏览器帧重新解码或生成位图。
class _LumeiRig {
  static const _xs = [
    0.0,
    32.0,
    68.0,
    99.0,
    122.0,
    151.0,
    182.0,
    215.0,
    245.0,
    273.0,
    301.0,
    329.0,
    358.0,
    389.0,
  ];
  static const _ys = [
    0.0,
    32.0,
    76.0,
    118.0,
    161.0,
    202.0,
    235.0,
    270.0,
    307.0,
    334.0,
    362.0,
    388.0,
    414.0,
    438.0,
    461.0,
    484.0,
    502.0,
    512.0,
  ];
  static const _steps = 36;
  final _frames = <int, ui.Vertices>{};
  final _weights = [
    for (final y in _ys)
      for (final x in _xs)
        (
          x: x,
          y: y,
          top: 1 - y / 512,
          // 腿从各自髋下抬起，腹部中线保持圆形，不被两只脚一起拖扁。
          front:
              _smooth((y - 402) / 101) *
              _smooth((x - 82) / 42) *
              _smooth((219 - x) / 43),
          back:
              _smooth((y - 402) / 101) *
              _smooth((x - 237) / 48) *
              _smooth((377 - x) / 43),
          heart:
              _smooth((y - 182) / 66) *
              _smooth((405 - y) / 58) *
              _smooth((268 - x) / 74),
          tail:
              _smooth((x - 289) / 55) *
              _smooth((y - 272) / 54) *
              _smooth((480 - y) / 60),
        ),
  ];
  late final _texture = Float32List.fromList([
    for (final p in _weights) ...[p.x, p.y],
  ]);
  late final _indices = Uint16List.fromList([
    for (var row = 0; row < _ys.length - 1; row++)
      for (var col = 0; col < _xs.length - 1; col++) ...[
        row * _xs.length + col,
        row * _xs.length + col + 1,
        (row + 1) * _xs.length + col,
        row * _xs.length + col + 1,
        (row + 1) * _xs.length + col + 1,
        (row + 1) * _xs.length + col,
      ],
  ]);

  static double _smooth(double v) {
    final x = v.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  ui.Vertices frame(LumeiPose pose) {
    final index = (pose.progress.clamp(0, 1) * _steps).round();
    final power = (pose.motion.clamp(0, 1) * 3).round();
    final key = (pose.action.index * (_steps + 1) + index) * 4 + power;
    return _frames.putIfAbsent(
      key,
      () => _makeFrame(pose.action, index / _steps, power / 3),
    );
  }

  ui.Vertices _makeFrame(LumeiAction action, double t, double power) {
    var frontX = 0.0, frontY = 0.0, backX = 0.0, backY = 0.0;
    var lean = 0.0, bounce = 0.0, heart = 0.0, tail = 0.0;
    switch (action) {
      case LumeiAction.idle:
        break;
      case LumeiAction.stride:
        final angle = t * math.pi * 2;
        final across = math.sin(angle) * power;
        final lift = math.cos(angle) * power;
        frontX = -47 * across;
        backX = 43 * across;
        frontY = -51 * math.max(0, lift);
        backY = -46 * math.max(0, -lift);
        lean = -18 * power - 7 * across;
        bounce = 15 * (1 - across.abs()) * power;
        heart = -7 * math.sin(angle - .65) * power;
        tail = 20 * math.sin(angle - .42) * power;
      case LumeiAction.jump:
        final tuck = math.sin(t * math.pi);
        frontX = -18 - 30 * t;
        frontY = -21 * (1 - t) - 39 * tuck;
        backX = 38 - 18 * tuck;
        backY = -8 - 40 * tuck;
        lean = -19 + 34 * t;
        bounce = -11 + 21 * tuck;
        heart = -16 * tuck;
        tail = -27 + 40 * t;
      case LumeiAction.land:
        final impact = (1 - _smooth(t)) * (1 - t * .5);
        frontX = -32 * impact;
        backX = 36 * impact;
        lean = -13 * impact;
        bounce = 68 * impact;
        heart = 14 * impact;
        tail = 28 * impact;
      case LumeiAction.turn:
        final bend = math.sin(math.pi * t);
        frontX = -49 * bend;
        backX = 30 * bend;
        backY = -24 * bend;
        lean = 26 * bend;
        bounce = 30 * bend;
        heart = 13 * bend;
        tail = -34 * bend;
      case LumeiAction.brake:
        final brace = 1 - _smooth(t);
        frontX = -38 * brace;
        backX = 11 * brace;
        lean = 20 * brace;
        bounce = 24 * brace;
        heart = 10 * brace;
        tail = -22 * brace;
    }
    final positions = Float32List.fromList([
      for (final p in _weights) ...[
        p.x + p.front * frontX + p.back * backX + p.top * lean,
        p.y +
            p.front * frontY +
            p.back * backY +
            p.top * bounce +
            p.heart * heart +
            p.tail * tail,
      ],
    ]);
    return ui.Vertices.raw(
      VertexMode.triangles,
      positions,
      textureCoordinates: _texture,
      indices: _indices,
    );
  }
}
