import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

part 'road_talk_lines.dart';

/// 两个人的声音在同一条音轨上，换人时不必再等一次网络请求。
class RoadTalk {
  const RoadTalk(this.lines, this.ends);
  final List<String> lines;
  final List<int> ends;

  static RoadTalk? forStage(int world, int level, PlayerRole role) {
    if (world < 0 || level < 0 || level >= GameConstants.levelsPerWorld) {
      return null;
    }
    final stage = world * GameConstants.levelsPerWorld + level;
    return stage < _exchanges.length ? _exchanges[stage][role] : null;
  }

  String asset(PlayerRole role) =>
      lineRecording('road', role.name, lines.join('\n'));

  String? caption(int milliseconds) {
    for (var i = 0; i < ends.length; i++) {
      if (milliseconds < ends[i]) return lines[i];
    }
    return null;
  }
}
