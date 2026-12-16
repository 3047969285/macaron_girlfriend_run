import 'package:flame/camera.dart' show Viewfinder;
import 'package:flame/components.dart' show Vector2;
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/game/macaron_game.dart';

/// 当窗口比整张地图还高时，多出的空间留给天空。高地图仍交给原有镜头跟随。
class LevelViewfinder extends Viewfinder {
  LevelViewfinder(this.game);

  final MacaronGame game;

  @override
  set position(Vector2 value) {
    if (game.levelReady) {
      final mapHeight = game.level.height * GameConstants.tileSize;
      final viewHeight = game.size.y / zoom;
      if (viewHeight > mapHeight) {
        super.position = Vector2(value.x, mapHeight - viewHeight / 2);
        return;
      }
    }
    super.position = value;
  }
}
