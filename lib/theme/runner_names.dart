import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 存档和资源仍用 lumei。对白、选角和关卡标题共用显示名。
extension RunnerName on PlayerRole {
  static const loopy = 'loopy';

  String get runnerName => switch (this) {
    PlayerRole.boyfriend => '男友',
    PlayerRole.girlfriend => '女友',
    PlayerRole.lumei => loopy,
  };
}
