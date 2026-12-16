import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 三对普通人的故事，每到一个歌曲世界，都能再见他们一次。
class SideStory {
  const SideStory._(this.title, this._chapters);

  final String title;
  final List<List<String>> _chapters;

  static const _levels = [0, 4, 8];

  static List<RunCard> onRoad(int world, int level) {
    final index = _levels.indexOf(level);
    if (index < 0) return const [];
    return all[index]._episode(world, level);
  }

  static List<RunCard> unlocked(int index, int frontier) {
    final story = all[index];
    final level = _levels[index];
    return [
      for (var world = 0; world < story._chapters.length; world++)
        if (world * GameConstants.levelsPerWorld + level < frontier)
          ...story._episode(world, level),
    ];
  }

  List<RunCard> _episode(int world, int level) {
    if (world < 0 || world >= _chapters.length) return const [];
    return [
      for (final (i, line) in _chapters[world].indexed)
        RunCard(
          speaker: title,
          text: line,
          world: world,
          level: level,
          part: i + 1,
          parts: _chapters[world].length,
        ),
    ];
  }

  static const all = [
    SideStory._('照相馆', [
      ['在我们拍合照的地方，老先生挪了挪椅子。', '她还没来，他先空出了半边。', '“她拍照，爱往我这边靠。”'],
      ['第二张照片里，两个人都还年轻。', '她说头一回见面，他坐得笔直。', '是她先把椅子往他那边挪了一点。'],
      ['后来，他的头发白了，她的手也会抖。', '每次拍照，他都把手放得很低。', '刚好让她一伸手就能握住。'],
      ['有一年，她忘了来照相馆的路。', '他在街角等着，朝她伸出手。', '“初次见面，能请你跳支舞吗？”'],
      ['她说不记得他，脚下却跟着他转起了圈。', '转到一半，她凑到他耳边。', '“慢一点。你又要踩到我的鞋了。”'],
      ['今年拍照时，她又忘了他的名字。', '他坐下时，她却把椅子往他那边挪了挪。', '“你坐那么远，怎么牵我的手呀？”'],
    ]),
    SideStory._('两张车票', [
      ['末班车上，我身旁的女孩拆开一封厚厚的信。', '里面是他跑来见她的每一张车票。', '她笑了。她也有一盒，方向正好反着。'],
      ['头一回约好见面，他们都扑了个空。', '她在他的车站，他在她的车站。', '那晚，两个人隔着电话笑到天亮。'],
      ['后来他们在两座城中间挑了一站。', '那儿没有景点，只有一条短短的街。', '他先到，买好两杯热茶，站在风里等她。'],
      ['有一回，她把脸藏在他肩上，没说话。', '“今天不想说再见。”', '他点点头，陪她坐到了她家那站。'],
      ['她在车票背面画了一张小小的桌子。', '他在桌子对面添了一把椅子。', '一年过去，纸上的家连窗台都有了。'],
      ['搬进新家那天，桌子还没买。', '两个人坐在地上，捧着两杯热茶。', '头一回，谁也没去看末班车的时间。'],
    ]),
    SideStory._('窗边的灯', [
      ['我们楼上那盏小灯，每天清早才灭。', '她上夜班，他天没亮就要出门。', '两个人的早安，总写在一块小黑板上。'],
      ['他画了碗热汤，旁边写着“在锅里”。', '她回家时，汤还是温的。', '第二天，黑板上多了一只洗好的碗。'],
      ['那天她在楼下坐了好久才敢进门。', '第二天，黑板上写着“今天不想笑”。', '他在下面画了两张一模一样的苦脸。'],
      ['再后来，门口多了一张长椅。', '他把出门的时间往前挪了十分钟。', '“不想上楼的话，我下来陪你坐。”'],
      ['她也把回家的路走快了一点。', '天亮前，他们在长椅上分一块蛋糕。', '她说，这十分钟，够我开心一整天。'],
      ['这天，她又在黑板上画了一张苦脸。', '眼泪才画了一半，他就从身后抱住了她。', '“今天来得及。再抱一会儿。”'],
    ]),
  ];
}
