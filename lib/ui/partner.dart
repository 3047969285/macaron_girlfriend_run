import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 同一件信物、一次回应或一段结局在三条路上的不同写法。
typedef PartnerLines = ({String lady, String man, String otter});

/// 只看本局的跑者。卡片翻页、换屏时不从设置里重新猜一次对象。
enum Partner {
  otter('小蓝', '围巾里的小家伙', '拉下围巾'),
  man('沈屿', '蒙面的他', '拉下围巾'),
  lady('晚晴', '蒙面的她', '揭开面纱');

  const Partner(this.nickname, this.alias, this.action);

  final String nickname, alias, action;

  static Partner of(PlayerRole role) => switch (role) {
    PlayerRole.lumei => otter,
    PlayerRole.girlfriend => man,
    PlayerRole.boyfriend => lady,
  };

  String line(PartnerLines lines) => switch (this) {
    lady => lines.lady,
    man => lines.man,
    otter => lines.otter,
  };

  String asset(bool masked) =>
      'assets/character/${name}_${masked ? "masked" : "open"}.webp';
}

enum PartnerPose { masked, unveil, revealed, smile, together }

typedef PartnerFrame = ({Partner who, PartnerPose pose});

extension PartnerLabel on PartnerFrame {
  bool get hidden => pose == PartnerPose.masked || pose == PartnerPose.unveil;
  String get speaker => hidden ? who.alias : who.nickname;
}
