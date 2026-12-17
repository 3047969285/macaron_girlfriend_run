import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/partner_paths.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 相册中的人只在回忆里出现。揭开初遇时的伪装后，仍要找回快门外的那一秒。
class PartnerStory {
  const PartnerStory(
    this.who,
    this.world,
    this.level, {
    required this.firstChoice,
    required this.previous,
    required this.recognized,
  });

  final Partner who;
  final int world, level;
  final bool? firstChoice, previous;
  final bool recognized;

  int get _meeting => firstChoice == true ? 3 : 2;
  bool get _before => world == 0 && level < _meeting;
  bool get _onTime => world == 0 && level == _meeting;
  bool get shouldUnveil => _onTime || (!_before && !recognized);
  PartnerFrame get face =>
      (who: who, pose: _before ? PartnerPose.masked : PartnerPose.smile);

  RunCard _line(String text, PartnerFrame frame, {bool mine = false}) =>
      RunCard(mine ? '我' : frame.speaker, text, portrait: frame);

  List<RunCard> meet() {
    final veiled = (who: who, pose: PartnerPose.masked);
    final exchange = PartnerPaths.scene(world, level, previous);
    // 跳关和旧进度也先认识眼前的人，再接续这关的约会。
    final catchUp = shouldUnveil && (!_onTime || firstChoice == null);
    final entry = shouldUnveil && !catchUp ? veiled : face;
    return [
      if (world == 0 && level == 0 || catchUp) ...[
        _line(
          '照片翻过来，是第一次约会时打的赌。你说，下次把脸遮起来，光凭一件小事，我还能不能认出你？',
          veiled,
          mine: true,
        ),
        _line(_clue, veiled, mine: true),
        _line(_invitation, veiled),
      ],
      if (catchUp) ..._uncover(),
      if (exchange != null) ...[
        _line(exchange.$1, entry, mine: true),
        _line(exchange.$2, entry),
      ],
      if (shouldUnveil && !catchUp) ..._uncover(),
      if (world > 0 && level == 10 && world < 5)
        _line(_postcards[who]![world - 1], face),
    ];
  }

  List<RunCard> _uncover() => [
    RunCard(
      '我',
      _giveaway,
      inspect: who.action,
      portrait: (who: who, pose: PartnerPose.unveil),
    ),
    _line(_answer, (who: who, pose: PartnerPose.revealed)),
    _line(_secret, (who: who, pose: PartnerPose.together), mine: true),
  ];

  String get _clue => switch (who) {
    Partner.otter => '黄伞下面，探出两只蓝耳朵。小家伙把信封角捏皱了，又用小爪子一点点压平。',
    Partner.man => '伞下的男生把围巾拉过鼻尖，低头拨了一下手表。银色的小纸鹤在他耳边晃了晃。',
    Partner.lady => '白纱后面有一双弯弯的眼睛。她举起相机，发间的纸鹤垂下来，痒得她直眨眼。',
  };

  String get _invitation => switch (who) {
    Partner.otter => '噜妹，说好不偷看的。还有……能不能帮我拿一下信？我快把它捏成一颗糖了。',
    Partner.man => '我也刚到。要不要跟我走一段？要是猜出我是谁，就来解开这条围巾。',
    Partner.lady => '先让我拍一张。猜到我是谁，才可以揭开面纱哦。来，看这里，一、二……',
  };

  String get _giveaway => switch (who) {
    Partner.otter => '每次写给我的信，右下角都有一排小月牙。我把爪子按上去，刚好合上。阿蓝，是你呀！',
    Partner.man => '快了三分钟。你每次等我都把表拨快，见我来了又往回调，说自己刚到。沈屿，我认出你了。',
    Partner.lady => '又是数到二就忍不住笑。晚晴，我每次都抢在三之前笑，是因为看见了你。',
  };

  String get _answer => switch (who) {
    Partner.otter => '噜妹，你怎么连信封都留着呀？我还以为，一笑露出这颗牙，才会被你认出来。',
    Partner.man => '嗯，是我。其实已经等了二十七分钟。我就是想早点儿见到你。',
    Partner.lady => '原来你也在看我呀。那天我连快门都忘了按，回家才发现相机里一张也没有。',
  };

  String get _secret => switch (who) {
    Partner.otter => '我也露出自己的小门牙。阿蓝把信塞给我，里面画着两颗牙挨在一起，底下写着「般配」。',
    Partner.man => '我把他的手表调回了准点。下次想我了就直说，我也想早点儿来。',
    Partner.lady => '我把相机转过来，跟她挤进小小的取景框。这一张，我们只数到二。',
  };

  // 每首歌的回信里都有一件只有这两个人才懂的小事。
  static const _postcards = {
    Partner.otter: [
      '噜妹，马背上那两个小坑，是我练习松开缰绳抱你时，紧张得抠出来的。',
      '你刚才一掉眼泪，我就把信递出去了。下次带两封，一封给你读，一封给你擦。',
      '想牵你，走了好长一段才发现，原来我一直牵着你怀里那颗心。',
      '你睡得可香了。我试着把尾巴抽出来三次，你就把它往怀里抱了三次。',
    ],
    Partner.man: [
      '我这次没拨表。想让你知道，为了见你我出发得有多早。',
      '刚才靠近车窗，我才发现耳边那只纸鹤，刚好贴着你画的半颗心。',
      '我把表摘了。你靠在我胳膊上，表扣会硌着你。',
      '五点二十，一分不差。我第一次觉得，这只表走得太快了。',
    ],
    Partner.lady: [
      '马跑起来，发簪掉了。我回去找的时候，你正蹲在风里一寸寸地摸。',
      '最后一班车开走，玻璃上映出你看我的样子。可惜相机放在包底了。',
      '今天我好好数到三。数完你也别放手，好不好？',
      '那张日出我总算洗出来了。太阳在最边上，你占了大半张。',
    ],
  };

  RunCard get epilogue {
    final line = switch ((firstChoice, previous)) {
      (false, false) => '那张原照空着的半边，刚好贴得下今天这个拥抱。你看，连折痕都对得上。',
      (false, true) => '我把两张照片叠在窗上。新照片里那把伞，刚好替一年前的你挡住了雨。',
      (true, false) => '我把录音往后接了十秒。明天叫醒我们的，是抱在一起时，两个人笑岔气的声音。',
      (true, true) => '我把手机举到伞下。你唱第一句，我接第二句，雨点替我们把后面那段敲完了。',
      _ => '明年，还是这个路口吧。换我站在这里，等你喊我的名字。',
    };
    return _line(line, (who: who, pose: PartnerPose.together));
  }
}
