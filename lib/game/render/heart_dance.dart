import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';
import 'package:macaron_girlfriend_run/game/player/girlfriend_player.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';
import 'package:macaron_girlfriend_run/game/render/love_aura.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/petal_lights.dart';

enum DanceCue { idle, stopFirst, step, turn, again, finish, bow, collect, rain }

typedef DancePrompt = ({DanceCue cue, int found, int seconds});

/// 跟着亮起的心跳三拍。只挂在游玩页，和关卡计分、纸鸟的三音暗号相互独立。
class HeartDance extends Component {
  HeartDance(this.game) : super(priority: 99);

  final MacaronGame game;
  final prompt = ValueNotifier<DancePrompt>((
    cue: DanceCue.idle,
    found: 0,
    seconds: 0,
  ));
  DanceCue get cue => prompt.value.cue;
  late final power = LovePower(game);
  late final _aura = LoveAura(power);
  late final _pose = _DancePose(game.player);
  late final _lights = PetalLights(game.songTheme.light);
  int _collected = 0;
  bool _spoke = false;
  int _found = 0;
  int _beat = 0;
  double _age = 0;

  static const _ready = .46;
  static const _timeout = 1.36;
  static const _notes = [
    AudioCue.postcardDo,
    AudioCue.postcardMi,
    AudioCue.postcardSol,
  ];

  bool get _canDance {
    final p = game.player;
    return p.visuallyGrounded &&
        p.velocity.x.abs() < 10 &&
        !game.leftPressed &&
        !game.rightPressed &&
        !p.ducking &&
        !p.bridgeHanging &&
        !p.skillDashing &&
        !p.pounding &&
        !p.isDriving &&
        !p.ridingWhiteHorse &&
        !p.flying &&
        !p.isInvincible &&
        !p.reachedGoal &&
        !p.dead;
  }

  @override
  void onMount() {
    super.onMount();
    _collected = game.collected;
    if (game.role == PlayerRole.lumei) unawaited(LumeiArt.preload());
    game.player.decorator.addLast(_pose);
  }

  @override
  void onRemove() {
    game.player.loopyStep = null;
    _aura.dispose();
    if (_pose.isLastDecorator) game.player.decorator.removeLast();
    super.onRemove();
  }

  /// 只接受新的按下。提前点不重置本拍，等爱心亮起仍可接上。
  AudioCue? tap() {
    if (!isMounted || game.userPaused || game.player.dead) return null;
    if (cue == DanceCue.collect ||
        cue == DanceCue.rain ||
        power.stage != LoveStage.running) {
      return null;
    }
    if (_beat == 0 && power.startFlight()) {
      _show(DanceCue.idle);
      return switch (game.role) {
        PlayerRole.boyfriend => AudioCue.postcardRe,
        PlayerRole.girlfriend => AudioCue.postcardMi,
        PlayerRole.lumei => AudioCue.postcardSol,
      };
    }
    if (!_canDance) {
      _end(DanceCue.stopFirst);
      return null;
    }
    if (_beat == 3 || _beat > 0 && _age < _ready) return null;
    _age = 0;
    _beat++;
    if (_beat == 3) _found = 0;
    _lights.step(game.player.position.toOffset(), _beat);
    _show(const [DanceCue.step, DanceCue.turn, DanceCue.bow][_beat - 1]);
    _pose.advance(_beat, 0, 0);
    return _notes[_beat - 1];
  }

  void _show(DanceCue next) {
    prompt.value = (
      cue: next,
      found: _found,
      seconds: _lights.flightLeft.ceil(),
    );
  }

  void _end(DanceCue next) {
    _beat = 0;
    _age = 0;
    _pose.active = false;
    _refreshChase(next);
  }

  void _refreshChase(DanceCue fallback) {
    if (_lights.inBloom) {
      _show(DanceCue.rain);
    } else if (_found < 3 && _lights.flightLeft > 0) {
      _show(DanceCue.collect);
    } else {
      _show(fallback);
    }
  }

