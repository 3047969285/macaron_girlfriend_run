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
    (clue: '盒里有六颗马卡龙，合照上却少了一个人。', ending: '那天雨好大，你把伞全偏向了我。'),
    (clue: '白围巾被风卷走了。城门那边，有人在等我。', ending: '走过三关才看清，你也在朝我跑。'),
    (clue: '末班车快到了，我们却隔着一面玻璃。', ending: '车开走了，玻璃上的雾里还留着半颗心。'),
    (clue: '在花架下练了好久，见到你又忘了。', ending: '你抱住我时，我才听见你也心跳得好快。'),
    (clue: '天快亮了，窗边那张合照怎么越来越淡？', ending: '照片背面写着，天黑后，去老街买两杯热奶茶。'),
    (clue: '街灯一盏盏熄了，便利店还为谁亮着？', ending: '你把白围巾分给我一半。咔嚓，这次谁都没走。'),
  ];

  /// 每一章留一张照片，同章任选一关达标即可。额外挑战不计入相册。
  static const snapshots = [
    '雨这么大，还逛吗？',
    '伞给你，我跑得快。',
    '原来你也淋湿了。',
    '把围巾系紧。',
    '过了这道关，就快到了。',
    '别跑，我也在往你那边走。',
    '末班车来了。',
    '你先走吧，我再等等。',
    '玻璃上那半颗心，是你画的？',
    '我有句话想说。',
    '等一下，我又忘词了。',
    '你先抱住了我。',
    '又陪我熬到天亮。',
    '那条花裙子还在。',
    '照片背面有你的字。',
    '老地方，两杯热的。',
    '再陪我走一盏灯吧。',
    '这次换我给你撑伞。',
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
