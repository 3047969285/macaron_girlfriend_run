import 'package:macaron_girlfriend_run/data/dawn_finale_course.dart';
import 'package:macaron_girlfriend_run/data/white_finale_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_crown_course.dart';
import 'package:macaron_girlfriend_run/data/white_snow_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_sand_course.dart';
import 'package:macaron_girlfriend_run/data/pale_photo_rail.dart';
import 'package:macaron_girlfriend_run/data/suyan_bell_gallery.dart';
import 'package:macaron_girlfriend_run/data/white_meadow_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_beacon_course.dart';
import 'package:macaron_girlfriend_run/data/white_hoop_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_slip_course.dart';
import 'package:macaron_girlfriend_run/data/silent_tunnel.dart';
import 'package:macaron_girlfriend_run/data/question_storm.dart';
import 'package:macaron_girlfriend_run/data/paired_mirror_bridge.dart';
import 'package:macaron_girlfriend_run/data/nameless_tower.dart';
import 'package:macaron_girlfriend_run/data/white_silver_course.dart';
import 'package:macaron_girlfriend_run/data/dawn_dike_course.dart';
import 'package:macaron_girlfriend_run/data/canyon_mirror.dart';
import 'package:macaron_girlfriend_run/data/white_spiral_course.dart';
import 'package:macaron_girlfriend_run/data/petal_bridge.dart';
import 'package:macaron_girlfriend_run/data/echo_hall.dart';
import 'package:macaron_girlfriend_run/data/lost_maze_stairs.dart';
import 'package:macaron_girlfriend_run/data/lamp_steps.dart';
import 'package:macaron_girlfriend_run/data/dawn_dew_course.dart';
import 'package:macaron_girlfriend_run/data/white_river_course.dart';
import 'package:macaron_girlfriend_run/data/fog_tower.dart';
import 'package:macaron_girlfriend_run/data/dawn_sun_course.dart';
import 'package:macaron_girlfriend_run/data/shadow_bubble_course.dart';
import 'package:macaron_girlfriend_run/data/white_saddle_course.dart';
import 'dart:math' as math;

import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/lost_seam.dart';
import 'package:macaron_girlfriend_run/data/briar_corridor.dart';
import 'package:macaron_girlfriend_run/data/lyric_world.dart';
import 'package:macaron_girlfriend_run/data/mist_rail_course.dart';
import 'package:macaron_girlfriend_run/data/reflection_fountain.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';
import 'package:macaron_girlfriend_run/data/suyan_bay.dart';

/// 场景种类，顺序与 [LevelScenes.kindWeights] 的列一致。
enum SceneKind {
  staircase,
  archipelago,
  tower,
  skyBridge,
  ziggurat,
  valley,
  cloudRoom,
  hangingGarden,
  coinWave,
}

/// 一个已放置的场景。坐标是最终关卡行数据里的绝对 (列, 行)。
class PlacedScene {
  const PlacedScene({
    required this.kind,
    required this.x,
    required this.width,
    required this.mirrored,
    required this.cells,
    this.climax = false,
    this.motif = false,
    this.lyricRoute,
    this.storyExpansion = false,
  });

  /// 种类。
  final SceneKind kind;

  /// 占地左端列（含）。
  final int x;

  /// 占地列数。
  final int width;

  /// 是否左右镜像。
  final bool mirrored;

  /// (列, 行) -> '=' | '?' | 'C' | 'M'，只含本场景写入的格子。
  final Map<(int, int), String> cells;

  /// 本关响度最高点最近的场景。
  final bool climax;

  /// 糖果波摆成了歌的标志造型。
  final bool motif;
  final String? lyricRoute;
  final bool storyExpansion;

  /// 同一个场景，标为高潮。
  PlacedScene asClimax() => PlacedScene(
    kind: kind,
    x: x,
    width: width,
    mirrored: mirrored,
    cells: cells,
    climax: true,
    motif: motif,
    lyricRoute: lyricRoute,
    storyExpansion: storyExpansion,
  );
}

/// 带场景的关卡行数据，场景按 x 从左到右。
class SceneResult {
  const SceneResult(this.rows, this.scenes);

  final List<String> rows;
  final List<PlacedScene> scenes;
}

/// 形状单元：(相对列, 离地高度 k, 字符)。
typedef _Cell = (int, int, String);

/// 天空层之上的场景组合：每关按世界权重规划种类，再在地面上方找空位放置。
class LevelScenes {
  LevelScenes._();

  /// 世界权重，下标 = 世界，列 = [SceneKind.index]。
  static const List<List<int>> kindWeights = [
    [4, 1, 1, 4, 1, 2, 1, 1, 4],
    [3, 1, 1, 1, 4, 1, 1, 4, 2],
    [1, 4, 4, 1, 1, 1, 1, 1, 4],
    [1, 6, 2, 4, 1, 1, 1, 1, 1],
    [3, 1, 1, 3, 1, 5, 1, 1, 3],
    [1, 1, 4, 1, 2, 1, 2, 4, 1],
    [3, 1, 1, 1, 1, 4, 3, 2, 1],
    [1, 1, 2, 1, 4, 1, 3, 5, 1],
    [2, 2, 2, 2, 2, 2, 2, 2, 2],
  ];

  /// 种类的响度分，顺序同 [SceneKind.values]。
  static const List<double> kindLoudness = [
    0.7,
    0.3,
    1.0,
    0.4,
    0.9,
    0.5,
    0.8,
    0.3,
    0.1,
  ];

  /// 计划场景数：clamp(关卡宽度 ÷ 30, 4, 14)。
  static int plannedCount(int width) => (width ~/ 30).clamp(4, 14);

  static final _kindPlans = <(int, int), List<SceneKind>>{};

  /// 关卡的场景种类计划（与 [compose] 同一套种子）。种类先按响度匹配到槽位，再要求相邻不重复、
  /// 相邻两关按位置对齐的相同比例不超过一半；换盐重抽最多 40 次。
  static List<SceneKind> planKinds(int world, int level) =>
      _kindPlans.putIfAbsent((
        world,
        level,
      ), () => List.unmodifiable(_planKinds(world, level)));

  static List<SceneKind> _planKinds(int world, int level) {
    final count = plannedCount(_levelWidth(world, level));
    final prev = level > 0 ? planKinds(world, level - 1) : null;
    for (var t = 0; t < 40; t++) {
      final salt = t * 1000;
      final plan = _loudnessMatch(
        _rawPlan(world, level, salt, count),
        world,
        level,
        salt,
      );
      if (_adjacentFree(plan) &&
          (prev == null || _sameShare(plan, prev) <= 0.5)) {
        return plan;
      }
    }
    return _rawPlan(world, level, 0, count);
  }

  static int _levelWidth(int world, int level) => 140 + world * 18 + level * 18;

  /// 场景槽位的左右范围：[_lo, _hi(width)]。
  static const int _lo = 18;
  static int _hi(int width) => width - 22;