  bool castBloom() {
    if (!isMounted || !game.levelReady || !power.castBloom()) return false;
    game.greetFirstFlight(LovePower.bloomTime);
    if (AudioService.instance.longing(game.role, reprise: _spoke)) {
      _spoke = true;
    }
    return true;
  }

  void _advancePower(double dt) {
    final old = power.motion;
    final casting = power.stage == LoveStage.longing;
    final previousAge = power.age;
    power.update(dt);
    _aura.update(dt);
    if (casting && power.stage != LoveStage.longing) {
      game.dismissFlightGuest();
    } else if (casting &&
        previousAge < LovePower.bloomTime &&
        power.age >= LovePower.bloomTime) {
      game.clearVisibleEnemiesForLove();
    }
    final motion = power.motion;
    _pose.gliding = power.steeringFlight && power.motionAge > .24;
    if (game.role == PlayerRole.lumei) {
      game.player.loopyStep = _pose.gliding ? LumeiFrame.fly : null;
    }
    if (motion == LoveStage.dance) {
      _pose.celebrate(power.motionAge / game.role.danceLength, dt);
    } else if (old == LoveStage.dance) {
      _pose.active = false;
    }
    if (motion == LoveStage.airborne && old != motion && !casting) {
      unawaited(AudioService.instance.powerUp());
    }
  }

  @override
  void update(double dt) {
    if (dt <= 0 || game.userPaused) return;
    final p = game.player;
    _pose.boyfriend?.update();
    final elapsed = dt.clamp(0.0, 1 / 30);
    _advancePower(elapsed);
    if (p.dead) {
      _collected = game.collected;
      _lights.clear();
      _end(DanceCue.idle);
      return;
    }
    if (game.collected > _collected) {
      _lights.pickup(p.position.toOffset(), p.facingRight);
      if (_lights.flightLeft > 0 && _found < 3) {
        _found = math.min(3, _found + game.collected - _collected);
        if (_found == 3) _lights.blossom();
      }
    }
    _collected = game.collected;
    _lights.advance(elapsed);
    if (_beat == 0 && cue == DanceCue.idle) return;
    if (cue == DanceCue.collect || cue == DanceCue.rain) {
      _refreshChase(DanceCue.idle);
      return;
    }
    _age += elapsed;
    if (_beat == 0) {
      if (_age >= 1 || _canDance) _end(DanceCue.idle);
      return;
    }
    if (!_canDance || _age >= (_beat == 3 ? 1.08 : _timeout)) {
      _end(DanceCue.idle);
      return;
    }
    if (_age >= _ready && _beat < 3) {
      _show(_beat == 1 ? DanceCue.again : DanceCue.finish);
    }
    _pose.advance(_beat, _age, elapsed);
  }

  @override
  void render(Canvas canvas) {
    final p = game.player;
    if (p.dead) return;
    _lights.paint(canvas, p.position.toOffset(), p.facingRight);
    _aura.paint(canvas, p.position.toOffset());
  }
}

/// 与常规渲染共用角色装饰器，跳舞只改变可见动作，不移动碰撞体。
class _DancePose extends Decorator {
  _DancePose(this.player)
    : boyfriend = player.role == PlayerRole.boyfriend
          ? BoyfriendArt(player)
          : null;

  final BoyfriendArt? boyfriend;
  BoyfriendFrame? _step;

  final GirlfriendPlayer player;
  late final _model = GirlfriendPlayer(
    role: player.role,
    cosmeticId: player.cosmeticId,
  );
  bool active = false;
  bool gliding = false;
  double _dressBeat = 0;
  double _side = 0;
  double _lift = 0;
  double _lean = 0;

