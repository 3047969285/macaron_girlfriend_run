import 'dart:async';

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/story_voice.dart';
import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/road_talk.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 一局共用一条人声通道。静音或弱网下仍走相同的字幕时间线。
class RoadSpeech {
  RoadSpeech(this.voice, this.role, this.talk);

  final StoryVoice voice;
  final PlayerRole role;
  final RoadTalk? talk;
  final _heard = <String>{};
  static const _wait = Duration(milliseconds: 1500);
  int _after = 0;
  int? _start;
  bool _played = false;
  String? _caption;
  String? get caption => _caption;
  bool get talking => _caption != null;

  void update(int now, double volume, {String? reply, required bool ready}) {
    if (talking) {
      if (voice.loading) return;
      // 以声音开始的时刻为起点，下载和解码的等待不算进第一句。
      _start ??= now;
      _caption = talk!.caption(now - _start!);
      if (!talking) _after = now + 1200;
      return;
    }
    if (reply != null) {
      _after = now + 1200;
      if (_heard.add(reply)) {
        read(reply, volume, reply: true, loadTimeout: _wait);
      }
      return;
    }
    if (_played || !ready || talk == null || now < _after || voice.value) {
      return;
    }
    _played = true;
    _caption = talk!.lines.first;
    unawaited(
      voice.play(
        talk!.asset(role),
        volume,
        automaticText: talk!.lines.join('\n'),
        loadTimeout: _wait,
      ),
    );
    if (!voice.loading) _start = now;
  }

  void read(
    String text,
    double volume, {
    bool reply = false,
    Duration loadTimeout = StoryVoice.defaultWait,
  }) {
    final speaker = reply ? Partner.of(role).name : role.name;
    unawaited(
      voice.play(
        lineRecording('road', speaker, text),
        volume,
        automaticText: text,
        loadTimeout: loadTimeout,
      ),
    );
  }

  void interrupt(int now) {
    _after = now + 1800;
    _caption = null;
    voice.stop();
  }
}
