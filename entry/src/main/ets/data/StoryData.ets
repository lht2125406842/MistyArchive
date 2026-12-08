import { ClueItem, SceneNode, EventNode, HypothesisItem, SuspectItem, EndingItem, Phase } from '../model/GameModels';

/**
 * 剧情数据层：场景 / 事件 / 线索 / 假设 / 嫌疑人 / 结局
 * 全部以常量数组描述，与逻辑引擎分离，便于后续增减剧情而不改动引擎代码。
 */

export const CASE_ID: string = 'misty-archive-001';
export const CASE_TITLE: string = '迷雾档案：淮上杂记失踪案';
export const MAX_ACTION_POINTS: number = 12;

/** 场景：四个可探索场景 + 一个推理台场景 */
export const SCENES: SceneNode[] = [
  {
    id: 'scene_lib',
    name: '图书馆·古籍室',
    subtitle: '案发第一现场',
    ambient: '顶灯只亮了一半，樟木柜的味道压在空气里。'
  },
  {
    id: 'scene_lab',
    name: '实验楼·三层连廊',
    subtitle: 'B 区储物柜所在',
    ambient: '连廊灯管嗡嗡作响，尽头堆着待报废的旧设备。'
  },
  {
    id: 'scene_dorm',
    name: '宿舍楼·花坛',
    subtitle: '通往实验楼的必经之路',
    ambient: '矮冬青被踩塌了一小块，泥还是湿的。'
  },
  {
    id: 'scene_canteen',
    name: '老食堂·储物间',
    subtitle: '周敬之的休息处',
    ambient: '后厨的抽油烟机停了，只剩墙角一台旧风扇。'
  },
  {
    id: 'scene_archive',
    name: '校史馆·档案室',
    subtitle: '推理与结案',
    ambient: '长桌上摊着线索板，图钉把时间线钉成了网。'
  }
];

/** 六条线索 */
export const CLUES: ClueItem[] = [
  {
    id: 'C1',
    name: '监控盲区时间表',
    sceneId: 'scene_lib',
    summary: '22:03—22:12 东侧走廊摄像头断电，与门禁系统重启时间完全重合。',
    detail: '设备日志显示：11 月 21 日 22:03，古籍室东侧走廊摄像头因「供电异常」掉线，22:12 恢复。' +
      '同一时段，门禁主机发生一次重启。异常时间窗只有九分钟，却刚好覆盖手稿从柜中取出所需的全部时间。'
  },
  {
    id: 'C2',
    name: '门禁刷卡记录',
    sceneId: 'scene_lib',
    summary: '周敬之 22:05 刷卡离馆，但同一张卡 22:38 又在实验楼连廊门禁出现。',
    detail: '门禁系统导出记录：卡号 0931（周敬之）11-21 22:05 离开图书馆，22:38 进入实验楼三层连廊。' +
      '一个人不可能在三十三分钟内先回宿舍再出现在实验楼，除非 22:05 那次刷卡的并不是他本人。'
  },
  {
    id: 'C3',
    name: '花坛鞋印',
    sceneId: 'scene_dorm',
    summary: '花坛泥土里留有 43 码皮鞋后跟印，鞋底带一枚修补钉痕。',
    detail: '鞋印深约一厘米，后跟左侧有一处不规则凹陷——与修补过的鞋钉形状一致。' +
      '周敬之那双旧皮鞋后跟正好补过一枚钉子，走路时右脚的落地角度也和印痕受力方向吻合。'
  },
  {
    id: 'C4',
    name: '储物柜租用登记',
    sceneId: 'scene_lab',
    summary: '连廊 B-17 储物柜租用人：周敬之，租期 11-20 至 11-27。',
    detail: '连廊储物柜由后勤统一管理，租用需登记姓名与工号。登记表上 11-20 那一行写着「周敬之，B-17，至 11-27」，' +
      '签字笔迹与借阅登记簿上的签名一致。也就是说，案发前一周他就准备好了转移的落点。'
  },
  {
    id: 'C5',
    name: '拼合的催款纸条',
    sceneId: 'scene_dorm',
    summary: '垃圾桶里拼出的纸条：本月不还清，就去学校把话说清楚。',
    detail: '碎纸被撕成六片，拼起来只有一行字：「本月不还清，22 号我就去学校把话说清楚。」' +
      '落款处没有署名，只按了一个红色指印。纸条背面印着「汇古斋」的浅色水印。'
  },
  {
    id: 'C6',
    name: '收购商名片',
    sceneId: 'scene_canteen',
    summary: '「汇古斋」李某名片，背面手写：民国手稿 押三万，11-21 已结。',
    detail: '名片正面印着「汇古斋 古籍字画 李某某」，背面是圆珠笔字迹：「民国手稿 押三万，11-21 已结」。' +
      '名片夹在储物间抽屉最下层，压在一叠药费单据下面。'
  }
];

