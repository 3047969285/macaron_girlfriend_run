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
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';
import 'package:macaron_girlfriend_run/game/render/love_aura.dart';
import 'package:macaron_girlfriend_run/game/render/love_power.dart';
import 'package:macaron_girlfriend_run/game/render/lumei_look.dart';
import 'package:macaron_girlfriend_run/game/render/petal_lights.dart';

enum DanceCue { idle, stopFirst, step, turn, again, finish, bow, collect, rain }

typedef DancePrompt = ({DanceCue cue, int found, int seconds});

/// 跟着亮起的心跳三拍。只挂在游玩页，和关卡计分、纸鸟的三音暗号相互独立。
class HeartDance extends Component {
  HeartDance(this.game, {this.storyDue}) : super(priority: 99);

  final bool Function()? storyDue;

  final MacaronGame game;
  final prompt = ValueNotifier<DancePrompt>((
    cue: DanceCue.idle,
    found: 0,
    seconds: 0,
  ));
  DanceCue get cue => prompt.value.cue;
  late final power = LovePower(game);
  late final _aura = LoveAura(power);
  set reduceMotion(bool value) => _aura.reduceMotion = value;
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
    if (game.role == PlayerRole.lumei) unawaited(LumeiLook.prepare());
    game.player.decorator.addLast(_pose);
  }

  @override
  void onRemove() {
    _aura.dispose();
    if (_pose.isLastDecorator) game.player.decorator.removeLast();
    super.onRemove();
  }

  /// 只接受新的按下。提前点不重置本拍，等爱心亮起仍可接上。
  AudioCue? tap() {
    if (!isMounted || game.userPaused || game.player.dead) return null;
    if (cue == DanceCue.collect ||
        cue == DanceCue.rain ||
        power.stage == LoveStage.airborne ||
        power.stage == LoveStage.dance) {
      return null;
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

  void _advancePower(double dt) {
    final old = power.stage;
    final previousAge = power.age;
    // 刚落地就到读信点，先让回忆打开。回到跑道再播放收翼的独白。
    if (old == LoveStage.landing && storyDue?.call() == true) return;
    power.update(
      dt,
      candy: game.collected - _collected,
      manual: _beat > 0 || cue == DanceCue.collect || cue == DanceCue.rain,
    );
    _aura.update(dt);
    final stage = power.stage;
    // 用模拟时间跨过盛放瞬间来结算。暂停、重绘、轻柔模式都不会重复命中。
    if (stage == LoveStage.longing &&
        previousAge < LovePower.bloomTime &&
        power.age >= LovePower.bloomTime) {
      game.clearVisibleEnemiesForLove();
    }
    _pose.gliding = power.steeringFlight && power.age > .24;
    if (stage == LoveStage.dance) {
      _pose.celebrate(power.age / game.role.danceLength, dt);
    } else if (old == LoveStage.dance) {
      _pose.active = false;
    }
    if (stage == old) return;
    if (old == LoveStage.longing) game.dismissFlightGuest();
    final audio = AudioService.instance;
    if (stage == LoveStage.dance) {
      unawaited(
        audio.collectNote(switch (game.role) {
          PlayerRole.boyfriend => AudioCue.postcardRe,
          PlayerRole.girlfriend => AudioCue.postcardMi,
          PlayerRole.lumei => AudioCue.postcardSol,
        }),
      );
    } else if (stage == LoveStage.airborne) {
      unawaited(audio.powerUp());
    } else if (stage == LoveStage.longing) {
      game.greetFirstFlight(LovePower.bloomTime);
      if (audio.longing(game.role, reprise: _spoke)) _spoke = true;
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
      if (!_aura.reduceMotion) {
        _lights.pickup(p.position.toOffset(), p.facingRight);
      }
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
    _lights.paint(
      canvas,
      p.position.toOffset(),
      p.facingRight,
      still: _aura.reduceMotion,
    );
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
        _lift = (beat == 2 ? 23 : 8) * wave;
        _side = side * math.sin(t * math.pi * 2) * 14;
        _lean = .24 * math.sin(t * math.pi * 4);
      case PlayerRole.lumei:
        _side = (beat.isEven ? -11 : 11) * wave;
        _lift = (8 + beat * 5) * wave;
        _lean = (beat.isEven ? -.32 : .32) * wave;
    }
  }

  void advance(int beat, double age, double dt) {
    active = true;
    final t = (age / (beat == 3 ? 1.04 : .46)).clamp(0.0, 1.0);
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
    if (player.role == PlayerRole.lumei && !LumeiLook.ready) {
      canvas.save();
      canvas.translate(player.width / 2, player.height + player.visualLift);
      canvas.scale(player.facingRight ? 1 : -1, player.ducking ? .54 : 1);
      LumeiLook.paint(canvas);
      canvas.restore();
      return;
    }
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
    canvas.translate(-x, -player.height);
    if (boyfriend == null) {
      _model.render(canvas);
    } else if (!boyfriend!.draw(canvas, dance: _step)) {
      draw(canvas);
    }
    canvas.restore();
  }
}
