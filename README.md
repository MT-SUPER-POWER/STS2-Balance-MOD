<div align="center">
  <img alt="logo" height="100" width="100" src="docs/img/icon.ico" />
  <h2> Sts2BalanceMod </h2>
  <p> Sts2BalanceMod — 《杀戮尖塔 2》平衡调整 Mod </p>
  <p>
    <img src="https://img.shields.io/badge/Language-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-blue?style=flat-square" alt="简体中文" />
    <a href="README_EN.md"><img src="https://img.shields.io/badge/Language-English-lightgrey?style=flat-square" alt="English" /></a>
  </p>
  <p>
    <img src="Assets/profile/ironclad.png" width="28" height="28" title="铁甲战士 (Ironclad)" />
    <img src="Assets/profile/silent.png" width="28" height="28" title="静默猎手 (Silent)" />
    <img src="Assets/profile/regent.png" width="28" height="28" title="储君 (Regent)" />
    <img src="Assets/profile/necrobinder.png" width="28" height="28" title="死灵缚者 (Necrobinder)" />
    <img src="Assets/profile/defect.png" width="28" height="28" title="故障机器人 (Defect)" />
  </p>
  <a href="https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/stargazers">
    <img src="https://img.shields.io/github/stars/MT-SUPER-POWER/STS2-Balance-MOD?style=flat" alt="Stars" />
  </a>
  <a href="https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/releases">
    <img src="https://img.shields.io/github/v/release/MT-SUPER-POWER/STS2-Balance-MOD" alt="Version" />
  </a>
  <a href="https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/issues">
    <img src="https://img.shields.io/github/issues/MT-SUPER-POWER/STS2-Balance-MOD" alt="Issues" />
  </a>
  <a href="https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/actions/workflows/code-check.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/MT-SUPER-POWER/STS2-Balance-MOD/code-check.yml?branch=main&label=Code%20Check&logo=github" alt="Code Check" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/MT-SUPER-POWER/STS2-Balance-MOD" alt="License" />
  </a>
</div>

## 安装

### 前置要求

