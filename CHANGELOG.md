# Changelog

本文件记录 [Sts2BalanceMod](https://github.com/MT-SUPER-POWER/STS2-Balance-MOD) 的版本变更。

每个版本以 `## vX.X.X` 为标题。推送 Tag 后 GitHub Actions 会自动在云端构建、打包，并将打包好的 zip 附件发布到对应的 Release 页面中，无须再本地手动上传。

已完成的所有改动见 [README.md](README.md#调整内容)；未完成的待办项见 [docs/balance-changes.md](docs/balance-changes.md)。

## v0.6.3

### Changed

- 卡牌（愚者）：「安可」[Encore] 升级调整为保持 0 费、回 1 费与抽 2 张牌，并将本回合可再打出牌数由 1 提升至 2（取消原版抽牌 +1 与旧版升级涨费 `C43`，改用独立设置开关 `C45`，CARD-ENCORE-02）。
- 卡牌（愚者）：「乐观」[Optimism] 回调为 v0.114.0 设计，基础恢复「消耗」词条，升级改为移除自身「消耗」并取消抽牌 `1 → 2`（保持每消耗 1 张「悲伤」抽 1 张），新增独立设置开关 `C44`（CARD-OPTIMISM-01）。

## v0.6.2

### Fixed

- 修复 v0.6.1 启动时误注册「随机数预测」适配方法，导致平衡模组初始化中断的问题。仅安装 RitsuLib 即可加载本模组。

## v0.6.1

### Added

- 「随机数预测」支持问号牌、奇怪的汤勺、枯木树枝、死灵之书、钻石头冠、日晷、悬浮风筝、蓝蜡烛、橙色药丸及尼利的宝典。新增沙堡选牌确认与单人诅咒钥匙开箱预览。
- 「随机数预测」支持对对碰暗牌、请勿敲击活蚌和大转盘落点，并可预览冒险者尸体、诅咒书本、大图书馆、增益研究者、心灵绽放和竞技场的随机结果。沿用预测模组的事件开关。
- 「随机数预测」新增华丽收场的费用和单次群攻预测、裂变的充能球移除与激发预测，以及冷却剂的能力牌抽牌预测。启动时按可用接口逐项启用，无需指定预测模组版本。

### Fixed

- 潘多拉魔盒恢复原版变牌随机流，保留等待确认的流程。沙堡和华美手镯不再提前显示随机选定的手动目标。
- 诅咒钥匙在开箱选完遗物后结算一次，避免刷新前进按钮时重复抽取诅咒。
- 图章戒指、坚固钳子等遗物的结算与四语描述共用动态变量，修复获得 999 金币但变量仍为 888 的问题。
- 修复「辉光」立即抽 2 张、预测却只显示 1 张的问题。适配「燃料」、两张巫术牌和「能量汲取+」，避免模拟全体升级时额外消耗随机数。
- 同步「内脏切除」的攻击次数、「硬撑」的伤口数量和「华丽收场」的升级减费。调整「冷却剂」「魔球」等卡牌时保留其他模组添加的变量。

## v0.6.0

### Added

- 新增预发布测试包工作流（`prerelease.yml`），支持推送 `vX.Y.Z-beta.1` 等预发布标签或手动触发构建，自动发布独立 GitHub Pre-release（不覆盖 Latest）；正式版工作流仅响应 `vX.Y.Z` 正式标签，普通 `push dev` 不再自动触发打包。
- 暗港新增「请勿敲击」。可拾荒获得 60 金币，或挑战 6×6 采珠棋盘。每次被咬累积 2 层中毒，第三次强制上岸。
- 新增「请勿敲击」「冒险者尸体」「对对碰」的独立设置开关。
- 事件「牧师」和「老乞丐」加入金光治疗、蓝焰净化和施舍后揭晓身份的演出。
- 事件「冒险者尸体」保留原画，加入探照光、搜查反馈和三组敌人各自的潜伏与惊醒演出。
- 事件：「增益研究者」加入药液气泡、炉火和三种实验演出，可在 Godot 中预览双选牌流程。

- 遗物：新增通用罕见遗物「问号牌」（Question Card），未来的卡牌奖励额外增加 1 张可选牌，并新增独立设置开关 `R31`（RELIC-QUESTION-CARD-01）。
- 事件「竞技场」加入动态阳光和阵风。首胜后看台欢呼，二胜领奖后回场接受更热烈的喝彩，逃离时观众齐声倒喝彩。
- 事件「神圣泉水」加入流水、水面倒影和环境音，喝水后金光从池中散开，驱散紫雾。
- 开发工具：新增「女巫形态」3D 预览，支持五个角色和四组战斗背景。幽灵逐段接力攻击，额外抽牌复用「对对碰」的正反面，从抽牌堆翻入手牌。预览不随 Mod 发布。
- 新增「女巫形态」3D 幽灵战斗特效正式接入，绑定能力生命周期、实际攻击命中、受击与额外抽牌幽灵伴飞，并保留其他形态特效（`CARD-WITCH-FORM-VFX`）。
- 事件：「红面具大人之墓」加入流动熔岩和三盏祭火，缅怀不同同伴时会触发各自的光效与声音。
- 事件：「心灵绽放」加入随选择变化的火焰、余烬和音效，「我即富足」会落下金币雨。

- 事件：「对对碰」增加独立火焰层与动态投影，「大转盘」增加随转速变化的舞台灯光和地面倒影。两者均可从初始选项开始预览。
- 事件：「诅咒书本」重绘神庙与石台，加入翻页、符文紫气与合书焚毁动画。拿走时会显示对应遗物的封面。
- 事件：「大图书馆」加入萤火虫、浮尘与翻页声。阅读时金光从书页飘向整个房间，随后浮现选牌界面。睡觉时暖光渐暗。
- 开发工具：新增可继承的事件布局，支持在 Godot 中单独预览图书馆，默认与游戏内一样完整显示背景。

### Changed

- 将「凋萎」「凡庸」「呼唤」动态卡框预览迁至独立 Mod [STS2 Dynamic Cards](https://github.com/MT-SUPER-POWER/STS2-Dynamic-Cards)，保留「女巫形态」的战斗特效。
- 「请勿敲击」回到事件页后再选奖励。全清可卖掉收获共得 200 金币，或带走 145 金币、移除 1 张牌并额外获得 4 层中毒。半途收手有独立的离场文案。
- 联机采珠时，入场、奖励和离开均需全员一致。只有全员全清才开放黑珍珠奖励，否则各自保留本盘金币和中毒。
- 战斗站位场景统一迁到 `scenes/encounters/`，保留原有怪物站位和遭遇规则。
- 事件：「对对碰」翻牌动画缩短至 0.12 秒，搭配原版发牌声。地精的单片镜会映出摇曳的烛火，镜框投影随之变化。
- 事件：「对对碰」和「大转盘」改用可独立运行的 Godot 场景。对对碰保留经典尖塔图案，增加暗金卡框并放大卡牌，无需全局悬停补丁。
- 愚者卡牌的牌名和描述改用原版图标显示「哇」「啾」「叽」，仍可按原名搜索。
- 兼容性：最低游戏版本调整为 v0.114.0，与 RitsuLib 0.6.19 一致。构建用 API 存根更新至游戏 v0.115.0。

### Fixed

- 修复「请勿敲击」采珠棋盘右侧的中毒图标遮挡下场战斗中毒提示的问题。
- 修复「请勿敲击」全清后奖励按钮在入场动画结束时重叠，导致「满载而归」无法点击的问题。
- 修复「小刀+」（PointyShiv）沿用原版飞刀卡图与四语描述重复显示「保留」「消耗」关键词的问题，替换为点点弯刃短刀专属立绘。
- 修复「对对碰」翻开卡牌时悬浮提示停留在屏幕左上角的问题，改为紧贴当前卡牌左右对齐显示并在失焦时可靠清理。
- 修复「女巫形态」打出时仅蜕变当前手牌的问题，改为蜕变本场战斗中所有牌堆（手牌、抽牌堆、弃牌堆、消耗堆）的基础打击与防御，并同步四语文本。
- 修复「大转盘」舞台下沿留空及小游戏弹层报错，补齐事件资源与四语文本。遗物预览与实际奖励一致。
- 修复联机「对对碰」只在本机加牌的问题。每配成一对，当前玩家获得一张牌。
- 开发工具：提交前改用 `pnpm exec lint-staged`，修复 Windows 下 `npx` 将检查脚本路径解析到仓库外的问题。

## v0.5.8

### Fixed

- 事件：补齐发布包中的怪物 Spine 图集和骨骼，修复面具强盗、心灵绽放等事件战斗加载失败。
- 事件：修正大转盘贴图路径的大小写，恢复转盘与按钮显示。
- 发布：GitHub 和 Steam 工坊在打包或上传前校验 PCK 的 Spine 文件、转盘贴图和版本清单。

### Changed

- 卡牌（愚者）：「安可」[Encore] 升级改为费用 +1（`0 → 1`）且本回合可再打出牌数 +1（`1 → 2`），取消原版抽牌 +1（保持抽 2 张），并新增独立设置开关 `C43`（CARD-ENCORE-01）。

## v0.5.7

### Added

- 仓库：新增中英文双语 GitHub Issue 表单模板（Bug 反馈、平衡性建议、本地化纠错）及配套分类标签。

### Changed

- 卡牌（故障机器人）：「耗尽」[Consume] 集中数值回调，基础与升级均 +1（1 / 2 → **2 / 3** 点集中，CARD-CONSUME-01 / `C34`）。
- 遗物（达尔夫）：先古遗物「星盘」[Astrolabe] 变牌并升级后弹出展示界面并异步等待玩家确认，确认前不结束流程且不存盘，与潘多拉的魔盒（`R11`）一致，并新增独立设置开关 `R30`（RELIC-ASTROLABE-01）。
- 文档：中英文创意工坊描述与 README 补充 `godot.log` 日志路径及 GitHub Issue 日志反馈指引。

## v0.5.6

### Changed

- 卡牌（愚者）：哇 啾 叽 [Wah Cho Ki] 费用回调至 **1 费**，其余效果与数值保持 v0.114 原版（CARD-WAH-CHO-KI-01 / `C41`）。
- 卡牌（愚者）：哇 交响乐 [Wah Symphony] 回调为计入所有含“哇”“啾”“叽”的卡牌，并恢复“哇”旋律悬停提示与四语本地化描述（CARD-WAH-SYMPHONY-01 / `C42`）。
- 文档：英文 README 补齐两张愚者卡牌的调整说明，中英文卡牌表共用游戏内愚者头像。

## v0.5.5

### Changed

- 更新故障机器人「递归」卡图，采用二代造型、四重正面头像和青白回响特效。
- 更新故障机器人「裂变」的卡图（CARD-FISSION-01）。
- 本地化：依据知识库人物称呼规范统一 `Pointy`（点点）与 `Bear`（熊）的中文翻译，更新「点点的双刺」「熊的皮甲」、红面具强盗「点点」及「红面具大人之墓」事件文本。

### Fixed

- 文档：修复 [README.md](README.md) 与 [README_EN.md](README_EN.md) 中先古遗物「精致的玩偶」错误使用事件问号图标的问题，改为探克斯（Tanx）头像图标。

## v0.5.4

### Fixed

- 创意工坊：上传内容时提交游戏分支范围，预览显示分支和清单版本，并拦截与仓库版本不符的清单。

## v0.5.3

### Added

- 设置：启动时校验开关编号及补丁、内容和本地化绑定，日志汇总生效的玩法设置并列出禁用项的编号。
- 测试：独立配置测试校验开关 ID 格式、重复、排序和退役编号。
- 联机：复用原版错误弹窗和按钮，显示配置差异总数和第一项，并在「详情」中列出所有差异及双方的值。配置报文无法读取时显示具体原因。
- 工具：新增 Node.js 创意工坊发布入口，支持内容预览、上传及中英文元数据更新。

### Changed

- 设置：开关清单按 C、R、E、M、G 分类和数字升序维护，保留已有开关 ID。
- 设置：简化设置页的待重启计数和状态计算。

### Fixed

- 联机：在原版 `SendHandshakeMessage` 发送前追加配置，避免旧的静态写入钩子可能被 JIT 内联绕过。错误详情随本次连接传递。
- 联机：修复「艳丽围巾回退」设置项 ID 与「日晷」冲突（同为 R13），导致多人联机发送握手包构造配置快照时抛出 `ArgumentException` 异常中断、进而引发双方握手超时 10 秒（客户端提示网络 ERROR）的问题；更正艳丽围巾 ID 为 R29，并加固了握手快照的防重与异常保护机制。
- 设置：将电动力学的闪电球群攻补丁改绑到电动力学开关（C22），开启或关闭能量汲取（C25）时群攻行为保持独立。

## v0.5.2

### Fixed

- 遗物：修复「涅奥的护符」（Neow's Talisman）内部反射 `AncientEventModel.RelicOption` 签名参数不匹配抛出 `TypeInitializationException`，导致选用「涅奥的头骨」（Neow's Bones）无法弹出先古遗物奖励界面的问题。
- 事件：修复先古之民 Tanx 事件补丁中 `RelicOption` 方法反射签名不匹配导致「精致的玩偶」（DelicateDoll）未能正确加入候选池的问题。

## v0.5.1

### Added

- 设置：新增「被遗忘的仪式：升级取消消耗」（C40）独立开关。
- 设置：为充能球锁定与伤害上下文补丁（C38）以及电动力学充能球群攻补丁添加设置控制。电动力学群攻在此版本绑定到 C25，v0.5.3 更正为 C22。

### Changed

- 卡牌：铁甲战士「被遗忘的仪式」（Forgotten Ritual）升级改为取消消耗词条（移除 Exhaust，保持获得 3 点能量，不再增加能量）（CARD-FORGOTTEN-RITUAL-NO-EXHAUST）。

### Fixed

- 兼容：修复宝箱跳过补丁因 v0.113.0 `NTreasureRoom.OnProceedButtonPressed` 重命名为 `OnProceedButtonReleased` 导致的 `Undefined target method` 崩溃。
- 兼容：修复充能球锁定补丁因 v0.113.0 `CreatureCmd.Damage` 增加 `ModifyDamageHookType` 参数导致的 `Undefined target method` 崩溃。
- 兼容：修复动态卡牌筛选补丁 `BalanceGeneratedCardPatch` 返回 null 元素引发的 Harmony 异常。

## v0.5.0

### Added

- 遗物：回退诺奴佩普先古遗物「艳丽围巾」（Brilliant Scarf）触发门槛削弱，恢复为每回合打出的第 5 张牌耗能为 0（RELIC-BRILLIANT-SCARF-REVERT）。
- 事件：调整 v0.113.0 新增事件多重诅咒惩罚，显秘瀑布（WaterfallOfObviousSecrets）暴打选项「内疚」诅咒由 2 张减少至 1 张；诺奴佩普温泉（ThermaeNonupeipe）痛饮泉水选项「内疚」诅咒由 3 张减少至 2 张（EVENT-NEW-EVENTS-CURSE-REDUCE）。
- 设置：新增「艳丽围巾回退」（R13）、「显秘瀑布：诅咒减 1」（E18）与「诺奴佩普温泉：诅咒减 1」（E19）独立开关。

### Changed

- 卡牌：重构先古能力牌「女巫形态」（Witch Form），移除虚无与固有，耗能改为 3 费（升级 2 费，获得固有）；打出时移除强制结束回合，立即将当前手牌中所有的基础打击与防御蜕变为升级后的「巫术打击+」与「巫术防御+」；能力效果改为常驻每回合开始额外多抽 1 张牌（CARD-WITCH-FORM-REWORK）。
- 遗物：重构先古遗物「精致的玩偶」（Delicate Doll），拾起时扣除最大生命值从 50% 下调至 25%，加入牌组的「女巫形态」改为未升级版本，并新增拾起时从牌组中选择 2 张牌蜕变为升级后的「巫术打击+」与「巫术防御+」（RELIC-DELICATE-DOLL-REWORK）。

### Removed

- 卡牌：移除「探寻」（Dowsing）问号房数量补丁，官方 v0.113.0 已原生将目标优化为 4 个问号房且避免战斗房变形（CARD-DOWSING-REMOVE-PATCH）。

### Fixed

- 兼容：全面适配游戏 v0.113.0 最新测试分支底层 API（包含 `CreatureCmd.LoseMaxHp` 参数变更、`RelicFactory.PullNextRelicForRewardFromFront` 遗物获取重构、`RelicModel.IsAllowedInternal` 虚方法调整及怪物死亡回调签名对齐）。

## v0.4.2

### Fixed

- 怪物：修复竞技场（Colosseum）四只怪物（蓝奴隶贩子、红奴隶贩子、奴隶贩子头目、地精大块头）的 `.tscn` 场景缺少 `preview_animation` 属性导致 Spine 骨骼在 Godot 编辑器中无法预览待机动画的问题；骨骼实际可用动画名已在 `GenerateAnimator` 中正确绑定（`"idle"` / `"animation"`）。

## v0.4.1

### Added

- 附魔：新增附魔「回响」（EchoEnchantment），被附魔的卡牌每回合能够重放 1 次（对齐「华彩」语法规则，支持 X 费卡牌二次结算）；可附魔常规攻击牌、技能牌与能力牌（排除不可打出牌、状态牌、诅咒牌），并在卡牌末尾呈现重放词条与专属回响 HoverTip 说明（ENCHANT-ECHO-WHIRLPOOL）。
- 设置：新增「旋转漩涡：回响附魔」（E17）Mod 设置独立启闭项。
- 工具：新增项目版本管理脚本 `scripts/bump.ts` 并集成至 `package.json`（支持 `pnpm bump [patch|minor|major|<version>]`）。

### Changed

- 事件：全面改造第 1 幕事件「旋转漩涡」（SpiralingWhirlpool），将选项 1 原版仅限基础打击/防御的「涡旋」（Spiral）附魔替换为自选牌的「回响」（EchoEnchantment）附魔；遭遇前置条件同步适配为牌组中存在可附魔回响的卡牌（保留选项 2 饮水回血）。
- 遗物：重构红面具强盗团专属事件遗物「尖刺的双刺」（Pointy's Twin Blades），第 1 回合将 2 张具备【保留】且打出时给予 1 层【虚弱】的【小刀+】（造成 6 点伤害，消耗）加入手牌。
- 遗物：重构红面具强盗团专属事件遗物「巨熊的皮甲」（Bear's Pelt），拾起时获得 8 点最大生命值，第 1 回合获得 10 点格挡，并对所有敌人施加 1 层【虚弱】。
- 事件：调整第 2 幕事件「面具强盗」（Masked Bandits）遭遇条件，移除 `TotalFloor >= 23` 楼层门槛，对齐原版「灯火钥匙」事件约束，避免因队列机制导致前中期问号房被永久跳过废弃。

## v0.4.0

### Added

- 遗物：新增红面具强盗团专属事件遗物「尖刺的双刺」（Pointy's Twin Blades），第 1 回合将 2 张小刀加入手牌，攻击对处于虚弱或易伤状态的敌人造成额外 3 点伤害。
- 遗物：新增红面具强盗团专属事件遗物「巨熊的皮甲」（Bear's Pelt），拾起时获得 8 点最大生命值，第 1 回合获得 8 点格挡；若场上有虚弱敌人额外获得 8 点格挡。
- 卡牌：新增 1 代经典回归卡牌——故障机器人普通技能牌「递归」（Recursion），1 费（升级 0 费），激发首位充能球并重新生成该充能球；特殊支持暗黑球（Dark Orb）保留蓄力数值与玻璃球（Glass Orb）保留衰减点数（CARD-RECURSION-01）。
- 设置：新增「递归」（C39）Mod 设置独立启闭项。

### Changed

- 事件：全面重构第 3 幕事件「红面具大人之墓」（Tomb of Lord Red Mask），限定必须持有「红面具」才可遭遇，并围绕红面具强盗三人组重构致敬选项（缅怀罗密欧获得 222 金币、缅怀尖刺获得「尖刺的双刺」、缅怀巨熊获得「巨熊的皮甲」或直接离开）。
- 卡牌：先古卡「女巫形态」（Witch Form）增加「虚无」（Ethereal）词条属性，升级后保留虚无并获得固有。
- 视觉：重绘先古卡「女巫形态」（Witch Form）对应的能力图标（WitchFormPower），保持枯萎玫瑰核心剪影的同时将其按原版规范放大至满画幅（~225px）、增加原版半透灰黑描边，并采用二代 Form 系列专属的魔女紫晶色系与赛璐珞分色阶。
- 卡牌：死灵缚者（骨妹）卡牌「猛撞」（Ram）数值重调，奥斯提失去生命由 6（升级：5）上调为 8（升级：7）点，对所有敌人造成 20（升级：26）点伤害。
- 卡牌：削弱故障机器人稀有技能牌「耗尽」（Consume），获得集中数值由 2（升级：3）点下调至 1（升级：2）点（CARD-CONSUME-01）。
- 卡牌：更新了「死亡收割」（Reaper）与「硬撑」（Power Through）的卡面立绘。
- 事件：调整原版事件「禅意织者」（Zen Weaver）删牌价格，删 1 张牌从 75 金上调至 100 金（事件触发门槛同步调整至 100 金），删 2 张牌从 150 金上调至 200 金。
- 文档：优化 `README.md` 卡牌与遗物调整表格，引入游戏原版战利品稀有度图标（普通/罕见/稀有/先古）替换纯文本稀有度展示。
- 文档：将贡献指南移至仓库根目录 [CONTRIBUTING.md](CONTRIBUTING.md)，匹配 GitHub 社区标准与 PR/Issue 指引 Tab 识别规范。

### Fixed

- 事件：修复经典回归事件「对对碰」（Match and Keep）翻牌小游戏中，鼠标悬停或手柄聚焦未翻开的暗牌时会弹出卡牌词条与介绍导致提前得知暗牌内容的漏洞；并在翻回背面与消除时彻底清理残留提示框。
- 卡牌：修复「裂变」（Fission）卡牌多余的 `消耗` 描述词条。
- 卡牌：修复「瞄准靶心」（Lock-On）卡牌对充能球索敌加伤异常的问题。
- 事件：修复「死亡的冒险者」（Dead Adventurer）进阶条件表述未对齐二代规范的问题。

### Removed

- 卡牌：完全移除死灵缚者（骨妹）卡牌「比试」（Sparring）及其配套的 Mod 设置项（C28）、四语种本地化与卡牌立绘资源。

## v0.3.10

### Added

- 事件：新增第 1 幕经典事件「冒险者尸体」（Dead Adventurer），初始有 25%（进阶 15+ 或不利事件进阶为 35%）概率遭遇一代精英怪物（地精大块头、乐嘉维林、哨兵），每次成功搜刮且未触发战斗后增加 25% 遇敌概率；战利品依次为金币、遗物与金币，击败精英后合并补发尸体剩余全部战利品（EVENT-DEAD-ADVENTURER-01）。
- 事件：新增经典全幕共享小游戏事件「对对碰」（Match and Keep），包含 4×3 翻牌配对消除互动界面，支持鼠标点击与手柄导航翻牌，配对成功即可直接获得对应卡牌（EVENT-MATCH-AND-KEEP-01）。
- 怪物：新增 1 代经典第 1 幕精英怪物「乐嘉维林」（Lagavulin）与「哨兵」（Sentry），包含完整 Spine 骨骼动画、战斗行动轮转机制以及「沉睡」与「金属化」能力机制。
- 卡牌：新增故障机器人稀有技能牌「耗尽」（Consume），2 费，失去 1 个充能球栏位，获得 2（升级：3）点集中；与机械臂、扩容形成球位闭环（CARD-CONSUME-01）。
- 卡牌：新增故障机器人稀有技能牌「裂变」（Fission），0 费消耗，基础移除所有充能球获得等量能量并抽牌，升级激发所有充能球获得等量能量并抽牌（CARD-FISSION-01）。
- 卡牌：新增故障机器人罕见攻击牌「瞄准靶心」（Bullseye），1 费造成 8（升级：11）点伤害并给予 2（升级：3）层「跟踪锁定」（Lock-On）；使目标受到充能球伤害增加 50%，且闪电球与暗黑球优先索敌锁定目标（CARD-BULLSEYE-01）。
- 遗物：新增故障机器人专属稀有遗物「机械臂」（Inserter），每 2 回合获得 1 个充能球栏位，为集中流提供长线球位再生引擎（RELIC-INSERTER-01）。
- 遗物：新增 1 代经典罕见通用遗物「蓝蜡烛」（Blue Candle），可以打出原本不能被打出的诅咒牌，打出诅咒牌会让你失去 1 点生命并将其消耗（RELIC-BLUE-CANDLE-01）。
- 设置：新增「蓝蜡烛」（R27）独立开关选项，支持在 Mod 设置中独立启闭与图鉴完全隔离。
- 设置：新增「移除人工合成」（C35）独立开关选项，支持在 Mod 设置中独立启闭。

### Changed

- 卡牌：故障机器人卡牌「碎片整理」（Defragment）稀有度由稀有（金卡）下调为罕见（蓝卡），降低集中流启动门槛（CARD-DEFRAGMENT-01）。
- 卡牌：从故障机器人卡池中完全移除原版卡牌「同步」（Synchronize），解决常驻集中回归后的陷阱牌问题（CARD-SYNCHRONIZE-01）。
- 卡牌：铁甲战士卡牌「且战且退」全语言同步更名（ENG: Fighting Retreat / ITA: Ritirata combattente / RUS: Отступление с боем）。
- 卡牌：从故障机器人卡池中完全移除原版卡牌「人工合成」（Synthesis），使其不再出现在选牌与商店中（CARD-SYNTHESIS-01）。

### Fixed

- 本地化：修复俄语与意语多语言翻译未对齐、缺失内容及历史旧键名。

## v0.3.9

### Added

- 可以自主调控选择开启和关闭的选项区域
- 设置界面：可以自主调控选择开启和关闭的平衡调整内容，调整后自动开启重启

### Changed

- 新增内容通过获取入口控制启停，保留旧存档模型；关闭原版调整时同时恢复对应原版说明。
- 文档：新增贡献指南文档

### Fixed

- 设置：修改开关后在最后操作的选项下方提示「重启游戏」，无需滚回页面顶部；撤销全部改动后隐藏提示。
- 设置与图鉴：修复被禁用的自定义卡牌与遗物在重启后依然会显示在主菜单「卡牌图鉴」与「遗物图鉴」中的问题，实现所见即所得的完全隐形（SETTINGS-COMPENDIUM-VISIBILITY-01）。
- 修复死灵书时间一直扣血拿不到的问题

## v0.3.8

### Quality

- steam 发包依赖关联到 `ritsulib`

### Changed

- 遗物：先古遗物「精致的玩偶」（Delicate Doll）拾起时增加诅咒代价，永久失去当前生命上限的 50%。（RELIC-DELICATE-DOLL-01）
- 遗物：商店遗物「王室印章」（Royal Stamp）放宽附魔类型约束——其对应的附魔「王室认证」（Royally Approved）不再仅限攻击牌与技能牌，能力牌（Power）亦可被附魔并获得【固有】与【保留】；同步更新多语言遗物说明文本。(RELIC-ROYAL-STAMP-01)
- 女巫形态：添加可控开启的能力，删除女巫形态的多抽 2

### Fixed

- 修复御守回合内抽到诅咒导致的计数导致的系列 bug 问题
- 本地化/遗物：修复涅奥开局选项中「涅奥的护符」（Neow's Talisman）的选项描述（`eventDescription`）仍显示旧版升级打击防御的问题，同步更新 4 国语言为新版 3 场战斗生命值为 1 的效果。

## v0.3.7

### Added

- 遗物：新增明日方舟巫恋——先古遗物「精致的玩偶」与先古卡「女巫形态」接入先古之民 Tanx 事件。
- 事件：新增 1 代经典回归事件「竞技场」（Colosseum）——注入至第三幕（Glory 荣耀之都）。完整还原两阶段角斗机制：(EVENT-COLOSSEUM-01)

### Changed

- 遗物：增益研究者事件遗物「突变之力」（Mutagenic Strength）力量平缓衰减重做——战斗开始时获得 3 点力量并附加 3 层专属 Debuff「突变衰退」（Mutagenic Decay），每回合结束流失 1 点力量直到 3 点扣完自动移除（可与人工制品 Artifact 正常联动抵挡流失保留永久力量）。同时为该 Debuff 设计并引入了基于 J.A.X. 折断针筒的专属透明图标。(RELIC-MUTAGENIC-01)
- 怪物/卡牌：永世沙漏（Aeonglass）状态牌「凋萎」（Wither）机制调整——对 FakeUpgrade 打 Patch，卡牌在战斗中每累计升级 2 次，打出消耗的费用 +1（初始 1 费，2 级 2 费，4 级 3 费，依次递增；新生成的凋萎卡牌通过自动补全升级次数同步对应费用）。(CARD-WITHER-01)
- 遗物：先古遗物「潘多拉的魔盒」（Pandora's Box）在变牌展示界面增加异步等待确认环节。在玩家点击确认前不结束流程且不落盘存盘，允许玩家在看到变换结果后通过 SL（保存并退出）重新进入游戏选择其他遗物；并修复因关闭信号时序导致需要点击两次确认的问题。(RELIC-PANDORAS-BOX-01)
- 卡牌：静默猎手稀有攻击牌「华丽收场」（Grand Finale）费用机制重构为按抽牌堆卡牌数按需扣费——实际消耗为 Max(0, 抽牌堆卡牌数 - 升级减费 - 化学X等增益)，打出条件为当前能量 >= 实际消耗。打出后仅扣除满足条件所需的费用，保留剩余能量以维持猎人当回合运转能力。(CARD-GRAND-FINALE-02)
- 卡牌：静默猎手能力牌「计划妥当」（Well-Laid Plans）费用调整为始终 1 费（未升级 1 费，升级后保持 1 费，升级仅增加保留张数 1 -> 2）。(CARD-WELL-LAID-PLANS-01)
- 基础设施/CI：清理 CI 中无效的测试步骤与触发路径，工作流精简为 `Code Check`（格式检查与编译构建）；同步清理工程配置与说明文档中的失效单元测试描述。

## v0.3.6

### Changed

- 卡牌：故障机器人能力牌「冷却剂」（Coolant）稀有度从金卡（Rare）降为蓝卡（Uncommon），重做为能力抽牌引擎——每当你打出一张能力牌，抽 1（升级后 2）张牌。(CARD-COOLANT-01)
- 遗物：涅奥遗物「涅奥的护符」（Neow's Talisman）重做为快速开局遗物——拾起后，你遇到的接下来的 3 场战斗中，所有敌人的生命值变为 1 点（带 3 次充能计数器，消耗完毕后置灰失效）；并限制为仅单人模式可用与出现，与飞鞋规则一致。(RELIC-NEOWS-TALISMAN-01 & RELIC-NEOWS-TALISMAN-02)
- 遗物：交换猎人（Silent）两个 DIY 遗物的稀有度——悬浮风筝（HoveringKite）从普通改为罕见，袖箭（WristBlade）从罕见改为普通。(RELIC-SWAP-01)
- 遗物：先古遗物「沙堡」（Sand Castle）调整——拾起时，先由玩家从牌组中选择 3 张可升级牌进行升级，随后在牌组剩余可升级牌中随机升级 3 张。(RELIC-SANDCASTLE-01)
- 卡牌：猎人「催化剂」（Accelerant）稀有度回退 Patch，恢复原版蓝卡罕见稀有度。(CARD-ROLLBACK-01)
- 卡牌：移除战士卡池移除「残酷」（Cruelty）的 Patch，恢复残酷正常在战士卡池出现。(CARD-ROLLBACK-02)
- 怪物：感染棱柱（Infested Prism）第 1 回合轻击行动施加的【脆弱】（Frail）层数从 2 层下调为 1 层，缩短脆弱持续周期，降低后续连击阶段的防御压力。(BOSS-INFESTED-PRISM-02)
- 卡牌：移除猎人的「侧步」（Step Aside）卡牌，不需要下回合加费卡，猎人已经有足够的当前回合收益卡

### Added

- 卡牌：新增铁甲战士多人专属罕见攻击牌「好友撞击」（Buddy Slam）——1（升级后 0）费，造成等同于其他队友中最高格挡值的伤害。(CARD-BUDDY-SLAM-01)
- 遗物：修复商店遗物「奇怪的汤勺」（Strange Spoon）机制——打出应消耗的牌时，有 50% 几率进入弃牌堆而不是消耗；打出【凋萎】（Wither）时 100% 必定消耗，并在说明文本与悬浮提示中明确说明。(RELIC-STRANGE-SPOON-01)

## v0.3.5

### Fixed

- JAX 多人事件修复
- 修复创世之柱找不到的问题
- 修复大转盘图片改名字丢失的问题
- 遭遇战与事件：修复心灵绽放事件遇到同族小队（The Kin）、史莱姆 Boss（Slime Boss）等多敌人时，由于未继承/适配遭遇场景（`EncounterScene`）与槽位（`Slots`）导致站位挤压错位与相机未正确缩放的问题。
- 修复六火亡魂缺少流动动画的问题
- 架构与解耦：重构 `BalanceMonsterTemplate` 怪物抽象基类，将分散在各子类（`AcidSlimeLarge`、`AcidSlimeMedium`、`SpikeSlimeLarge`、`SpikeSlimeMedium`、`Romeo` 等）中的状态机历史判定逻辑（`LastMove` / `LastTwoMoves` / `LastMoveBefore`）与本地化方法（`MoveTitle` / `MonsterLoc`）统一收敛至基类中复用。
- 怪物图鉴动作修复：重构怪物图鉴动作生成机制，完全对齐游戏原生 `FromState` 规范，解决图鉴中 DIY 怪物招式预览不全或动画无法完整执行的问题；补全 Hexaghost 动作本地化 Key（`SEAR` / `TACKLE`），并使动画工具（`FastAttack` / `Jump` / `Shake`）全面兼容图鉴预览环境。
- 史莱姆分裂视觉修复：修复史莱姆老大（`Slime Boss`）与大型史莱姆（`AcidSlimeLarge` / `SpikeSlimeLarge`）在执行分裂（`Split`）时，因大史莱姆死亡消散淡出延迟导致与新生成的两只小史莱姆视觉重叠同屏三图的问题；在分裂瞬间立即隐藏大史莱姆节点并增加图鉴安全判断。
- 守护者图鉴与动画修复：修复守护者（`Guardian`）在图鉴中形态切换与 Spine 动作脱节的问题；支持图鉴环境下节点自适应解析与 Spine 动画（`idle` / `transition` / `defensive`）平滑过渡，并为各招式（`CloseUp` / `RollAttack` / `TwinSlam` / `Bash` 等）添加前置形态自适应保障。
- 特效与资源完整性补全：地毯式排查所有特效与粒子资源，补齐 TimeWarp 回合结束时钟旋转特效专用图集资源（`powers.atlas` / `powers.png`）与材质切片，修正 Hexaghost 火焰打击特效的原生场景路径解析（`SceneHelper`）。
- 六火亡魂图鉴视效修复：修复六火亡魂（`Hexaghost`）在图鉴（Bestiary）中因非战斗房间环境下未初始化 `HexaghostVisuals` 导致等离子流动层与六枚火球特效缺失的问题；通过 `EnsureVisuals` 并在 `GenerateBestiaryMoveList` 阶段自适应初始化视效控制器，重构各等离子层为正数 `ZIndex` 避免被 UI 背景板遮挡，并默认点燃火球以便图鉴预览。
- 修复心灵绽放战斗黑屏崩溃：移除 `MindBloomBossEncounter` 错误设置的 `HasCustomBackground` 标志，避免游戏在从事件切入 Boss 战预加载资源时因查找不存在的背景层目录（`scenes/backgrounds/...`）抛出 `InvalidOperationException` 导致淡出后永久黑屏。
- 史莱姆老大与守护者动作特效兼容优化：参照 AFTP 标准，完善史莱姆老大（`Slime Boss`）准备猛击（`PrepSlam` 喊话/震屏）、猛击（`Slam` 跳跃动画 + 绿色重击 `vfx_heavy_blunt` 特效）以及守护者（`Guardian`）旋风斩（`CleaveEffect` 剑气横扫）与防御变形聚气（`IntenseZoomEffect`）在战斗房间与图鉴中的全容器挂载。

## v0.3.4

### Fixed

- 事件联机：修复了多人模式自定义事件是否选项一致导致的冲突问题。
- 事件联机：修复了「增益研究者」（Augmenter / J.A.X. 事件）与「诅咒书本」（Cursed Tome）未声明 `IsShared => false` 导致的多人联机事件同步冲突与报错问题。
- 事件 UI：修复了大转盘（Wheel of Change）事件转盘与按钮素材文件名大小写不匹配（`Wheel.png` / `WheelArrow.png` / `SpinButton.png`）导致的加载报错与转盘无法弹出问题。
- 遗物图标：修复了火堆界面悬停/选中 Mod 选项时（如 Smoke 宁静烟斗），因为遗物命名规则和官方不一样导致的问题

### Changed

- 遗物平衡：调整「华美手镯」（Beautiful Bracelet），拾起时由随机 4 张牌附魔改为玩家自选 4 张牌定向附魔【迅捷 2】（RELIC-05）。
- 卡牌平衡：将铁甲战士卡牌「跃跃欲试」（Expect a Fight）中文译名调整为「且战且退」（CARD-15）。
- 卡牌平衡：撤销「火箭飞拳」（Rocket Punch）降费补丁与文本覆盖，完全恢复官方原版效果（生成状态牌时费用 -1 直到打出）（CARD-16）。
- 卡牌平衡：撤销「创世之柱」（Pillar of Creation）格挡数值补丁与文本覆盖，完全恢复官方原版机制与数值（CARD-17）。
- Boss 平衡：战损能力加强感染棱柱 [InfestedPrism]。提升前 3 回合基础攻击与防御面板（轻击 14/12 +2 易碎、重击 22/20 +12/10 格挡、连击 7×3/6×3）；第 4 回合【强化】保留喘息机制（无攻击意图），获得的【力量】提升为 3/2（高阶 A2+ / 低阶 A0）；未格挡命中施加的【感染】层数从 2 提高至 3 层（BOSS-01-BUFF）。

## v0.3.3

### Added

- 基础设施：新增 `tests/Sts2BalanceMod.Tests` C# xUnit 测试工程，包含文件 PascalCase 规范、本地化覆盖率、模型与资源文件匹配、Harmony Patch 反射真实性及版本号一致性等 23 项正向与反向自动化测试用例，并将其接入 `.github/workflows/code-check.yml` CI 流程。
- 基础设施：新增 `.github/workflows/code-check.yml`（`Code Check & Test`）工作流，在 `main` 分支的 Push 和 PR 触发时自动进行依赖还原、C# 项目编译、`dotnet format` 格式验证及 `dotnet test` 单元测试。
- 基础设施：在 `README.md` 与 `README_EN.md` 顶部新增 `Code Check & Test` 工作流状态 Badge 徽章。

### Changed

- 基础设施：更新 Agent 工作流与 CodeGraph 规范，集成 CodeGraph 默认开启的自动监听与实时同步（Auto-Sync）特性，移除手动执行 `codegraph sync` 的繁琐步骤。

## v0.3.2

### Fixed

- 卡牌平衡：核对并修正「火箭飞拳」（Rocket Punch）生成状态牌后的降费逻辑。严格匹配文本“此牌的耗能在下一次打出前降为0”，生成状态牌时将每张飞拳实体的费用置为 0 费 (`SetUntilPlayed(0)`)；单张飞拳打出后其各自 0 费效果随打出正常清空，洗回牌组再抽到时恢复 2 费（CARD-14）。
- 资源规范：清理 `images/` 目录下所有混杂的旧 `snake_case` 下划线遗留文件，并将 `image_gen` 工具链与 `ModAssetPaths` 全面规范为 100% PascalCase（大驼峰）格式，生成全量干净、无内容重叠的卡牌立绘、满画幅先古卡、遗物轮廓图与事件图片。
- 修复大图书馆事件缺少背景图的问题
- 事件兼容：修复老乞丐（[OldBeggar](file:///d:/Github/STS2-Balance-MOD/Sts2BalanceModCode/Events/OldBeggar.cs)）事件在进入时由于选项方法名与本地化 Key (SNAKE_CASE) 不匹配导致 `Description` 为 `null` 进而触发 `NullReferenceException` 崩溃的问题，同时修正初始立绘文件名为 `OldBeggar.png`。

## v0.3.1

### Fixed

- 资源路径：修正 `ModAssetPaths` 中拼接 `res://` 资源路径时使用 `Path.Join` 产生 Windows 反斜杠 `\` 的问题，解决游戏中卡牌立绘、能力与遗物图标丢失以及事件背景图片加载失败导致的崩溃。
- 事件兼容：修复 `MindBloom` 心灵绽放事件与战斗 Patch 中的 API 命名空间和类型引用错误（`MapPointRoomHistoryEntry` / `CombatReplayWriter`）。

## v0.3.0

### Changed

- 基础设施：迁移至 RitsuLib，移除本 Mod 对 BaseLib 的包引用、manifest 依赖及 Debug 部署逻辑；构建时自动解析最新稳定版以跟随游戏与上游框架更新。本版本不包含刻意的玩法或平衡改动。
- 内容：卡牌、遗物、能力、事件、怪物和遭遇改用 RitsuLib 自动注册与模板资源配置；事件专用遭遇不进入常规章节池。
- 配置：两个可选平衡开关改由 RitsuLib 数据存储与设置页持久化。
- 路径与本地化：集中资源路径管理，迁移本地化 key 以匹配 RitsuLib 规范化 Model ID。
- 结构：代码根目录改为 `Sts2BalanceModCode/`，以 `BalanceModEntry` 作为唯一入口；共享模板集中在 `Abstract/`，视觉、音频与战斗状态辅助代码收拢至 `Runtime/`。
- 附魔：铁砧附魔改为 RitsuLib 自动注册与标准 `enchantments.json` 本地化；共享模板集中图标和默认值，授予来源通过统一扩展完成附魔与预览，玩家可见效果保持不变（ENCHANTMENT-01）。
- 规范：参考 `D:\Github\sts2-arknights-mod` 全面规范图片资源与生成器命名为大驼峰（PascalCase），遗物轮廓图统一收拢至 `images/relics/outlines/{Name}.png`，`ModAssetPaths` 统一自动解析大驼峰资源路径。
- 图片工具链：移植参考项目的遗物 outline 生成算法；清理 Alpha 碎片、从主图提取主题色，并以 4 倍超采样生成 94×94 的白色主体与固定 3px 主题色外环（IMAGE-GEN-01）。
- 遗物资源：替换矮人铁砧（DwarfAnvil）高清母版并重新生成 94×94 主图、256×256 大图；全部 19 张 Mod 遗物 outline 统一改用主图自动取色算法重新生成（IMAGE-GEN-02）。
- 图片工具链：遗物生成器收敛为 `files / --input / --output` 三个必要入口，删除手工 outline、描边宽度及仅生成轮廓图的分支，并清理 19 张已无消费者的手工 outline 母版（IMAGE-GEN-03）。

### Fixed

- 兼容性：保留通用 Model ID 初始化守卫，避免同时安装 BaseLib 的其他 Mod 时在 `ModelDb.InitIds` 触发空引用。
- 构建：使用 NuGet 部署的唯一 `mod_manifest.json`，并清理旧 `STS2-RitsuLib.json`，避免游戏重复加载同一 RitsuLib Mod ID。

## v0.2.0

### Added

- 遗物：新增先古遗物「破旧的玩偶」（ShabbyDoll），获得时扣除 50% 最大生命值上限，并将玩家牌组中所有的基础【打击】与【防御】卡牌替换为升级后的【巫术打击+】与【巫术防御+】（RELIC-01）。
- 卡牌：新增卡牌【巫术打击】(SorceryStrike) 与【巫术防御】(SorceryDefend)，及其巫术易伤/巫术虚弱能力（RELIC-01）。
- 事件：Patch 先古之民 Tanx 事件（`Tanx.GenerateInitialOptions`），为玩家提供【破旧的玩偶】作为先古遗物选项（RELIC-01）。
- 设置：接入 BaseLib Mod 配置页面与持久化，并补齐英语、简体中文、意大利语和俄语界面文本（CONFIG-01）。
- 设置：新增“启用感染棱柱重做”开关，默认开启，关闭时完整恢复原版开场能力与行动状态机，并补齐四语言设置文本（CONFIG-02）。
- 基础设施：新增 Steam 创意工坊配置文件目录 `workshop/` 与 `sync-workshop` Python 自动转换脚本。
- Boss：按 Acts From the Past v1.0.5 移植守护者、六火亡魂、史莱姆老大及史莱姆完整两级分裂怪物链，并补齐 Mode Shift、Sharp Hide、Split 能力、行动状态机、动画、音效与 VFX（AFP-BOSS-01/02/03）。
- Encounter：新增三个 `RoomType.Monster` 心灵绽放专用遭遇；不进入普通地图池，史莱姆遭遇包含七个固定分裂槽位。
- 事件：新增第三幕（Glory / 荣耀之地）事件“大图书馆”（The Library），提供 20 张跨职业卡牌中选择 1 张及回复 33% 最大生命值两个选项，并补齐英语、简体中文、意大利语和俄语本地化（THE-LIBRARY-01）。
- 文档：新增 README 中英文语言切换 Tab 导航 ([README.md](README.md) / [README_EN.md](README_EN.md))，并将商店区域及商店遗物来源图标替换为商人 Profile 头像图标 (`Assets/profile/merchant.png`)。
- 本地化：补齐三个 Boss、分裂怪物、专用遭遇和心灵绽放战间页面的英语、简体中文、意大利语与俄语文本。

### Changed

- 遗物：日晷每累计洗牌 3 次获得的能量由 2 点提高至 3 点，触发频率与跨战斗计数保持不变（SUNDIAL-01）。
- 遗物：坚固钳子的格挡保留上限由 20 点下调至 15 点，并同步更新描述动态数值（STURDY-CLAMP-01）。
- 卡牌：调整「华丽收场」（Grand Finale）升级效果，取消 X+2 打出判断（基础与升级统一为抽牌堆卡牌数 ≤ X），改为打出时少扣除 2 点费用（扣除 Max(0, X-2) 能量）（GRAND-FINALE-02）。
- 事件：重新设计“禅意织者”（Zen Weaver）删牌事件的价格。删 1 张牌 (Emotional Awareness) 从 125 金下调至 75 金（事件出现门槛降至 75 金）；删 2 张牌 (Arachnid Acupuncture) 从 250 金下调至 150 金；顿悟维持 50 金（ZEN-WEAVER-01）。
- 事件：新增“为事件添加‘离开’选项”开关，统一控制“除虫者”“科学怪人”和“药水的未来？”三个事件的离开分支；默认开启，并在下次进入事件时生效（CONFIG-01）。
- 事件：心灵绽放第一战结算后恢复事件，玩家可带着 50 金币与稀有遗物离开，或接受不预览 Boss 与强化的未知第二战；点击后等概率抽取守护者、六火亡魂或史莱姆老大，并分别从耐久池（生命 +25% / 10 层覆甲 / 10 层再生）和威胁池（定制力量 / 1 层仪式）各抽取一项。胜利额外获得 100 金币、稀有遗物和罕见遗物，并保留普通怪物房奖励；强化只作用于开场 Boss，史莱姆分裂体不继承（MIND-BLOOM-02）。
- 图鉴：将红面具劫匪遭遇注册为事件战斗，使尖头（Pointy）、罗密欧（Romeo）、熊（Bear）显示在怪物图鉴「事件」分组中；保留 `RoomType.Monster` 与原有事件、奖励流程（MASKED-BANDITS-02）。
- 图鉴：仅将心灵绽放三场预留的往昔 Boss 第二战遭遇注册为事件战斗；第一战原版 Boss 包装遭遇不进入「事件」分组，实际战斗抽选与第二战入口状态保持不变（MIND-BLOOM-03）。
- 构建：删除 `Sts2BalanceMod/monsters/.gdignore`，让全部自定义怪物资源进入 Godot 扫描；移除场景对游戏本体 C# 源文件的导出期依赖，改由运行时视觉补丁包装 `NCreatureVisuals`，并将 LibGDX `.atlas` 加入 PCK 导出白名单。
- 遗物：鉴于先古遗物「破旧的玩偶」（ShabbyDoll）强度过高，暂时注释并禁用 ShabbyDoll 遗物代码及 Tanx 事件 Patch。

### Fixed

- 事件：修复心灵绽放第一战结束后清空战斗回放、第二战却未重新调用 `RecordInitialState`，导致首回合 checksum 抛出异常、结束回合控件消失且战斗卡死的问题；同时将金币/遗物过滤器收窄到第一战包装遭遇，使第二战按设计保留普通怪物房金币、卡牌与药水概率（MIND-BLOOM-02）。
- 事件：修复心灵绽放第一战胜利后退出并读档会重建初始页面、从而可重复挑战并领取奖励的问题；事件现在根据当前地图点已保存的 `MindBloomBossEncounter` 胜利历史恢复战间抉择页（MIND-BLOOM-04）。
- 图鉴：修复心灵绽放第一战包装遭遇将密林与暗港全部原版一层 Boss、随从错误归入「事件」分组的问题。
- 事件：第一战返回心灵绽放时重置并重新绑定原版 `EventCombatSynchronizer`，避免未来从同一事件进入第二战时抛出 `already ready`。
- 资源：修复 `.gdignore` 导致自定义怪物场景、Spine 与贴图未进入 PCK 的问题；最终 PCK 已核对包含全部怪物资源、VFX 图集和三组 Boss 音效。
- 文档：修正 README.md 中守护者、六火亡魂与史莱姆老大 Boss 图标错用为普通怪物图标的问题，提取并补齐对应的 Boss 地图图标。

## v0.1.7

### Changed

- 遗物：「尼利的宝典」（NilrysCodex）每回合末展示的 3 张候选卡牌改为升级版，玩家获得的将是升级后的卡牌（RELIC-04）。

## v0.1.6

### Changed

- 卡牌：修复「计划妥当」（Well-Laid Plans）升级时不降低耗能的问题，升级后正常从 2 费降至 1 费（CARD-11）。
- 卡牌：支持「计划妥当」（Well-Laid Plans）能力层数可叠加，重复打出时保留卡牌张数正常累加（CARD-12）。
- 卡牌：修正「火箭飞拳」（Rocket Punch）多语言描述文本，移除冗余的前置文本数字 0 并补齐抽牌文本（CARD-13）。

## v0.1.5

### Fixed

- baselib 底层 bug 修复 ModelID Patch 不正确

### Added

- 俄文本地化

### Changed

- 卡牌：回调「火箭飞拳」（Rocket Punch）为降至 0 费效果，生成状态牌时直接降为 0 费（CARD-09）。
- 卡牌：调整「华丽收场」（Grand Finale）升级效果为抽牌堆卡牌数 ≤ X + 2 时允许打出，且升级不再增加伤害（CARD-10）。
- 卡牌：调整「巨镰」（The Scythe）初始伤害为 16 点（CARD-08）。
- 卡牌：调整「创世之柱」（Pillar of Creation）格挡数值为 3 点（升级后 4 点）（CARD-07）。
- 遗物：重构「烘焙手套」（Toasty Mittens），回合开始可从手牌选择 1 张卡牌消耗（提供 Skip 选项），成功消耗后获得 1 点力量（RELIC-02）。
- 遗物：回调「图章戒指」（Signet Ring）获得金币为 999（RELIC-03）。

### Removed

- 卡牌：撤销「放松」（Relax）格挡增强 Patch，保持官方原版属性（CARD-06）。

## v0.1.4

### FIXED

- 卡牌：修复「计划妥当」（Well-Laid Plans）回合结束选卡保留界面，自动过滤掉手牌中已经具有【保留】属性的卡牌（CARD-04）。

## v0.1.3

### Added

- 卡牌：新增静默猎手（Silent）罕见攻击卡牌「内脏切除」（Eviscerate），耗能 3（本回合每丢弃 1 张牌耗能 -1），造成 7（升级 9）点伤害 3 次（CARD-01）。
- 事件：为「药水的未来？」（The Future of Potions）事件初始选项中新增「离开」分支，允许玩家保留药水直接离开（EVENT-01）。

### Refactored

- CI/CD：重构 Release GitHub Actions 工作流，采用官方 `actions/github-script@v7` 原生提取 `CHANGELOG.md` 版本日志，支持 `## vX.X.X` / `## [X.X.X]` 格式并移除对三方 Action 及 PowerShell 脚本的依赖。

### Changed

- 卡牌：从静默猎手卡池中移除原版卡牌「精密」（Pinpoint），由「内脏切除」（Eviscerate）替代（CARD-01）。

- 怪物：红面具强盗 Bear（熊）首回合【熊抱 BEAR_HUG】的 Debuff 从施加 1 层【易伤】调整为减少 2 点【敏捷】（MONSTER-01）。

## v0.1.2

### Refactored

- BOSS：重构感染棱柱 [InfestedPrism]，移除开场【活力火花】技能牌污染，改为受击穿透格挡叠加可计数的【感染】[InfectedPower] 机制，并重构 4 回合固定行动循环（轻击 / 重击 / 连击 / 强化）（BOSS-01）。

### Fixed

- BOSS：修复感染棱柱的单段攻击在部分被格挡时重复叠加【感染】的问题；同一攻击段对每名玩家最多施加 2 层，连击仍按每段独立结算（BOSS-01）。

### Changed

- 卡牌：巨镰 [The Scythe] 初始伤害由 13 提高至 20，维持每次打出后 4 / 5 的伤害成长（CARD-05）。
- 遗物：灵魂契约 [Soul Contract] 改为商店遗物，并移除拾取时扣除 10% 最大生命的代价（RELIC-03）。

## v0.1.1

### Changed

- 卡牌：回调魔球 [The Ball] 的每次打出成长幅度至 15 / 20（CARD-01）。
- 卡牌：回调触媒 [Accelerant] 至稀有（CARD-02）。
- 卡牌：恢复计划妥当 [Well-Laid Plans] 为 1 费、保留最多 1 / 2 张牌的效果；未选择的手牌会正常弃置，计划妥当仍支持多人游戏（CARD-03）。
- 卡牌：调整华丽收场 [Grand Finale] 为 X 费卡牌，打出条件调整为抽牌堆的牌数小于或等于 X（即当前能量）（CARD-04）。
- 遗物：历史课 [History Course] 恢复重复攻击牌与技能牌；诺努佩佩的钻石王冠 [Nonupeipe's Diamond Diadem] 恢复少牌回合受到敌人伤害减半（RELIC-01、RELIC-02）。

### Added

- UI/UX：添加「猛撞」（Ram）卡牌立绘（卡图）
- UI/UX：完善「进化」（Evolve）卡牌立绘（卡图）

### Changed

- 卡牌：探寻（Dowsing）任务要求从进入 5 个 ? 房间调整为进入 4 个 ? 房间（CARD-01）

### Docs

- 文档：将 [README.md](README.md) 中所有表格的卡牌、遗物、怪物和事件名称统一更新为 `中文 [英文]` 格式，便于代码查阅与检索

### Devops

- AI：添加了一套 AI 开发工具（skills）

## v0.1.0

### Added

- 卡牌：新增战士罕见卡牌「进化」（Evolve）与对应能力「进化」（EvolvePower）（CARD-04）
  - 效果：每当你抽到一张状态牌，抽 1（未升级）/ 2（升级）张牌。
  - 资源：生成并配置了「进化」卡牌插图 `evolve.png` 及能力图标 `evolve_power.png`。
- 本地化：补充了「进化」卡牌及能力的中文、英文、意大利文三语本地化翻译与说明。
- UI：采用中和作为 mod 的封面图
- 遗物：为新增遗物「灵魂契约」（SoulContract）添加限制补丁，使其仅出现在先古之民「瓦库」（Vakuu）的专属遗物池中。此外，拦截 Vakuu 的 `Pool1` 选项，固定让该遗物出现在第一选项，且当且仅当玩家卡组中拥有包含消耗（Exhaust）属性的卡牌时才出现该选项。

### Changed

- 卡牌：探寻（Dowsing）任务要求从进入 5 个 ? 房间调整为进入 4 个 ? 房间（CARD-01）
- 遗物：诅咒钥匙（CurseKey）跳过宝箱功能重构 + 诅咒时机调整（RELIC-01）
  - 移除独立跳过按钮，复用 ProceedButton，开箱前显示”跳过宝箱”+ 图标，点击后直接离开；开箱后恢复原生行为。
  - 诅咒改为选完遗物后生成（`UpdateText(ProceedLoc)` 时），而非开箱瞬间。
  - 选遗物时文字残留 Skip 修复、地图返回黑屏修复。`SkipLoc` 改为 `gameplay_ui.json`。
- 卡牌：战士卡牌「放血」（Bloodletting）稀有度由蓝卡（Uncommon）改回白卡（Common）（CARD-01）。
- 卡牌：颜色无特定「创世之柱」（Pillar of Creation）平衡调整（CARD-02）
  - 数值：护甲从原版的 5/8 调整为 3/4（通过 `BaseBlock = 3`，`UpgradeBlock = 1` 实现）。
  - 效果：重构其 Power 逻辑，由”每回合首次生成卡牌时触发”修改为”每当你生成一张卡牌均获得格挡”。
  - 描述：在 localization overrides 中重写了其三语描述以符合全新行为。
- 卡池：将「残酷」（Cruelty）从战士卡池中过滤移除，实现用「进化」无缝替代「残酷」（CARD-03）。

### Chore

- 新增 `.editorconfig`：统一 C# 12 代码风格规则（缩进、换行、命名等），与 `dotnet format` 配合
- 新增 `.github/workflows/lint.yml`：PR 自动触发 `dotnet format --verify-no-changes` 格式检查
- 新增 `.github/workflows/ai-review.yml`：PR 自动调用 Gemini Flash API 进行 AI 代码审查
- 优化构建与打包流程：消除 36 个重复 UID 警告、Unrecognized UID 警告、`.NET: Failed to load project assembly` 错误警告、Godot 导出崩溃 MSB3073 干扰警告，实现编译/打包 0 错误、0 警告输出

### Fixed

- 遗物：修复坚固夹子（SturdyClamp）因为 API 更新接口导致的错误

## v0.0.8.2-beta

### Added

- 事件：为「除虫者」（Bugslayer）事件初始选项新增「离开」分支，玩家可以安全离开而不用被迫选择卡牌。
- 事件：为「科学怪人」（TinkerTime，对应 `MadScience.cs`）事件初始选项新增「离开」分支，玩家可以选择直接走开而无须被迫当实验对象。
- 基础设施：在 `.csproj` 中增加了对 `BSchneppe.Sts2.ReferenceAssemblies` 和 `Lib.Harmony` 的条件引用，解决了在没有游戏文件的 CI 构建机上的编译依赖。
- 基础设施：重构了 GitHub Actions 的 `release.yml` 流程。目前当推送 tag（如 `v0.0.8.2-beta`）时，云端自动下载并配置 Godot 4.5.1 Mono 命令行工具及导出模板，全自动完成打包与 zip 上传，实现全托管的 CI/CD 发布。

### Fixed

- 遗物：修复「枯木树枝」（DeadBranch）对回合结束时消耗的虚无牌生成新牌时，因重复调用生成函数导致新加入手牌没有正确获得保留（Retain）效果的 BUG。

## v0.0.8.1-beta

### Added

- 遗物：新增 Hunter（Silent）专属罕见遗物「袖箭」（WristBlade）及其配套的中、英、意三语本地化与图标资源
- 遗物：新增 Hunter（Silent）专属普通遗物「悬浮风筝」（HoveringKite）及其配套的中、英、意三语本地化与图标资源
- 卡牌：新增 Necrobinder（骨妹）普通卡牌「猛撞」（Ram）及其配套的中、英、意三语本地化（CARD-11）
- 卡牌：新增 Necrobinder（骨妹）卡牌「比试」（Sparring）及其配套的中、英、意三语本地化与卡牌立绘（CARD-10）
- 基础设施：添加了 CodeGraph 相关的配置（如 Cursor/Gemini MCP、opencode、CLAUDE.md 等），方便在 Agent 中对项目源码进行快速索引和跳转
- 基础设施：为 `image_gen` 中的所有图片处理脚本添加了命名规范化功能（驼峰/大写转下划线蛇形小写 `to_snake_case`），使输出的资源文件名自动匹配游戏内 `RemovePrefix().ToLowerInvariant()` 路径规则（例如 `DeathReap.png` 自动转换为 `death_reap.png`）

### Changed

- 卡牌：能量汲取（Drain Power / DRAIN_POWER）伤害从 10/12 调整为 6/8，升级后由“随机升级 3 张”改为“升级弃牌堆的所有牌”（CARD-01）
- 卡牌：吸引仇恨（Pull Aggro / PULL_AGGRO）升级后属性调整为：召唤生命 6，格挡 9（CARD-02）
- 卡牌：回调了「挽歌」（Dirge）的消耗（Exhaust），但是增加了升级后的保留属性

### Fixed

- 修复/清理：移除了无用的 Time Eater 资源文件，并修复了 Romeo 怪物类中 `Mock` 异步方法缺少 `await` 的编译警告（CS1998）
- 修复：解决悬浮风筝（HoveringKite.cs）中因未对 Owner 或 Owner.Creature 进行空值校验而导致的潜在空引用解引用编译警告（CS8602）
- 修复：解决心灵绽放（MindBloom）事件点击 Boss 战斗分支时，由于传入了已 calls `.ToMutable()` 的 mutable 遭遇模型，导致 `EnterCombatWithoutExitingEvent` 内部重复调用 `ToMutable()` 触发 `MutableModelException` 崩溃的问题。改为直接传递 canonical 遭遇模型。

## v0.0.8-beta

### Added

- 卡牌：新增猎人金卡「步步为营」（StepByStep），X 费用消耗，后续 X 回合每回合 +1 抽 +1 能量（CARD-09）
- 能力：新增 `StepByStepPower`，基于 `ClarityPower` + `EnergyNextTurnPower` 实现多回合持续效果
- 能力图标：新增 `step_by_step_power.png` 大小图

### Changed

- BOSS：沙漏回归
- CARD: 沙漏的凋零卡，改为可以用一费打出消耗
- CARD: 鸡煲的压缩回调

### Fixed

- BUG：修复全神贯注的弃牌数量可选的问题

## v0.0.7

### Added

- 事件：更新自定义事件池的背景图
- 事件：新增老乞丐事件，要求每名玩家至少 75 金币才会进入事件池；给金币后切换为牧师图并进入删牌阶段。
- 遗物：活雾（瓦库）改为删4，不再删3。
- 事件：大转盘事件现在有自定义转盘 UI（移植自 ActsFromThePast 的 NWheelSpinScreen + WheelSpinMinigame）
- 怪物：时间吞噬者 Time Warp 触发时现在有时钟弹出视觉效果（移植自 ActsFromThePast 的 TimeWarpTurnEndEffect）
- 遗物：新增商店遗物「矮人铁砧」（DwarfAnvil），拾起时选择 3 张牌为它们附加「锻造」附魔；被附魔的牌费用永久 -1（最低 0 费），由 `ForgeEnchantment` 通过 `CardEnergyCost.UpgradeBy(-1)` 实现。

### Changed

- 音频：Sts2ModAudio 升级为 AFTP 风格（FadeIn/FadeOut/BossStinger/音量联动）
- 音频：移除旧 LocalAudioPatch 注入机制，改用 ModBgmPatch（Hook.BeforeCombatStart 触发 TimeEater BGM）
- 音频：TimeEaterBoss 移除 `CustomBgm`，由 ModBgmPatch 直接使用 Sts2ModAudio.FadeIn 播放
- 遗物：矮人铁砧效果从「Smith 锻造次数叠加公式」简化为「拾起时选 3 张牌附魔（费用 -1）」
- 事件：死灵书事件（CursedTome）和 J.A.X. 事件（Augmenter）**限制为仅 Act 2（Hive）出现**，避免第一幕过早遇到过于强大的遗物/卡牌。

### Fixed

- 事件：心灵绽放「我即战争」分支改为使用自定义 `MindBloomBossEncounter`（RoomType.Monster），避免 BOSS 战结束后误触发通关换幕。
- 事件：心灵绽放「我即战争」分支改为从本局第一层全量 Boss 池真随机选取，不再限制"已遭遇过的"。
- 事件：面具强盗事件改为限定在 Act 2（Hive）触发，修复事件不出现的 BUG-12
- 音频：修复带 `CustomBgm` 的 Boss 遭遇（TimeEater 等）战斗结束后 MOD 自定义 BGM 不停止的问题。
- 事件：修复心灵绽放 BOSS 战导致在第三幕会直接认为是和原版一样的 Boss 战，直接结束游戏的问题。
- 事件：面具帮熊Bear的Bear Hug改为施加1层脆弱，不再减少玩家敏捷。
- 事件：心灵绽放限制为仅在第三幕事件池出现，保留三层内宝箱前后分支阈值判断。
- Boss：多人模式下 TimeEater 血量按玩家数放大（456/480 × n），TimeWarp 计数改为 `12 + 3 × (n - 1)` 并在每次触发后按同一公式回填。
- 本地化：锻造附魔描述中 `{Energy:energyIcons()}` 改为 `{Amount:energyIcons()}`，匹配 `EnergyIconsFormatter` 期望的变量名（参考 Sown）。
- 附魔图标：`ForgeEnchantmentIconPatch` 通过 Harmony 重定向 `EnchantmentModel.get_IconPath`，把图标路径指向 `res://Sts2BalanceMod/images/enchantments/forge_enchantment.png`，避免回退到 `missing_enchantment.png`。

### Docs

- README：重写「调整内容」章节，按商店 / 卡牌 / 回归卡牌 / 怪物 Boss / 事件 / 遗物 / 附魔分类，并标注每条改动的原版效果对照，方便玩家快速了解 Mod 改动。
- `docs/balance-changes.md`：精简为只保留未完成的待办项（CARD-08 / CARD-09）与未解决的 BUG / FEATURE；所有已完成项移到 README。

## v0.0.6

**修复**

- 联机：升级最低 BaseLib 依赖到 `3.2.1`，避免旧版自定义消息注册表在反序列化联机数据包时抛出 `KeyNotFoundException`。
- 编译：修复 `ModeShiftPower.cs` 中 `decimal→int` 类型转换错误。
- 编译：修复 `Guardian.cs` 中 `ConditionalBranchState` 构造参数错误，创建 `SelectorBranchState` 自定义分支类替代。
- 编译：修复 `ModeShiftPower` 和 `SharpHidePower` 缺少本地化条目导致的 STS001 错误。
- 警告：修复 `MindBloom.cs` 中 `Rng` 空引用警告（CS8602）。
- Boss：将 TimeEater 本地音乐资源目录从 `bgm` 统一为 `music`，并让本地 OGG 音乐播完后自动循环。
- Boss：修正抽牌减少说明，明确层数代表持续回合数，效果固定为每回合少抽 1 张牌。
- Boss：为 TimeEater 的本地 OGG 音乐与 TimeWarp 音效增加 Godot 音频播放桥，避免把 `res://` 资源传给 FMOD 后报找不到音乐/音效路径。
- Boss：Head Slam 叠加 TimeWarp 凝视特效与原本命中打击特效；TimeWarp 强制结束回合取消额外屏幕特效，改为延长音效提示。
- Boss：修正 TimeEater 的 BGM 与 TimeWarp 音效资源路径，避免进入第三幕或触发时间扭曲时报缺失资源。
- Boss：TimeWarp 计数归零时直接回填至 12，不再被系统移除；触发强制结束玩家回合时延长播放时间扭曲音效提示。
- Boss：按设计表修正 TimeEater 招式，Head Slam 改为 2 层抽牌减少，A19+ 才塞入 2 张黏液；Ripple 不再施加脆弱；Haste 仅在 A19+ 额外获得格挡。

**补充修复**

- 红面具事件：Bear/Pointy/Romeo 改用 `res://Assets/ActsFromPast/ActsFromThePast/monsters/` 下的新资源路径，并为 MaskedBandits 事件接入可预加载 portrait，避免迁移目录后事件或战斗视觉资源为空。
- 构建：禁用只支持简单资源的 quick PCK，改由 Godot export 产出完整 PCK；Debug 不再把 `Assets`、`images`、`localization` 作为裸目录复制到 mods 目录。

**新增**

- 怪物：红面具三人帮 — Pointy（尖头）、Romeo（罗密欧）、Bear（熊）模型与战斗 AI。
- 遭遇：RedMaskBandits 遭遇战，三个强盗同时登场。
- 事件：MaskedBandits 事件，第 2 幕第 23 层后触发，可选择交金或战斗获取红面具。
- 卡牌：新增 J.A.X. 与死灵诅咒，作为一代事件回归依赖。
- 遗物：新增死灵之书、尼利的宝典、英雄宝典、绽放印记与突变之力。
- 事件：新增诅咒书本、增益研究者、神圣泉水、牧师、大转盘、红面具大人之墓，并简单注入现有事件池。
- Boss：移植时间吞噬者，接入时间扭曲能力、Boss 候选池与 ActsFromThePast 怪物资源。
- Boss：移植收藏家，接入收藏家本体、Torch Head 召唤物、Boss 候选池与 ActsFromThePast 怪物资源。
- 资源：补充 J.A.X.、死灵诅咒及本批一代事件遗物的卡图/遗物贴图。
- 抽象基类：新增 `Sts2MonsterModel`（怪物基类）和 `Sts2EncounterModel`（遭遇基类），统一 MOD 怪物/遭遇代码模式。

**变更**

- Boss：时间吞噬者改为替换三层 `AeonglassBoss`（永世沙漏）候选，不再追加到三层 Boss 池，保持三层 Boss 数量不变。
- Boss：Collector Boss 代码仍暂注释（`#if false`），资源与本地化保留，后续版本恢复开发。
- 怪物：移除六火亡魂（Hexaghost）及其心灵绽放遭遇，资源不再需要。
- 重构：Collector、TorchHead、TimeEater 改为继承 `Sts2MonsterModel`；CollectorBoss、TimeEaterBoss 改为继承 `Sts2EncounterModel`。

**修复**

- Boss：补充 `res://images/ui/run_history/time_eater_boss*.png` 兼容图标，修复进入第三幕时顶部 Boss 图标预加载失败导致的崩溃。
- Boss：恢复 TimeEater/TimeEaterBoss 编译，补齐半血 Haste 转阶段台词气泡、`TalkPos` Marker2D、Head Slam 减抽牌能力与三语本地化。
- ActsFromThePast 资源：修正 `Assets/ActsFromPast/ActsFromThePast/` 下场景、Spine 数据与导入元数据的 `res://ActsFromThePast/` 旧路径，改为当前项目实际路径，避免 monster `.tscn` 打开时视觉资源为空。
- 怪物图鉴 Error：红面具三人帮（Bear/Pointy/Romeo）spine 资源路径迁移至 `res://Assets/ActsFromThePast/ActsFromThePast/`；所有 61 个怪物 .tscn 恢复 `NCreatureVisuals.cs` 脚本引用（Godot 4 C# 脚本运行时由程序集解析，该引用是怪物视觉系统必需组件）。
- 图鉴名称显示 `monsters.XXX.name`：`Sts2MonsterModel` 覆盖 `Title` 属性显式拼接 `STS2BALANCEMOD-` 前缀；新增 `MonsterLocalizationInjectionPatch` 运行时注入 MOD 的 `monsters.json`。
- MaskedBandits 事件注册到 `ActModel.GenerateRooms` 事件池，第 2 幕问号格可见。
- RedMaskBandits 遭遇注入 `Hive.GenerateAllEncounters`，三怪在 Compendium 图鉴可见。

**本地化**

- 新增 eng/zhs/ita 三语言红面具强盗团本地化（名字、技能、事件文案）。
- 新增 eng/zhs/ita 三语言红面具强盗团本地化对话气泡文案

**调整**

- 骨妹挽歌：改为升级后不消耗，但不再提高召唤次数（CARD-01）
- 红面具从一般共享遗物池移除，改为通过红面具相关事件获得（RELIC-08）。
- 红面具大人之墓：移除支付敬意选项上的原生红面具 HoverTip，避免原生遗物描述解析能量图标池时中断事件初始化。
- 心灵绽放先接入非战斗分支；打一层 Boss 分支等待 Boss/遭遇资源链移植。

**文档**

- 新增 STS1 内容回归盘点清单，基于 ActsFromThePast 整理一代候选池与合并优先级
- 更新平衡调整清单，加入一代内容回归合并路线图

## v0.0.5

**新增**

- 遗物 · 宁静烟斗（PeacePipe）：在火堆新增烟斗选项，可移除一张牌（RELIC-05）。
- 遗物 · 诅咒钥匙（CurseKey）：每回合 +1 费用，每次获取奖励时获得一张随机诅咒牌（RELIC-07）
- 遗物 · 咖啡杯（CoffeeCup）：无法在火堆休息，每回合 +1 费用（RELIC-07）
- 遗物 · 融合之锤（FusionHammer）：无法锻造，每回合 +1 费用（RELIC-07）
- 遗物 · 微笑面具（SmilingMask）：删牌价格固定 50 金币（RELIC-06）

**变更**

- 骨妹挽歌：升级后改为不消耗，且不再提高召唤次数（CARD-01）

## v0.0.4

**新增**

- 遗物 · 御守（Omamori）：抵消接下来获得的 2 张诅咒牌，带计数器显示（EVENT-04）
- 遗物 · 枯木树枝（DeadBranch）：消耗牌时随机加入一张手牌（RELIC-03）
- 事件：旧日垃圾堆奖励池加入御守
- 补丁：坚固钳子保留护甲 10 → 20（RELIC-04）
- 本地化：新增意大利语（`ita`）翻译

**修复**

- 死亡收割：修复仅能攻击单体的问题，现对所有敌人生效（BUG-02）
- 枯木树枝：虚无牌消耗后，树枝生成的牌保留在手牌，不再误入弃牌堆（BUG-03）

**文档**

- 修正 README 中从其他项目拷贝的错误链接与项目名
- 新增 CHANGELOG 与 GitHub Actions 自动发布流程
- 添加 WatcherMod 参考 Mod 为 git submodule

## v0.0.3

**新增**

- 遗物 · 日晷（Sundial）：每将抽牌堆洗牌 3 次，获得 2 点能量（RELIC-01）
- 遗物 · 橙色药丸（OrangePill）：同一回合内打出攻击 / 技能 / 能力牌各一张后，移除所有负面效果（RELIC-02）
- 补丁：Boss 沙漏凋零卡改为可打出并消耗，保留成长机制（MON-01）
- 补丁：暂时从猎人卡池移除袖里乾坤，避免与刀舞定位冲突（CARD-08）

**变更**

- 刀舞：删除消耗词条，稀有度提升为蓝卡（CARD-02）
- 声明最低游戏版本 `0.107.0`，锁定 BaseLib `3.2.0+`
- 引入 `Sts2RelicModel` / `Sts2PowerModel` 抽象基类，重构遗物与能力注册方式

**修复**

- 橙色药丸：修复回合外未正确清理状态的问题
- 电动力学：修复特斯拉电圈无法触发群伤的问题
- 修复遗物图标文件命名不规范导致缺少图框的问题
- 联机黑屏：修复 `ModelId entry ID out of range` 报错（BUG-01）

**文档**

- 添加 README.md（安装指南、调整摘要、项目结构）

## v0.0.2

**新增**

- 卡牌回归 · 死亡收割（战士，LEGACY-01）
- 卡牌回归 · 硬撑（战士，LEGACY-02）
- 卡牌回归 · 全神贯注（猎人，LEGACY-03）
- 卡牌回归 · 电动力学（机器人，替换吞噬暗影，LEGACY-04）
- 补丁：V6+ 高阶删牌价格调整为 75 基础 + 25/次递增（SHOP-01）

**变更**

- 骨妹挽歌：改为不消耗（CARD-01）
- 杂技：蓝卡降为白卡（CARD-03）
- 认知偏差：五回合内每回合扣 1 点聚焦，之后停止扣除（CARD-04）
- 多重释放：升级后增加保留词条（CARD-05）
- 幽魂形态：清除减敏捷负面效果（CARD-07）
- 放松：格挡 15/17 → 18/20（CARD-06）
- 卡池注入方式由 Harmony Patch 改为 `ModHelper.AddModelToPool`

**修复**

- 声明不支持旧版游戏，避免版本不匹配时内部报错

**文档**

- 添加 `docs/sts2-modding-guide.md` 与 `docs/balance-changes.md`
- 添加 `AGENTS.md` 协作规范与知识库

## v0.0.1

**新增**

- 初始化 Godot 4 + C# + BaseLib + Harmony 项目框架
- Mod 入口 `MainFile.cs` 与资源路径工具 `StringExtensions`
- 图片批处理脚本 `image_gen/`（卡牌 / 遗物 / 能力切图）
- GitHub Actions 发布工作流
