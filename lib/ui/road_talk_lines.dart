part of 'road_talk.dart';

// 每段录音的换人时间与结束时间，单位为毫秒。
const _exchanges = <Map<PlayerRole, RoadTalk>>[
  {
    // 1-01
    PlayerRole.girlfriend: RoadTalk(
      ['听得见吗？店里这首。', '听得见。你还跟着哼呢。'],
      [2721, 5352],
    ),
    PlayerRole.boyfriend: RoadTalk(['喂，我到店门口了。', '等我一下，别挂啊。'], [2148, 3936]),
    PlayerRole.lumei: RoadTalk(['我刚发了张照片，收到没？', '收到了，手指头挡了一半。'], [2428, 4800]),
  },
  {
    // 1-02
    PlayerRole.girlfriend: RoadTalk(
      ['地方你挑，我好找。', '那就街角那家，有两扇玻璃门。'],
      [1973, 4944],
    ),
    PlayerRole.boyfriend: RoadTalk(['明天我穿白衬衫。', '这么巧？那我换一件。'], [1639, 4296]),
    PlayerRole.lumei: RoadTalk(['明天见了面，我先说什么呀？', '就说，哎，你总算来啦。'], [2319, 4944]),
  },
  {
    // 1-03
    PlayerRole.girlfriend: RoadTalk(['我好像看见你了。', '那我举一下手。现在呢？'], [1648, 4224]),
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
      ['字写小点儿，纸快不够了。', '那我写你手上行不行？'],
      [2624, 4584],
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
    PlayerRole.girlfriend: RoadTalk(['走过桥就各回各家啊。', '嗯。咱俩走慢点儿。'], [2273, 4512]),
    PlayerRole.boyfriend: RoadTalk(['你怎么还不走啊？', '我等你拐过去再走。'], [1649, 3000]),
    PlayerRole.lumei: RoadTalk(['你干嘛跟我学？', '你先挥手的呀，我得挥回去。'], [1383, 3960]),
  },
  {
    // 1-08
    PlayerRole.girlfriend: RoadTalk(['再挨近一点。', '再近，你就踩着我了。'], [1318, 3384]),
    PlayerRole.boyfriend: RoadTalk(['来得及，数到十呢。', '你把镜头盖拿下来呀！'], [2155, 4008]),
    PlayerRole.lumei: RoadTalk(['我站这儿，拍得到吗？', '你往下蹲一点，耳朵出去了。'], [1861, 4368]),
  },
  {
    // 1-09
    PlayerRole.girlfriend: RoadTalk(['这张我眼睛都没睁开。', '可那天你就这么笑的。'], [2098, 4080]),
    PlayerRole.boyfriend: RoadTalk(['这张能给我吗？', '好。我再去洗一张。'], [1421, 3816]),
    PlayerRole.lumei: RoadTalk(['咱俩怎么都闭着眼睛呀？', '因为你说，谁先睁眼谁请客。'], [1887, 5160]),
  },
  {
    // 1-10
    PlayerRole.girlfriend: RoadTalk(
      ['我说下次，你还真翻日历啊？', '嗯。周五晚上你有空吗？'],
      [2738, 5616],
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
      ['你那句快到了，我听了三遍。', '后面是不是还有报站声？'],
      [2728, 4632],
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
      ['你画的箭头怎么是弯的？', '那儿有个卖烤红薯的，绕一下。'],
      [3407, 6168],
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
      ['不用来接，我认得路。', '好。那我在这儿偶遇你。'],
      [2214, 4728],
    ),
    PlayerRole.boyfriend: RoadTalk(['照片收到了吗？', '收到了。你往左挪两步。'], [1249, 4200]),
    PlayerRole.lumei: RoadTalk(['我到啦，你在哪儿呀？', '你听，我敲两下站牌。'], [1632, 3864]),
  },
  {
    // 2-08
    PlayerRole.girlfriend: RoadTalk(
      ['你刚到，咖啡就喝完了？', '还有一口。凉了。', '等多久了？', '够我把你那段语音，听两遍。'],
      [2377, 4578, 5870, 8280],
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
    PlayerRole.girlfriend: RoadTalk(['只剩半个钟头了。', '那去吃碗面吧。就在对面。'], [1851, 4680]),
    PlayerRole.boyfriend: RoadTalk(
      ['晚一班，我能多待多久？', '我查查。你先坐下歇会儿。'],
      [2259, 5568],
    ),
    PlayerRole.lumei: RoadTalk(['想吃什么？咱们时间还够。', '那我要那种，得现包的饺子。'], [3142, 5520]),
  },
  {
    // 2-10
    PlayerRole.girlfriend: RoadTalk(
      ['你上回到家，都过十二点了？', '怕吵醒你，就没打电话。'],
      [2719, 5136],
    ),
    PlayerRole.boyfriend: RoadTalk(['你怎么还没睡呀？', '等你说一声到了。说了就睡。'], [1894, 4680]),
    PlayerRole.lumei: RoadTalk(['到家给我发个点就行。', '好。我要是发两个呢？'], [1929, 4440]),
  },
  {
    // 2-11
    PlayerRole.girlfriend: RoadTalk(['下周还来吗？', '来。咱俩一人跑一趟。'], [1499, 4152]),
    PlayerRole.boyfriend: RoadTalk(['下次别说顺路了。', '好。那我就说，我想见你了。'], [1509, 4968]),
    PlayerRole.lumei: RoadTalk(['周六还坐靠窗那边吗？', '嗯。这回给你留个座。'], [2059, 4512]),
  },
  {
    // 3-01
    PlayerRole.girlfriend: RoadTalk(
      ['我说不用接，你听见没有呀？', '听见了。你还问了两遍我在哪儿。'],
      [2741, 6144],
    ),
    PlayerRole.boyfriend: RoadTalk(['出站了没？', '等一下，我把耳机摘了。'], [1199, 3072]),
    PlayerRole.lumei: RoadTalk(
      ['你怎么知道我坐哪趟车？', '你拍窗外的时候，车票也拍进去了。'],
      [2094, 5424],
    ),
  },
  {
    // 3-02
    PlayerRole.girlfriend: RoadTalk(
      ['你那边，椅子什么颜色？', '红的。你别告诉我还有一座喷泉。'],
      [2334, 5832],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['咱俩拍的真是同一个地方吗？', '你那张有太阳，我这边全是阴影。'],
      [2499, 5592],
    ),
    PlayerRole.lumei: RoadTalk(['看见我冲你招手没？', '没。倒是有个小朋友在跟我招手。'], [1852, 4920]),
  },
  {
    // 3-03
    PlayerRole.girlfriend: RoadTalk(
      ['别过来了，我快走到了。', '等会儿，你走的是哪一头？'],
      [2451, 4560],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['我下楼梯了，你呢？', '我也下来了。哎，咱俩先停一下。'],
      [1199, 4752],
    ),
    PlayerRole.lumei: RoadTalk(
      ['箱子在这儿，怎么就我一个影子？', '你把电话举高点，我喊一声。'],
      [2668, 5424],
    ),
  },
  {
    // 3-04
    PlayerRole.girlfriend: RoadTalk(
      ['我差点儿拉错人了。', '幸亏我先给你打了个电话。'],
      [1828, 4032],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['刚才有个人，背影特像你。', '扎着头发吗？我今天披着呢。'],
      [2248, 5352],
    ),
    PlayerRole.lumei: RoadTalk(['听见你喊我了，在哪儿？', '嘘，我刚才认错人了。'], [2315, 4392]),
  },
  {
    // 3-05
    PlayerRole.girlfriend: RoadTalk(
      ['我坐下了。你慢慢说。', '好。咱们先找个都看得见的东西。'],
      [2769, 6144],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你看得见卖水的机器吗？', '看得见。最底下一排是不是空的？'],
      [2989, 6600],
    ),
    PlayerRole.lumei: RoadTalk(['我旁边有台卖水的，嗡嗡响。', '嗯，电话里我都听得见。'], [2709, 4944]),
  },
  {
    // 3-06
    PlayerRole.girlfriend: RoadTalk(['等等，广播太响了。', '没事，我等它说完。'], [2210, 4128]),
    PlayerRole.boyfriend: RoadTalk(['喂？你还在听吗？', '在。你别挂，我换个耳朵。'], [2419, 5424]),
    PlayerRole.lumei: RoadTalk(['刚才你说，什么包子？', '我说，别一个人提箱子。'], [2325, 4800]),
  },
  {
    // 3-07
    PlayerRole.girlfriend: RoadTalk(['你等一下，我刚才说错了。', '嗯。我听着呢。'], [2798, 5040]),
    PlayerRole.boyfriend: RoadTalk(['我刚说回去，你走了吗？', '没走。我还在听呢。'], [2520, 5016]),
    PlayerRole.lumei: RoadTalk(
      ['你真想让我回去呀？', '我说回去的时候，声音有点小，对吧？'],
      [1846, 4464],
    ),
  },
  {
    // 3-08
    PlayerRole.girlfriend: RoadTalk(
      ['你是不是哭了？', '就一点点。现在好了。', '我不挂，行吗？', '嗯。让我听着你走路。'],
      [1713, 4830, 6662, 9336],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['今天，能不能让我歇一会儿？', '坐下吧。我来找你。', '你能跟我说会儿话吗？', '嗯。想听什么？'],
      [2876, 5572, 7117, 9432],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我不想找路了。', '好。那咱们说会儿话吧。', '我今天，一点儿也不好。', '那就从早上开始说。'],
      [1417, 4199, 6355, 8208],
    ),
  },
  {
    // 3-09
    PlayerRole.girlfriend: RoadTalk(
      ['你回去还有车吗？', '有啊。就是得多陪你坐一会儿。'],
      [1918, 5808],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你把时刻表往上翻一点。', '看见了吧？还有一班，赶得上。'],
      [1929, 5496],
    ),
    PlayerRole.lumei: RoadTalk(['别掰手指头啦，来得及。', '我算的是，还能一起待多久。'], [2370, 4920]),
  },
  {
    // 3-10
    PlayerRole.girlfriend: RoadTalk(
      ['喂，你听见没有？两声。', '嗯。现在把电话放下，转过来。'],
      [3146, 6432],
    ),
    PlayerRole.boyfriend: RoadTalk(['箱子给我吧。', '这回听清了。比电话里清楚。'], [1567, 4608]),
    PlayerRole.lumei: RoadTalk(['哎？我听见两个你。', '你挑一个吧。身后这个能帮你提包。'], [2150, 5856]),
  },
  {
    // 3-11
    PlayerRole.girlfriend: RoadTalk(
      ['下回，你还来接我吗？', '来。你从哪扇门出来，我记下。'],
      [2251, 5448],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这次怎么不说不用来了？', '上次见到你，我高兴了一路。'],
      [2380, 5328],
    ),
    PlayerRole.lumei: RoadTalk(
      ['这回咱们说好，在南门碰头。', '好。我把南门两个字写手心里。'],
      [2494, 5760],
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
    PlayerRole.girlfriend: RoadTalk(['你走里面吧，这儿有台阶。', '好。借你一只手。'], [2496, 4704]),
    PlayerRole.boyfriend: RoadTalk(['刚才差点没站稳。', '那你还把手藏兜里？'], [1577, 3240]),
    PlayerRole.lumei: RoadTalk(['这一步有点高，慢一点啊。', '你站下面，万一我踩空了呢？'], [2568, 5856]),
  },
  {
    // 4-03
    PlayerRole.girlfriend: RoadTalk(
      ['你那盆葱，活了多久？', '从周三，一直到周五晚上。'],
      [2291, 4800],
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
    PlayerRole.girlfriend: RoadTalk(['你数慢点，我还没想好。', '好。一。够慢吗？'], [2472, 5088]),
    PlayerRole.boyfriend: RoadTalk(
      ['你刚才想说什么呀？', '你先别看我。一看我就忘词。'],
      [1901, 4560],
    ),
    PlayerRole.lumei: RoadTalk(['你数到三，我就说。', '那我得把一，念得长一点。'], [1907, 4272]),
  },
  {
    // 4-06
    PlayerRole.girlfriend: RoadTalk(
      ['刚才那声，吓我一跳。', '我也是。咱俩手都攥紧了。'],
      [2294, 5232],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['这次换我问吧。明天晚上呢？', '几点？你还没说几点。'],
      [2912, 5784],
    ),
    PlayerRole.lumei: RoadTalk(['刚才数到哪儿啦？', '二。你把我的手捏了两下。'], [1380, 4104]),
  },
  {
    // 4-07
    PlayerRole.girlfriend: RoadTalk(
      ['我还没说去哪儿呢。', '你说哪儿都行。哎，我是不是答太快了？'],
      [1671, 5736],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['刚才咱俩想的是一件事吗？', '嗯。我也想明天见你。'],
      [2009, 4680],
    ),
    PlayerRole.lumei: RoadTalk(['水里那颗星星怎么跑了？', '飞机呀。你抬头，还能追上。'], [2191, 5328]),
  },
  {
    // 4-08
    PlayerRole.girlfriend: RoadTalk(['你不是说你不冷吗？', '坐下来才觉得有点儿。'], [1769, 3480]),
    PlayerRole.boyfriend: RoadTalk(
      ['你那边够盖吗？', '够。就是胳膊得往你这边靠点儿。'],
      [1464, 4416],
    ),
    PlayerRole.lumei: RoadTalk(['我把拉链拉上试试？', '别，我另一只手还在外头呢。'], [1716, 4512]),
  },
  {
    // 4-09
    PlayerRole.girlfriend: RoadTalk(
      ['我以为，一直就我一个人喜欢你。', '我也是。所以才多绕了两圈。', '我还以为你不认路呢。', '这条路啊？我走过好多回了。'],
      [3226, 6600, 8490, 11760],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你刚才那句，我能再听一遍吗？', '我说，我也喜欢你。听清啦？', '听清了。', '那你怎么还让我说呀？'],
      [2631, 6095, 6961, 8784],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你怎么把脸藏起来了？', '我在笑啊。等我笑完了再出来。', '那我也躲一会儿。', '你也在笑啊？'],
      [2128, 4944, 6305, 7248],
    ),
  },
  {
    // 4-10
    PlayerRole.girlfriend: RoadTalk(
      ['今天几号？我想记一下。', '照片上有。明年咱们还站这儿。'],
      [2909, 5976],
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
      ['照片好像有点糊。', '别删。你看，咱俩的手还牵着呢。'],
      [1952, 5688],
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
      ['天快亮了，你看窗外。', '我拉开窗帘了。你那边更红一点。'],
      [2309, 5664],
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
      ['你怎么还带着袜子啊？', '上回你站一路，鞋里一直响。'],
      [2053, 4968],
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
      ['给你画扇窗。还缺点什么？', '一张桌子啊。得放得下两碗粥。'],
      [2809, 6312],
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
      ['我睡了多久？怎么不叫我？', '你手还握着勺子呢，没舍得叫。', '那你在门口干什么？', '你说过，睡着了怕人看。'],
      [3540, 6619, 8554, 11064],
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
      ['这一张，我头发好乱。', '你刚睡醒。我记得那天风特别大。'],
      [2209, 5880],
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
      ['眼睛都睁不开了，靠一会儿吧。', '那你别动，我就靠五分钟。'],
      [2719, 5088],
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
      ['你叫过我吗？我怎么不记得。', '你还跟我讨价还价呢。'],
      [3056, 5112],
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
      ['周五六点半，还是老地方？', '好。我下班就过去。'],
      [2532, 4752],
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
      ['还记得咱俩头一回来这家店吗？', '记得。门铃一响，你就回头。'],
      [3156, 6504],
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
      ['你还记得，拍完咱俩说什么了吗？', '记得。你说，这次肯定拍全了。'],
      [2794, 6384],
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
      ['这张票，你一直留着啊？', '嗯。翻到背面，看看几点。'],
      [2281, 5280],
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
      ['我还在。就是有点儿生气。', '是我不好，让你等了这么久。'],
      [3467, 6072],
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
      ['你到哪儿了？说真的。', '还在等红灯。过了街就给你打。'],
      [2580, 5784],
    ),
    PlayerRole.boyfriend: RoadTalk(['你不用出来接我。', '好。我就在店里，等你过来。'], [1739, 4776]),
    PlayerRole.lumei: RoadTalk(['别一边跑一边打字啦。', '好。我到路口再打给你。'], [1829, 4632]),
  },
  {
    // 6-07
    PlayerRole.girlfriend: RoadTalk(
      ['找到你了。第二张，咱俩都在。', '是吗？那张给我留着。'],
      [3614, 6144],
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
      ['我一直以为是我把你挤出去了。', '哪儿啊，我追伞去了。'],
      [2859, 4704],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['你退那一步，是为了给我挡雨啊？', '嗯。总不能两个人都淋着吧。'],
      [2529, 5760],
    ),
    PlayerRole.lumei: RoadTalk(['你那天怎么跑出画面了呀？', '我怕伞骨碰着你的耳朵。'], [2296, 4416]),
  },
  {
    // 6-09
    PlayerRole.girlfriend: RoadTalk(['看见我了吗？', '看见了。绿灯亮了，快过来。'], [1378, 4992]),
    PlayerRole.boyfriend: RoadTalk(['我看见你的伞了。', '嗯。我也看见你了。'], [1455, 3840]),
    PlayerRole.lumei: RoadTalk(['我在玻璃门这儿！', '知道啦。你都快把脸贴上去了。'], [1238, 4272]),
  },
  {
    // 6-10
    PlayerRole.girlfriend: RoadTalk(
      ['下回就发一句，晚点到，行吗？', '好。再忙，也不让你干等。'],
      [3242, 6336],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['对不起，今天让你等急了。', '说真的，我以为你不来了。'],
      [2890, 5448],
    ),
    PlayerRole.lumei: RoadTalk(
      ['我看了好多次手机。', '对不起。下次换班前，我先给你打电话。'],
      [1831, 6432],
    ),
  },
  {
    // 6-11
    PlayerRole.girlfriend: RoadTalk(
      ['还拍一张吗？这张你没看镜头。', '不用了。这张我在看你。', '那你在笑什么？', '你终于坐下了。'],
      [3520, 6426, 8021, 9576],
    ),
    PlayerRole.boyfriend: RoadTalk(
      ['椅子往我这边挪一点吧。', '已经挨着了。再挪就得坐一把了。', '行。就这一把吧。', '好。包给我，放我这边。'],
      [1891, 5267, 7523, 10728],
    ),
    PlayerRole.lumei: RoadTalk(
      ['你笑什么呀？', '这回，咱俩都没闭眼睛。', '还是拍糊了。', '没事。跟第一张正好是一对。'],
      [1181, 3737, 5262, 9024],
    ),
  },
];
