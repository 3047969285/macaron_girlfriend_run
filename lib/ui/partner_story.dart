import 'package:macaron_girlfriend_run/data/game_models.dart';
import 'package:macaron_girlfriend_run/theme/runner_names.dart';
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
      if (level == GameConstants.levelsPerWorld - 1 &&
          world < _postcards.length)
        _line(who.line(_postcards[world]), face),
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
    Partner.otter => '${RunnerName.loopy}，说好不偷看的。还有……能不能帮我拿一下信？我快把它捏成一颗糖了。',
    Partner.man => '我也刚到。要不要跟我走一段？要是猜出我是谁，就来解开这条围巾。',
    Partner.lady => '先让我拍一张。猜到我是谁，才可以揭开面纱哦。来，看这里，一、二……',
  };

  String get _giveaway => switch (who) {
    Partner.otter => '每次写给我的信，右下角都有一排小月牙。我把爪子按上去，刚好合上。阿蓝，是你呀！',
    Partner.man => '快了三分钟。你每次等我都把表拨快，见我来了又往回调，说自己刚到。沈屿，我认出你了。',
    Partner.lady => '又是数到二就忍不住笑。晚晴，我每次都抢在三之前笑，是因为看见了你。',
  };

  String get _answer => switch (who) {
    Partner.otter => '${RunnerName.loopy}，你怎么连信封都留着呀？我还以为，一笑露出这颗牙，才会被你认出来。',
    Partner.man => '嗯，是我。其实已经等了二十七分钟。我就是想早点儿见到你。',
    Partner.lady => '原来你也在看我呀。那天我连快门都忘了按，回家才发现相机里一张也没有。',
  };

  String get _secret => switch (who) {
    Partner.otter => '我也露出自己的小门牙。阿蓝把信塞给我，里面画着两颗牙挨在一起，底下写着「般配」。',
    Partner.man => '我把他的手表调回了准点。下次想我了就直说，我也想早点儿来。',
    Partner.lady => '我把相机转过来，跟她挤进小小的取景框。这一张，我们只数到二。',
  };

  // 每一首歌结束，先读到眼前这个人私下记住的事。最后一首直接进入合照。
  static const _postcards = <PartnerLines>[
    (
      lady: '那天我把纸翼带回去，压在书里。你写的字隔了好几页，还有浅浅的印子。我舍不得用橡皮擦。',
      man: '你总问我怎么每次都刚到。花都快落光了，我想多看几眼你从树下跑过来的样子。',
      otter: '${RunnerName.loopy}，那半颗糖我收到啦。只剩手心一点点甜，我就这么举着爪子，一路舍不得放下。',
    ),
    (
      lady: '我把你画的两匹马寄回家了。我妈看了一眼就说，画这张画的人，一定常常看着你。',
      man: '这一趟三道关，我没拨表。想到你也在赶来的路上，我连等你的那几分钟都喜欢。',
      otter: '到了才发现，原来咱们两只口袋都系得太紧了。你咬开我的结，我来咬你的，行不行？',
    ),
    (
      lady: '那天站台冷，我把信封一只只拆开，轮流读给自己听。第一行都是你的名字，念起来就暖和一点。',
      man: '你喊我先看你的时候，我正想拨表。那天我总算学会了，想见你，就问你什么时候来。',
      otter: '我把两张票贴在床头。做噩梦醒来，摸一摸那两排小牙印，我就知道你也来接我了。',
    ),
    (
      lady: '恋语花散。那晚我听了两遍。你轻声念了一遍，等你睡着了，我把信举到耳边，自己又念了一遍。',
      man: '你转身那一下，我连你落在哪儿都算好了。可你一开口，我把练过的话全忘了，就想抱住你。',
      otter: '想我就叫我。要是门口半天没动静，你把门往里拉一下。我个子矮，有时候够不着铃。',
    ),
    (
      lady: '明早吃面包吧，老街转角那一家。明天以后的事，咱们吃早饭的时候，一件一件地商量。',
      man: '第一排的票你记得留给我。我会早点来的，这一次，我想看着你从台下走到光里。',
      otter: '我给咱俩的小摊起了个名字，叫坐下来吃。再也不用担心跑得不够快，糖会化在路上了。',
    ),
  ];

  RunCard anniversary(bool recording) {
    final line = recording
        ? who.line((
            lady: '还记得那段录音吗？我把它设成了闹钟。六封信里的每个早上，都想被你的歌声叫醒。',
            man: '闹钟一直唱着你录的那句歌。我上班前，跟着它练了一年。今天能不能换我请你跳舞？',
            otter: '我把你的歌设成了闹钟。你唱第一句，我唱第二句，咔嚓一声，咱们的小糖摊开门啦。',
          ))
        : who.line((
            lady: '你寄来的原照，我一直夹在信里。右边的位置还给我留着吗？这一次，我想听你数到二。',
            man: '我把原照贴在表盖里面了。每次你想再跳一次，就打开看看。那天你明明笑得那么开心。',
            otter: '你看，原照上我脚下还垫着两块糖。现在不用啦，我只要靠在你肩上，就和你一样高。',
          ));
    return _line(line, face);
  }

  RunCard get epilogue {
    final versions = switch ((firstChoice, previous)) {
      (false, false) => (
        lady: '我把原照和今天这张都夹进信封。你伸手抱住我的这一秒，我要寄给当年那个不敢寄信的人。',
        man: '从你起跳到我抱住你，刚好一秒。我把两张照片都藏进表盖了，以后想看你，就打开这一秒。',
        otter: '我把原照里垫脚的糖拿掉了。你一抱我，我的耳朵就比你高了。快看，照片都快装不下啦。',
      ),
      (false, true) => (
        lady: '我把两张照片对着灯一叠。你今天举的伞，刚好替那年站在雨里的我，也挡了一次雨。',
        man: '我把两张照片并排放好。左边，我在镜头外接住你。右边，你把我拉进伞下。花瓣都落在我们中间。',
        otter: '原照上空着的半边，今天刚好够我把伞撑开。下回下雨，咱们的糖也有地方躲啦。',
      ),
      (true, false) => (
        lady: '录音多了四个字，恋语花散。这回谁也没剪掉后面的声音，是你抱住我时，信纸贴在心口的响声。',
        man: '你录的歌又唱到了最后一拍。你转身，我伸手，这一次抱得太久，闹钟都唱到第二遍了。',
        otter: '你听，闹钟里多了一声咚。那是我扑到你怀里的声音。明早听见这一声，记得再抱一下呀。',
      ),
      (true, true) => (
        lady: '伞下那段歌声，我录到最后也没停。走回家的一路，雨和风都能听见，你一声声在叫我的名字。',
        man: '你在伞下唱起那句歌，我终于跟上了最后的转身。明早闹钟再响，咱们就从这里接着跳。',
        otter: '我把伞下那句歌接到闹钟后面啦。你听，雨点一响，两个人一起唱，糖星也在跟着咚咚跳。',
      ),
      _ => (
        lady: '明年还在这儿拍照吧。那封信你先收好，回信我想写一辈子。',
        man: '明年还在这棵花树下跳舞吧。这一次，我会告诉你，我到底早到了多久。',
        otter: '明年还来这儿分糖吧。你带一半，我带一半，我们挨着坐，就有一整颗星。',
      ),
    };
    return _line(who.line(versions), (who: who, pose: PartnerPose.together));
  }
}
