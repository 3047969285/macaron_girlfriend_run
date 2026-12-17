import 'package:macaron_girlfriend_run/ui/partner.dart';
import 'package:macaron_girlfriend_run/ui/partner_paths.dart';
import 'package:macaron_girlfriend_run/ui/road_dialogue.dart';
import 'package:macaron_girlfriend_run/ui/run_card.dart';

/// 先收到回应，再看见本人。认出对方的依据，都来自此前的信物。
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

  int get _arrival => firstChoice == true ? 3 : 2;
  int get _reveal => _arrival + 3;
  bool get _distant =>
      (world == 0 && level < _arrival) || (world == 5 && level < 8);
  bool get firstAppearance => world == 0 && level == _arrival;
  bool get _onTime => world == 0 && level == _reveal;
  bool get _veiled => world == 0 && level < _reveal;
  bool get shouldUnveil => _onTime || (!_distant && !_veiled && !recognized);
  bool get dependsOnFirstChoice => world == 0 && level >= 2 && level <= 6;

  PartnerFrame? get face {
    if (_distant) return null;
    return (who: who, pose: _veiled ? PartnerPose.masked : PartnerPose.smile);
  }

  List<RunCard> meet() {
    if (shouldUnveil) return _uncover();
    final frame = face;
    final answer = PartnerPaths.answer(who, world, level, previous);
    if (firstAppearance) {
      return [
        RunCard('一年前', _clue),
        RunCard(who.alias, answer ?? _invitation, portrait: frame),
      ];
    }
    if (answer != null) {
      final label = world == 5 && level != 4 ? '后来你说' : '回信';
      return [RunCard(frame?.speaker ?? label, answer, portrait: frame)];
    }
    if (frame == null) return const [];
    final shared = RoadDialogue.forStage(world, level)!;
    return [
      RunCard('我', shared.mine),
      RunCard(frame.speaker, shared.yours, portrait: frame),
    ];
  }

  // 从旧进度进入后半程时，把初遇作为一小段回想。第一次读到名字必在揭面之后。
  List<RunCard> _uncover() => [
    if (!_onTime)
      RunCard('初遇', _clue, portrait: (who: who, pose: PartnerPose.masked)),
    RunCard(
      '我',
      _giveaway,
      inspect: who.action,
      portrait: (who: who, pose: PartnerPose.unveil),
    ),
    RunCard(
      who.nickname,
      _answer,
      portrait: (who: who, pose: PartnerPose.revealed),
    ),
    RunCard('我', _secret, portrait: (who: who, pose: PartnerPose.together)),
  ];

  String get _clue => who.line((
    otter: '他把围巾拉到了眼睛底下。摊主问要几颗糖，他先低头数了数兜里的硬币。',
    man: '那年第一次见你，花树下只露出一双眼睛。你躲在围巾后面，悄悄把表拨慢了三分钟。',
    lady: '那天风很大，白纱缠住了她的发夹。她腾不出手来，拿胳膊肘碰了碰我的肩。',
  ));

  String get _invitation => who.line((
    otter: '我只带了买一颗糖的钱。要是不嫌小，咱俩分吧？',
    man: '我刚到。风这么大，去店里等雨停吧？',
    lady: '你能帮我把那一角拉住吗？今天已经勾了三回了。',
  ));

  String get _giveaway => who.line((
    otter: '他咬住围巾，腾出两只爪子分糖。布边那排小月牙，我见过。结打紧了，他示意我帮个忙。',
    man: '又是慢了三分钟。我伸手指指表，你不好意思地笑了，把围巾的一端递给我。',
    lady: '她举起相机，数到二，自己先笑弯了眼睛。白纱又飘过来。她指了指发夹。',
  ));

  String get _answer => who.line((
    otter: '你怎么知道是我？我忍了半天没笑，就怕一张嘴，先露出这两颗牙。',
    man: '好吧，我早到了二十七分钟。我怕你觉得迟到了，一路跑过来，又崴到脚。',
    lady: '你怎么每次都笑得比快门早一点？我试了好几次，老拍不到。',
  ));

  String get _secret => who.line((
    otter: '阿蓝，你寄给我的每个信封，上面都有这排牙印。我一个也没扔。',
    man: '沈屿，明天你早点告诉我。那二十七分钟，我也想跟你待在一起。',
    lady: '晚晴，我在看你笑呀。相机借我，这次换我拍你。只数到二。',
  ));

  RunCard _reply(String line, PartnerPose pose) =>
      RunCard(who.nickname, line, portrait: (who: who, pose: pose));

  RunCard anniversary(bool recording) {
    final line = recording
        ? who.line((
            lady: '你发的那段录音，我一直拿来当闹钟。最喜欢你忘词那一下。先清了清嗓子，自己就笑了。',
            man: '闹钟一直唱着你录的那句歌。我上班前，跟着它练了一年。今天能不能换我请你跳舞？',
            otter: '那首歌我一直拿来当闹钟。每次响到第二句，我都要听你笑完，才舍得按掉。',
          ))
        : who.line((
            lady: '你寄来的原照，我一直夹在信里。右边的位置还给我留着吗？这一次，我想听你数到二。',
            man: '我把原照贴在表盖里面了。每次你想再跳一次，就打开看看。那天你明明笑得那么开心。',
            otter: '你看，原照上我脚下还垫着两块糖。现在不用啦，我只要靠在你肩上，就和你一样高。',
          ));
    return _reply(line, PartnerPose.smile);
  }

  RunCard get epilogue {
    final versions = switch ((firstChoice, previous)) {
      (false, false) => (
        lady: '我把两张照片装进同一个信封了。原来我画的那只手，正好搭在今天抱你的地方。',
        man: '原照里我伸着手。今天真接住你了。等等，表带好像勾着你的头发了。',
        otter: '以前我画了两块糖垫脚。今天你一抱我，照片里只剩半只耳朵了。',
      ),
      (false, true) => (
        lady: '伞还放在门口。拿上吧，回去的时候你撑。上周湿的那边肩膀，今天换我照顾。',
        man: '你上回跳起来，我没在画面里。今天我倒是进来了，头上还顶着一片花瓣。',
        otter: '原照里空着的那块，今天总算坐满了。伞呢？别又落在店里了。',
      ),
      (true, false) => (
        lady: '录音多了四个字，恋语花散。这回谁也没剪掉后面的声音，是你抱住我时，信纸贴在心口的响声。',
        man: '你录的歌又唱到了最后一拍。你转身，我伸手，这一次抱得太久，闹钟都唱到第二遍了。',
        otter: '刚才你抱着我，跟着录音哼到第二句。我头一回听见你没跑调。',
      ),
      (true, true) => (
        lady: '刚才收伞时，我忘了关录音。你在问老板，能不能多洗一张。好巧，我也想要。',
        man: '你在伞下唱起那句歌，我终于跟上了最后的转身。明早闹钟再响，咱们就从这里接着跳。',
        otter: '把那段录音再放一遍吧。明早闹钟响的时候，咱俩挤一把伞，一起去喝豆浆。',
      ),
      _ => (
        lady: '明年还在这儿拍照吧。先把今天这张寄给我好吗？信箱空了好一阵子了。',
        man: '明年还在这棵花树下跳舞吧。这一次，我会告诉你，我到底早到了多久。',
        otter: '明年还来这儿分糖吧。你带一半，我带一半，我们挨着坐，就有一整颗星。',
      ),
    };
    return _reply(who.line(versions), PartnerPose.together);
  }
}
