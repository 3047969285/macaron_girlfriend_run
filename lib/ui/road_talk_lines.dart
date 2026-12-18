part of 'road_talk.dart';

// 每段录音的换人时间与结束时间，单位为毫秒。
const _exchanges = <Map<PlayerRole, RoadTalk>>[
  {
    // 1-01
    PlayerRole.girlfriend: RoadTalk(
      ['把手机往店里挪一点。', '听见了？', '嗯。去年你唱错的地方，原来是这么唱的。'],
      [2023, 3229, 7560],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['老板拿了两个纸袋。', '你先别拆那个小的啊。', '怎么，还藏东西了？'],
      [1959, 4019, 5880],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你怎么不说话啦？', '看照片呢。', '把手机拿远点，我只能看见你的鼻子。'],
      [1877, 3141, 6648],
    ),
  },
  {
    // 1-02
    PlayerRole.girlfriend: RoadTalk(
      ['明天我能早到十分钟吗？', '你早到，干吗问我呀？', '想多见你十分钟。'],
      [2575, 4880, 6648],
    ),
    PlayerRole.boyfriend: RoadTalk(['明天我穿白衬衫。', '这么巧？那我换一件。'], [1639, 4296]),
    PlayerRole.lumei: RoadTalk(['明天见了面，我先说什么呀？', '就说，哎，你总算来啦。'], [2319, 4944]),
  },
  {
    // 1-03
    PlayerRole.girlfriend: RoadTalk(
      ['等一下，别挂。', '怎么了？', '我走过去的时候，想听听你第一句怎么说。'],
      [1654, 2742, 6144],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我在红绿灯这儿，过完街就到。', '别跑，还剩三秒。'],
      [2521, 4344],
    ),
    PlayerRole.lumei: RoadTalk(['你旁边是不是有个风车？', '嗯，有一整排呢。你说哪个呀？'], [2140, 4968]),
  },
  {
    // 1-04
    PlayerRole.girlfriend: RoadTalk(['手给我一下。', '等会儿，还有一片在鞋底下。'], [1336, 3840]),
    PlayerRole.boyfriend: RoadTalk(['你往里站一点。', '那你也过来呀，伞够大。'], [1111, 3240]),
    PlayerRole.lumei: RoadTalk(['你那只袖子都湿啦。', '拧一拧。哎，别对着我呀！'], [1581, 4752]),
  },
  {
    // 1-05
    PlayerRole.girlfriend: RoadTalk(
      ['你这个字，怎么写一半啊？', '笔没水了。你别偷看。'],
      [2410, 4992],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你别转过来，我还没写完。', '你把纸举高点，玻璃上全看见了。'],
      [2492, 5616],
    ),
    PlayerRole.lumei: RoadTalk(['你写完了？', '还差个句号。哎，雨给点上了。'], [1160, 4080]),
  },
  {
    // 1-06
    PlayerRole.girlfriend: RoadTalk(
      ['雨好像停了。', '嗯。', '那你怎么还撑着？', '你也没往外走啊。'],
      [1551, 2416, 3970, 5544],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你看，雨停了。', '嗯，我看见了。', '那你倒是收伞呀。', '再等一盏红灯吧。'],
      [1841, 3897, 5762, 7224],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你看，伞又歪啦。', '你那边没淋着吧？', '我没淋着。你呢？', '我嘛……左耳朵有点凉。'],
      [1769, 3273, 5328, 7560],
    ),
  },
  {
    // 1-07
    PlayerRole.girlfriend: RoadTalk(
      ['明晚七点，一起吃饭？', '这几步路，还得发条消息啊？', '怕你当面不好意思拒绝我。'],
      [2375, 5120, 7464],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你把手机拿出来一下。', '干吗？', '我订了明天的位子。两个人的。', '我看看……还挺会挑。'],
      [1655, 2620, 5985, 7872],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你看一下，选哪家？', '这三家店怎么都在我家楼下？', '上回你说，吃饱了就走不动啦。'],
      [2275, 4905, 7632],
    ),
  },
  {
    // 1-08
    PlayerRole.girlfriend: RoadTalk(
      ['袖子借我一下。', '擦什么呀？', '镜头上有雾。好，站这儿，给你留了位置。'],
      [1918, 3262, 7608],
    ),
    PlayerRole.boyfriend: RoadTalk(['来得及，数到十呢。', '你把镜头盖拿下来呀！'], [2155, 4008]),
    PlayerRole.lumei: RoadTalk(['我站这儿，拍得到吗？', '你往下蹲一点，耳朵出去了。'], [1861, 4368]),
  },
  {
    // 1-09
    PlayerRole.girlfriend: RoadTalk(
      ['老板，这张能多洗一份吗？', '你手里那张给我吧。我想要有你指印的。'],
      [2779, 6792],
    ),
    PlayerRole.boyfriend: RoadTalk(['这张能给我吗？', '好。我再去洗一张。'], [1421, 3816]),
    PlayerRole.lumei: RoadTalk(['咱俩怎么都闭着眼睛呀？', '因为你说，谁先睁眼谁请客。'], [1887, 5160]),
  },
  {
    // 1-10
    PlayerRole.girlfriend: RoadTalk(
      ['周六去看早场吧。', '你起得来吗？', '你给我打个电话，应该就行。'],
      [2050, 3549, 6144],
    ),
    PlayerRole.boyfriend: RoadTalk(['我周末都行，你呢？', '这周末就行，干吗等下周？'], [1119, 3624]),
    PlayerRole.lumei: RoadTalk(['你是不是打算带两把伞？', '嗯，一把挡雨，一把给你拿着。'], [2360, 5064]),
  },
  {
    // 1-11
    PlayerRole.girlfriend: RoadTalk(['出门没？我怕你赶。', '刚坐下，还靠窗呢。'], [2764, 4968]),
    PlayerRole.boyfriend: RoadTalk(['我给你带了条围巾。', '那我脖子这条，先摘了。'], [1839, 4008]),
    PlayerRole.lumei: RoadTalk(['我在站口。看见我就招手哦。', '看见了。你回头，另一边。'], [2891, 6216]),
  },
  {
    // 2-01
    PlayerRole.girlfriend: RoadTalk(['上车了？坐哪边啊？', '左边。哎，真能看见河！'], [2601, 5736]),
    PlayerRole.boyfriend: RoadTalk(
      ['地图上看着挺近的。', '你把它放大一点。再放大一点。'],
      [1798, 5208],
    ),
    PlayerRole.lumei: RoadTalk(['报个站名，我听听。', '等一下，刚才光顾着看羊了。'], [2098, 4536]),
  },
  {
    // 2-02
    PlayerRole.girlfriend: RoadTalk(
      ['听，那个铃铛又响了。', '那个背红书包的小孩儿？'],
      [2229, 4224],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这弯儿拐得我有点晕。', '先别看手机了，我说给你听。'],
      [1668, 4512],
    ),
    PlayerRole.lumei: RoadTalk(['你每次坐车都坐这排吗？', '嗯，前面那个铃铛，够不着。'], [2309, 5136]),
  },
  {
    // 2-03
    PlayerRole.girlfriend: RoadTalk(
      ['听见报站没？下一站先别下。', '你每次到这儿，都快晚上九点了吧？'],
      [3382, 6192],
    ),
    PlayerRole.boyfriend: RoadTalk(['到哪儿了？', '快到了。哎，我也这么说了。'], [1028, 4128]),
    PlayerRole.lumei: RoadTalk(['你说快到的时候，是到哪儿呀？', '说实话？刚看见河。'], [2368, 4896]),
  },
  {
    // 2-04
    PlayerRole.girlfriend: RoadTalk(
      ['你看见蓝色的棚子没？', '看见了。我刚从那儿走出来。'],
      [2116, 5280],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你把地图拍歪了？', '把手机倒过来。对了，背后才是码头。'],
      [1838, 6216],
    ),
    PlayerRole.lumei: RoadTalk(['你画的这个小圈圈是什么？', '你呀。让你站在那儿等我。'], [2206, 4968]),
  },
  {
    // 2-05
    PlayerRole.girlfriend: RoadTalk(
      ['折好了，船头有点歪。', '先别放水里，我想看看。'],
      [2407, 4608],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我那张票，你还留着吗？', '留着呢。夹在书里当书签了。'],
      [2529, 5880],
    ),
    PlayerRole.lumei: RoadTalk(['我的船怎么老打转呀？', '一边坐一个，试试。'], [1816, 3744]),
  },
  {
    // 2-06
    PlayerRole.girlfriend: RoadTalk(
      ['这围巾，好像没那么扎了。', '嗯，拆的时候还扎了我一下。'],
      [2543, 5256],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你下巴那儿还红吗？', '不了。你什么时候学会缝的？'],
      [1879, 4440],
    ),
    PlayerRole.lumei: RoadTalk(['你给我缝了个小口袋？', '嗯，坐车的零钱放那儿。'], [1771, 3888]),
  },
  {
    // 2-07
    PlayerRole.girlfriend: RoadTalk(
      ['拍照的人，能往右站一点吗？', '你怎么知道我站在哪儿？'],
      [2895, 4896],
    ),
    PlayerRole.boyfriend: RoadTalk(['照片收到了吗？', '收到了。你往左挪两步。'], [1249, 4200]),
    PlayerRole.lumei: RoadTalk(['我到啦，你在哪儿呀？', '你听，我敲两下站牌。'], [1632, 3864]),
  },
  {
    // 2-08
    PlayerRole.girlfriend: RoadTalk(
      ['你手里那是什么？', '猜猜。刚出炉的。', '给我闻闻。', '哎，你别连纸袋一起咬啊。'],
      [2005, 4752, 6117, 8736],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你在那边笑什么？', '我再转一圈，咱俩又得错过。', '那你站着。', '嗯。我不走了。'],
      [1834, 4600, 5802, 8496],
    ),
    PlayerRole.lumei: RoadTalk(
      ['咱俩谁都别动啦！', '好。那你把手伸过来。', '摸到啦！', '怎么这么凉啊？'],
      [1770, 4412, 5067, 6432],
    ),
  },
  {
    // 2-09
    PlayerRole.girlfriend: RoadTalk(
      ['来得及吃吗？', '我问过了，过了街就是站台。吃不完那份给我。'],
      [1647, 6504],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['晚一班，我能多待多久？', '我查查。你先坐下歇会儿。'],
      [2259, 5568],
    ),
    PlayerRole.lumei: RoadTalk(['想吃什么？咱们时间还够。', '那我要那种，得现包的饺子。'], [3142, 5520]),
  },
  {
    // 2-10
    PlayerRole.girlfriend: RoadTalk(
      ['你怎么从来不说要坐这么久？', '说过。有一回你睡着了，我没把你叫醒。'],
      [2982, 7104],
    ),
    PlayerRole.boyfriend: RoadTalk(['你怎么还没睡呀？', '等你说一声到了。说了就睡。'], [1894, 4680]),
    PlayerRole.lumei: RoadTalk(['到家给我发个点就行。', '好。我要是发两个呢？'], [1929, 4440]),
  },
  {
    // 2-11
    PlayerRole.girlfriend: RoadTalk(
      ['你今天……也出门了？', '等会儿，你把窗边的字拍清楚点。', '坏了。咱俩买的都是去程票。'],
      [2440, 5750, 8880],
    ),
    PlayerRole.boyfriend: RoadTalk(['下次别说顺路了。', '好。那我就说，我想见你了。'], [1509, 4968]),
    PlayerRole.lumei: RoadTalk(['周六还坐靠窗那边吗？', '嗯。这回给你留个座。'], [2059, 4512]),
  },
  {
    // 3-01
    PlayerRole.girlfriend: RoadTalk(
      ['你现在方便接视频吗？', '我头发都睡扁了。', '那你别开摄像头，看我就行。'],
      [2367, 4368, 7152],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我把回程的票改了。', '啊？为什么？', '你下夜班，我想陪你吃顿热的。'],
      [1791, 4026, 6576],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你找找包侧面。', '这儿怎么多了个充电宝呀？', '出门前给你装的。线也在。'],
      [1700, 3770, 6840],
    ),
  },
  {
    // 3-02
    PlayerRole.girlfriend: RoadTalk(
      ['看见卖花的了吗？', '我这边只有个修手机的。', '等会儿，你把镜头抬高点。'],
      [1955, 4436, 6936],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我看见你拍的那家花店了。', '那你进来躲会儿风。', '不对，这家写着二店。'],
      [2283, 4368, 6480],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我这儿有个小孩在喂鸽子。', '你等会，我问问卖玉米的阿姨。', '你买一根吧，别光问路呀。'],
      [2609, 5374, 7800],
    ),
  },
  {
    // 3-03
    PlayerRole.girlfriend: RoadTalk(
      ['箱子重不重？', '还行。', '你每次提重东西就不说话。先放下，喘口气。'],
      [1730, 2883, 7488],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你照常从员工口出来吧。', '那条路在修啊。', '好，我去问问穿制服的师傅。'],
      [2340, 4095, 6600],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我听见你下楼了。', '你怎么知道？', '你每下一步，拉链上那个小铃铛都响一下。'],
      [1883, 3091, 6960],
    ),
  },
  {
    // 3-04
    PlayerRole.girlfriend: RoadTalk(
      ['完了，刚才喊错人了。', '喊的什么？', '你在家那个小名。', '……那我就当没听见。'],
      [2572, 3777, 5780, 7248],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你今天穿的白外套？', '嗯。怎么啦？', '还好我没过去。刚才那个背影太像你了。'],
      [1675, 3920, 7680],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我好像看见你的围巾了！', '我围巾上绣的什么呀？', '等会儿。那是条牵狗绳。'],
      [2035, 4159, 6672],
    ),
  },
  {
    // 3-05
    PlayerRole.girlfriend: RoadTalk(
      ['手机能立住吗？', '大概吧。你看得清吗？', '看得清。你先把鞋脱了，看看磨破没有。'],
      [1802, 4550, 8808],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你把视频开一下，我给你看个笑话。', '怎么只剩三个轮了？', '第四个刚才自己下楼了。'],
      [2595, 4630, 6792],
    ),
    PlayerRole.lumei: RoadTalk(
      ['口袋里还有硬币吗？', '怎么啦？', '去买罐热牛奶，先捂捂爪子。'],
      [2053, 2973, 5952],
    ),
  },
  {
    // 3-06
    PlayerRole.girlfriend: RoadTalk(
      ['把手机贴近点。', '你说。', '刚才那声叹气，隔这么远都听见了。'],
      [1846, 2948, 6288],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你别往回跑。', '我听见检票了。', '我知道，你今天站了八个钟头。找地方坐。'],
      [1473, 3248, 8232],
    ),
    PlayerRole.lumei: RoadTalk(
      ['喂，你那边好吵呀。', '我出来了。', '外头冷不冷？', '能听清你说话就行。'],
      [2085, 3171, 4596, 6480],
    ),
  },
  {
    // 3-07
    PlayerRole.girlfriend: RoadTalk(
      ['喂？你还在吗？', '在。刚才那句不用来，你能不能当没听见？', '好。那你再说一遍，想让我怎么办？'],
      [2190, 6467, 9960],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我收回刚才那句。', '哪句？', '让你回去那句。你今天过得不好，我想陪陪你。'],
      [1723, 2748, 6936],
    ),
    PlayerRole.lumei: RoadTalk(
      ['那我往回走了啊？', '……你真走啊？', '往回走，才能到你那边呀。'],
      [1818, 2861, 5112],
    ),
  },
  {
    // 3-08
    PlayerRole.girlfriend: RoadTalk(
      ['能不能先欠我一样东西？', '什么？', '一会儿见到我，别把脸转过去。让我看看你。'],
      [2447, 3471, 7824],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你下班以后，吃饭了吗？', '没。', '那今天我陪你吃。你挑地方，远一点也行。'],
      [2400, 3235, 7416],
    ),
    PlayerRole.lumei: RoadTalk(
      ['先说好啊。', '什么呀？', '发卡先摘了啊，上次扎得我下巴好疼。'],
      [1342, 2370, 6072],
    ),
  },
  {
    // 3-09
    PlayerRole.girlfriend: RoadTalk(
      ['你能吃辣吗？', '今天不太能。', '行。我跟老板说一声，先把辣油给我装开。'],
      [1642, 3325, 7368],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['不用给我买票了。', '你打算怎么回去？', '送完你，我坐夜班。上车给你发个消息。'],
      [1539, 3474, 7560],
    ),
    PlayerRole.lumei: RoadTalk(
      ['馄饨铺还开着吗？', '老板说，给咱俩留最后一锅。', '那我要加个蛋。'],
      [1805, 5020, 6192],
    ),
  },
  {
    // 3-10
    PlayerRole.girlfriend: RoadTalk(
      ['先把右边那只耳机摘了。', '摘了。', '听这边。', '……原来你在这儿啊。'],
      [2690, 3726, 4930, 6288],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我把箱子放这儿了。', '不先拿行李吗？', '我想先接你，行李等一会儿。'],
      [1655, 3370, 5736],
    ),
    PlayerRole.lumei: RoadTalk(
      ['慢点，地上滑。', '别动！', '要干吗呀？', '我助跑一下，接好啦！'],
      [2062, 2742, 3994, 5736],
    ),
  },
  {
    // 3-11
    PlayerRole.girlfriend: RoadTalk(
      ['我到南门了。你抬下头。', '这回怎么换你来啦？', '你也试试，下车就有人等。'],
      [3191, 5269, 7920],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你从哪儿出来？', '还得十分钟才能换完衣服。', '不着急，我给你留了半个烤红薯。'],
      [1439, 4354, 7008],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你走过啦，我在后面！', '你不是说这周排练吗？', '我跟人换了场，今天我接你。'],
      [2041, 4465, 6960],
    ),
  },
  {
    // 4-01
    PlayerRole.girlfriend: RoadTalk(
      ['这条街，咱们刚才走过吧？', '嗯。卖花的都跟我打三回招呼了。'],
      [2470, 6096],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['前面那个路口，还拐吗？', '再拐一回吧，今天不赶时间。'],
      [2232, 4944],
    ),
    PlayerRole.lumei: RoadTalk(['怎么又是这家店呀？', '我认得这只猫。刚才它还醒着呢。'], [1793, 4800]),
  },
  {
    // 4-02
    PlayerRole.girlfriend: RoadTalk(
      ['上头那位，肯赏个脸吗？', '请我干嘛？', '下来陪我走一段。'],
      [2697, 4028, 5568],
    ),
    PlayerRole.boyfriend: RoadTalk(['刚才差点没站稳。', '那你还把手藏兜里？'], [1577, 3240]),
    PlayerRole.lumei: RoadTalk(['这一步有点高，慢一点啊。', '你站下面，万一我踩空了呢？'], [2568, 5856]),
  },
  {
    // 4-03
    PlayerRole.girlfriend: RoadTalk(
      ['你那盆葱，活了多久？', '从周三，一直到周五晚上。', '后来呢？', '后来，下面条了。'],
      [2640, 5410, 6574, 8376],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这个好养，忘了浇水也能活。', '你说的该不会又是葱吧？'],
      [2559, 4560],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我能养活这盆小花吗？', '能啊。你记得浇水，我记得提醒你。'],
      [1889, 5688],
    ),
  },
  {
    // 4-04
    PlayerRole.girlfriend: RoadTalk(['车过去了。', '我知道。再牵一会儿吧。'], [1104, 3672]),
    PlayerRole.boyfriend: RoadTalk(['手有点凉啊。', '刚才还好。你一牵，我就紧张。'], [2429, 6096]),
    PlayerRole.lumei: RoadTalk(['你抓得我手心都出汗啦。', '那，换只手？'], [2156, 3816]),
  },
  {
    // 4-05
    PlayerRole.girlfriend: RoadTalk(
      ['得我转过去，你才好意思说吗？', '你数到三吧。不许偷看。', '好。一。'],
      [2947, 6232, 6816],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你刚才想说什么呀？', '你先别看我。一看我就忘词。'],
      [1901, 4560],
    ),
    PlayerRole.lumei: RoadTalk(['你数到三，我就说。', '那我得把一，念得长一点。'], [1907, 4272]),
  },
  {
    // 4-06
    PlayerRole.girlfriend: RoadTalk(
      ['要不，刚才的二就算三了吧？', '不行。', '为什么？', '我还想听你亲口说。'],
      [3226, 4086, 5212, 7008],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['刚才那句，你听清了吗？', '没有。', '那挺好。这回让我先说。'],
      [2570, 3575, 6288],
    ),
    PlayerRole.lumei: RoadTalk(['刚才数到哪儿啦？', '二。你把我的手捏了两下。'], [1380, 4104]),
  },
  {
    // 4-07
    PlayerRole.girlfriend: RoadTalk(
      ['明晚其实有两张票。', '还约了谁？', '另一张给你。跟别人去，我紧张什么。'],
      [3014, 4378, 8496],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['刚才咱俩想的是一件事吗？', '嗯。我也想明天见你。'],
      [2009, 4680],
    ),
    PlayerRole.lumei: RoadTalk(['水里那颗星星怎么跑了？', '飞机呀。你抬头，还能追上。'], [2191, 5328]),
  },
  {
    // 4-08
    PlayerRole.girlfriend: RoadTalk(
      ['你往这边坐坐。', '我再挪，车来了就看不见了。', '那就坐下一班。'],
      [1962, 4880, 6312],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你那边够盖吗？', '够。就是胳膊得往你这边靠点儿。'],
      [1464, 4416],
    ),
    PlayerRole.lumei: RoadTalk(['我把拉链拉上试试？', '别，我另一只手还在外头呢。'], [1716, 4512]),
  },
  {
    // 4-09
    PlayerRole.girlfriend: RoadTalk(
      ['我喜欢你。', '……你对着站牌说干吗？', '怕你一看我，我又改成明天见了。'],
      [1461, 3499, 6552],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我练了一个礼拜。现在能说了吗？', '能。', '我喜欢你。你慢慢想，不急着答。', '那我想完了。我也喜欢你。'],
      [3210, 4085, 8130, 11400],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我有点喜欢你。', '一点点？', '昨天一点点，今天又多了一大截。', '那明天再问你一次。'],
      [1736, 2901, 6377, 8112],
    ),
  },
  {
    // 4-10
    PlayerRole.girlfriend: RoadTalk(
      ['往我这边靠一点。', '再靠就出画了。', '我看过取景框了，你放心。'],
      [1954, 3733, 6168],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['镜头怎么又擦了一遍？', '我手没地方放，有点紧张。'],
      [2099, 4464],
    ),
    PlayerRole.lumei: RoadTalk(
      ['以后每年都来这儿拍一张吧。', '好。明年，咱俩还穿这件外套。'],
      [2308, 5880],
    ),
  },
  {
    // 4-11
    PlayerRole.girlfriend: RoadTalk(
      ['我到家了。', '好。', '你怎么还没挂？', '你先把手摊开，我发个东西给你看。'],
      [1529, 2259, 3861, 6960],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我再拍一张清楚的？', '不用。刚才那张，手抖得一模一样。'],
      [1714, 5784],
    ),
    PlayerRole.lumei: RoadTalk(['你看，路灯都弯了。', '那拍照的时候，咱俩谁在晃呀？'], [2133, 4608]),
  },
  {
    // 5-01
    PlayerRole.girlfriend: RoadTalk(
      ['早啊。你这是刚醒，还是没睡？', '我刚醒。你呢，又值了一宿？'],
      [3792, 7104],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你怎么知道我下班了？', '平时这会儿，你都给我打个哈欠。'],
      [1995, 4992],
    ),
    PlayerRole.lumei: RoadTalk(['还没睡呀？', '刚要睡。想先跟你说句早安。'], [1340, 4128]),
  },
  {
    // 5-02
    PlayerRole.girlfriend: RoadTalk(
      ['想吃什么？我先替你排队。', '你今天不用赶车？', '班换好了。你慢慢过来。'],
      [3000, 4881, 7560],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这班船，比上次早十分钟。', '正好。咱们能坐下来吃了。'],
      [2805, 6024],
    ),
    PlayerRole.lumei: RoadTalk(['这一船的人，全在睡觉。', '那你小点声。我也小点声。'], [2178, 5016]),
  },
  {
    // 5-03
    PlayerRole.girlfriend: RoadTalk(
      ['坐着，别踩地上。', '你蹲那儿干吗？', '我挡着点。你把湿袜子换了。'],
      [2201, 3735, 6936],
    ),
    PlayerRole.boyfriend: RoadTalk(['先喝口热的。', '你手冻成这样，杯子给你捂着。'], [1381, 4128]),
    PlayerRole.lumei: RoadTalk(['我给你表演一个踩水。', '别呀，我就带了一双干的！'], [1800, 4176]),
  },
  {
    // 5-04
    PlayerRole.girlfriend: RoadTalk(
      ['桌子靠窗放，好不好？', '嗯。吃早饭的时候，能晒着太阳。'],
      [2279, 6144],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['借你筷子一用。', '你拿它量什么呢？', '看看靠窗那块，放不放得下吃饭的桌子。'],
      [1470, 3285, 6720],
    ),
    PlayerRole.lumei: RoadTalk(['这张小桌子，是不是歪了？', '你歪着脑袋看，就正啦。'], [2299, 4416]),
  },
  {
    // 5-05
    PlayerRole.girlfriend: RoadTalk(
      ['我刚才是不是问得太早了？', '没有。我在想家里放不放得下。'],
      [2549, 5592],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你刚才，怎么不说话了？', '我在数，过年来几个人。'],
      [2373, 4560],
    ),
    PlayerRole.lumei: RoadTalk(['这么大张桌子，坐得满吗？', '连你那三个朋友，正好坐满。'], [2286, 5016]),
  },
  {
    // 5-06
    PlayerRole.girlfriend: RoadTalk(
      ['醒了？', '你怎么在外面？', '电话响了。你睡得熟，我就出来接了。'],
      [990, 2618, 6360],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['脸上有道印儿。', '桌子上趴的。你在外头站多久了？', '没多久啊。', '鼻子都冻红了，还说没多久。'],
      [1631, 4896, 5874, 8376],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我刚才是不是打呼噜啦？', '我没听见。旁边那桌也说没有。', '你还问人家啦？', '小点声，他们还没走呢。'],
      [2088, 5544, 6770, 9192],
    ),
  },
  {
    // 5-07
    PlayerRole.girlfriend: RoadTalk(
      ['那只碗还在吗？', '上个月我去的时候还在。', '等下回咱们再去，我去跟老板讨个价。'],
      [2002, 4725, 7944],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这儿还剩两张，你想拍什么？', '下一张，你也进来，好不好？'],
      [2694, 5280],
    ),
    PlayerRole.lumei: RoadTalk(['你猜，咱俩认识多久了？', '等一下，我从第一张开始数。'], [2437, 4824]),
  },
  {
    // 5-08
    PlayerRole.girlfriend: RoadTalk(
      ['你坐我这边。', '这边看得见日出吗？', '看得见。靠窗会晃，我给你挡着点。'],
      [1635, 3735, 7488],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你要困了就靠我肩上。', '你先把哈欠打完，别憋着。'],
      [1925, 4488],
    ),
    PlayerRole.lumei: RoadTalk(
      ['等会儿太阳一出来，你就喊我啊。', '好。你听见了，要答应一声。'],
      [2445, 5736],
    ),
  },
  {
    // 5-09
    PlayerRole.girlfriend: RoadTalk(['咱们几点来的？', '天还黑着呢。你睡得挺香。'], [1498, 4464]),
    PlayerRole.boyfriend: RoadTalk(['太阳都这么高了啊。', '嗯。要不，再等个日落？'], [1819, 5136]),
    PlayerRole.lumei: RoadTalk(['我做了个梦，梦见日出啦。', '哎，早知道就叫你拍张照了。'], [2261, 4872]),
  },
  {
    // 5-10
    PlayerRole.girlfriend: RoadTalk(
      ['这段怎么只有声音啊？', '揣口袋的时候，忘按停了。', '发我吧。别剪。'],
      [2182, 5160, 7392],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这张拍得真好。什么时候拍的？', '你说再睡五分钟的时候。'],
      [3029, 5136],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你想看海，还是先看你自己？', '看海。哎，怎么下一张又是我呀？'],
      [2878, 6024],
    ),
  },
  {
    // 5-11
    PlayerRole.girlfriend: RoadTalk(
      ['洗完了我去拿？', '一起去吧。', '也好。这回你挑，我不偷看。'],
      [1780, 3183, 6528],
    ),
    PlayerRole.boyfriend: RoadTalk(['喝什么？我顺路买。', '跟你一样。冰少一点。'], [2659, 4896]),
    PlayerRole.lumei: RoadTalk(
      ['这卷拍完了，下一卷呢？', '先留一张，拍你拿到照片的样子。'],
      [2309, 5376],
    ),
  },
  {
    // 6-01
    PlayerRole.girlfriend: RoadTalk(
      ['我点了少冰的，你尝一口。', '怎么有两根吸管？', '怕你又说只尝一口。'],
      [2762, 4549, 6432],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['以前等我的时候，你都干什么？', '数门铃。第八声才等到你。'],
      [2449, 5640],
    ),
    PlayerRole.lumei: RoadTalk(
      ['以前你怎么一进门就能找到我呀？', '因为你每次都坐在靠门那张椅子上。'],
      [2765, 6360],
    ),
  },
  {
    // 6-02
    PlayerRole.girlfriend: RoadTalk(
      ['你还记得当时老板说什么吗？', '他说，看镜头。', '咱俩谁也没听。'],
      [3110, 5122, 6720],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['那天拍照，我记得你站在右边。', '对。伞就搁在我右手边。'],
      [2769, 5808],
    ),
    PlayerRole.lumei: RoadTalk(
      ['上回拍照，你穿的什么颜色呀？', '想不起来啦。伞是黄的，这个我记得。'],
      [2489, 6528],
    ),
  },
  {
    // 6-03
    PlayerRole.girlfriend: RoadTalk(
      ['以前这条围巾，你补过几回？', '两回。你每次都说，凑合戴吧。'],
      [2809, 6120],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['上回你教我打的那个结，我忘了。', '还好上回录了视频。你翻翻。'],
      [2908, 6360],
    ),
    PlayerRole.lumei: RoadTalk(['还记得那天找针吗？', '找了半天，最后在你袖口上。'], [2121, 4512]),
  },
  {
    // 6-04
    PlayerRole.girlfriend: RoadTalk(
      ['你再看一眼背面。', '这两个小字是你写的？', '嗯。写完就塞回去了，没敢递给你。'],
      [2032, 4416, 8280],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['十点十八。那个数是你写的？', '是呀。我怕光记着聊天，忘了时间。'],
      [3147, 7560],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你把票折这么小，干什么呀？', '口袋就这么大呀。再大，装不下了。'],
      [2254, 6096],
    ),
  },
  {
    // 6-05
    PlayerRole.girlfriend: RoadTalk(
      ['你先别说没关系。', '……我没打算说。', '嗯。你说吧。我听着。'],
      [1950, 3596, 6864],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我想说没事，可我等了好久。', '对不起。我该早点告诉你。'],
      [3611, 6816],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我以为，你已经回去了。', '想回去的。走到门口，又坐下了。'],
      [2481, 5760],
    ),
  },
  {
    // 6-06
    PlayerRole.girlfriend: RoadTalk(
      ['老板还在吗？', '在，叫我回去看底片。', '我七点二十到。麻烦他多等五分钟，行吗？'],
      [1637, 3954, 8088],
    ),
    PlayerRole.boyfriend: RoadTalk(['你不用出来接我。', '好。我就在店里，等你过来。'], [1739, 4776]),
    PlayerRole.lumei: RoadTalk(['别一边跑一边打字啦。', '好。我到路口再打给你。'], [1829, 4632]),
  },
  {
    // 6-07
    PlayerRole.girlfriend: RoadTalk(
      ['你那天是不是差点摔了？', '鞋底有点滑。你别往后翻了，挺狼狈的。'],
      [2671, 7008],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你还记得那阵风吗？', '记得。吹得我眼睛都睁不开。'],
      [1515, 4896],
    ),
    PlayerRole.lumei: RoadTalk(['照片上，我是不是又闭着眼睛？', '没有。你在看我呢。'], [3191, 5112]),
  },
  {
    // 6-08
    PlayerRole.girlfriend: RoadTalk(
      ['你看最左边那个小孩。', '他怎么捂着眼睛啊？', '那把伞一翻，我以为要把他给刮跑了。'],
      [2232, 4130, 7296],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你那天笑什么？', '你不是说新买的伞能扛八级风吗？', '我回去就把好评删了。'],
      [1395, 4480, 6024],
    ),
    PlayerRole.lumei: RoadTalk(['你那天怎么跑出画面了呀？', '我怕伞骨碰着你的耳朵。'], [2296, 4416]),
  },
  {
    // 6-09
    PlayerRole.girlfriend: RoadTalk(
      ['看见我了吗？', '看见了。', '等车过完。今天我等你，差不了这十秒。'],
      [1509, 2668, 7104],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你在门里等一下。', '你拿的什么呀？', '我把垫子铺开，台阶有点滑。'],
      [1473, 3098, 5400],
    ),
    PlayerRole.lumei: RoadTalk(['我在玻璃门这儿！', '知道啦。你都快把脸贴上去了。'], [1238, 4272]),
  },
  {
    // 6-10
    PlayerRole.girlfriend: RoadTalk(
      ['我下班要是赶不上，换衣服前先跟你说。', '你要是说晚半小时，我还能去吃碗面。', '你没吃饭？'],
      [3674, 7214, 8256],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我刚才有点生气，所以没回你。', '我知道。你平时不打句号。'],
      [3900, 7200],
    ),
    PlayerRole.lumei: RoadTalk(
      ['给你带了个烤红薯。', '我今天有点不开心。', '那就先搁着。你说，我把手擦干净。'],
      [2065, 4170, 8208],
    ),
  },
  {
    // 6-11
    PlayerRole.girlfriend: RoadTalk(
      ['等一下，能把快门借我吗？', '你来按？', '这次等你笑了，我再按。'],
      [2847, 3867, 6000],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我有件事一直没告诉你。', '什么事？', '今天是我跟老板说，多留一把椅子的。'],
      [2285, 3540, 6408],
    ),
    PlayerRole.lumei: RoadTalk(
      ['靠过来点，我耳朵要放不下啦。', '你把那只耳朵搭我头上吧。', '那你不许挠我。'],
      [3350, 5805, 7272],
    ),
  },
];
