import 'package:macaron_girlfriend_run/data/song_profile.dart';

enum LyricLandmark { street, gate, mirror, heartbeat, clock, streetlight }

class LyricChapter {
  const LyricChapter(this.name, this.landmark);
  final String name;
  final LyricLandmark landmark;
}

class LyricWorld {
  LyricWorld._();

  /// 选关时给出线索，过完这一曲才揭晓照片上的一处细节。
  static const memories = [
    (clue: '约好了一起取合照，袋里却只有我的单人照。', ending: '洗出那张照片才知道，你湿了半边肩膀。'),
    (clue: '你说顺路，我也去坐了一趟白马线。', ending: '两小时零八分，还没算你一个人回去的路。'),
    (clue: '你说你在喷泉旁边，我也在。', ending: '后来想见你，我就直接说想见你了。'),
    (clue: '从车站回家只有一条街，怎么走了那么久？', ending: '数到二就够了，第三声我们都在笑。'),
    (clue: '五点二十，我刚下班，你刚起床。', ending: '两张船票，换来一起睡的一个回笼觉。'),
    (clue: '说好六点半，便利店已经换了一次班。', ending: '那张合照里，你在听我说话，我在看你。'),
  ];

  /// 相册按原来的十八个位置保存。照片显影时，题字也会在跑道上出现一次。
  static const snapshots = [
    '那天雨停了，谁也没收伞。',
    '灯又亮了，你还站在桥头。',
    '你问下次，我就开始看日历了。',
    '隔着耳机，我认出了那个弯。',
    '平安夜，你在车窗上画了棵树。',
    '后来每到周六，换我去找你。',
    '下车前，我就摘了耳机。',
    '那句“都行”，我没说出口。',
    '那声铃响，我听见了两遍。',
    '那晚回家，我们绕了三圈。',
    '车过去了，你还牵着我。',
    '第一张合照，两个人都手抖。',
    '早起十分钟，就能一起吃早饭。',
    '那张没买的桌子，已经坐满了朋友。',
    '那天的日出，是你替我看的。',
    '每次门铃一响，我都回头。',
    '最后一张，你把伞留在了画里。',
    '快门响时，我们都在看对方。',
  ];
  static const targets = [3, 5, 8];

  static int snapshotIndex(int world, int level) =>
      SongProfile.songIndexOf(world) * targets.length + _chapterIndex(level);

  static int snapshotTarget(int level) => targets[_chapterIndex(level)];

  static const chapters = <List<LyricChapter>>[
    [
      LyricChapter('一把黄伞', LyricLandmark.street),
      LyricChapter('风中的约定', LyricLandmark.street),
      LyricChapter('回首那一天', LyricLandmark.mirror),
    ],
    [
      LyricChapter('踏上归途', LyricLandmark.gate),
      LyricChapter('风沙三关', LyricLandmark.gate),
      LyricChapter('找回相见', LyricLandmark.gate),
    ],
    [
      LyricChapter('你的眼中', LyricLandmark.mirror),
      LyricChapter('两人的距离', LyricLandmark.mirror),
      LyricChapter('未说的答案', LyricLandmark.heartbeat),
    ],
    [
      LyricChapter('悄悄心动', LyricLandmark.heartbeat),
      LyricChapter('靠近的心跳', LyricLandmark.heartbeat),
      LyricChapter('温柔相拥', LyricLandmark.heartbeat),
    ],
    [
      LyricChapter('清晨钟点', LyricLandmark.clock),
      LyricChapter('一起走过的街', LyricLandmark.street),
      LyricChapter('留在回忆里', LyricLandmark.clock),
    ],
    [
      LyricChapter('夜色里的路', LyricLandmark.streetlight),
      LyricChapter('游走与迷失', LyricLandmark.streetlight),
      LyricChapter('远去的灯光', LyricLandmark.streetlight),
    ],
  ];

  static LyricChapter chapterFor(int world, int level) {
    return chaptersFor(world)[_chapterIndex(level)];
  }

  static List<LyricChapter> chaptersFor(int world) =>
      chapters[SongProfile.songIndexOf(world)];

  static int _chapterIndex(int level) => level.clamp(0, 10) * 3 ~/ 11;

  static const preferredSceneKinds = <List<int>>[
    [6, 3, 0], // rooms, streets and steps
    [3, 4, 5], // bridges, gates and valleys
    [6, 2, 5], // rooms, towers and distance
    [7, 6, 3], // gardens, rooms and bridges
    [2, 3, 6], // clocks, streets and rooms
    [5, 2, 3], // valleys, towers and night roads
  ];

  static double sceneBias(int world, int level, int kind) {
    return kind == preferredScene(world, level) ? 0.22 : 0;
  }

  static int preferredScene(int world, int level) {
    return preferredSceneKinds[SongProfile.songIndexOf(world)][_chapterIndex(
      level,
    )];
  }
}