  /// 槽位列：在 [_lo, _hi] 上按 0.15 + 响度加权做逆累积分布取点，吸附到最近的小节线（_lo + k × 小节长度），
  /// 与前一个槽位至少隔半小节（不够就顺延到下一条小节线）。
  static List<int> _slotColumns(int world, int level, int n, int width) {
    final hi = _hi(width);
    final bar = SongProfile.barTiles(world);
    final cum = List<double>.filled(hi - _lo + 1, 0);
    var total = 0.0;
    for (var x = _lo; x <= hi; x++) {
      total +=
          0.15 +
          SongProfile.levelEnergyAt(world, level, (x - _lo) / (hi - _lo));
      cum[x - _lo] = total;
    }
    final cols = <int>[];
    var x = _lo;
    for (var i = 0; i < n; i++) {
      final target = (i + 0.5) / n * total;
      while (x < hi && cum[x - _lo] < target) {
        x++;
      }
      var c = _lo + (x - _lo + bar ~/ 2) ~/ bar * bar;
      if (cols.isNotEmpty && c < cols.last + bar ~/ 2) {
        c = _lo + (cols.last + bar ~/ 2 - _lo + bar - 1) ~/ bar * bar;
      }
      cols.add(math.min(c, hi));
    }
    return cols;
  }

  /// 响度匹配：计划里的种类按响度从低到高，与槽位（响度加 ±0.1 抖动）按响度从低到高一一对应；结果仍按槽位从左到右排列。
  static List<SceneKind> _loudnessMatch(
    List<SceneKind> raw,
    int world,
    int level,
    int salt,
  ) {
    final n = raw.length;
    final width = _levelWidth(world, level);
    final rnd = math.Random(world * 1009 + level * 37 + 11 + salt + 1);
    final loud = [
      for (final c in _slotColumns(world, level, n, width))
        SongProfile.levelEnergyAt(
              world,
              level,
              (c - _lo) / (_hi(width) - _lo),
            ) +
            rnd.nextDouble() * 0.2 -
            0.1,
    ];
    final slotRank = [for (var i = 0; i < n; i++) i]
      ..sort((a, b) => loud[a].compareTo(loud[b]));
    final byLoudness = [...raw]
      ..sort(
        (a, b) =>
            (kindLoudness[a.index] +
                    LyricWorld.sceneBias(world, level, a.index))
                .compareTo(
                  kindLoudness[b.index] +
                      LyricWorld.sceneBias(world, level, b.index),
                ),
      );
    final out = [...raw];
    for (var r = 0; r < n; r++) {
      out[slotRank[r]] = byLoudness[r];
    }
    return out;
  }

  static bool _adjacentFree(List<SceneKind> plan) => [
    for (var i = 1; i < plan.length; i++) plan[i] != plan[i - 1],
  ].every((b) => b);

  /// 在 [rows]（已含天空层）上方放置场景。地面站立行 g = rows.length - 3。
  /// 最高砖行、种类不够多样，或高潮不够高时换种子重放，最多 4 次，取得分最高的一次。
  static SceneResult compose(List<String> rows, int world, int level) {
    if (world == 0 && level == 8) {
      // 双回弹支路已经手工布置。固定验过的散景，不为额外的生成支路重选。
      return _composeOnce(rows, world, level, 0);
    }
    SceneResult? best;
    var bestScore = -1;
    final want = plannedCount(rows.first.length) - 2;
    final g = rows.length - 3;
    for (var salt = 0; salt < 24; salt++) {
      final r = _composeOnce(rows, world, level, salt);
      final n = r.scenes.length;
      final topOk = r.scenes.map(_topRow).toSet().length >= (n >= 7 ? 3 : 2);
      final kindOk =
          r.scenes.map((s) => s.kind).toSet().length >=
          math.min(n >= 8 ? 5 : 4, n);
      final climaxOk = r.scenes.every((s) => !s.climax || _topRow(s) <= g - 9);
      final lyricOk = r.scenes.any((s) => s.lyricRoute != null);
      final branchOk = r.scenes.any((s) => _hasThemeBranch(s, world, level, g));
      final score =
          (topOk ? 400 : 0) +
          (kindOk ? 200 : 0) +
          (climaxOk ? 100 : 0) +
          (lyricOk ? 20 : 0) +
          (branchOk ? 15 : 0) +
          math.min<int>(n, want);
      if (score > bestScore) {
        best = r;
        bestScore = score;
      }
      if (topOk && kindOk && climaxOk && lyricOk && branchOk && n >= want) {
        break;
      }
    }
    if (best != null && !best.scenes.any((s) => s.lyricRoute != null)) {
      for (var salt = 0; salt < 24; salt++) {
        final candidate = _composeOnce(
          rows,
          world,
          level,
          salt,
          forceLyric: true,
        );
        if (candidate.scenes.any((s) => s.lyricRoute != null)) return candidate;
      }
    }
    return best!;
  }

