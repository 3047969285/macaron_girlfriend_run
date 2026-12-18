import 'dart:typed_data';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/synth_wav.dart';

/// 合成器只在预热时运行。长片段保留原素材、截取点和合成后备。
enum AudioCue {
  power(SynthWav.powerUp, voices: 2),
  vehicle(SynthWav.vehicle),
  coin(SynthWav.coin, voices: 4),
  click(SynthWav.click),
  jump(SynthWav.jump, voices: 2),
  stomp(SynthWav.stomp, voices: 2),
  hurt(SynthWav.hurt),
  win(SynthWav.win),
  dash(SynthWav.skillDash),
  shoot(SynthWav.shoot, voices: 2),
  enemy(SynthWav.enemySkill),
  spring(SynthWav.spring),
  shutter(SynthWav.shutter),
  surprise(SynthWav.surprise),
  combo(SynthWav.combo),
  blossom(SynthWav.blossom),
  postcardDo(null, pitchHz: 261.63),
  postcardRe(null, pitchHz: 293.66),
  postcardMi(null, pitchHz: 329.63),
  postcardSol(null, pitchHz: 392),
  postcardLa(null, pitchHz: 440),
  // 语音未就绪时当拍只奏钢琴，不延迟补播独白。
  girlfriendVoice(
    SynthWav.blossom,
    spoken: true,
    asset: 'audio/longing_girlfriend.wav',
  ),
  boyfriendVoice(
    SynthWav.blossom,
    spoken: true,
    asset: 'audio/longing_boyfriend.wav',
  ),
  lumeiVoice(SynthWav.blossom, spoken: true, asset: 'audio/longing_lumei.wav'),
  march(SynthWav.marchLoop, asset: 'audio/meme_li_march.mp4', loop: true),
  gum(SynthWav.gumLoop, asset: 'audio/meme_orchid.mp4', loop: true),
  mamba(
    SynthWav.mambaOut,
    asset: 'audio/meme_mamba_out.mp4',
    offset: Duration(seconds: 11),
    length: Duration(milliseconds: 3500),
  ),
  kill(
    null,
    asset: 'audio/meme_gum.mp4',
    offset: Duration(milliseconds: 2750),
    length: Duration(milliseconds: 2750),
  );

  const AudioCue(
    this._synthesize, {
    this.voices = 1,
    this.spoken = false,
    this.asset,
    this.loop = false,
    this.offset = Duration.zero,
    this.length,
    this.pitchHz,
  });

  // 老录音留在资源库。手机和浏览器都只预热本轮会播放的声音。
  static final gameplay = values
      .where(
        (cue) => switch (cue) {
          march || gum || mamba || kill => false,
          _ => true,
        },
      )
      .toList(growable: false);

  static AudioCue voiceOf(PlayerRole role) => switch (role) {
    PlayerRole.girlfriend => girlfriendVoice,
    PlayerRole.boyfriend => boyfriendVoice,
    PlayerRole.lumei => lumeiVoice,
  };

  bool get isFinale => spoken || this == blossom;
  final bool spoken;
  final Uint8List Function()? _synthesize;
  final double? pitchHz;
  Uint8List Function()? get synthesize {
    final pitch = pitchHz;
    return pitch == null ? _synthesize : () => SynthWav.postcardNote(pitch);
  }

  final int voices;
  final String? asset;
  final bool loop;
  final Duration offset;
  final Duration? length;
}

/// 用玩家自己的跳跃写三音暗号。最后一曲按拾取时机逐个回答，不启动延时播放器。
class MemoryPhrase {
  MemoryPhrase({this.reply});

  final int? reply;
  int _bits = 0;
  int count = 0;
  int? get pattern => count == _notes.length ? _bits : null;
  static const _notes = [
    [AudioCue.postcardDo, AudioCue.postcardRe],
    [AudioCue.postcardMi, AudioCue.postcardSol],
    [AudioCue.postcardSol, AudioCue.postcardLa],
  ];

  bool highAt(int index) => (_bits & (1 << index)) != 0;

  AudioCue? pickup({required bool airborne}) {
    if (count >= _notes.length) return null;
    final bit = 1 << count;
    final high = reply == null ? airborne : (reply! & bit) != 0;
    if (high) _bits |= bit;
    return _notes[count++][high ? 1 : 0];
  }
}

/// play 只派发已就绪的声音。没有资源时不排队，避免切关后补响。
abstract interface class CueBank {
  Future<void> warm();
  void unlock();
  void setVolumes(double sound, double music);
  bool play(AudioCue cue);
  void stopTheme();
}

/// 能中断角色独白的音效池。暂停时只收掉这一句，避免跨场景串音。
abstract interface class VoiceCueBank implements CueBank {
  void stopVoice();
}

/// 解码完成后由当前页决定是否开声。启动时传入结束回调，返回该次播放的停止操作。
typedef StartRecording = VoidCallback Function(VoidCallback onEnded);

abstract interface class StoryCueBank implements CueBank {
  Future<StartRecording> prepareRecording(String asset);
}

/// 仅浏览器需要。准备下一页时不占用当前的人声通道。
abstract interface class RecordingWarmup {
  void prefetch(String asset);
}

/// 网络原曲尚未出声时，由同一个音频上下文接续伴奏。与短音和道具主题分开停止。
abstract interface class InterludeCueBank implements CueBank {
  bool get contextReady;
  bool get interludePlaying;
  void startInterlude();
  void stopInterlude({bool fade = false});
}
