# 卡牌、事件、遗物与随机数预测

卡牌的数值和文本独立生效，无需安装预测模组。适配使用已有开关，在游戏 v0.115.0 上以 Random Foreseer [v0.20.1](https://github.com/hotwords123/StS2.RandomForeseer/tree/v0.20.1) 和 [v0.21.0](https://github.com/hotwords123/StS2.RandomForeseer/tree/v0.21.0) 做回归。版本号只用于记录测试环境和诊断。

## 哪些改动能直接被预测器读取

原版卡的 `CanonicalVars` 生成初始变量，`DynamicVars` 保存每张牌当前的值。升级、出牌和本地化应使用同一个变量。调整单项数值时用 [AdjustBase](../../../Sts2BalanceModCode/Patches/Cards/CardVariableAdjustments.cs) 复制目标变量，保留其具体类型和其余字段。

| 卡牌 | 数值来源 | 验收重点 |
| --- | --- | --- |
| 辉光 C30 | `Cards` 增加 1，沿用原版 `Stars` 升级 | 两个等级立即抽 2 张，下回合不额外抽。关闭后两回合各抽 1 张 |
| 燃料 C20 | 保留 `Energy`，补充 `Cards` | 回能后抽 1 / 2 张。关闭后只回能 |
| 巫术打击、巫术防御 E14 | `Cards` 和各自的 `PowerVar` | 默认抽 1 张，修改抽牌变量后预测跟随变化 |
| 内脏切除 C16 | `Damage`、`HitCount` | 预测 3 段攻击，无修正时合计 21 / 27 |
| 能量汲取 C25 | `Damage` 减少 4，保留 `Cards` | 基础随机选 2 张，升级后按弃牌堆顺序选全部可升级牌 |
| 魔球 C32 | `Increase` 增加 5 | 成长值 15 / 20，降级后还原 |
| 冷却剂 C21 | `CoolantPower` 减少 1，触发时读取模拟层数 | 打出自己的能力牌后抽牌，含冷却剂自身，叠层后按总层数抽取 |
| 华丽收场 C11 | `EnergySaved`、模拟抽牌堆与 X 费加成 | 可打出判断与扣费共用公式，最低 0。X 不改变攻击段数 |
| 裂变 C37 | 模拟球数乘以 `Energy` 和 `Cards` | 基础移除、升级逐个激发，再回能抽牌。保留球槽 |
| 硬撑、女巫形态 | `Cards`、`WitchFormPower` | 伤口数量和回合开始额外抽牌数跟随卡牌变量 |

安可、吸引仇恨、巨镰已在升级或成长时更新原生变量。裂变按充能球个数乘以单球收益。全神贯注和计划妥当的 `Cards` 分别表示弃牌和保留数量，不能将所有含 `Cards` 的卡牌视为直接抽牌。

## 需要单独适配的结算

[上游推断器](https://github.com/hotwords123/StS2.RandomForeseer/blob/v0.21.0/RandomForeseerCode/InCombat/Mirrors/Cards/OnPlay/Inference/CardOnPlayInferrer.cs) 读取原始 `OnPlay`，无法看到 Harmony 增删的步骤。[可选适配](../../../Sts2BalanceModCode/Patches/Cards/RandomForeseerCardPatch.cs) 在模组加载完成后按开关检查实际类型、方法签名和所需字段，只操作预测副本。

- 辉光和燃料先模拟资源收益，再按 `Cards` 抽牌。巫术牌复用预测器的攻击或格挡与抽牌逻辑。关闭模组牌预测时保留预测器的选择。
- [上游能量汲取](https://github.com/hotwords123/StS2.RandomForeseer/blob/v0.21.0/RandomForeseerCode/InCombat/Mirrors/Cards/OnPlay/CardSelectionCardMirrors.cs) 固定执行随机选择。只替换该调用，与真实出牌共用选牌逻辑。升级后跳过洗牌，避免推进后续模拟随机数。
- [华丽收场与冷却剂](../../../Sts2BalanceModCode/Patches/Cards/RandomForeseerCardPatch.Combat.cs) 从预测器的战斗状态读取能量、抽牌堆和能力层数。冷却剂只在常规出牌后阶段触发一次。抽牌上限、洗牌和禁止抽牌由预测器处理。
- [裂变](../../../Sts2BalanceModCode/Patches/Cards/RandomForeseerCardPatch.OnPlay.cs) 在处理前记录球数。升级后逐个激发队首的球，避免把同一个球重复激发多次。基础版逐个移除模拟副本，不能清空球槽容量。

未安装时跳过适配。若某个接口缺失，日志中搜索 `Random Foreseer` 和 `Skipped` 查看受影响的功能。共用推断入口变化会影响依赖它的牌，独立的冷却剂触发和能量汲取选牌仍可安装。上游保留旧签名但改变行为时，仍需重跑测试。

## 事件与小游戏

[事件适配](../../../Sts2BalanceModCode/Runtime/RandomForeseerEvents.cs)通过预测器的事件注册表接入选项悬浮窗和事件设置页。加载后才解析接口，未安装预测器时保留原流程。[各事件的预测方法](../../../Sts2BalanceModCode/Runtime/RandomForeseerEvents.Predictions.cs)只在对应选项触发。

- 事件自身的随机选择使用当前 `Rng.ToSerializable()` 创建副本。实际结算与预览共用转盘落点、搜查判定、书本选择及 Boss 强化抽取逻辑。预览不能调用 `Populate`、设置遭遇强化或创建真实局内卡牌。
- 奖励、变牌和遗物借助上游的模拟器读取副本。增益研究者使用 `Niche` 随机流，按可用的选牌接口绑定预览。竞技场与心灵绽放的战后遗物只在关闭公平模式时显示。
- 棋盘只读取已发好的牌、当前蚌群和既定落点。联机同步仍只传递玩家实际选择。预测开关不参与存档、投票或联机配置校验。

## 遗物

[遗物适配入口](../../../Sts2BalanceModCode/Runtime/RandomForeseerRelics.cs)在模组加载完成后，根据已启用的遗物和实际可用的接口注册监听器。没有安装预测器时，魔盒的变牌修复、遗物数值和确认流程仍然生效。

| 场景 | 预览和实际结算如何对齐 |
| --- | --- |
| 潘多拉魔盒 R11 | 依牌组顺序变化可移除的基础打击与防御，使用玩家的 `PlayerRng.Transformations`。不再推进共享 `Niche`，本地玩家确认后拾取任务才结束 |
| 沙堡 R01、华美手镯 R09 | 自选前不替玩家抽取目标。沙堡在确认页按当前选择筛出仍可升级的牌，用 `Niche` 副本计算额外目标。返回重选后重新计算 |
| 问号牌 R31 | 旧版重掷与新版运行模拟都复用实际候选过滤、去重和重复兜底规则。使用各自模拟器的奖励随机数与稀有度状态，固定奖励及普通选牌不加牌 |
| 奇怪的汤勺 R26、枯木树枝 R15 | 先用 `CombatCardSelection` 预测出牌去向，凋萎不判定。只有真正消耗才用 `CombatCardGeneration` 生牌。沿用棱彩宝石卡池与虚无触发的临时保留 |
| 死灵之书、尼利的宝典 E05 | 同一模拟内只有第一次符合费用的攻击牌会额外打出。回合末仅展示宝典的升级候选，不假定玩家是否选择或把牌插入何处 |
| 日晷 R13、悬浮风筝 R24、橙色药丸 R14 | 从当前计数和打牌状态开始，每次预测独立维护，清除负面效果时排除魂缚锁链 |
| 蓝蜡烛 R27、钻石头冠 R06 | 在模拟器内结算失去生命。减伤使用本回合真实与模拟的已完成出牌记录，以及模拟中的敌方回合 |
| 诅咒钥匙 R21、御守 R16 | 根据当前单人宝箱和 `Niche` 副本展示诅咒，预览不扣御守次数。跳过宝箱不会触发实际抽取 |

沙堡确认页和宝箱预览遵循预测器的先古遗物开关与公平模式。选牌或领取遗物触发其他模组改变卡池、牌组或随机流时，实际结果可能随之改变。英雄宝典和历史课在玩家回合开始后执行，上游的回合结束预测只推演到敌方行动，不提前猜测下一回合的开局。

## 启动回归

`StartupPatchPlanExcludesOptionalAdapters` 通过 [BalanceRegistry.Validate](../../../Sts2BalanceModCode/Settings/BalanceRegistry.cs) 生成启动列表，再用实际安装逻辑检查「辉光」补丁。启动列表只包含显式标注 `[HarmonyPatch]` 且没有未绑定泛型参数的类型。手动注册的 `Prefix`、`Postfix` 方法等到 `ModsLoadedEvent` 后再绑定预测器接口。

1. 仅启用 RitsuLib 和本模组，重启游戏。检查本次日志有 `Sts2BalanceMod 加载完成`，没有 `Undefined target method` 或模组初始化异常。单独看到主菜单或模组数量不足以判定加载成功。
2. 用临时存档打开单人模式，选择铁甲战士，进入第一幕并开始战斗。
3. 额外启用「随机数预测」后重启，检查两个模组均完成初始化，再验证下方的预测用例。

## 本地回归

在本机安装游戏，按[上游测试指南](https://github.com/hotwords123/StS2.RandomForeseer/blob/v0.21.0/docs/testing.md) 为待测的上游检出目录配置 `local.props`。从本仓库根目录执行以下命令，示例假设两个仓库同级。

```powershell
dotnet build -c Release -p:SkipGodotExport=true
$targets = (Resolve-Path docs/tests/foreseer/BalanceForeseer.targets).Path
dotnet test ../StS2.RandomForeseer/tests/RandomForeseer.Tests/RandomForeseer.Tests.csproj -c Release "-p:CustomAfterMicrosoftCommonTargets=$targets" --filter FullyQualifiedName~BalanceForeseer
```

测试只在本次构建中把[卡牌测试](BalanceForeseerTests.cs)、[事件测试](BalanceForeseerEventTests.cs)和[遗物测试](BalanceForeseerRelicTests.cs)加入上游测试工程。检测到新版拾取模拟器时还会加入[运行副本测试](BalanceForeseerRunRelicTests.cs)。魔盒用例拦截变牌命令和确认窗口，检查随机序列与等待时序。实际窗口、工坊加载、悬停显示与双端体验仍需在游戏内验证。

在 Godot 4.5.1 中执行 `godot --headless --script res://docs/tests/events/foreseer.gd` 验证翻牌、危险标记与落点，再执行 `godot --headless --script res://docs/tests/events/pearl_dive.gd` 验证采珠结算与联机选择。
