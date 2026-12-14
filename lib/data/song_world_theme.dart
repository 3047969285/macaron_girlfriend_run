import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/data/song_profile.dart';

enum SongWorldTheme {
  firstLove('心意', '心意守护', Color(0xFFEA7896), Color(0xFF815568)),
  whiteHorse('马蹄踪', '白马奔行', Color(0xFFCE9B57), Color(0xFF76513B)),
  reflection('镜片', '倒影护盾', Color(0xFF79C8CE), Color(0xFF426D83)),
  quietLove('花瓣', '花瓣相伴', Color(0xFFC996D9), Color(0xFF66517E)),
  dawn('时间标记', '留住时光', Color(0xFFE6B852), Color(0xFF8B6650)),
  lost('路灯之光', '归路指南', Color(0xFF8CA5DD), Color(0xFF424B72));

  const SongWorldTheme(
    this.collectibleName,
    this.rewardName,
    this.light,
    this.dark,
  );

  final String collectibleName;
  final String rewardName;
  final Color light;
  final Color dark;

  /// 歌曲的主技能与奖励配套。触控、键盘和选关说明共用这份映射。
  HeroSkill get signatureSkill => switch (this) {
    firstLove => HeroSkill.airHop,
    whiteHorse => HeroSkill.dash,
    reflection => HeroSkill.shield,
    quietLove => HeroSkill.petalVolley,
    dawn => HeroSkill.pound,
    lost => HeroSkill.grapple,
  };

  String get skillTip => switch (this) {
    firstLove => '空中再跳一次',
    whiteHorse => '向前冲过敌人',
    reflection => '短暂保护自己',
    quietLove => '向前发射花瓣',
    dawn => '从空中快速落地',
    lost => '拉向前方高台',
  };

  static const rewardInterval = 8;

  String get rewardDescription => switch (this) {
    firstLove => '收集 $rewardInterval 个心意，获得短暂守护',
    whiteHorse => '收集 $rewardInterval 个马蹄踪，刷新闪冲',
    reflection => '收集 $rewardInterval 片镜片，刷新护盾',
    quietLove => '收集 $rewardInterval 片花瓣，短暂招来附近的花瓣',
    dawn => '收集 $rewardInterval 个时间标记，恢复 2 秒',
    lost => '收集 $rewardInterval 个路灯之光，刷新糖线',
  };

  static SongWorldTheme forWorld(int world) =>
      values[SongProfile.songIndexOf(world)];
}