  /// 邀舞转身、花间旋步和左右踏跳共用原角色骨架与装扮。
  void celebrate(double fraction, double dt) {
    final t = fraction.clamp(0.0, .999);
    final beat = (t * 3).floor() + 1;
    final progress = (t * 3) % 1;
    advance(beat, progress * (beat == 3 ? 1.04 : .46), dt);
    final wave = math.sin(progress * math.pi);
    final side = player.facingRight ? 1.0 : -1.0;
    switch (player.role) {
      case PlayerRole.boyfriend:
        _step = [
          BoyfriendFrame.invite,
          BoyfriendFrame.turn,
          BoyfriendFrame.jump,
        ][beat - 1];
        _lean = side * (beat == 1 ? .06 : -.1) * wave;
        _lift = beat == 1 ? 0 : 11 * wave;
      case PlayerRole.girlfriend:
        _lift += 8 * math.sin(t * math.pi) * math.sin(t * math.pi);
        _side = side * math.sin(t * math.pi * 2) * 9;
      case PlayerRole.lumei:
        _side = (beat.isEven ? -11 : 11) * wave;
        _lift = (8 + beat * 5) * wave;
        _lean = (beat.isEven ? -.32 : .32) * wave;
    }
  }

  void advance(int beat, double age, double dt) {
    active = true;
    final t = (age / (beat == 3 ? 1.04 : .46)).clamp(0.0, 1.0);
    if (player.role == PlayerRole.girlfriend) {
      _dressBeat = beat - 1 + t;
      final crest = math.sin(t * math.pi);
      final step = math.sin(_dressBeat * math.pi * 2 / 3);
      _side = (player.facingRight ? 1 : -1) * 10 * step;
      _lift = (beat == 3 ? 17 : 4) * crest * crest;
      _lean = -.039 * step;
      return;
    }
    final arc = math.sin(t * math.pi);
    final foot = beat == 2 ? -1.0 : 1.0;
    final direction = player.facingRight ? 1.0 : -1.0;
    final hop = ((t - .13) / .54).clamp(0.0, 1.0);
    final airborne = beat == 3 && hop > 0 && hop < 1;
    final stride = beat < 3 && t < .92 ? foot * 194.0 : 0.0;
    _side = foot * direction * 10 * arc;
    _lift = airborne ? 4 * 17 * hop * (1 - hop) : 0;
    _lean = beat == 3
        ? direction *
              (t > .67 ? .28 * math.sin((t - .67) * math.pi / .33) : -.12 * arc)
        : -.17 * foot * direction * arc;
    if (boyfriend != null) {
      _step = switch (beat) {
        1 => BoyfriendFrame.invite,
        2 => BoyfriendFrame.turn,
        _ => airborne ? BoyfriendFrame.turn : BoyfriendFrame.bow,
      };
      return;
    }
    if (player.role == PlayerRole.lumei) {
      _model.loopyStep = LumeiFrame.dance(beat, t);
    }
    _model
      ..facingRight = beat == 2 && t < .84
          ? !player.facingRight
          : player.facingRight
      ..poweredUp = player.poweredUp
      ..superMode = player.superMode
      ..gumBubble = player.gumBubble
      ..plantBuddyActive = player.plantBuddyActive
      ..plantFacingRight = player.plantFacingRight
      ..holdingCandyGun = player.holdingCandyGun
      ..onGround = !airborne
      ..x += stride * dt;
    _model.velocity.setValues(stride, airborne ? 870 * (hop - .5) : 0);
    _model.update(dt);
  }

  @override
  void apply(void Function(Canvas) draw, Canvas canvas) {
    if (!active || player.dead || !player.visuallyGrounded || player.ducking) {
      final glide = gliding && !player.dead && !player.flying
          ? BoyfriendFrame.fall
          : null;
      if (boyfriend?.draw(canvas, dance: glide) != true) draw(canvas);
      return;
    }
    final x = player.width / 2;
    canvas.save();
    canvas.translate(x + _side, player.height + player.visualLift - _lift);
    canvas.rotate(_lean);
    if (player.role == PlayerRole.girlfriend) {
      canvas.scale(player.facingRight ? 1 : -1, 1);
      final painted = player.drawDance(canvas, _dressBeat);
      canvas.restore();
      if (!painted) draw(canvas);
      return;
    }
    canvas.translate(-x, -player.height);
    if (boyfriend == null) {
      _model.render(canvas);
    } else if (!boyfriend!.draw(canvas, dance: _step)) {
      draw(canvas);
    }
    canvas.restore();
  }
}