/** 三段推理假设 */
export const HYPOTHESES: HypothesisItem[] = [
  {
    id: 'H1',
    title: '假设一：时间线是伪造的',
    summary: '用监控与门禁两条记录互相校验，证明离馆时间不成立。',
    requireClues: ['C1', 'C2'],
    conclusion: '22:05 的离馆记录发生在系统重启窗口内，不能作为不在场证明；持卡人 22:38 仍在校内。',
    failHint: '仅凭口供无法否定离馆时间，需要设备侧的两条独立记录互相印证。'
  },
  {
    id: 'H2',
    title: '假设二：转移路径可以复原',
    summary: '把鞋印与储物柜登记串起来，还原手稿离开现场后的去向。',
    requireClues: ['C3', 'C4'],
    conclusion: '手稿沿花坛小路被搬到实验楼连廊，落点是案发前一周就租好的 B-17 储物柜。',
    failHint: '没有落点登记，路径推断只是猜测，无法指向具体位置。'
  },
  {
    id: 'H3',
    title: '假设三：动机链条能够闭合',
    summary: '催款压力与交易凭据同时存在，才能说明为什么是「押」而不是「偷」。',
    requireClues: ['C5', 'C6'],
    conclusion: '催款纸条与收购商名片构成同一条债务链：11-21 手稿以三万元抵押成交。',
    failHint: '只有威胁、没有交易凭据，动机仍然悬空。'
  }
];

/** 嫌疑人 */
export const SUSPECTS: SuspectItem[] = [
  {
    id: 'S_ZHOU',
    name: '周敬之',
    role: '古籍室值班管理员（工龄十七年）',
    profile: '唯一持钥匙的人，11-20 登记取出《淮上杂记》，还书栏至今空白。'
  },
  {
    id: 'S_LIN',
    name: '林小满',
    role: '古籍室数字化实习生',
    profile: '熟悉设备与监控盲区，正在准备古籍数字化比赛作品，最近频繁加班到闭馆。'
  },
  {
    id: 'S_CHEN',
    name: '陈亦舟',
    role: '前志愿讲解员（同班同学）',
    profile: '上学年评优落选后退出讲解队，多次在群里抱怨「馆里的东西本来就是摆设」。'
  }
];

/** 两个结局 */
export const ENDINGS: EndingItem[] = [
  {
    id: 'E_TRUE',
    title: '结局 A · 迟到的证词',
    kind: 'true',
    narrative: '三条假设全部成立后，你把线索板摊在王馆长面前：断电九分钟、替刷的门禁卡、花坛里的钉痕鞋印、' +
      '提前一周租下的储物柜，以及那张写着「押三万」的名片。周敬之没有再辩解，只说了一句「我爱人下个月要交手术费」。' +
      '手稿在 B-17 储物柜里被完整取回，收购商那边的交易被及时叫停。校史馆的展柜重新亮起灯，你在讲解词的最后加了一行小字：' +
      '「本件曾失踪七日。」',
    tip: '你以完整证据链完成了指认，属于真结局。'
  },
  {
    id: 'E_FALSE',
    title: '结局 B · 替罪的影子',
    kind: 'false',
    narrative: '你在证据尚不完整时给出了结论。林小满因为在场时间对不上、又熟悉监控盲区，被推到了最前面。' +
      '她在谈话记录上签了字，实习鉴定被撤回，数字化比赛的名额换成了别人。' +
      '半年后，后勤清理连廊旧柜，B-17 里还剩一层樟木屑和一张写着「押三万」的名片——那时你已经毕业，' +
      '档案里留下的那一页，成了你自己也翻不过去的错。',
    tip: '证据链未闭合即下结论，属于误判结局。'
  }
];

