import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 车票是记时的便签。先看见离开的时间，第三章才知道末班车几点开。
abstract final class LastBus {
  static RunCard clue(int world, Partner who) {
    if (_clues[world] case final clue?) return clue;
    assert(world == 3);
    final stop = who.line((
      lady: '你停在药店门口，举着相机等对面的灯亮。我靠在墙上，偷偷把脚从新鞋里退出来一点。',
      man: '新鞋磨破了我的脚。我没敢说。正好你蹲在药店门口系鞋带，我也跟着歇了一会儿。',
      otter: '新雨靴有点磨脚。幸好你蹲在药店门口，隔着花盆叫那只橘猫。我能坐在台阶上歇一会儿。',
    ));
    return RunCard('第一次送你去车站', stop, image: MemoryPrint.pharmacy);
  }

  static const _clues = <int, RunCard>{
    0: RunCard(
      '第一个周六',
      '我在一张旧车票背面画了从我家到车站的路。你借过笔，在旁边写下十点十八。',
      image: MemoryPrint.fold,
    ),
    1: RunCard(
      '白围巾',
      '那张票被你折了两折，塞进白围巾的小兜。每个周六，一到十点十八，你就站起来找外套。',
      image: MemoryPrint.map,
    ),
    2: RunCard(
      '南门',
      '我放大了你发来的时刻表。末班车，十点四十。从我家楼下走过去，要二十二分钟吗？',
      image: MemoryPrint.timetable,
    ),
    4: RunCard(
      '有天早上',
      '我一个人走了那条路。从楼下到车站，十二分钟就够了。我又算了一遍。那多出来的十分钟呢？',
      image: MemoryPrint.watch,
    ),
  };

  /// 上一次见面时借走的围巾，让两个人终于能对着同一张票说话。
  static List<RunCard> unfold(Partner who) {
    final face = (who: who, pose: PartnerPose.smile);
    return [
      const RunCard(
        '我',
        '我把车票摊在桌上。“十点十八分。你每次都提前十分钟走，是怕赶不上车吗？”',
        inspect: '抚平折痕',
        image: MemoryPrint.openTicket,
      ),
      RunCard(
        who.nickname,
        who.line((
          lady: '“第一次你送我，路灯底下，我看见你白袜子后面有一点红。你还催我跑。”',
          man: '“你以为你藏得好啊？每到路口，你就把一只脚抬起来，假装在看鞋底。”',
          otter: '“你走路平常是哒哒哒的。那天过了药店，左脚就没声了。”',
        )),
        portrait: face,
      ),
      RunCard(who.nickname, '“后来我就早十分钟出门。这样你要是还想送我，咱俩就能慢慢走。”', portrait: face),
      RunCard(
        '我',
        '“那双鞋，我就穿过一回。”\n我拿指甲顺着折痕划了两下。“后来走得慢，是舍不得你走。”',
        image: MemoryPrint.openTicket,
      ),
      RunCard(
        who.nickname,
        who.line((
          lady: '“我知道。”\n她把相机放回桌上。“后来在药店门口，我连镜头盖都没摘。”',
          man: '“我知道。”\n你低下头笑了。“我的鞋带也没松过。”',
          otter: '“我知道。”\n小蓝也小声说了件事。“那只猫，第二个礼拜就让老板娘抱回家养了。”',
        )),
        portrait: face,
      ),
    ];
  }
}