  static SceneResult _composeOnce(
    List<String> rows,
    int world,
    int level,
    int salt, {
    bool forceLyric = false,
  }) {
    final grid = [for (final r in rows) r.split('')];
    final g = grid.length - 3;
    final w = grid.first.length;
    final banned = List.filled(w, false);
    if (world == 0 && level == 0) {
      // 留出首关屋顶的起跳、抬脚和落回街道的完整空间。
      banned.fillRange(40, 58, true);
    } else if (world == 0 && level == 1) {
      for (final (from, to) in SuyanBay.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 0) {
      // 保留驿关空中弹射弧、碎桥和越墙后的回落区。
      banned.fillRange(37, 71, true);
      // 灯关的震波靠起跳躲避，两边都不能在玩家的跳跃弧线上补砖。
      banned.fillRange(116, 133, true);
    } else if (world == 1 && level == 1) {
      // 不让散景挤进横跃弧，或削弱高处与洞底两种可选路线。
      banned.fillRange(45, 90, true);
      banned.fillRange(143, 163, true);
    } else if (world == 1 && level == 2) {
      // 正、反两次弹射的落点净空；坡后两个道具仍然自选。
      banned.fillRange(13, 23, true);
      banned.fillRange(60, 92, true);
      banned.fillRange(141, 160, true);
      banned.fillRange(170, 178, true);
    } else if (world == 1 && level == 10) {
      for (final (from, to) in WhiteFinaleCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 9) {
      for (final (from, to) in WhiteSnowCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 8) {
      for (final (from, to) in WhiteMeadowCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 7) {
      for (final (from, to) in WhiteHoopCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 6) {
      for (final (from, to) in WhiteSilverCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 5) {
      for (final (from, to) in WhiteSpiralCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 4) {
      for (final (from, to) in WhiteRiverCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 1 && level == 3) {
      for (final (from, to) in WhiteSaddleCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 0) {
      // 镜廊要保留三次渡台和两次贴水短跳的净空，震波后留出落脚点。
      banned.fillRange(8, 53, true);
      banned.fillRange(72, 86, true);
    } else if (world == 2 && level == 1) {
      for (final (from, to) in ReflectionFountain.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 2) {
      for (final (from, to) in MistRailCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 3) {
      for (final (from, to) in ShadowBubbleCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 4) {
      for (final (from, to) in LampSteps.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 5) {
      for (final (from, to) in CanyonMirror.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 6) {
      for (final (from, to) in SilentTunnel.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 9) {
      for (final (from, to) in NamelessTower.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 8) {
      for (final (from, to) in PairedMirrorBridge.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 2 && level == 7) {
      for (final (from, to) in QuestionStorm.clear) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 0) {
      // 从起跳标记到下车落地留整段净空，随机砖不能截断两层之间的跳跃。
      banned.fillRange(48, 101, true);
      // 保持末班站的两件自选道具可从支路抵达。
      banned.fillRange(188, 198, true);
    } else if (world == 4 && level == 1) {
      // 保留闹钟的下砸入口及三次潮沟跳跃，不让随机砖改写两种方案。
      banned.fillRange(55, 87, true);
    } else if (world == 4 && level == 2) {
      // 挡板后的视线、跳浪弧、退潮台和自选机坪需要保留。
      banned.fillRange(48, 94, true);
      banned.fillRange(156, 171, true);
      banned.fillRange(178, 189, true);
      banned.fillRange(220, 229, true);
    } else if (world == 4 && level == 10) {
      for (final (from, to) in DawnFinaleCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 9) {
      for (final (from, to) in DawnCrownCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 8) {
      for (final (from, to) in DawnSandCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 7) {
      for (final (from, to) in DawnBeaconCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 6) {
      for (final (from, to) in DawnSlipCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 5) {
      for (final (from, to) in DawnDikeCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 4) {
      for (final (from, to) in DawnDewCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 4 && level == 3) {
      for (final (from, to) in DawnSunCourse.clearSections) {
        banned.fillRange(from, to, true);
      }
    } else if (world == 5 && level == 0) {
      // 糖线按最近实台吸附。保留去程、折返和渡口的净空，避免新砖截走糖线。
      banned.fillRange(9, 31, true);
      banned.fillRange(100, 119, true);
      banned.fillRange(153, 182, true);
    }
    if (world == 5 && level == 2) {
      for (final (from, to) in LostSeam.clearSections) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 5 && level == 9) {
      banned.fillRange(4, 30, true);
      banned.fillRange(71, 134, true);
      banned.fillRange(200, 219, true);
    }
    if (world == 5 && level == 8) {
      banned.fillRange(4, 30, true);
      banned.fillRange(73, 134, true);
    }
    if (world == 5 && level == 7) {
      for (final (from, to) in LostMazeStairs.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 5 && level == 6) {
      for (final (from, to) in EchoHall.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 5 && level == 5) {
      for (final (from, to) in PetalBridge.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 5 && level == 4) {
      for (final (from, to) in FogTower.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 5 && level == 3) {
      for (final (from, to) in BriarCorridor.clearSections) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 3 && level == 0) {
      // 保留缓步引花的视线、渡台的完整行程，以及终点相拥的花瓣轮廓。
      banned.fillRange(18, 30, true);
      banned.fillRange(38, 65, true);
      // 清空弹射后的落点和起跳区。避免随机谷顶把玩家压回月兔的弹跳高度。
      banned.fillRange(106, 114, true);
      banned.fillRange(130, 149, true);
      banned.fillRange(178, 191, true);
    }
    if (world == 3 && level == 1) {
      // 保护两层水岸以及读图视线；岸外仍可布置叙事庭院和装饰。
      banned.fillRange(48, 101, true);
      banned.fillRange(105, 111, true);
      banned.fillRange(127, 136, true);
      banned.fillRange(187, 199, true);
    }
    if (world == 5 && level == 1) {
      // 框住升降车厢、矮门和它们的出入口；其他地段仍保留歌曲叙事场景。
      banned.fillRange(59, 98, true);
      banned.fillRange(108, 130, true);
      banned.fillRange(230, 241, true);
    }
    if (world == 3 && level == 2) {
      // 保留三发花弹的空中视线、弹垫支路和云端落区。
      banned.fillRange(48, 101, true);
      banned.fillRange(126, 147, true);
      banned.fillRange(218, 226, true);
    }
    if (world == 0 && level == 2) {
      // 上坡、推车到位和落回旧街都不能被生成的砖截住。
      banned.fillRange(54, 91, true);
      banned.fillRange(106, 115, true);
      banned.fillRange(163, 171, true);
    }
    if (world == 3 && level == 9) {
      banned.fillRange(3, 29, true);
      banned.fillRange(70, 123, true);
      banned.fillRange(193, 215, true);
    }
    if (world == 3 && level == 8) {
      banned.fillRange(4, 25, true);
      banned.fillRange(76, 137, true);
      banned.fillRange(176, 187, true);

    }
    if (world == 3 && level == 7) {
      banned.fillRange(29, 43, true);
      banned.fillRange(64, 82, true);
      banned.fillRange(83, 149, true);
      banned.fillRange(156, 173, true);
      banned.fillRange(193, 214, true);
      banned.fillRange(223, 239, true);
      banned.fillRange(258, 271, true);
    }
    if (world == 3 && level == 6) {
      // 流星长跨不能借到程序砖；低路仍留可见的跑跳入口。
      banned.fillRange(29, 47, true);
      banned.fillRange(66, 78, true);
      banned.fillRange(81, 147, true);
      banned.fillRange(180, 200, true);
      banned.fillRange(259, 273, true);
    }
    if (world == 3 && level == 5) {
      // 逐间露出的窗棂不能凭空堵住原来的起落路径。
      banned.fillRange(31, 46, true);
      banned.fillRange(67, 76, true);
      banned.fillRange(85, 137, true);
      banned.fillRange(225, 237, true);
    }
    if (world == 3 && level == 4) {
      // 萤火叶台淡入淡出，不能由程序砖替玩家补上完整落点。
      banned.fillRange(35, 54, true);
      banned.fillRange(108, 175, true);
      banned.fillRange(92, 104, true);
      banned.fillRange(176, 193, true);
      banned.fillRange(239, 252, true);
      banned.fillRange(205, 230, true);
    }
    if (world == 3 && level == 3) {
      // 四块月影及落回河岸的整段跳跃不要被自动场景改写。
      banned.fillRange(51, 96, true);
      banned.fillRange(97, 110, true);
      banned.fillRange(134, 158, true);
      banned.fillRange(234, 243, true);
    }
    if (world == 0 && level == 9) {
      for (final (from, to) in SuyanBellGallery.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 0 && level == 8) {
      for (final (from, to) in PalePhotoRail.clear) {
        banned.fillRange(from, to, true);
      }
    }
    if (world == 0 && level == 7) {
      banned.fillRange(32, 47, true);
      banned.fillRange(64, 74, true);
      banned.fillRange(81, 143, true);
      banned.fillRange(207, 223, true);
      banned.fillRange(234, 244, true);
    }
    if (world == 0 && level == 6) {
      banned.fillRange(32, 46, true);
      banned.fillRange(62, 72, true);
      banned.fillRange(77, 127, true);
      banned.fillRange(160, 169, true);
      banned.fillRange(196, 231, true);
    }
    if (world == 0 && level == 5) {
      // 确保峡壁可借力，且峡谷中的小径仍看得清。
      banned.fillRange(83, 133, true);
      banned.fillRange(35, 46, true);
      banned.fillRange(168, 177, true);
      banned.fillRange(189, 200, true);
      banned.fillRange(209, 218, true);
    }
    if (world == 0 && level == 4) {
      // 露珠腔不由随机砖改写，保留池岸怪物的正规起跳弧。
      banned.fillRange(31, 40, true);
      banned.fillRange(53, 70, true);
      banned.fillRange(72, 123, true);
    }
    if (world == 0 && level == 3) {
      // 保留河滩、布帘和堤台之间的完整起落区域。
      banned.fillRange(49, 102, true);
      banned.fillRange(126, 138, true);
    }
    for (var r = 0; r < g; r++) {
      for (var c = 0; c < w; c++) {
        if (grid[r][c] == 'S') {
          for (var x = math.max(0, c - 3); x <= math.min(w - 1, c + 11); x++) {
            banned[x] = true;
          }
        }
      }
    }
    // 地面弹簧的飞行区（左 3、右 11 列，同天空弹簧）：弹起的玩家落在基础台阶上时，这里的砖不能挡住它。
    final springZone = List.filled(w, false);
    final riskySpringZone = List.filled(w, false);
    for (var c = 0; c < w; c++) {
      if (grid[g][c] == 'S') {
        final nearGap = List.generate(
          12,
          (i) => c + i,
        ).any((i) => i < w && grid[g + 1][i] == ' ' && grid[g + 2][i] == ' ');
        for (var x = math.max(0, c - 3); x <= math.min(w - 1, c + 11); x++) {
          springZone[x] = true;
          if (nearGap) riskySpringZone[x] = true;
        }
      }
    }
    final baseCoins = rows.fold(0, (n, r) => n + 'C'.allMatches(r).length);
    final boss = level == GameConstants.levelsPerWorld - 1
        ? grid[g].indexOf('B')
        : -1;
    final writer = _Writer(
      grid,
      banned,
      springZone,
      riskySpringZone,
      boss,
      math.max(0, math.min(12, 96 - baseCoins)),
      SongProfile.of(world).motif,
      SongProfile.songIndexOf(world),
      world,
      level,
    );
    final kinds = planKinds(world, level);
    final seed = world * 1009 + level * 37 + 11 + salt * 100003;
    final slots = _slotColumns(world, level, kinds.length, w);
    final seg = (_hi(w) - _lo) ~/ kinds.length;
    final placed = <PlacedScene>[];
    final pending = <int>[];
    final midpoint = kinds.length ~/ 2;
    final reserved = forceLyric
        ? writer.place(
            _lyricKinds[SongProfile.songIndexOf(world)],
            null,
            null,
            math.Random(seed + 7919),
            slots[midpoint],
            w,
            _lo,
            w - 20,
            lyricOnly: true,
          )
        : null;
    for (var i = 0; i < kinds.length; i++) {
      final rnd = math.Random(seed + i * 17);
      final last = placed.isEmpty ? null : placed.last;
      final minX = last == null ? _lo : math.max(_lo, last.x + last.width + 2);
      if (reserved != null && i == midpoint) {
        placed.add(reserved);
        continue;
      }
      final maxX = reserved != null && i < midpoint ? reserved.x - 3 : w - 20;
      final s = _fallback(
        writer,
        kinds[i],
        last?.kind,
        reserved != null && i == midpoint - 1 ? reserved.kind : null,
        rnd,
        slots[i],
        seg ~/ 2,
        minX,
        maxX,
        near: 2,
      );
      if (s != null) {
        placed.add(s);
      } else {
        pending.add(i);
      }
    }
    // 第二轮（实现增补）：段内放不下的，去已放场景之间的空隙里找位置，列表保持从左到右。
    for (final i in pending) {
      final target = slots[i];
      int gapLeft(int j) =>
          j == 0 ? _lo : placed[j - 1].x + placed[j - 1].width + 2;
      int gapRight(int j) => j == placed.length ? w - 20 : placed[j].x - 3;
      final order = [for (var j = 0; j <= placed.length; j++) j]
        ..sort(
          (a, b) => ((gapLeft(a) + gapRight(a)) ~/ 2 - target).abs().compareTo(
            ((gapLeft(b) + gapRight(b)) ~/ 2 - target).abs(),
          ),
        );
      // 种类不足 5 种时先试本关还没有的种类，保证至少 min(5, n) 种。
      final have = {for (final s in placed) s.kind};
      final cands = have.length < 5
          ? [
              for (final k in SceneKind.values)
                if (!have.contains(k)) k,
              kinds[i],
            ]
          : [kinds[i]];
      done:
      for (final kind in cands) {
        for (final j in order) {
          final minX = gapLeft(j);
          final maxX = gapRight(j);
          if (maxX - minX < 6) {
            continue;
          }
          final s = _fallback(
            writer,
            kind,
            j == 0 ? null : placed[j - 1].kind,
            j == placed.length ? null : placed[j].kind,
            math.Random(seed + i * 17 + 7),
            (minX + maxX) ~/ 2,
            (maxX - minX) ~/ 2,
            minX,
            maxX,
          );
          if (s != null) {
            placed.insert(j, s);
            break done;
          }
        }
      }
    }
    _tryLyricRoute(writer, placed, world, w, math.Random(seed + 73));
    _climax(writer, placed, world, level, w, g, math.Random(seed + 97));
    return SceneResult([for (final r in grid) r.join()], placed);
  }

  static void _tryLyricRoute(
    _Writer writer,
    List<PlacedScene> placed,
    int world,
    int width,
    math.Random rnd,
  ) {
    final hasLyric = placed.any((s) => s.lyricRoute != null);
    if (placed.any((s) => _hasThemeBranch(s, world, writer.level, writer.g))) {
      return;
    }
    final kind = _lyricKinds[SongProfile.songIndexOf(world)];
    final n = placed.length;
    final requiredKinds = math.min(n >= 8 ? 5 : 4, n);
    final cap = (n + 2) ~/ 3 + 1;
    for (var i = 0; i < n; i++) {
      final old = placed[i];
      final left = i == 0 ? null : placed[i - 1];
      final right = i == n - 1 ? null : placed[i + 1];
      if (left?.kind == kind || right?.kind == kind) continue;
      final kinds = [
        for (var j = 0; j < n; j++)
          if (j != i) placed[j].kind,
        kind,
      ];
      if (kinds.toSet().length < requiredKinds ||
          kinds.where((k) => k == kind).length > cap) {
        continue;
      }
      final minX = left == null ? _lo : left.x + left.width + 2;
      final maxX = right == null ? width - 20 : right.x - 3;
      writer.release(old);
      final route = writer.place(
        kind,
        left?.kind,
        right?.kind,
        rnd,
        old.x,
        maxX - minX,
        minX,
        maxX,
        lyricOnly: true,
        branchOnly: hasLyric,
      );
      if (route != null) {
        placed[i] = route;
        return;
      }
      writer.reclaim(old);
    }
  }

  /// 离全关响度最高点最近的场景标为高潮。它的最高砖不到 g − 9 时，换成 tower / ziggurat / cloudRoom 中第一个放得下的；都放不下则保留原样。
  static void _climax(
    _Writer writer,
    List<PlacedScene> placed,
    int world,
    int level,
    int width,
    int g,
    math.Random rnd,
  ) {
    if (placed.isEmpty) {
      return;
    }
    final hi = _hi(width);
    var peak = _lo;
    var peakE = -1.0;
    for (var x = _lo; x <= hi; x++) {
      final e = SongProfile.levelEnergyAt(world, level, (x - _lo) / (hi - _lo));
      if (e > peakE) {
        peakE = e;
        peak = x;
      }
    }
    double dist(PlacedScene s) => (s.x + s.width / 2 - peak).abs();
    var idx = 0;
    for (var i = 1; i < placed.length; i++) {
      if (dist(placed[i]) < dist(placed[idx])) {
        idx = i;
      }
    }
    final old = placed[idx];
    if (_topRow(old) <= g - 9) {
      placed[idx] = old.asClimax();
      return;
    }
    final left = idx > 0 ? placed[idx - 1] : null;
    final right = idx < placed.length - 1 ? placed[idx + 1] : null;
    final minX = left == null ? _lo : left.x + left.width + 2;
    final maxX = right == null ? width - 20 : right.x - 3;
    final cap = (placed.length + 2) ~/ 3 + 1;
    writer.release(old);
    for (final kind in const [
      SceneKind.tower,
      SceneKind.ziggurat,
      SceneKind.cloudRoom,
    ]) {
      final used =
          placed.where((s) => s.kind == kind).length -
          (old.kind == kind ? 1 : 0);
      if (used + 1 > cap) {
        continue;
      }
      final taller = writer.place(
        kind,
        left?.kind,
        right?.kind,
        rnd,
        old.x + old.width ~/ 2,
        maxX - minX,
        minX,
        maxX,
      );
      if (taller != null) {
        placed[idx] = taller.asClimax();
        return;
      }
    }
    writer.reclaim(old);
    placed[idx] = old.asClimax();
  }

  static int _topRow(PlacedScene s) => s.cells.entries
      .where((e) => '=?'.contains(e.value))
      .map((e) => e.key.$2)
      .reduce(math.min);

  /// 先试吸附后的列 ±[near]，再用 ±[span] 搜索；都放不下再用糖果波（糖果波本身放不下就返回 null）。
  static PlacedScene? _fallback(
    _Writer writer,
    SceneKind kind,
    SceneKind? left,
    SceneKind? right,
    math.Random rnd,
    int target,
    int span,
    int minX,
    int maxX, {
    int near = 0,
  }) {
    // 此处每个候选区间使用独立种子。所有图案都需要入口，整段无法落脚时无需重抽。
    if (minX > maxX ||
        !writer._entries.getRange(minX, maxX + 1).contains(true)) {
      return null;
    }
    final s = writer.place(
      kind,
      left,
      right,
      rnd,
      target,
      span,
      minX,
      maxX,
      near: near,
    );
    if (s != null || kind == SceneKind.coinWave) {
      return s;
    }
    return writer.place(
      SceneKind.coinWave,
      left,
      right,
      rnd,
      target,
      span,
      minX,
      maxX,
      near: near,
    );
  }

  static List<SceneKind> _rawPlan(int world, int level, int salt, int count) {
    final rnd = math.Random(world * 1009 + level * 37 + 11 + salt);
    final wts = kindWeights[world];
    final n = SceneKind.values.length;
    final cap = (count + 2) ~/ 3;
    final distinct = math.min(6, count);
    for (var tries = 0; tries < 200; tries++) {
      final bag = List.filled(n, 0);
      for (var i = 0; i < distinct; i++) {
        final k = _pick(rnd, [
          for (var j = 0; j < n; j++)
            if (bag[j] == 0) j,
        ], wts);
        bag[k] = 1;
      }
      for (var i = distinct; i < count; i++) {
        final k = _pick(rnd, [
          for (var j = 0; j < n; j++)
            if (bag[j] < cap) j,
        ], wts);
        bag[k]++;
      }
      // 每关至少一个糖果波（标志造型只能摆在糖果波里）：没有就换掉出现最多的一种。
      final coin = SceneKind.coinWave.index;
      if (bag[coin] == 0) {
        final most = bag.reduce(math.max);
        bag[_pick(rnd, [
          for (var j = 0; j < n; j++)
            if (bag[j] == most) j,
        ], wts)]--;
        bag[coin]++;
      }
      final story = LyricWorld.preferredScene(world, level);
      if (bag[story] == 0) {
        final candidates = [
          for (var j = 0; j < n; j++)
            if (bag[j] > 1 && j != coin) j,
        ];
        if (candidates.isNotEmpty) {
          bag[_pick(rnd, candidates, wts)]--;
          bag[story]++;
        }
      }
      final lyric = _lyricKinds[SongProfile.songIndexOf(world)].index;
      if ((SongProfile.songIndexOf(world) == 3 || level == 0) &&
          bag[lyric] == 0) {
        final candidates = [
          for (var j = 0; j < n; j++)
            if (bag[j] > 0 && j != coin && j != story) j,
        ];
        if (candidates.isNotEmpty) {
          final repeated = candidates.where((j) => bag[j] > 1).toList();
          bag[_pick(rnd, repeated.isEmpty ? candidates : repeated, wts)]--;
          bag[lyric]++;
        }
      }
      final seq = <SceneKind>[];
      for (var i = 0; i < count; i++) {
        final cands = [
          for (var j = 0; j < n; j++)
            if (bag[j] > 0 && (seq.isEmpty || seq.last.index != j)) j,
        ];
        if (cands.isEmpty) {
          break;
        }
        final k = _pick(rnd, cands, wts);
        bag[k]--;
        seq.add(SceneKind.values[k]);
      }
      if (seq.length == count) {
        return seq;
      }
    }
    return [for (var i = 0; i < count; i++) SceneKind.values[i % n]];
  }

  static int _pick(math.Random rnd, List<int> cands, List<int> wts) {
    var roll = rnd.nextInt(
      [for (final k in cands) wts[k]].reduce((a, b) => a + b),
    );
    for (final k in cands) {
      roll -= wts[k];
      if (roll < 0) {
        return k;
      }
    }
    return cands.last;
  }

  static double _sameShare(List<SceneKind> a, List<SceneKind> b) {
    final m = math.min(a.length, b.length);
    var same = 0;
    for (var i = 0; i < m; i++) {
      if (a[i] == b[i]) {
        same++;
      }
    }
    return same / m;
  }
}

/// 一次放置的候选：随机参数和奖励预算都在这里决定。
class _Pen {
  _Pen(this.rnd, this.coins, this.mLeft, this.entryCap, this.songMotif);

  final math.Random rnd;
  final int entryCap;
  final List<(int, int)> songMotif;
  int coins;
  int mLeft;
  bool ok = true;
  bool usedMotif = false;
  String? lyricRoute;
  bool storyExpansion = false;

  /// 留给糖果波标志造型的糖果名额：其他种类不能用掉它。
  int reserve = 0;
  final List<_Cell> cells = [];

  /// 一段砖（k 行，从 start 起 len 块）；dx == q 的那块是 `?`。k=3 的入口段长度不超过 [entryCap]。
  void bricks(int k, int start, int len, {int q = -1}) {
    final n = k == 3 ? math.min(len, entryCap) : len;
    for (var i = 0; i < n; i++) {
      cells.add((start + i, k, start + i == q ? '?' : '='));
    }
  }

  /// 可选糖果：预算够且随机命中才放。
  void coin(int dx, int k) {
    if (coins > reserve && rnd.nextBool()) {
      coins--;
      cells.add((dx, k, 'C'));
    }
  }

  /// 支线路标：有剩余预算时放一颗可拾取的糖果，不挤占主题造型。
  void landing(int dx) {
    bricks(7, dx, 2);
    if (coins > reserve) {
      coins--;
      cells.add((dx, 8, 'C'));
    }
  }

  /// 顶部奖励：有 M 名额时随机放马卡龙，否则放糖果。
  void top(int dx, int k) {
    if (mLeft > 0 && rnd.nextBool()) {
      mLeft--;
      cells.add((dx, k, 'M'));
    } else if (coins > reserve) {
      coins--;
      cells.add((dx, k, 'C'));
    }
  }
}

void _draw(SceneKind kind, _Pen p) {
  switch (kind) {
    case SceneKind.staircase:
      _staircase(p);
    case SceneKind.archipelago:
      _archipelago(p);
    case SceneKind.tower:
      _tower(p);
    case SceneKind.skyBridge:
      _skyBridge(p);
    case SceneKind.ziggurat:
      _ziggurat(p);
    case SceneKind.valley:
      _valley(p);
    case SceneKind.cloudRoom:
      _cloudRoom(p);
    case SceneKind.hangingGarden:
      _hangingGarden(p);
    case SceneKind.coinWave:
      _coinWave(p);
  }
}

const _lyricKinds = [
  SceneKind.cloudRoom,
  SceneKind.skyBridge,
  SceneKind.tower,
  SceneKind.hangingGarden,
  SceneKind.tower,
  SceneKind.valley,
];

int _themeBranchOffset(int song, int phase) => switch (song) {
  0 => phase == 0 ? 14 : 19,
  1 || 3 => phase == 0 ? 16 : 20,
  2 || 4 => phase == 0 ? 9 : 12,
  _ => phase == 0 ? 18 : 22 + phase,
};

bool _hasThemeBranch(PlacedScene scene, int world, int level, int ground) {
  if (scene.lyricRoute == null) return false;
  final phase = (level.clamp(0, 10) * 3 ~/ 11).clamp(0, 2);
  final dx = _themeBranchOffset(SongProfile.songIndexOf(world), phase);
  final x = scene.x + (scene.mirrored ? scene.width - 1 - dx : dx);
  return scene.cells[(x, ground - (phase == 0 ? 7 : 9))] == '=';
}

bool _drawLyricRoute(
  int song,
  int world,
  int level,
  SceneKind kind,
  _Pen p, {
  bool branch = false,
  bool expansion = false,
}) {
  final phase = (level.clamp(0, 10) * 3 ~/ 11).clamp(0, 2);
  if (kind != _lyricKinds[song]) return false;
  p.lyricRoute = ['街角房顶', '白马三关', '倒影双塔', '心跳花园', '时钟街区', '夜行归路'][song];
  switch (song) {
    case 0:
      p.bricks(3, 0, 3);
      final length = 8 + phase;
      p.bricks(7, 4, length, q: 7);
      p.bricks(10, phase == 2 ? 6 : 5, length - (phase == 2 ? 3 : 2));
      p.top(4, 8);
      // 后段屋檐提供独立的回落点，玩家可选择高处奖励或继续前行。
      if (phase > 0) p.landing(16);
    case 1:
      p.bricks(3, 0, 2);
      p.bricks(7, 3, 2);
      p.bricks(9, phase == 1 ? 5 : 6, 8 + phase + (phase == 1 ? 1 : 0));
      p.coin(7, 10);
      p.coin(10, 10);
      p.coin(13, 10);
      // 归途末段有一座低于主桥的驿站，给跳跃失误留出恢复空间。
      if (phase > 0) p.landing(17);
    case 2:
      p.bricks(3, 0, 3);
      p.bricks(7, 3, 2 + phase % 2);
      p.bricks(9, phase == 2 ? 1 : 0, 2 + phase % 2);
      p.bricks(10, 5, 2 + phase);
      p.top(6, 11);
      if (phase > 0) p.landing(9 + phase);
    case 3:
      p.bricks(3, 0, 2);
      p.bricks(7, 3, 2);
      p.bricks(8, 6, 8 + phase);
      p.bricks(7, phase == 2 ? 7 : 8, 1);
      p.bricks(7, phase == 2 ? 11 : 12, 1);
      p.coin(10, 5);
      p.coin(13, 5);
      // 花园出口设置下层分支，不改变地面保底路线。
      if (phase > 0) p.landing(17);
    case 4:
      p.bricks(3, 0, 3);
      p.bricks(7, 4, 2);
      p.bricks(9, phase == 2 ? 0 : 1, 3);
      p.bricks(10, 5, 2 + phase);
      p.top(5, 11);
      if (phase > 0) p.landing(9 + phase);
    case 5:
      p.bricks(3, 0, 2);
      p.bricks(7, 3, 2);
      p.bricks(10, 6, phase == 2 ? 3 : 2);
      p.bricks(7, 10, 2 + phase);
      p.bricks(10, 14 + phase, 2);
      p.coin(10, 8);
      if (phase > 0) p.landing(18 + phase);
  }
  if (branch) {
    final x = _themeBranchOffset(song, phase);
    final height = phase == 0 ? 7 : 9;
    final length = song == 2 || song == 4 ? 2 : 2 + ((world + level) % 2);
    p.bricks(height, x, length);
    p.coin(x + length ~/ 2, height + 1);
    if (expansion) {
      if (song == 2 || song == 4) {
        if (phase == 0) {
          p.bricks(9, 12, 2);
        } else {
          p.bricks(7, 7 + phase, 2);
        }
      } else {
        final nextX = x + length + 2;
        final (nextHeight, nextLength) = switch (song) {
          0 => (height + 1, 3), // 街角：宽屋檐接上一级屋顶。
          1 => (height, 3), // 白马：平桥接驿站，保持水平动线。
          3 => (height - 2, 2), // 心跳：从花园高台落回低台。
          _ => (height == 7 ? 9 : 7, 2), // Lost：折返高低错落的灯台。
        };
        p.bricks(nextHeight, nextX, nextLength);
        p.coin(nextX, nextHeight + 1);
      }
      p.storyExpansion = true;
    }
  }
  return true;
}

void _staircase(_Pen p) {
  final r = p.rnd;
  var x = 2 + r.nextInt(2);
  p.bricks(3, 0, x);
  var k = 3;
  var start = 0;
  var len = x;
  for (final next in [7, 9, if (r.nextBool()) 10]) {
    start = x + 1 + r.nextInt(2);
    len = next == 10 ? 3 + r.nextInt(3) : 2 + r.nextInt(2);
    p.bricks(next, start, len);
    x = start + len;
    k = next;
  }
  p.top(start + len ~/ 2, k + 1);
}

void _archipelago(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 3);
  var x = 3;
  var prevK = 3;
  final n = 3 + r.nextInt(3);
  final islands = <(int, int, int)>[];
  for (var i = 0; i < n; i++) {
    final last = i == n - 1;
    final k = i == 0 ? 7 : (prevK + r.nextInt(7) - 3).clamp(7, 10);
    final gap = i == 0 ? 1 + r.nextInt(2) : 1 + r.nextInt(3);
    final start = x + gap;
    final len = last ? 3 + r.nextInt(2) : 2 + r.nextInt(3);
    p.bricks(k, start, len, q: last ? start + len ~/ 2 : -1);
    islands.add((start, len, k));
    x = start + len;
    prevK = k;
  }
  final (s, l, k) = islands[r.nextInt(n - 1)];
  p.coin(s + l ~/ 2, k + 1);
}

void _tower(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 3);
  p.bricks(7, 3, 2 + r.nextInt(2));
  p.bricks(9, 1, 2 + r.nextInt(2));
  const s3 = 4;
  final l3 = 2 + r.nextInt(2);
  p.bricks(10, s3, l3);
  if (r.nextInt(5) < 2) {
    final s4 = s3 + l3 + 1;
    p.bricks(10, s4, 2);
    p.top(s4, 11);
  } else {
    p.top(s3 + l3 ~/ 2, 11);
  }
}

void _skyBridge(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 2);
  var start = 3 + r.nextInt(2);
  p.bricks(7, start, 2);
  var x = start + 2;
  final bk = r.nextBool() ? 8 : 9;
  final bl = 10 + r.nextInt(7);
  start = x + 1;
  final hole = r.nextInt(5) < 2 ? 1 + r.nextInt(bl - 9) : -1;
  for (var i = 0; i < bl; i++) {
    if (i != hole) {
      p.cells.add((start + i, bk, '='));
    }
  }
  final off = r.nextInt(3);
  final cn = 3 + r.nextInt(3);
  for (var i = off, n = 0; i < bl && n < cn; i += 2, n++) {
    p.coin(start + i, bk + 1);
  }
  x = start + bl;
  start = x + 1;
  p.bricks(7, start, 2);
  x = start + 2;
  p.bricks(3, x + 1 + r.nextInt(2), 2);
}

void _ziggurat(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 3);
  final s = 4 + r.nextInt(2);
  final len = 7 + r.nextInt(3);
  p.bricks(7, s, len);
  p.bricks(8, s + 1, len - 2);
  p.bricks(9, s + 2, len - 4);
  p.top(s + 2 + (len - 4) ~/ 2, 10);
}

void _valley(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 2);
  var x = 2;
  var start = 0;
  void tier(int k, int len, int gapLo, int gapHi) {
    start = x + gapLo + r.nextInt(gapHi - gapLo + 1);
    p.bricks(k, start, len);
    x = start + len;
  }

  tier(7, 2, 1, 2);
  tier(10, 3, 1, 2);
  final tl = 3 + r.nextInt(3);
  tier(7, tl, 2, 3);
  p.coin(start + tl ~/ 2, 8);
  tier(10, 3, 1, 2);
  tier(7, 2, 2, 3);
  tier(3, 2, 1, 2);
}

void _cloudRoom(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 3);
  final fs = 4 + r.nextInt(2);
  final fl = 8 + r.nextInt(3);
  p.bricks(7, fs, fl, q: fs + fl ~/ 2);
  p.bricks(10, fs + 1, fl - 2);
  p.top(fs, 8);
}

void _hangingGarden(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 2);
  final s = 2 + 1 + r.nextInt(2);
  p.bricks(7, s, 2);
  final d = s + 3;
  final dl = 10 + r.nextInt(5);
  p.bricks(8, d, dl);
  for (var c = d + 3; c < d + dl; c += 3 + r.nextInt(2)) {
    p.cells.add((c, 7, '='));
    if (c + 1 < d + dl) {
      p.coin(c + 1, 5);
    }
  }
}

void _coinWave(_Pen p) {
  final r = p.rnd;
  p.bricks(3, 0, 3);
  final s = 4 + r.nextInt(2);
  p.bricks(7, s, 2);
  if (p.coins < 6) {
    p.ok = false;
    return;
  }
  final motif = p.songMotif;
  if (r.nextInt(10) < 7 && p.coins >= motif.length) {
    for (final (dx, dk) in motif) {
      p.cells.add((s + 3 + dx, 5 + dk, 'C'));
    }
    p.coins -= motif.length;
    p.usedMotif = true;
    return;
  }
  final n = math.min(p.coins, 6 + r.nextInt(5));
  final type = r.nextInt(3);
  for (var i = 0; i < n; i++) {
    final k = switch (type) {
      0 => 7 + (1.5 * math.sin(2 * math.pi * i / n)).round(),
      1 => 5 + math.min<int>(i, n - 1 - i),
      _ => 5 + i % 3,
    };
    p.cells.add((s + 3 + i, k, 'C'));
  }
  p.coins -= n;
}

/// 一个关卡内的放置状态：按顺序放场景，失败则回滚。
class _Writer {
  _Writer(
    this.grid,
    this.banned,
    this.springZone,
    this.riskySpringZone,
    this.boss,
    this.coins,
    this.motif,
    this.song,
    this.world,
    this.level,
  );

  final List<List<String>> grid;
  final List<bool> banned;
  final List<bool> springZone;
  final List<bool> riskySpringZone;
  final int boss;
  final List<(int, int)> motif;
  final int song;
  final int world;
  final int level;
  int coins;
  int mLeft = 1;
  final Set<int> owned = {};

  int get h => grid.length;
  int get w => grid.first.length;
  int get g => h - 3;

  /// 在 [target] 附近找一个能放下的位置：先试 ±[near] 列（吸附小节线），再试 ±[span] 列；形状失败时重抽参数。
  PlacedScene? place(
    SceneKind kind,
    SceneKind? left,
    SceneKind? right,
    math.Random rnd,
    int target,
    int span,
    int minX,
    int maxX, {
    int near = 0,
    bool lyricOnly = false,
    bool branchOnly = false,
  }) {
    if (kind == left || kind == right) {
      return null;
    }
    for (final reach in [if (near > 0) near, span]) {
      for (var attempt = 0; attempt < 24; attempt++) {
        final pen = _Pen(
          rnd,
          coins,
          mLeft,
          attempt % 3 == 2 ? 1 : (attempt % 3 == 1 ? 2 : 3),
          motif,
        )..reserve = kind == SceneKind.coinWave ? 0 : motif.length;
        if ((branchOnly && attempt >= 4) || (lyricOnly && attempt >= 8)) break;
        if (attempt >= 8 ||
            !_drawLyricRoute(
              song,
              world,
              level,
              kind,
              pen,
              branch: attempt < 4,
              expansion: attempt < 2,
            )) {
          if (lyricOnly) return null;
          _draw(kind, pen);
        }
        if (!pen.ok) {
          return null;
        }
        final width = pen.cells.map((e) => e.$1).reduce(math.max) + 1;
        for (var d = 0; d <= reach; d++) {
          for (final x in d == 0 ? [target] : [target - d, target + d]) {
            final end = x + width - 1;
            if (x < minX || end > maxX) continue;
            // 所有图案从入口砖起笔。两端都要占格，镜像时入口在右端。
            if (banned[x] || banned[end]) continue;
            for (final mirror in const [false, true]) {
              if (!_entries[mirror ? end : x]) continue;
              final s = _commit(kind, pen, width, x, mirror);
              if (s != null) {
                return s;
              }
            }
          }
        }
      }
    }
    return null;
  }

  /// 撤掉一个已放置的场景（高潮换种类前用）；[reclaim] 把它原样写回。
  void release(PlacedScene s) {
    for (final e in s.cells.entries) {
      final (c, r) = e.key;
      grid[r][c] = ' ';
      if ('=?'.contains(e.value)) {
        owned.remove(r * w + c);
      }
      if (e.value == 'C') {
        coins++;
      }
      if (e.value == 'M') {
        mLeft++;
      }
    }
  }

  void reclaim(PlacedScene s) {
    for (final e in s.cells.entries) {
      final (c, r) = e.key;
      grid[r][c] = e.value;
      if ('=?'.contains(e.value)) {
        owned.add(r * w + c);
      }
      if (e.value == 'C') {
        coins--;
      }
      if (e.value == 'M') {
        mLeft--;
      }
    }
  }

  PlacedScene? _commit(
    SceneKind kind,
    _Pen pen,
    int width,
    int x,
    bool mirror,
  ) {
    int col(int dx) => x + (mirror ? width - 1 - dx : dx);
    for (final (dx, k, ch) in pen.cells) {
      final c = col(dx);
      final r = g - k;
      if (r < 0 ||
          grid[r][c] != ' ' ||
          banned[c] ||
          riskySpringZone[c] ||
          (r >= g - 5 && r <= g - 3 && _liftShaft(c))) {
        return null;
      }
      if ('=?'.contains(ch) &&
          ((r > g - 7 && r != g - 3) || (r >= g - 7 && springZone[c]))) {
        return null;
      }
      if (boss >= 0 && (c - boss).abs() <= 14) {
        return null;
      }
      if ((ch == '=' || ch == '?') &&
          (!_isolated(c, r) || (r == g - 3 && !_entries[c]))) {
        return null;
      }
    }
    final cells = <(int, int), String>{};
    for (final (dx, k, ch) in pen.cells) {
      cells[(col(dx), g - k)] = ch;
    }
    for (final e in cells.entries) {
      grid[e.key.$2][e.key.$1] = e.value;
    }
    if (!_verify(cells)) {
      for (final key in cells.keys) {
        grid[key.$2][key.$1] = ' ';
      }
      return null;
    }
    for (final e in cells.entries) {
      if (e.value == '=' || e.value == '?') {
        owned.add(e.key.$2 * w + e.key.$1);
      }
    }
    coins -= cells.values.where((v) => v == 'C').length;
    mLeft -= cells.values.where((v) => v == 'M').length;
    return PlacedScene(
      kind: kind,
      x: x,
      width: width,
      mirrored: mirror,
      cells: cells,
      motif: pen.usedMotif,
      lyricRoute: pen.lyricRoute,
      storyExpansion: pen.storyExpansion,
    );
  }

  /// 升降台通道（行 g-5…g-3，列 I-1…I+3）不放场景，免得挡住 stage_platform 的升降路径。
  bool _liftShaft(int c) {
    for (var i = c - 3; i <= c + 1; i++) {
      if (i >= 0 && i < w && grid[g - 4][i] == 'I') {
        return true;
      }
    }
    return false;
  }

  /// 砖上方 3 格必须空（落脚格和两格头顶）；下方 3 格不能有已放场景的砖，否则会挡住它们的落脚点。
  bool _isolated(int c, int r) {
    if (_sol(c, r - 1) || _sol(c, r - 2)) {
      return false;
    }
    for (var y = r + 1; y <= math.min(h - 1, r + 3); y++) {
      if (owned.contains(y * w + c)) {
        return false;
      }
    }
    return true;
  }

  // 缺口、机关和禁放列只取决于原地形。占位和净空会变，仍在 _commit 里判断。
  late final _entries = List.generate(
    w,
    (c) => !banned[c] && !springZone[c] && !riskySpringZone[c] && _entryOk(c),
    growable: false,
  );

  /// 入口砖（k=3）所在列的地面条件，见 API.md 1.2。
  bool _entryOk(int c) {
    bool gap(int i) => grid[g + 1][i] == ' ' && grid[g + 2][i] == ' ';
    for (var i = c - 1; i <= c + 1; i++) {
      if (i < 0 || i >= w || grid[g + 1][i] != '#' || grid[g + 2][i] != '#') {
        return false;
      }
    }
    for (var i = c - 3; i <= c + 3; i++) {
      if (i < 0 || i >= w || grid[g - 2][i] == 'D' || grid[g][i] == 'S') {
        return false;
      }
      if (i <= c + 2 && gap(i) && (i == 0 || !gap(i - 1))) {
        return false;
      }
    }
    for (var i = c - 2; i <= c + 2; i++) {
      if ('AEGRTLYJ'.contains(grid[g][i]) || 'UXOI'.contains(grid[g - 3][i])) {
        return false;
      }
    }
    return true;
  }

  /// 保守可达性：每段砖（露出的一面）和 M 都要能从地面跳到。
  bool _verify(Map<(int, int), String> cells) {
    final cols = [for (final k in cells.keys) k.$1];
    final seen = _reach(
      math.max(0, cols.reduce(math.min) - 8),
      math.min(w - 1, cols.reduce(math.max) + 8),
    );
    final bricks =
        [
          for (final e in cells.entries)
            if (e.value == '=' || e.value == '?') e.key,
        ]..sort(
          (a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1),
        );
    for (var i = 0; i < bricks.length;) {
      var j = i;
      while (j + 1 < bricks.length &&
          bricks[j + 1].$2 == bricks[i].$2 &&
          bricks[j + 1].$1 == bricks[j].$1 + 1) {
        j++;
      }
      final r = bricks[i].$2;
      var exposed = false;
      var reached = false;
      for (var c = bricks[i].$1; c <= bricks[j].$1; c++) {
        if (r > 0 && !_sol(c, r - 1)) {
          exposed = true;
          reached = reached || seen.contains((r - 1) * w + c);
        }
      }
      if (exposed && !reached) {
        return false;
      }
      i = j + 1;
    }
    return cells.entries.every(
      (e) => e.value != 'M' || seen.contains(e.key.$2 * w + e.key.$1),
    );
  }

  /// 从 [lo, hi] 列内的地面出发，BFS 出所有能站到的格子（编码 r * w + c）。
  Set<int> _reach(int lo, int hi) {
    final firstRow = math.max(0, g - 11);
    final standingRows = [
      for (var c = lo; c <= hi; c++)
        [
          for (var r = firstRow; r <= g; r++)
            if (_stand(c, r)) r,
        ],
    ];
    final seen = <int>{};
    final q = <(int, int)>[];
    for (var c = lo; c <= hi; c++) {
      if (grid[g + 1][c] == '#' && standingRows[c - lo].contains(g)) {
        seen.add(g * w + c);
        q.add((c, g));
      }
    }
    for (var i = 0; i < q.length; i++) {
      final (c, r) = q[i];
      for (var c2 = math.max(lo, c - 5); c2 <= math.min(hi, c + 5); c2++) {
        final dx = (c2 - c).abs();
        for (final r2 in standingRows[c2 - lo]) {
          final rise = r - r2;
          final ok = rise >= 0
              ? (rise <= 3 && dx <= 4) || (rise == 4 && dx <= 3)
              : rise >= -12;
          if (ok && seen.add(r2 * w + c2)) {
            q.add((c2, r2));
          }
        }
      }
    }
    return seen;
  }

  bool _sol(int c, int r) =>
      r >= 0 && r < h && c >= 0 && c < w && '#=?DUXOI'.contains(grid[r][c]);

  bool _stand(int c, int r) =>
      r >= 0 &&
      r < h - 1 &&
      !_sol(c, r) &&
      _sol(c, r + 1) &&
      !_sol(c, r - 1) &&
      !_sol(c, r - 2);
}