/** 十四个事件节点 */
export const EVENTS: EventNode[] = [
  {
    id: 'e01',
    sceneId: 'scene_lib',
    title: '王馆长的请托',
    body: '王馆长把值班室的门掩上，压低声音：馆里那册民国捐赠的《淮上杂记》不见了，柜门没有被撬。' +
      '报警要走流程，他想先请你这个校史馆讲解员私下查一查。你只有十二次行动机会，走错一步，线索就会被抹平。',
    requirePhase: Phase.Intake,
    requireClues: [],
    requireEvents: [],
    requireFlags: [],
    cost: 0,
    grantClues: [],
    setFlags: ['case_open'],
    choices: [
      {
        id: 'c01a',
        text: '接受调查，先看登记簿',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'accepted',
        reply: '你答应了。王馆长把值班室钥匙推到你面前，「柜子的备用钥匙在我这儿，一把都没少。」'
      },
      {
        id: 'c01b',
        text: '先问清楚：最后一次见到手稿是什么时候',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'accepted',
        reply: '「11 月 20 号下午，周师傅登记取出去做除尘，说第二天还回来。」王馆长顿了顿，「第二天柜子就空了。」'
      }
    ]
  },
  {
    id: 'e02',
    sceneId: 'scene_lib',
    title: '借阅登记簿',
    body: '登记簿摊在值班台上，最近一页的字迹压得很重。11-20 那一行写着：周敬之，《淮上杂记》，取出除尘。' +
      '还书栏是空的，签名笔锋在最后一笔上洇开了一小团墨。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e01'],
    requireFlags: [],
    cost: 1,
    grantClues: [],
    setFlags: ['read_registry'],
    choices: [
      {
        id: 'c02a',
        text: '翻回前三个月，比对签名',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'signature_checked',
        reply: '前三个月的签名收笔都干净利落，只有这一页洇了墨——写字的人手在抖。'
      }
    ]
  },
  {
    id: 'e03',
    sceneId: 'scene_lib',
    title: '监控室的九分钟',
    body: '监控室的值班员打哈欠：「那天晚上系统自己重启了一次，东边走廊有九分钟没录上。」' +
      '你让他把设备日志调出来，屏幕上一行红色的「供电异常」正好落在 22:03。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e02'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C1'],
    setFlags: [],
    choices: [
      {
        id: 'c03a',
        text: '记录断电与重启的精确时间',
        effectClue: '',
        actionDelta: 0,
        setFlag: '',
        reply: '你抄下两个时间点：22:03 掉线，22:12 恢复。九分钟，足够搬走一册手稿。'
      }
    ]
  },
  {
    id: 'e04',
    sceneId: 'scene_lib',
    title: '门禁系统的导出记录',
    body: '门禁后台需要管理员账号才能导出。王馆长把账号写在便签上递给你，' +
      '表格刷出来时，你注意到 0931 这个卡号出现了两次。',
    requirePhase: Phase.Survey,
    requireClues: ['C1'],
    requireEvents: ['e03'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C2'],
    setFlags: [],
    choices: [
      {
        id: 'c04a',
        text: '把两次刷卡记录截图存档',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'gate_logged',
        reply: '22:05 离馆、22:38 进实验楼连廊——同一张卡，两个不可能同时成立的位置。'
      }
    ]
  },
  {
    id: 'e05',
    sceneId: 'scene_lab',
    title: '走访林小满',
    body: '林小满正在扫描仪前校色，听说手稿丢了，手一抖把一页影印件推歪了。' +
      '「我那天八点半就走了，值班表上有签到。」她没有抬头。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e01'],
    requireFlags: [],
    cost: 1,
    grantClues: [],
    setFlags: ['lin_met'],
    choices: [
      {
        id: 'c05a',
        text: '先聊扫描进度，不急着质疑',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'lin_trust',
        reply: '她放松了一点：「还差最后十二页。周师傅说除尘期间不让我碰原件，所以我只能扫影印件。」'
      },
      {
        id: 'c05b',
        text: '直接问她为什么熟悉监控盲区',
        effectClue: '',
        actionDelta: -1,
        setFlag: 'lin_alert',
        reply: '她把校色板扣在桌上：「因为我要躲着抽烟，行了吧。」接下来的话，她一句都不肯多说。'
      }
    ]
  },
  {
    id: 'e06',
    sceneId: 'scene_lab',
    title: 'B 区储物柜管理室',
    body: '连廊尽头的管理室堆着租用登记表。后勤师傅翻了半天，抽出 11 月那一册：' +
      '「B 区是长租柜，学生和职工都能租，一个月二十块。」',
    requirePhase: Phase.Survey,
    requireClues: ['C1'],
    requireEvents: ['e05'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C4'],
    setFlags: [],
    choices: [
      {
        id: 'c06a',
        text: '逐行核对 11-20 前后的租用记录',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'locker_checked',
        reply: '11-20 那天只新增了一条：B-17，周敬之，租期至 11-27。案发前一天。'
      }
    ]
  },
  {
    id: 'e07',
    sceneId: 'scene_lab',
    title: '连廊里的陈亦舟',
    body: '陈亦舟靠在连廊栏杆上玩手机，看见你就笑：「查案呢？我早说过那馆里没一个干净的。」' +
      '他说自己那天在宿舍打游戏，室友能作证——但你注意到他手里拎着的，是古籍室专用的无酸手套。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e05'],
    requireFlags: [],
    cost: 1,
    grantClues: [],
    setFlags: ['chen_met'],
    choices: [
      {
        id: 'c07a',
        text: '追问手套的来源',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'chen_glove',
        reply: '「上周讲解队清理库房，我顺手拿的，不行？」他把手套塞进兜里，转身走了。'
      },
      {
        id: 'c07b',
        text: '不纠缠，记下他的说辞',
        effectClue: '',
        actionDelta: 0,
        setFlag: '',
        reply: '你把他说的「宿舍打游戏」记进笔记——这条口供，之后再核。'
      }
    ]
  },
  {
    id: 'e08',
    sceneId: 'scene_dorm',
    title: '花坛边的鞋印',
    body: '花坛的矮冬青被踩塌了一小块，泥还是湿的。一枚皮鞋后跟印嵌在土里，' +
      '后跟左侧有一处不规则凹陷。从走向看，人是贴着墙根往实验楼方向去的。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e02'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C3'],
    setFlags: [],
    choices: [
      {
        id: 'c08a',
        text: '用手机拍下印痕并比对标尺',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'print_shot',
        reply: '鞋印长约三十厘米，后跟受力偏右——一个走路习惯把重心压在右脚的人。'
      }
    ]
  },
  {
    id: 'e09',
    sceneId: 'scene_dorm',
    title: '垃圾桶里的碎纸',
    body: '花坛边的垃圾桶里，最上面一层是六片被撕开的纸。碎口还能对上，' +
      '纸背有浅浅的水印，像是某家店铺的印制品。',
    requirePhase: Phase.Survey,
    requireClues: ['C3'],
    requireEvents: ['e08'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C5'],
    setFlags: [],
    choices: [
      {
        id: 'c09a',
        text: '就地拼合六片碎纸',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'note_joined',
        reply: '「本月不还清，22 号我就去学校把话说清楚。」落款没有名字，只有一枚红色指印。'
      }
    ]
  },
  {
    id: 'e10',
    sceneId: 'scene_canteen',
    title: '老周的第二次谈话',
    body: '周敬之在储物间收拾保温杯，看见你就先开了口：「该说的我都说了，那天我二十二点零五就走了。」' +
      '你把门禁记录放在桌上，他盯着 22:38 那一行，手指在杯壁上停住了。',
    requirePhase: Phase.Survey,
    requireClues: ['C2'],
    requireEvents: ['e04'],
    requireFlags: [],
    cost: 1,
    grantClues: [],
    setFlags: ['zhou_pressed'],
    choices: [
      {
        id: 'c10a',
        text: '问他家里是不是有事',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'zhou_soft',
        reply: '他沉默了很久：「我爱人下个月要手术。你别问了，问了我也还不上。」'
      },
      {
        id: 'c10b',
        text: '直接摊牌：卡是谁刷的',
        effectClue: '',
        actionDelta: -1,
        setFlag: 'zhou_hard',
        reply: '「你要定我的罪，就拿证据来。」他把保温杯盖拧得很紧，谈话到此为止。'
      }
    ]
  },
  {
    id: 'e11',
    sceneId: 'scene_canteen',
    title: '抽屉最下层',
    body: '储物间的旧抽屉卡住了，你用力一拉，里面掉出一叠药费单据。' +
      '单据下面压着一张名片，背面是圆珠笔字迹。',
    requirePhase: Phase.Survey,
    requireClues: [],
    requireEvents: ['e10'],
    requireFlags: [],
    cost: 1,
    grantClues: ['C6'],
    setFlags: [],
    choices: [
      {
        id: 'c11a',
        text: '把名片和药费单据一并收好',
        effectClue: '',
        actionDelta: 0,
        setFlag: 'card_kept',
        reply: '「汇古斋 古籍字画」——背面写着：民国手稿 押三万，11-21 已结。'
      }
    ]
  },
  {
    id: 'e12',
    sceneId: 'scene_archive',
    title: '线索板整理',
    body: '校史馆的档案室有一张长桌，你把照片、记录、纸条按时间顺序钉上去。' +
      '当六条线索各自归位，三段假设的轮廓第一次显出来。',
    requirePhase: Phase.Deduction,
    requireClues: ['C1', 'C2', 'C3', 'C4'],
    requireEvents: ['e04', 'e08'],
    requireFlags: [],
    cost: 0,
    grantClues: [],
    setFlags: ['board_ready'],
    choices: [
      {
        id: 'c12a',
        text: '进入推理台',
        effectClue: '',
        actionDelta: 0,
        setFlag: '',
        reply: '线索板上的红线越拉越密，只剩下最后一步：把假设一条条验证过去。'
      }
    ]
  },
  {
    id: 'e13',
    sceneId: 'scene_archive',
    title: '三组条件验证',
    body: '每一条假设都必须由对应线索同时支撑，少一条就是推断，不是证据。' +
      '验证通过后，结论会写进线索板右侧的「已成立」栏。',
    requirePhase: Phase.Deduction,
    requireClues: ['C1', 'C2', 'C3', 'C4', 'C5', 'C6'],
    requireEvents: ['e12'],
    requireFlags: ['board_ready'],
    cost: 0,
    grantClues: [],
    setFlags: ['deduction_open'],
    choices: [
      {
        id: 'c13a',
        text: '打开推理台开始验证',
        effectClue: '',
        actionDelta: 0,
        setFlag: '',
        reply: '推理台只有三行位置，每一行都在等一对线索。'
      }
    ]
  },
  {
    id: 'e14',
    sceneId: 'scene_archive',
    title: '最终判断',
    body: '王馆长把三个人的谈话记录并排放在桌上：「你只有一次机会。指认谁，我按谁的名字往上报。」' +
      '线索板上的红线全部指向同一个方向，但决定权在你手上。',
    requirePhase: Phase.Verdict,
    requireClues: [],
    requireEvents: ['e13'],
    requireFlags: [],
    cost: 0,
    grantClues: [],
    setFlags: ['verdict_open'],
    choices: [
      {
        id: 'c14a',
        text: '进入指认环节',
        effectClue: '',
        actionDelta: 0,
        setFlag: '',
        reply: '你在纸上写下三个名字，又划掉两个。'
      }
    ]
  }
];
