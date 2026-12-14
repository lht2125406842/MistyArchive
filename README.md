# 迷雾档案（Misty Archive）

> 一款基于 HarmonyOS ArkTS / ArkUI 的校园线索推理与多结局探索应用。
> 玩家扮演校史馆志愿讲解员，在 12 次行动机会内查清《淮上杂记》失踪案。

## 一、功能

| 模块 | 说明 |
| --- | --- |
| 场景勘察 | 4 个可探索场景（图书馆古籍室、实验楼连廊、宿舍楼花坛、老食堂储物间）+ 1 个推理台场景 |
| 事件节点 | 14 个事件节点，每个节点有前置阶段、前置线索、前置事件三重校验 |
| 线索系统 | 6 条线索，收集后进入线索板，可展开查看详情 |
| 推理条件 | 3 组「两线索组合」的假设，验证成立后写入线索板 |
| 结局分支 | 2 个结局：证据链完整且指认正确为真结局，否则为误判结局 |
| 状态提示 | 阶段进度条（接案 / 勘察 / 推理 / 结案）、行动点、线索计数 |
| 存档恢复 | Preferences 自动存档 + 3 个手动方案槽，杀进程后重开可续接 |
| 重开 | 一键重置全部存档，回到首局 |

## 二、开发环境

| 项目 | 版本 |
| --- | --- |
| IDE | DevEco Studio 5.0.5（build 5.0.5.165） |
| SDK | HarmonyOS 5.0.5 Release，API 17 |
| 语言 | ArkTS（Stage 模型） |
| UI | ArkUI 声明式开发 |
| 测试框架 | @ohos/hypium 1.0.21 |
| 最低 API | compatibleSdkVersion 5.0.5(17) |

## 三、运行方法

1. 打开 DevEco Studio，`File > Open` 选择本仓库根目录（不要单独打开 entry）。
2. 首次打开会提示 Sync，等待 hvigor 与 ohpm 依赖下载完成。
3. 首次运行需配置签名：`File > Project Structure > Signing Configs`，勾选 `Automatically generate signature`（需登录华为账号）。
4. 选择 `entry` 模块与 Phone 模拟器（或真机），点击 Run。
5. 首屏为「迷雾档案」主菜单，点「开始调查」进入勘察页。

> 若使用命令行：`hvigorw --mode module -p product=default assembleHap`。

## 四、测试

13 条单元测试覆盖正常、边界、异常三类场景，位于 `entry/src/test/`：

```bash
# 命令行执行本地单元测试
hvigorw --mode module -p module=entry@default -p product=default test
```

在 DevEco Studio 中也可右键 `entry/src/test/GameEngine.test.ets` 选择 `Run`。

| 编号 | 用例 | 类型 |
| --- | --- | --- |
| 1 | initial_state 初始状态字段 | 正常 |
| 2 | intake_advance_phase 接案推进阶段 | 正常 |
| 3 | event_locked_without_prerequisite 前置未满足 | 边界 |
| 4 | clue_deduplicated 线索去重 | 边界 |
| 5 | invalid_clue_rejected 非法线索编号 | 异常 |
| 6 | hypothesis_requires_both_clues 缺线索假设不成立 | 边界 |
| 7 | hypothesis_verified_once 假设只记一次 | 边界 |
| 8 | action_point_exhausted 行动点耗尽 | 边界 |
| 9 | true_ending 真结局 | 正常 |
| 10 | false_ending_on_weak_evidence 证据不足误判 | 异常 |
| 11 | false_ending_on_wrong_suspect 指认错误 | 异常 |
| 12 | serialize_round_trip 存档往返一致 | 正常 |
| 13 | deserialize_broken_data 损坏存档回退 | 异常 |

## 五、工程结构

```
MistyArchive/
├── AppScope/                       # 应用级配置与图标
├── entry/                          # 主模块
│   └── src/
│       ├── main/
│       │   ├── ets/
│       │   │   ├── common/Theme.ets         # 配色与字号常量
│       │   │   ├── data/StoryData.ets       # 场景 / 事件 / 线索 / 假设 / 结局
│       │   │   ├── engine/GameEngine.ets    # 推理引擎（纯逻辑，可单测）
│       │   │   ├── entryability/EntryAbility.ets
│       │   │   ├── model/GameModels.ets     # 数据模型与枚举
│       │   │   ├── pages/                   # 6 个页面
│       │   │   ├── service/SaveService.ets  # Preferences 持久化
│       │   │   └── viewmodel/GameSession.ets
│       │   ├── resources/
│       │   └── module.json5
│       └── test/                   # 13 条单元测试
├── docs/
│   ├── 软件需求说明书.md
│   └── images/                     # 架构图、状态机图、数据模型图
├── tools/make_assets.py            # 图标与配图生成脚本
└── README.md
```

## 六、界面截图

运行后可截取以下 6 张图放入 `docs/screenshots/`：

1. 主菜单（含「继续调查」状态）
2. 场景勘察页（事件列表与阶段进度）
3. 事件详情浮层（选项按钮）
4. 线索板（6 格线索 + 3 组假设）
5. 最终判断页（3 名嫌疑人）
6. 结局页（真结局 / 误判结局）

> 本仓库未内置运行截图与录屏文件，需在模拟器或真机上实际运行后补录，避免将设计与实现稿当成运行结果。

## 七、设计约束

- 全部剧情为内置静态数据，不联网、不调用 AI 生成，符合课程「不要求 AI 生成剧情或在线服务器」的要求。
- 存档只保存编号与计数值，剧情正文始终由 `StoryData` 提供，因此后续增改剧情不会破坏旧存档。
- 引擎与 UI 解耦，`GameEngine` 不引用任何 ArkUI 组件，可在本地单元测试中直接运行。

## 八、许可

MIT
