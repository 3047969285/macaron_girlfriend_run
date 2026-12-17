import 'package:macaron_girlfriend_run/data/game_models.dart';

/// 只看本局的跑者。卡片翻页、换屏时不从设置里重新猜一次对象。
enum Partner {
  otter('阿蓝', '围巾里的小家伙', '拉下围巾'),
  man('沈屿', '蒙面的他', '拉下围巾'),
  lady('晚晴', '蒙面的她', '揭开面纱');

  const Partner(this.nickname, this.alias, this.action);

  final String nickname, alias, action;

  static Partner of(PlayerRole role) => switch (role) {
    PlayerRole.lumei => otter,
    PlayerRole.girlfriend => man,
    PlayerRole.boyfriend => lady,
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