1. **[Slay the Spire 2](https://store.steampowered.com/app/2868840/Slay_the_Spire_2/)** 版本 ≥ 0.114.0
2. **[RitsuLib](https://github.com/BAKAOLC/STS2-RitsuLib)** — Mod 加载前置库，需先安装与当前游戏版本兼容的最新稳定版

### 安装步骤

1. 从 [最新正式版](https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/releases/latest) 下载 ZIP。
2. 打开游戏安装目录，在游戏可执行文件旁的 `mods/Sts2BalanceMod/` 下解压出同名的 `.dll`、`.pck` 和 `.json` 三个文件。
3. 将 RitsuLib 安装到 `mods/STS2-RitsuLib/`。
4. 启动游戏，在 Mod 管理页面确认 `Sts2BalanceMod` 已勾选

维护者可用 [Node.js 工坊发布脚本](CONTRIBUTING.md#用-nodejs-更新-steam-创意工坊) 预览和上传本地发布包。

---

## 调整内容

[v0.6.3](CHANGELOG.md#v063) 调整愚者「安可」升级为保持 0 费、抽 2 张且本回合可再打出 2 张牌，并将愚者「乐观」回调为基础带消耗、升级移除消耗（不再提升抽牌）。

> [!note]
> 以下是本 Mod 已经实装的所有平衡与内容调整。
>
> 版本变更记录见 **[CHANGELOG.md](CHANGELOG.md)**，能力与效果手册见 **[docs/powers.md](docs/powers.md)**，事件与遭遇手册见 **[docs/events.md](docs/events.md)**，待办项见 **[docs/balance-changes.md](docs/balance-changes.md)**。

### Mod 设置

在 RitsuLib 的 Mod 设置页面按分区调整，默认全部开启；已有三个开关的选择会保留。内容分区默认折叠，展开后逐项开关，不提供全开 / 全关。侧栏保留简短分区名，条目说明显示当前状态。完整条目见 [分区开关清单](docs/settings-catalog-proposal.md)。

| 分区 | 控制内容 |
| --- | --- |
| 新增卡牌 / 新增普通遗物 | 每张卡牌、每件普通遗物独立开关 |
| 新增事件 / 回归事件 | 每个事件独立开关，专属奖励和配套机制跟随事件 |
| 原版卡牌 / 普通遗物 / 事件调整 | 逐项恢复或启用调整，三个事件的离开选项分别控制 |
| 先古之民调整 | 独立于普通遗物，按先古之民分组；玩偶联动归探克斯，咖啡杯等归达尔夫 |
| 怪物 / 通用规则 | 凋萎、感染棱柱、商店删牌与诅咒钥匙单人跳过宝箱 |

配置保存后统一**重启游戏生效**。 修改开关后，刚操作的选项下方会显示「重启游戏」按钮，可继续调整后统一重启；撤销全部待生效改动后提示消失。列表通过下拉选择「全部 / 当前生效 / 待重启」，区分已启用、已关闭和待生效的选择；主菜单设置页提供「保存并重启游戏」，对局或房间内请先退出到主菜单。关闭新增内容会阻止后续常规获取并在图鉴中彻底隐形，旧存档已经持有的内容仍保留，不撤销已经发生的永久变化。

`godot.log` 的启动摘要会列出生效的玩法设置数量，以及已关闭的玩法设置编号。

联机入房时检查双方**本次启动生效的玩法配置**。有差异时，原版错误弹窗显示差异数量和第一项，选择「详情」可查看全部设置及双方的值。配置缺失或无法读取时，弹窗会指出失败环节。

开发环境的路径、DLL 与目录说明见 [贡献指南](CONTRIBUTING.md)。

### 商店

#### 高进阶删牌价格（SHOP-01）

- **原版**：A6+ 删牌一律 50 金币，后续每删一张 +25。
- **MOD 改后**：小于A6 基础 50 金币（每张 +25），**A6+ 基础 75 金币**（每张 +25）。

### 卡牌调整

本模组只需 RitsuLib 作为前置。若同时启用[随机数预测](https://steamcommunity.com/sharedfiles/filedetails/?id=3747531952)，本模组会在加载完成后自动识别可用接口，无需指定版本。支持「辉光」「燃料」「能量汲取」「华丽收场」「裂变」与「冷却剂」的调整效果。请开启「自动推断卡牌效果」，预测「裂变」等新增牌还需关闭「仅预测原版卡牌」。[适配范围](docs/tests/foreseer/README.md)

「凋萎」「凡庸」「呼唤」的动态卡框已迁至独立视觉 Mod [STS2 Dynamic Cards](https://github.com/MT-SUPER-POWER/STS2-Dynamic-Cards)，可单独安装。

[「女巫形态」特效预览](Sts2BalanceMod/scenes/cards/preview/witch_form/witch_form.tscn)可在 Godot 中按 F6 运行。三只缝口幽灵环绕角色，按 M 切换多段攻击，点击抽牌堆查看翻牌入手。左右拖动调整角度，按 T 对照卡图。该 3D 幽灵特效已同步接入正式战斗（含环绕、实战多段攻击、受击与额外抽牌幽灵伴飞）。

| 卡牌 | 角色 | 类型 | 稀有度 | 原版 | MOD 改后 |
| --- | :-: | :-: | :-: | --- | --- |
| **挽歌 [Dirge]** | <img src="Assets/profile/necrobinder.png" width="22" height="22" title="死灵缚者 (Necrobinder)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 升级后召唤次数 +1，消耗，灵魂+ | 升级后**额外追加保留词条** |
| **刀舞 [Blade Dance]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 技能 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | 白卡（普通），打出后消耗 | 删除消耗词条，稀有度升为 <img src="Assets/rarity/uncommon.png" width="18" height="18" valign="middle" title="罕见 (Uncommon)"> **罕见**，可多次复用 |
| **杂技 [Acrobatics]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 蓝卡（罕见），入手门槛较高 | 稀有度降为 <img src="Assets/rarity/common.png" width="18" height="18" valign="middle" title="普通 (Common)"> **普通**，提升入手概率 |
| **认知偏差 [Biased Cognition]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 能力 | <img src="Assets/rarity/special.png" width="22" height="22" title="先古 (Ancient)"> | 每回合 -1 集中，永久持续 | 集中在对应回合后自动消失，不再扣除超出提升点数的集中 |
| **多重释放 [Multicast]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 升级后 X+1 次释放 | 升级改为仅追加**保留**词条（取消原版 X+1） |
| **幽魂形态 [Wraith Form]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 能力 | <img src="Assets/rarity/special.png" width="22" height="22" title="先古 (Ancient)"> | 获得无实体后每回合累积减敏捷负面 | 打出时只施加无实体，**彻底删除减敏捷负面效果** |
| **袖里乾坤 [Up My Sleeve]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 每次打出后减少费用，定位与刀舞冲突 | 从猎人卡池中**完全移除** |
| **燃料 [Fuel]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/special.png" width="22" height="22" title="特殊 (Token)"> | 获得 1 / 2 点能量 | 获得 1 点能量，**抽 1 / 2 张牌** |
| **能量汲取 [Drain Power]** | <img src="Assets/profile/necrobinder.png" width="22" height="22" title="死灵缚者 (Necrobinder)"> | 攻击 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | 造成 10/12 伤害，升级后随机升级弃牌堆 3 张 | 伤害降为 **6/8**；基础随机升级弃牌堆 **2 张**，升级后改为升级弃牌堆**全部可升级牌** |
| **吸引仇恨 [Pull Aggro]** | <img src="Assets/profile/necrobinder.png" width="22" height="22" title="死灵缚者 (Necrobinder)"> | 技能 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | 升级后原版数值 | 升级后调整为：**召唤 6，格挡 9 点** |
| **凋萎 [Wither]** | <img src="Assets/map/aeonglass_boss.png" width="22" height="22" title="永世沙漏 (Aeonglass)"> | 状态 | <img src="Assets/rarity/special.png" width="22" height="22" title="状态 (Status)"> | 不可打出，回合结束受伤害，随沙漏成长 | 改为 **1 费可打出**，打出后消耗；且**每累计 2 次升级打出费用 +1**（保留成长机制） |
| **辉光 [Glow]** | <img src="Assets/profile/regent.png" width="22" height="22" title="储君 (Regent)"> | 技能 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | 获得星尘，本回合和下回合各抽 1 张 | **立即抽 2 张**，下回合不再额外抽牌。升级多获得 1 星尘 |
| **放血 [Bloodletting]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 蓝卡（罕见）（v1.0.9 修改） | 稀有度改回 <img src="Assets/rarity/common.png" width="18" height="18" valign="middle" title="普通 (Common)"> **普通** |
| **且战且退 [Fighting Retreat]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 原官方名称「跃跃欲试 / Expect a Fight」 | 全语言调整名称为**「且战且退 / Fighting Retreat」**，机制与数值保持原版一致 |
| **被遗忘的仪式 [Forgotten Ritual]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 消耗，本回合消耗过牌获得 3（升级：4）点能量 | 升级后**取消消耗**词条（保持获得 3 点能量） |
| **魔球 [The Ball]** | <img src="Assets/profile/colorless.png" width="22" height="22" title="无色 (Colorless)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 每次打出后伤害成长 **10 / 15** | 成长幅度改为 **15 / 20** |
| **巨镰 [The Scythe]** | <img src="Assets/profile/necrobinder.png" width="22" height="22" title="死灵缚者 (Necrobinder)"> | 攻击 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 2 费，消耗；造成 13 点伤害，每次打出后伤害成长 **4 / 5** | 初始伤害调整为 **16** 点，配合官方 **5 / 7** 的成长幅度 |
| **计划妥当 [Well-Laid Plans]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 能力 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 金卡（稀有），2 / 1 费；回合结束时不弃牌 | 稀有度降为 <img src="Assets/rarity/uncommon.png" width="18" height="18" valign="middle" title="罕见 (Uncommon)"> **罕见**，**1 费（升级不减费）**；回合结束时保留最多 **1 / 2** 张牌（再次打出保留张数可叠加，选卡界面自动过滤手牌中已有【保留】属性的牌），未选择的手牌正常弃置，并保留多人可用支持 |
| **华丽收场 [Grand Finale]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 攻击 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 0 费，抽牌堆有 0 张牌时打出 | **X 费**，按抽牌堆张数扣能量。升级少扣 2 点，化学 X 等加成进一步减费，最低 0 点。能量足够即可打出 |
| **精密 [Pinpoint]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 耗能按技能打出数减少，造成伤害 | 从猎人卡池中**完全移除**（由「内脏切除」替代） |
| **冷却剂 [Coolant]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 能力 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 金卡（稀有），1 费；回合开始按充能球种类加格挡 | 稀有度降为 <img src="Assets/rarity/uncommon.png" width="18" height="18" valign="middle" title="罕见 (Uncommon)"> **罕见**，1 费；重做为能力抽牌引擎——每当你打出一张能力牌，抽 **1 / 2** 张牌（类似 1 代散热片） |
| **人工合成 [Synthesis]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 2 费，造成 14 / 20 伤害，下一张能力牌 0 费 | 从机器人卡池中**完全移除** |
| **碎片整理 [Defragment]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 能力 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 金卡（稀有），1 费；获得 1（升级 2）点集中 | 稀有度降为 <img src="Assets/rarity/uncommon.png" width="18" height="18" valign="middle" title="罕见 (Uncommon)"> **罕见**，让集中流基础地基更易获取（CARD-DEFRAGMENT-01） |
| **同步 [Synchronize]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 罕见，1 费；按充能球种类加临时集中 | 从机器人卡池中**完全移除** |
| **旋律图标 [Melody Icons]** | <img src="Assets/profile/fool.png" width="22" height="22" alt="愚者 (Fool)" title="愚者 (Fool)"> | 全部 | — | 牌名和描述用文字显示「哇」「啾」「叽」 | 三种旋律只显示对应图标，仍可按原名搜索 |
| **哇 啾 叽 [Wah Cho Ki]** | <img src="Assets/profile/fool.png" width="22" height="22" alt="愚者 (Fool)" title="愚者 (Fool)"> | 攻击 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | **2 费**，造成 8/10 伤害、8/10 格挡、抽 1/2 张牌 | 费用回调为 **1 费**，其余数值与效果保持原版 |
| **哇 交响乐 [Wah Symphony]** | <img src="Assets/profile/fool.png" width="22" height="22" alt="愚者 (Fool)" title="愚者 (Fool)"> | 攻击 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 仅统计含“啾”或“叽”的牌增加伤害 | 回调为统计含**“哇”“啾”“叽”**的所有牌，并恢复对应旋律提示 |
| **乐观 [Optimism]** | <img src="Assets/profile/fool.png" width="22" height="22" alt="愚者 (Fool)" title="愚者 (Fool)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 1 费，无消耗；每消耗 1 张悲伤抽 **1 / 2** 张牌 | 回调为 v0.114.0 设计：基础恢复**消耗**，升级改为**移除消耗**（每消耗 1 张悲伤保持抽 1 张） |
| **安可 [Encore]** | <img src="Assets/profile/fool.png" width="22" height="22" alt="愚者 (Fool)" title="愚者 (Fool)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 0 费，升级后抽牌 `2 → 3`，本回合可再打出牌数仍为 `1` | 保持 **0 费**、回 1 费、抽 **2** 张牌，升级改为本回合可再打出牌数 **`1 → 2`**（取消抽牌 +1） |

### 一代卡牌回归

| 卡牌 | 角色 | 类型 | 稀有度 | 费用 | 效果（基础 / 升级） |
| --- | :-: | :-: | :-: | :-: | --- |
| **死亡收割 [Death Reap]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 攻击 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 2 | 消耗。对所有敌人造成 **4 / 6** 点伤害，并回复等量于实际造成的非格挡伤害的生命值。 |
| **硬撑 [Power Through]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 1 | 获得 **15 / 20** 点格挡，将 2 张伤口加入手牌。 |
| **进化 [Evolve]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 能力 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 1 | 每当你抽到一张状态牌，抽 **1 / 2** 张牌。 |
| **全神贯注 [Concentrate]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 技能 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 0 | 丢弃 **3 / 2** 张牌，获得 2 点能量。 |
| **内脏切除 [Eviscerate]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 3 | 本回合每丢弃 1 张牌耗能 -1 点。造成 **7 / 9** 点伤害 3 次。 |
| **电动力学 [Electrodynamics]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 能力 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 2 | 召唤 **2 / 3** 个闪电球，且闪电球改为攻击所有敌人。 |
| **耗尽 [Consume]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 2 | 失去 1 个充能球栏位，获得 **2 / 3** 点集中。（CARD-CONSUME-01） |
| **裂变 [Fission]** [卡图](Sts2BalanceMod/images/card_portraits/big/Fission.png) | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 0 | 消耗。移除（升级：激发）所有充能球。每移除/激发一个充能球，获得 1 点能量并抽 1 张牌。（CARD-FISSION-01） |
| **瞄准靶心 [Bullseye]** | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 1 | 造成 **8 / 11** 点伤害。给予 **2 / 3** 层【跟踪锁定】。（CARD-BULLSEYE-01） |
| **递归 [Recursion]** [卡图](Sts2BalanceMod/images/card_portraits/big/Recursion.png) | <img src="Assets/profile/defect.png" width="22" height="22" title="故障机器人 (Defect)"> | 技能 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | **1 / 0** | 激发你最右侧的充能球。然后生成一个刚才被激发的充能球。（CARD-RECURSION-01） |

### 新增卡牌

| 卡牌 | 角色 | 类型 | 稀有度 | 费用 | 效果（基础 / 升级） |
| --- | :-: | :-: | :-: | :-: | --- |
| **猛撞 [Ram]** | <img src="Assets/profile/necrobinder.png" width="22" height="22" title="死灵缚者 (Necrobinder)"> | 攻击 | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | 2 | 奥斯提失去 **8 / 7** 点生命，对所有敌人造成 **20 / 26** 点伤害；奥斯提生命不足时无法触发效果。 |
| **步步为营 [Step by Step]** | <img src="Assets/profile/silent.png" width="22" height="22" title="静默猎手 (Silent)"> | 技能 | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | X | 消耗。接下来 X（升级：X+1）回合，每回合多抽 1 张牌并多获得 1 点能量。升级后额外获得保留词条。 |
| **好友撞击 [Buddy Slam]** | <img src="Assets/profile/ironclad.png" width="22" height="22" title="铁甲战士 (Ironclad)"> | 攻击 | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 1（升级：0） | **仅多人模式出现**。造成等同于其他队友中最高格挡值的伤害。 |
| **女巫形态 [Witch Form]** | <img src="Assets/profile/colorless.png" width="22" height="22" title="无色 (Colorless)"> | 能力 | <img src="Assets/rarity/special.png" width="22" height="22" title="先古 / 特殊 (Special)"> | 3（升级：2） | 每回合开始时额外多抽 1 张牌。打出时将本场战斗中所有的基础打击与防御蜕变为升级后的「巫术打击+」与「巫术防御+」。升级后获得固有。（由先古遗物「精致的玩偶」获得，可在 Mod 设置中开关联动） |

### 能力调整

> [!tip]
> 完整的能力、减益与 Boss 机制说明见 **[docs/powers.md](docs/powers.md)**。

| 能力 / 效果 | 分类 | 来源 | 效果说明 |
| :-- | :-: | :-- | :-- |
| <img src="Assets/powers/electrodynamics_power.png" width="22" height="22" valign="middle"> **电动力学 [Electrodynamics]** | 玩家 Buff | <img src="Assets/profile/defect.png" width="18" height="18" title="故障机器人"> 故障机器人卡牌「电动力学」 | [闪电]球改为攻击所有敌人。 |
| <img src="Assets/powers/evolve_power.png" width="22" height="22" valign="middle"> **进化 [Evolve]** | 玩家 Buff | <img src="Assets/profile/ironclad.png" width="18" height="18" title="铁甲战士"> 铁甲战士卡牌「进化」 | 每当你抽到状态牌，抽 **1 / 2** 张牌。 |
| <img src="Assets/powers/step_by_step_power.png" width="22" height="22" valign="middle"> **步步为营 [Step by Step]** | 玩家 Buff | <img src="Assets/profile/silent.png" width="18" height="18" title="静默猎手"> 静默猎手卡牌「步步为营」 | 每回合多抽 1 张牌并多获得 1 点能量，持续 **X / X+1** 回合。 |
| <img src="Sts2BalanceMod/images/powers/WitchFormPower.png" width="22" height="22" valign="middle"> **女巫形态 [Witch Form]** | 玩家 Buff | 先古卡「女巫形态」（遗物「精致的玩偶」/ Tanx 事件） | 在你的回合开始时，额外多抽 1 张牌。 |
| <img src="Sts2BalanceMod/images/powers/LockOnPower.png" width="22" height="22" valign="middle"> **跟踪锁定 [Lock-On]** | Debuff | <img src="Assets/profile/defect.png" width="18" height="18" title="故障机器人"> 故障机器人卡牌「瞄准靶心」 | 受到的[充能球]伤害增加 **50%**；闪电球与暗黑球优先索敌该目标；回合结束减少 1 层。 |
| <img src="Assets/powers/sorcery_weak.png" width="22" height="22" valign="middle"> **巫术虚弱 [Sorcery Weak]** | Debuff | 先古卡「巫术防御」（探克斯 Tanx） | 造成的攻击伤害减少 **40%**。若本回合进行过攻击，回合结束时减少 1 层。 |
| <img src="Assets/powers/sorcery_vulnerable.png" width="22" height="22" valign="middle"> **巫术易伤 [Sorcery Vulnerable]** | Debuff | 先古卡「巫术打击」（探克斯 Tanx） | 受到的攻击伤害增加 **75%**。若本回合受到过攻击，回合结束时减少 1 层。 |
| <img src="Assets/powers/infected_power.png" width="22" height="22" valign="middle"> **感染 [Infected]** | Debuff | <img src="Assets/map/elite.png" width="18" height="18"> 感染棱柱 Boss | 回合结束时失去 **{Amount}** 点生命（穿透格挡攻击施加）。 |
| <img src="Assets/powers/MutagenicDecayPower.png" width="22" height="22" valign="middle"> **突变衰退 [Mutagenic Decay]** | Debuff | 遗物「突变之力」（J.A.X. 事件） | 回合结束时失去 1 点力量，持续 3 回合（层数逐回合递减至 0 移除）。 |
| <img src="Assets/powers/mode_shift_power.png" width="22" height="22" valign="middle"> **形态转换 [Mode Shift]** | Boss 机制 | <img src="Assets/map/guardian_boss.png" width="18" height="18"> 守护者 Boss | 受到 **{Amount}** 点未被格挡伤害后转入防御模式。 |
| <img src="Assets/powers/sharp_hide_power.png" width="22" height="22" valign="middle"> **尖刺外壳 [Sharp Hide]** | Boss 机制 | <img src="Assets/map/guardian_boss.png" width="18" height="18"> 守护者 Boss | 攻击者每次攻击受到 **{Amount}** 点伤害。 |
| <img src="Assets/powers/split_power.png" width="22" height="22" valign="middle"> **分裂 [Split]** | Boss 机制 | <img src="Assets/map/slime_boss.png" width="18" height="18"> 史莱姆老大 Boss | 生命值 ≤ **50%** 时分裂成 2 只较小的史莱姆。 |
| <img src="Assets/powers/time_warp_power.png" width="22" height="22" valign="middle"> **时间扭曲 [Time Warp]** | Boss 机制 | 1 代 Boss 时间吞噬者（代码预留） | 玩家再打出 **{Amount}** 张牌后结束其回合并获得 2 力量。 |

### 怪物与 Boss

| 名称 | 编号 | 原版机制 | MOD 改后机制 |
| :-- | :-- | :-- | :-- |
| <img src="Assets/map/aeonglass_boss.png" width="22" height="22" valign="middle"> **永世沙漏 [Aeonglass]** | MON-01 | 永世沙漏 Boss 生成的凋萎卡无法打出，进入手牌扣血且每次强化增加扣血量。 | 凋萎卡改为**可打出并消耗**；基础 1 费，随沙漏强化**每 2 次升级打出费用 +1**。 |
| <img src="Assets/map/elite.png" width="22" height="22" valign="middle"> **感染棱柱 [InfestedPrism]** | BOSS-01 | 开场污染玩家技能牌（活力火花），玩家打出污染技能为棱柱增加力量；4回合循环均为攻击。 | 移除【活力火花】机制，改为未格挡攻击时叠加【感染】[InfectedPower]（每段+3层），重构为前3回合高伤害攻击 + 第4回合防守加强（+3/+2力量）的4回合循环（支持 Mod 设置切换）。 |
| <img src="Assets/map/monster.png" width="22" height="22" valign="middle"> **红面具强盗 熊 [Bear]** | MONSTER-01 | 首回合【熊抱 BEAR_HUG】给予目标 1 层【易伤】 (`VulnerablePower`)。 | 【熊抱 BEAR_HUG】Debuff 修改为减少 2 点【敏捷】 (`DexterityPower` -2)。 |
| <img src="Assets/map/guardian_boss.png" width="22" height="22" valign="middle"> **守护者 [Guardian]** | AFP-BOSS-01 | - | 按 Acts From the Past v1.0.5 移植完整行动循环、形态转换、Mode Shift、Sharp Hide、动画与音效；提供不进入普通地图池的心灵绽放专用遭遇。 |
| <img src="Assets/map/hexaghost_boss.png" width="22" height="22" valign="middle"> **六火亡魂 [Hexaghost]** | AFP-BOSS-02 | - | 按 Acts From the Past v1.0.5 移植六火球状态、Divider/Sear/Inferno、灼伤升级、火焰特效与音效；提供不进入普通地图池的心灵绽放专用遭遇。 |
| <img src="Assets/map/slime_boss.png" width="22" height="22" valign="middle"> **史莱姆老大 [Slime Boss]** | AFP-BOSS-03 | - | 按 Acts From the Past v1.0.5 移植 Boss、酸液/尖刺史莱姆大型与中型单位及完整两级分裂链；提供七槽位的心灵绽放专用遭遇。 |

### 事件与遭遇

安装[随机数预测](https://steamcommunity.com/sharedfiles/filedetails/?id=3747531952)后，开启「预测事件选项结果」，可在「事件预测管理」里逐项关闭。只影响本机显示。[事件适配清单](docs/events.md#随机数预测)

| 小游戏 | 预测开启时 |
| --- | --- |
| 对对碰 | 开始前预览候选牌，发牌后以半透明牌面标出暗牌 |
| 请勿敲击 | 未打开的活蚌显示毒液标记，手动插旗仍然有效 |
| 大转盘 | 悬停查看结果，转动前高亮落点 |

| 新增事件 | 玩法 |
| --- | --- |
| [请勿敲击](docs/events.md#请勿敲击暗港) | 暗港拾荒得 60 金币，或扫雷采珠。每次被咬累积 2 层中毒。全清后回事件页选 200 金币，或 145 金币、删 1 张牌并额外中毒 4 层。联机须全员全清、投票一致。 |

> [!tip]
> 完整的事件选择分支、触发条件与详细逻辑请查阅 **[docs/events.md](docs/events.md)**。

#### 原版事件调整

- **旋转漩涡 [Spiraling Whirlpool]**：将选项 1「凝视漩涡」的原版「涡旋」（仅限基础打击/防御）附魔替换为 <img src="Sts2BalanceMod/images/enchantments/EchoEnchantment.png" width="18" height="18" valign="middle"> **「回响」[Echo]** 附魔（被附魔的牌每回合能够重放 1 次，支持常规攻击/技能/能力牌与 X 费卡牌）；触发条件同步放宽至牌组中存在符合回响条件的卡牌。
- **显秘瀑布 [Waterfall of Obvious Secrets]**：暴打选项塞入的「内疚」诅咒由 2 张减少至 **1 张**。
- **诺奴佩普温泉 [Thermae Nonupeipe]**：痛饮泉水选项塞入的「内疚」诅咒由 3 张减少至 **2 张**。
- **禅意织者 [Zen Weaver]**：删牌价格分别下调至 **100 / 200 金币**。
- **旧日垃圾堆 [Trash Heap]**：遗物奖励池加入 <img src="Assets/relics/omamori.png" width="18" height="18" valign="middle"> **御守**。
- **除虫者 / 科学怪人 / 药水的未来？**：初始选项中新增可配置的 **「离开」** 分支。
- **探克斯 [Tanx]**：联动开关开启时（可在 Mod 设置中开关，默认开启），将先古遗物 <img src="Sts2BalanceMod/images/relics/DelicateDoll.png" width="18" height="18" valign="middle"> **精致的玩偶** 加入随机 3 选 1 候选池；关闭时从候选池移除并仅提供原版先古遗物。

#### 一代事件回归

详细选项与机制见 [docs/events.md](docs/events.md#一代回归事件-sts1-classic-events-return)。

### 遗物

可选搭配[随机数预测](https://steamcommunity.com/sharedfiles/filedetails/?id=3747531952)。启用模组监听器可预测遗物触发的连锁效果。单人公平模式下会隐藏沙堡的额外升级和诅咒钥匙的开箱预览。[适配与验证清单](docs/tests/foreseer/README.md#遗物)

| 场景 | 预测内容 |
| --- | --- |
| 拾取与奖励 | 问号牌的额外候选。沙堡选满后在确认页显示随机升级目标，华美手镯保留自选 |
| 单人宝箱 | 悬停未打开的宝箱可查看诅咒钥匙将给的诅咒，以及御守可抵消的数量 |
| 战斗 | 奇怪的汤勺与枯木树枝的消耗联动、回能、重复出牌、失去生命、清除负面效果与减伤 |
| 回合结束 | 尼利的宝典的升级候选，仍可跳过选择 |

#### 新增遗物

| 遗物 | 类型 | 描述 |
| :-- | :-: | :-- |
| <img src="Sts2BalanceMod/images/relics/DelicateDoll.png" width="22" height="22" valign="middle"> **精致的玩偶 [Delicate Doll]** | <img src="Assets/profile/tanx.png" width="22" height="22" title="探克斯 (Tanx)"> | 先古遗物。拾起时失去 25% 最大生命值上限，将一张未升级的【女巫形态】加入牌组，并选择 2 张牌蜕变为升级后的「巫术打击+」与「巫术防御+」。第 1 回合开始时对所有敌人施加 2 层易伤与 2 层虚弱。（通过 Tanx 事件获取，可在 Mod 设置中开关联动） |
| <img src="Assets/relics/sundial.png" width="22" height="22" valign="middle"> **日晷 [Sundial]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 每将抽牌堆洗牌 3 次（跨战斗保留计数），获得 3 点能量。 |
| <img src="Assets/relics/orange_pill.png" width="22" height="22" valign="middle"> **橙色药丸 [Orange Pill]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 同一回合打出攻击 / 技能 / 能力各一张后，移除所有负面效果（女王的魂缚锁链除外）。 |
| <img src="Assets/relics/dead_branch.png" width="22" height="22" valign="middle"> **枯木树枝 [Dead Branch]** | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 每消耗一张牌，随机将一张牌加入手牌（虚无牌触发时给当回合保留）。 |
| <img src="Assets/relics/omamori.png" width="22" height="22" valign="middle"> **御守 [Omamori]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 抵消接下来获得的 2 张诅咒牌（带计数器）。 |
| <img src="Assets/relics/peace_pipe.png" width="22" height="22" valign="middle"> **宁静烟斗 [Peace Pipe]** | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 在火堆新增"烟斗"选项，可删除一张牌。 |
| <img src="Assets/relics/smiling_mask.png" width="22" height="22" valign="middle"> **微笑面具 [Smiling Mask]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 删牌价格固定为 50 金币。 |
| <img src="Assets/relics/coffie_cup.png" width="22" height="22" valign="middle"> **咖啡杯 [Coffee Cup]** | <img src="Assets/profile/darv.png" width="22" height="22" title="达尔夫 (Darv)"> | 无法在火堆休息，但每回合 +1 费用。 |
| <img src="Assets/relics/fusion_hammer.png" width="22" height="22" valign="middle"> **融合之锤 [Fusion Hammer]** | <img src="Assets/profile/darv.png" width="22" height="22" title="达尔夫 (Darv)"> | 无法锻造，但每回合 +1 费用。 |
| <img src="Assets/relics/curse_key.png" width="22" height="22" valign="middle"> **诅咒钥匙 [Curse Key]** | <img src="Assets/profile/darv.png" width="22" height="22" title="达尔夫 (Darv)"> | 每回合 +1 费用，每次打开宝箱获得一张随机诅咒。**仅限单人模式出现，单人模式下可通过右下角的"跳过宝箱"按钮（ProceedButton）直接离开，同时规避诅咒。** |
| <img src="Assets/relics/dwarf_anvil.png" width="22" height="22" valign="middle"> **矮人铁砧 [Dwarf Anvil]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 拾起时选择 3 张牌附加"锻造"附魔，被附魔的牌费用永久 -1（最低 0 费）。 |
| <img src="Assets/relics/wrist_blade.png" width="22" height="22" valign="middle"> **袖箭 [Wrist Blade]** | <img src="Assets/rarity/common.png" width="22" height="22" title="普通 (Common)"> | <img src="Assets/profile/silent.png" width="18" height="18" valign="middle" title="静默猎手"> 猎人专属。费用为 0 的攻击牌额外造成 4 点伤害。 |
| <img src="Assets/relics/hovering_kite.png" width="22" height="22" valign="middle"> **悬浮风筝 [Hovering Kite]** | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | <img src="Assets/profile/silent.png" width="18" height="18" valign="middle" title="静默猎手"> 猎人专属。你在每回合第一次弃牌时，获得 1 点能量。 |
| <img src="Assets/relics/soul_contract.png" width="22" height="22" valign="middle"> **灵魂契约 [Soul Contract]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 选择牌组中的 1 张有消耗的牌，永久去除其消耗属性。 |
| <img src="Assets/relics/strange_spoon.png" width="22" height="22" valign="middle"> **奇怪的汤勺 [Strange Spoon]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 应被消耗的牌在被打出时有 50% 几率改为被丢弃。（凋萎必定会被消耗） |
| <img src="Sts2BalanceMod/images/relics/BlueCandle.png" width="22" height="22" valign="middle"> **蓝蜡烛 [Blue Candle]** | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 可以打出原本不能被打出的诅咒牌（0 费打出；原本有费用的诅咒按原费支付），打出诅咒牌会让你失去 1 点生命并将其消耗。 |
| <img src="Sts2BalanceMod/images/relics/Inserter.png" width="22" height="22" valign="middle"> **机械臂 [Inserter]** | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | <img src="Assets/profile/defect.png" width="18" height="18" valign="middle" title="故障机器人"> 机器人专属。每 2 回合，获得 1 个充能球栏位。（RELIC-INSERTER-01） |
| <img src="Sts2BalanceMod/images/relics/QuestionCard.png" width="22" height="22" valign="middle"> **问号牌 [Question Card]** | <img src="Assets/rarity/uncommon.png" width="22" height="22" title="罕见 (Uncommon)"> | 在未来的卡牌奖励中，额外多 1 张卡牌可供选择。（RELIC-QUESTION-CARD-01） |
| <img src="Assets/relics/nilrys_codex.png" width="22" height="22" valign="middle"> **尼利的宝典 [Nilry's Codex]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 每回合结束时，从 3 张随机**升级版**卡牌中选择 1 张洗入抽牌堆。（RELIC-04：MOD 改为展示升级版） |
| <img src="Assets/relics/mutagenic_strength.png" width="22" height="22" valign="middle"> **突变之力 [Mutagenic Strength]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 战斗开始时获得 3 点力量并附加 3 层「突变衰退」（每回合结束流失 1 点力量直到扣完；可与人工制品正常联动抵挡流失）。 |
| <img src="Assets/relics/pointys_twin_blades.png" width="22" height="22" valign="middle"> **点点的双刺 [Pointy's Twin Blades]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 第 1 回合将 2 张具备保留且能施加虚弱的小刀+加入手牌。（红面具大人之墓事件） |
| <img src="Assets/relics/bears_pelt.png" width="22" height="22" valign="middle"> **熊的皮甲 [Bear's Pelt]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 拾起时获得 8 点最大生命值。第 1 回合获得 10 点格挡，并对所有敌人施加 1 层虚弱。（红面具大人之墓事件） |

#### 原版调整

| 遗物 | 类型 | 原版 | MOD 改后 |
| :-- | :-: | :-- | :-- |
| <img src="Assets/relics/sand_castle.png" width="22" height="22" valign="middle"> **沙堡 [Sand Castle]** | <img src="Assets/profile/orobas.png" width="22" height="22" title="奥罗波斯 (Orobos)"> | 拾起时随机升级 6 张牌 | 拾起时改为选择 3 张牌升级，然后随机升级 3 张牌 |
| <img src="Assets/relics/sturdy_clamp.png" width="22" height="22" valign="middle"> **坚固钳子 [Sturdy Clamp]** | <img src="Assets/rarity/rare.png" width="22" height="22" title="稀有 (Rare)"> | 保留 10 护甲 | 保留 **15 护甲** |
| <img src="Assets/relics/preserved_fog.png" width="22" height="22" valign="middle"> **活雾 [Preserved Fog]** | <img src="Assets/profile/vakuu.png" width="22" height="22" title="瓦库 (Vakuu)"> | 删除 3 张牌 | 删除 **4 张牌** |
| <img src="Assets/relics/red_mask.png" width="22" height="22" valign="middle"> **红面具 [Red Mask]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 在一般共享遗物池中 | 从一般共享遗物池**移除**，只通过红面具相关事件获得 |
| <img src="Assets/relics/history_course.png" width="22" height="22" valign="middle"> **历史课 [History Course]** | <img src="Assets/map/event.png" width="22" height="22" title="事件 (Event)"> | 只重复上回合最后打出的攻击牌 | 回调为重复上回合最后打出的**攻击牌或技能牌** |
| <img src="Assets/relics/diamond_diadem.png" width="22" height="22" valign="middle"> **诺努佩佩的钻石王冠 [Nonupeipe's Diamond Diadem]** | <img src="Assets/profile/nonupeipe.png" width="22" height="22" title="诺努佩佩 (Nonupeipe)"> | 战斗开始时获得 20 格挡，并在下回合开始时保留 | 回调为：一回合打出不超过 2 张牌时，受到的敌人伤害减半 |
| <img src="Assets/profile/nonupeipe.png" width="22" height="22" valign="middle"> **艳丽围巾 [Brilliant Scarf]** | <img src="Assets/profile/nonupeipe.png" width="22" height="22" title="诺努佩佩 (Nonupeipe)"> | 每回合打出第 6 张牌耗能为 0（v0.113.0 削弱） | 回调为每回合打出的**第 5 张牌**耗能为 0 |
| <img src="Assets/relics/toasty_mittens.png" width="22" height="22" valign="middle"> **烘焙手套 [Toasty Mittens]** | <img src="Assets/profile/tezcatara.png" width="22" height="22" title="提兹卡塔拉 (Tezcatara)"> | 回合开始自动从抽牌堆消耗 1 张牌并 +1 力量 | 回合开始支持从手牌中选择 1 张卡牌消耗（**提供 Skip 选项**），成功消耗后才获得 1 点力量 |
| <img src="Assets/relics/signet_ring.png" width="22" height="22" valign="middle"> **图章戒指 [Signet Ring]** | <img src="Assets/profile/nonupeipe.png" width="22" height="22" title="诺努佩佩 (Nonupeipe)"> | 获得 888 金币 | 回调获得 **999** 金币 |
| <img src="Assets/relics/beautiful_bracelet.png" width="22" height="22" valign="middle"> **华美手镯 [Beautiful Bracelet]** | <img src="Assets/profile/nonupeipe.png" width="22" height="22" title="诺努佩佩 (Nonupeipe)"> | 随机 4 张牌附魔【迅捷 2】 | 拾起时改为由玩家**自选 4 张牌**定向附魔【迅捷 2】 |
| <img src="Assets/profile/neow.png" width="22" height="22" valign="middle"> **涅奥的护符 [Neow's Talisman]** | <img src="Assets/profile/neow.png" width="22" height="22" title="涅奥 (Neow)"> | 拾起时升级 1 张打击和 1 张防御 | 重做为快速开局遗物（类似 1 代《涅奥的悲哀》）：你遇到的接下来 **3 场战斗**中，所有敌人的生命值变为 **1 点**（带 3 次充能计数器，消耗完毕后置灰失效）；**与飞鞋一致，仅限单人模式出现与选用**。 |
| <img src="Assets/relics/pandoras_box.png" width="22" height="22" valign="middle"> **潘多拉魔盒 [Pandora's Box]** | <img src="Assets/profile/darv.png" width="22" height="22" title="达尔夫 (Darv)"> | 变化可移除的基础打击和防御 | 变牌结果与原版一致。展示后等待玩家确认，再结束拾取并存盘 |
| <img src="Assets/relics/astrolabe.png" width="22" height="22" valign="middle"> **星盘 [Astrolabe]** | <img src="Assets/profile/darv.png" width="22" height="22" title="达尔夫 (Darv)"> | 选牌变化并升级后立即结束流程并落盘存盘，无法等待确认或 SL 重选 | 变牌升级后弹出展示界面并异步等待确认。在玩家点击确认前不结束流程且不存盘，支持等待确认或 SL 重新选择 |
| <img src="Assets/relics/royal_stamp.png" width="22" height="22" valign="middle"> **王室印章 [Royal Stamp]** | <img src="Assets/profile/merchant.png" width="22" height="22" title="商人 (Merchant)"> | 拾起时只能从牌组中选择一张攻击牌或技能牌附魔【王室认证】（固有+保留） | 放宽附魔类型约束，**能力牌**亦可被附魔【王室认证】 |

---

## 问题反馈与日志提交

游玩过程中如遇到报错、卡死或效果异常，欢迎前往 [GitHub Issues](https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/issues/new) 提交问题并附上日志文件 `godot.log`：

### 日志文件路径

- **Windows**：`%AppData%/SlayTheSpire2/logs/godot.log`（按 `Win + R` 或在资源管理器地址栏输入 `%AppData%\SlayTheSpire2\logs` 回车即可打开）
- **macOS**：`~/Library/Application Support/SlayTheSpire2/logs/godot.log`
- **Linux**：`~/.local/share/SlayTheSpire2/logs/godot.log`

### 提交日志 Issue 步骤

1. 打开 **[新建 GitHub Issue](https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/issues/new)** 页面。
2. 填写标题并说明触发场景（涉及的卡牌 / 遗物 / 事件、单人或联机）、复现步骤，以及当前游戏版本与 Mod 版本。
3. 将上述路径中的 `godot.log` 文件直接拖拽至 Issue 输入框作为附件上传（或粘贴末尾报错堆栈），点击 **Create** 提交。

---

## 项目知识库

👉 **[文档知识库总索引 (docs/README.md)](docs/README.md)**

- **[能力与效果手册](docs/powers.md)**：包含 Mod 内所有 Buff、Debuff、Boss 机制能力及原版修改说明。
- **[事件与遭遇手册](docs/events.md)**：包含 1 代回归事件、原版事件调整、选择分支与触发条件。
- **[STS2 Mod 制作指南](docs/sts2-modding-guide.md)**：从零开始制作 STS2 Mod 的教程。
- **[图片生成自动化脚本](image_gen/)**：遗物工具从主图自动提取主题色，一次生成 94×94 主图、256×256 大图和带 3px 主题色外环的 94×94 outline。
- **[技术分析报告](docs/README.md#技术分析报告)**：红面具事件分层架构分析、宝箱房跳过功能技术报告等。
- **[未完成需求清单](docs/balance-changes.md)** 与 **[版本变更日志](CHANGELOG.md)**。

## 关于尖塔

1. [杀戮尖塔2 Wiki](https://sts2.huijiwiki.com/wiki/%E9%A6%96%E9%A1%B5)
2. [杀戮尖塔1 Wiki](https://sts.huijiwiki.com/wiki/%E9%A6%96%E9%A1%B5)
3. [Steam 官方公告](https://steamcommunity.com/games/2868840/announcements/)
4. [玩家数据统计](https://spire-codex.com/)
5. [模组开发教程](https://tutorials.sts2modding.com/)

## 许可证 (License)

本项目基于 **[GNU General Public License v3.0 (GPL-3.0)](LICENSE)** 协议开源。

- 允许免费使用、修改（二次开发）及商业分发。
- **开源传染性约束**：任何使用本项目代码进行二次开发（二开）或商业分发衍生作品，**必须以 GPL-3.0 协议开源其全部源代码**，不得闭源。
