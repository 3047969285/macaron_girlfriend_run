import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/player/lumei_art.dart';
import 'package:macaron_girlfriend_run/game/render/boyfriend_art.dart';

/// 开屏预载、封面与合照共用同一张原画。
extension RunnerPortrait on PlayerRole {
  String get portraitAsset => switch (this) {
    PlayerRole.lumei => LumeiArt.asset,
    PlayerRole.girlfriend => 'assets/character/hero.webp',
    PlayerRole.boyfriend => BoyfriendArt.portrait,
  };
}
