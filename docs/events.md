# Sts2BalanceMod — 事件与遭遇手册 (Events Guide)

本文档介绍 **Sts2BalanceMod** 的原创事件、原版调整和一代回归事件。

## 自定义事件场景

### 独立小游戏

在 Godot 中打开下列事件场景按 **F6** 从初始选项开始试玩。**V** 对比光效开关，**B** 单看背景，**R** 返回初始选项，**Esc** 退出。预览不写入存档。

| 入口 | 预览与游戏 |
| --- | --- |
| [对对碰](../Sts2BalanceMod/scenes/events/custom/match_and_keep/match_and_keep.tscn) | 点击「继续」查看规则，再点「开始小游戏」。4×3 暗牌，5 次机会。预览用固定的 6 对样例牌，游戏中使用事件实际抽取的卡牌。 |
| [大转盘](../Sts2BalanceMod/scenes/events/custom/wheel_of_change/wheel_of_change.tscn) | 点击「转动」进入小游戏，点弯箭头或按回车旋转。预览随机展示六种落点，游戏中由事件先确定结果，场景只控制旋转和停靠。 |

对对碰、大转盘与请勿敲击共用 `NMinigameOverlay` 接入游戏弹层。未开启预测时，对对碰首次翻开才创建原版卡牌，翻回或移除时清理悬浮提示。联机时同步配对位置，每位玩家每配成一对获得一张牌。

弹层从原版栈移除后会延迟释放。`NMinigameOverlay.Play` 等待弹层的 `TreeExited`，让棋盘先在 `tree_exiting` 时恢复事件栏。若在事件栏隐藏时创建按钮，原版 `NEventOptionButton.AnimateIn` 可能把所有按钮的目标纵坐标都记为 0，动画结束时就会重叠。

每个事件的 `vfx.tscn` 挂在原版 `Portrait` 下，初始选项、小游戏和结算共用一个背景。进入小游戏时收起正文和选项，只加载 `minigame.tscn` 前景。退出时恢复事件内容。替换底图时需核对灯芯、灯泡和舞台射灯的位置。

- [对对碰烛光](../Sts2BalanceMod/scenes/events/custom/match_and_keep/candlelight.gdshader) 在暗青色镜片上绘制两处烛火倒影和金框投影。底图保留 1672×940 原尺寸，镜片中心为（770, 321）。`Illustration/Flames` 下五支蜡烛和两盏壁灯各自缓慢摆动，镜片倒影与对应火苗共用 [运动和亮度函数](../Sts2BalanceMod/scenes/events/custom/match_and_keep/flame_motion.gdshaderinc)。翻开和翻回各用 0.12 秒，使用原版发牌声。两张牌一起翻回时只播放一次。
- [转盘舞台灯](../Sts2BalanceMod/scenes/events/custom/wheel_of_change/stage_lights.gdshader) 让拱门和桌沿的灯泡依次亮起。转盘转速控制跑马灯，开奖时光线渐亮再回落。舞台下沿延伸地砖和倒影，保留原图构图。抽到遗物时，悬浮提示和领奖共用同一次抽取。

### 请勿敲击（暗港）

[游戏事件](../Sts2BalanceModCode/Events/PearlDive.cs)只在暗港出现。联机时，入场、奖励和离开均须全员投同一选项，分票时可改投。选择下水后，每人独立操作相同布局的棋盘。棋盘只同步翻开的格子，先上岸的人回到事件页等待同伴。

在 Godot 中打开[请勿敲击](../Sts2BalanceMod/scenes/events/custom/pearl_dive/preview/pearl_dive.tscn)，按 **F6** 可单人试玩。模拟联机时，在首次投票前按 **F2–F4** 加入同伴，再按 **F1–F4** 切换玩家投票、扫雷和选牌。全员选择离开后关闭试玩。**R** 重置整场试玩。试玩沿用本机游戏资源，删牌使用样例牌组，不联网、不写入存档。

场景设在退潮后的栈桥下。[木桩和横梁](../Sts2BalanceMod/scenes/events/custom/pearl_dive/jetty.svg)、[警告牌](../Sts2BalanceMod/scenes/events/custom/pearl_dive/warning.svg)与[泥滩](../Sts2BalanceMod/scenes/events/custom/pearl_dive/mudflat.svg)可在 Godot 中分层调整。按 **F6** 后，[栈桥脚本](../Sts2BalanceMod/scenes/events/custom/pearl_dive/wharf.gd)从本机游戏资源包加载暗港拱门与渔网，[水面着色器](../Sts2BalanceMod/scenes/events/custom/pearl_dive/tide.gdshader)在拱门下绘制倒影。

[Blender 源文件](../Assets/events/pearl_dive/TideClam.blend)内嵌外壳和内壁贴图，时间线第 1、27、77 帧分别对应待机、咬合和露出黑珍珠。[巨蚌场景](../Sts2BalanceMod/scenes/events/custom/pearl_dive/clam.tscn)加载 [GLB](../Sts2BalanceMod/scenes/events/custom/pearl_dive/tide_clam.glb)，朝玩家偏右 16°，可在检查器中调整 `Facing`。下壳固定，上壳绕后缘开合。三只小蚌沿用手绘图层。

模型的 `Paint` UV 对应[外壳](../Sts2BalanceMod/scenes/events/custom/pearl_dive/shell_blue.png)和[内壁](../Sts2BalanceMod/scenes/events/custom/pearl_dive/shell_lining.png)，`Growth` UV 让[分色着色器](../Sts2BalanceMod/scenes/events/custom/pearl_dive/valve.gdshader)沿九道褶绘制暗线和高光。重新导出时保留两组 UV、铰链原点和材质槽名称。按 **V** 对比[水雾](../Sts2BalanceMod/scenes/events/custom/pearl_dive/shallows.gdshader)、[湿面反光](../Sts2BalanceMod/scenes/events/custom/pearl_dive/brine.gdshader)和动态水纹。

- 岸边拾荒得 60 金币。下水后在 6×6 浅滩找出 29 只空蚌，每只值 5 金币，开局亮出的安全格也计入。左键开蚌，右键插旗或拔旗。数字表示相邻八格中的活蚌数，标齐后点击数字可连开，已经咬过人的蚌也计入。
- 按 **C** 或点击「收手」保留当前金币。标错时一次连开最多挨一口，第三次被咬自动上岸。每次被咬给下一场战斗累积 2 层中毒，读档保留。中毒按原版规则在自己的回合开始时结算，例如 6 层会在首回合出牌前扣 6 点生命，随后降为 5 层。
- 全员开完全部空蚌后，回事件页选择「满载而归」或「夺取黑珍珠」。前者共得 200 金币，后者得 145 金币、各自移除 1 张牌并额外累积 4 层中毒。两种选择都保留此前的中毒。只要有玩家没有可移除的牌，全队只能卖掉收获。
- 有人收手或被强制上岸时，全队都没有黑珍珠奖励，各自保留实际金币和中毒。半途逃跑会被蚌群嘲笑。结算后全员选择离开，再由游戏显示「继续」。

### 战斗站位场景

战斗站位统一放在 [scenes/encounters](../Sts2BalanceMod/scenes/encounters/)，文件名使用小写下划线，省略来源前缀及 `_event`、`_encounter` 后缀。例如 [colosseum_second.tscn](../Sts2BalanceMod/scenes/encounters/colosseum_second.tscn) 对应 `ModAssetPaths.EncounterScene("colosseum_second")`。根节点为 `Encounter`，子节点 `Marker2D` 的名字和顺序对应遭遇的 `Slots`。多个遭遇可以共用同一份站位。

### 通用事件布局

每个事件在 `Sts2BalanceMod/scenes/events/custom/<事件目录>/` 内管理自己的场景、着色器、特效和音效。底图统一从 `Sts2BalanceMod/images/events/` 引用。以 [大图书馆](../Sts2BalanceMod/scenes/events/custom/library/) 为例：

| 文件 | 用途 |
| --- | --- |
| [default_event_layout.tscn](../Sts2BalanceMod/scenes/events/default_event_layout.tscn) | 共用编辑模板，对齐原版的背景画框、特效层、标题、正文和选项容器。 |
| [custom/library/the_library.tscn](../Sts2BalanceMod/scenes/events/custom/library/the_library.tscn) | 继承模板的完整事件入口，供编辑和 F6 预览。 |
| [custom/library/vfx.tscn](../Sts2BalanceMod/scenes/events/custom/library/vfx.tscn) | 游戏和预览共用的特效子场景，单独打开只看得到局部光效。 |
| [preview/game_assets.gd](../Sts2BalanceMod/scenes/events/preview/game_assets.gd) | F6 时只读挂载本机游戏包，复用原版字体和选项。事件自己的预览逻辑放在 `custom/library/preview/`。 |

### 大图书馆

**大图书馆 [The Library]** 保留底图左下方摊开的书。萤火虫在书边缓慢漂浮，各自渐亮渐暗。点击「阅读」后，金色光点随翻页声飘向房间各处。光点散开时，原版选牌界面浮现。普通模式等待 1.2 秒，快速模式等待 0.48 秒，瞬时模式直接选牌。光效位于卡牌下方，选牌后不重复播放。睡觉时暖光和萤火虫一起渐暗。音效跟随游戏主音量与音效音量。

在 Godot 4.5.1 打开 `custom/library/the_library.tscn`，选中 `Portrait` 后按 **Shift+F** 查看完整背景。按 **F6** 运行当前场景，预览依次从 `STS2_GAME_PCK` 和 `Directory.Build.props` 的 `Sts2Path` 查找游戏包，未找到时可手动选择 `SlayTheSpire2.pck`。

预览默认等比显示完整背景。按 **F** 切换全图与铺满，铺满时会裁掉部分边缘。**空格** 对比原画，**Tab** 显隐界面，**M** 静音，**Esc** 退出。按 **R** 或点击「阅读」，从 20 张固定样例牌中选一张查看故事。按 **S** 或点击「睡觉」查看休憩效果，治疗量以 80 点最大生命值计算。「继续」返回初始画面。预览不修改存档。

游戏内仍使用原版 `NEventLayout`。`TheLibrary.AssetProfile` 通过 `ModAssetPaths.EventVfx("library")` 将特效挂到 `Portrait`。[event_illustration.gd](../Sts2BalanceMod/scenes/events/event_illustration.gd) 按 `KeepAspectCentered` 完整显示背景。图书馆母版已向上下扩展至 1672×941，默认批量生成时直接保留原图。吊灯（446, 195）和摊开的书（356, 678）使用母版像素坐标，特效与画面等比缩放。其他宽高比的屏幕可能有上下或左右留边。新增事件时，在 `export_presets.cfg` 排除对应的预览入口，保留 `vfx.tscn` 及其依赖。

### 神圣泉水

在 Godot 中打开 [the_divine_fountain.tscn](../Sts2BalanceMod/scenes/events/custom/divine_fountain/the_divine_fountain.tscn)，按 **F6** 从选项页开始。按 **1** 喝水，**2** 离开，**R** 重来。预览不改动牌组。

水流从石雕掌心落到池中，水柱和飞溅独立绘制，墙面与地砖只改变受光。游戏移除可移除的诅咒后，金色波纹从池面散开，紫雾消退。离开时不触发净化。流水声跟随主音量和环境音量。

### 诅咒书本

打开 [custom/cursed_tome/cursed_tome.tscn](../Sts2BalanceMod/scenes/events/custom/cursed_tome/cursed_tome.tscn) 后按 **F6**。按 **1** 或 **2** 选择对应选项，按 **R** 从头预览。可连续按四次 **1** 到达末页，再按 **1** 拿走或按 **2** 合书。初始页按 **2** 直接离开。预览不会扣血或发放遗物。

石台和神庙绘在同一张背景里。按 **L** 打开图层面板，可分别查看背景、书本、投影、符文紫气、三层蓝雾、余烬、燃烧和事件界面。蓝雾属于神庙环境，合书或拿走后仍然流动。

书本默认摊开。紫气从符文笔画间升起，翻页时短暂增强，眼纹留在右页上。离开或停止时书本合拢，预览中按 **C** 可切换三款封面。拿走时封面对应本次获得的遗物，书本合拢后在原地燃尽。

[Blender 源文件](../Assets/events/cursed_tome/Grimoire.blend) 保留独立的封面、书脊、纸叠和翻页网格。[Godot 书本场景](../Sts2BalanceMod/scenes/events/custom/cursed_tome/models/lectern.tscn) 通过 `Rig` 调整整本书相对承台的俯仰角。修改角度时保持靠近玩家的书口贴台，并核对[符文紫气](../Sts2BalanceMod/scenes/events/custom/cursed_tome/miasma.gdshader)是否贴合字迹。

### 竞技场

打开 [colosseum.tscn](../Sts2BalanceMod/scenes/events/custom/colosseum/colosseum.tscn) 后按 **F6**。按 **1** 模拟首胜，再按 **1** 看二胜庆祝或按 **2** 逃离。**R** 重来，**L** 开关图层面板，**Tab** 显隐界面。预览跳过实际战斗，不发放奖励。

入场时铁栅栏升起，场内没有彩纸。首战返回后看台欢呼，金币和彩纸落下。选择「懦弱」会听到渐远的倒喝彩。二胜结算原有奖励后回到竞技场，金色卷带分两波落下，终场页只保留「继续」。两场庆祝过后都保留同样密度的零星彩纸。翻转金币取自本机游戏包，不计入奖励。

`Colosseum.Resume` 按返回的战斗区分两次胜利。读档时先检查第二战的历史记录，避免重复开放挑战。`OnRoomEnter` 只在原版布局挂载后播放当前阶段的演出。

看台底声和欢呼声取自 Gregor Quendel 的 [Free Crowd Cheering Sounds](https://opengameart.org/content/free-crowd-cheering-sounds) 第 10、04、03 段，按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。嘘声取自 HowardV 的 [crowd booing](https://freesound.org/people/HowardV/sounds/264378/)（CC0）。[署名与混音说明](../Sts2BalanceMod/scenes/events/custom/colosseum/CREDITS.txt) 随包导出。

### 心灵绽放

打开 [custom/mind_bloom/mind_bloom.tscn](../Sts2BalanceMod/scenes/events/custom/mind_bloom/mind_bloom.tscn) 后按 **F6**。点击选项或按 **1 / 2 / 3** 选择，按 **H** 在「我即富足」和「我即健康」之间切换，按 **L** 查看图层，按 **R** 重来。预览跳过战斗，第一战后显示「继续深入」和「就此醒来」，第二战入场动画结束后回到开头。

游戏内由 `MindBloom.OnRoomEnter` 为首次进入和第一战返回设置不同的火光。各选项只触发本地演出，战斗切换和奖励发放无需等待动画。换图时核对[火焰着色器](../Sts2BalanceMod/scenes/events/custom/mind_bloom/vision.gdshader)中的人脸范围、眉心印记和骷髅眼窝的位置。

「我即富足」实际入账后，原版宝箱的 12 帧翻转金币从画面上方落下。普通速度下持续约 4 秒，`PlayerCmd.GainGold` 播放入账声，随后两次较轻的落币声逐渐收尾。快速模式缩短动画并省去中间一声。重来会清除金币并停止后续音效。

Windows 独立预览从 `STS2_GAME_PCK` 或 `Directory.Build.props` 指定的本机游戏目录加载 FMOD，复用游戏的三档金币音效。仅通过文件选择器挂载 PCK 时可以看金币雨，试听收钱声需要配置游戏目录。

### 红面具大人之墓

在 Godot 中打开 [tomb_of_lord_red_mask.tscn](../Sts2BalanceMod/scenes/events/custom/tomb_of_lord_red_mask/tomb_of_lord_red_mask.tscn)，按 **F6** 预览。悬停选项时，对应的祭火会升高。按 **1 / 2 / 3** 分别缅怀罗密欧、点点和熊，**4** 离开。按 **K** 切换是否持有红面具，**L** 切换图层面板，**R** 重来。未持有面具时第一项锁定，按 **2** 离开。

祭坛正面的面具单独成层。编辑器用仓库中的图标定位，运行时从游戏资源包加载正式版红面具，水平翻转后由祭火照亮。罗密欧分支与心灵绽放共用[金币雨](../Sts2BalanceMod/scenes/events/gold_rain.gd)，只在实际入账时落币，收钱声只播一次。熔岩声改编自 craigsmith 的 [S32-15 Scifi lava bubbling](https://freesound.org/people/craigsmith/sounds/675729/)（CC0），截取两段混合为 24 秒循环，详见[音频来源](../Sts2BalanceMod/scenes/events/custom/tomb_of_lord_red_mask/CREDITS.txt)。

### 增益研究者

打开 [augmenter.tscn](../Sts2BalanceMod/scenes/events/custom/augmenter/augmenter.tscn) 按 **F6**。按 **1** 看 J.A.X. 入牌，按 **2** 进入选牌界面，点击两张不同的牌查看变化。再次点击第一张牌可取消选择。按 **3** 查看突变剂，**K** 切换变化选项的锁定状态，**L** 查看图层，**R** 在选项页或结算页重来。

预览用固定样例牌演示变化，不读写存档。游戏中仍由 `CardSelectCmd.FromDeckForTransformation` 选择真实牌组中的牌，沿用原有的随机变化和奖励规则。针筒气泡和炼药炉使用原图坐标，药液声从本机游戏包加载。

### 冒险者尸体

在 Godot 打开 [dead_adventurer.tscn](../Sts2BalanceMod/scenes/events/custom/dead_adventurer/dead_adventurer.tscn) 后按 **F6**。预览从「搜查 / 离开」开始，鼠标移到搜查按钮或地面可查看探照光。按 **1 / 2** 选择，**E** 切换敌人，**P** 切换第三次惊醒、搜完三次、立即惊醒或随机，**A** 切换初始概率，**R** 重来。空格对比原图，**Tab** 显隐界面，**M** 静音。首轮预览按金币、遗物、惊醒的顺序演示，遗物以日晷为例。预览不会结算奖励或修改存档。

游戏沿用原版战斗事件布局。房间就绪后，`DeadAdventurer.OnRoomEnter` 将 [搜查场景](../Sts2BalanceMod/scenes/events/custom/dead_adventurer/vfx.tscn) 挂在战斗镜头下，复用原有地牢和尸体。哨兵有电光和机械声，地精大块头的脚步震落碎屑，乐嘉维林的鼾声伴随冷雾。惊醒后潜伏的敌人显形，迎战时撤掉搜查特效和声音。

找到金币时，游戏由 `PlayerCmd.GainGold` 按实际入账金额播放声音。独立预览用本机 FMOD 播放 30 金币对应的 `gold_1`。搜到遗物或扑空时不额外播放翻找声。Windows 预览通过 `STS2_GAME_PCK` 或 `Directory.Build.props` 定位游戏安装目录，加载 Spine 和 FMOD。

### 牧师与老乞丐

在 Godot 打开 [牧师](../Sts2BalanceMod/scenes/events/custom/cleric/cleric.tscn) 或 [老乞丐](../Sts2BalanceMod/scenes/events/custom/old_beggar/old_beggar.tscn)，按 **F6** 从选项页开始。按 **1–3** 选择，**E** 切换事件，**R** 重来，**K** 查看金币不足时的锁定选项，**L** 查看图层。结局页的「继续」在预览里切到另一场。模拟治疗以 80 点最大生命值为例，净化可点击一张样例牌查看移除效果，不修改存档。

两场事件共用[牧师场景](../Sts2BalanceMod/scenes/events/custom/cleric/vfx.tscn)。悬停治疗时金球聚光，悬停净化时蓝焰升高。老乞丐收下金币后甩开外套，露出牧师身份，再提供净化。游戏内仍然独立抽取事件。治疗花费 35 金币，净化或施舍花费 75 金币，施舍后净化不再收费。删牌沿用原版选牌界面，瞬时模式跳过等待。

## 随机数预测

安装[随机数预测](https://steamcommunity.com/sharedfiles/filedetails/?id=3747531952)后，在相应的单人或多人模式中开启「预测事件选项结果」，再到「事件预测管理」选择要显示的事件。小游戏中的提示跟随本机设置。关闭预测后，未翻开的牌和未打开的蚌恢复隐藏，已做的选择保留。

| 事件 | 预览位置与内容 |
| --- | --- |
| 对对碰 | 悬停「开始小游戏」预览六对牌的种类。发牌后暗牌显示半透明牌面，仍需翻开才能配对 |
| 请勿敲击 | 采珠时用毒液图标标明尚未打开的活蚌，不会替玩家插旗或开蚌 |
| 大转盘 | 悬停「转动」查看奖惩，转盘上高亮将要停靠的区域，开始旋转后隐藏高亮 |
| 冒险者尸体 | 每次悬停「搜查」预览下一次结果，可能遇敌、获得金币、获得遗物或一无所获 |
| 诅咒书本 | 阅读或翻页时预览最终可获得的书，排除已持有的候选 |
| 大图书馆 | 悬停「阅读」预览可选卡牌 |
| 增益研究者 | 悬停「当实验对象」预览变化候选，选牌时按选择顺序预览。需开启变牌预测 |
| 心灵绽放 | 预览首战 Boss 和继续深入时的 Boss、耐久强化与威胁强化 |
| 竞技场 | 预览第二场战斗的稀有与罕见遗物 |

公平模式下隐藏竞技场与心灵绽放的战后遗物。预测不触发实际战斗、不领取奖励，也不推进真实随机数。队友操作或其他模组改变局面后，重新悬停可以查看当前结果。[无界面回归](tests/foreseer/README.md)

## 事件配图

增益研究者（J.A.X.）的母版、预览和游戏资源共用同一张 1828×860 原图。批量生成时保留原图，运行时用暗部和烟雾填补画面边缘。

诅咒书本、大图书馆、神圣泉水、心灵绽放和红面具大人之墓的母版已扩展为 1672×941。默认批量生成时直接保留原图，避免重新裁切后特效错位。

竞技场保留 1671×941 的无直射光底图。[阳光](../Sts2BalanceMod/scenes/events/custom/colosseum/sunlight.gdshader) 绘制太阳、光束和看台受光，[地面扬沙](../Sts2BalanceMod/scenes/events/custom/colosseum/ground_dust.gdshader) 随阵风扫过沙地。右侧文字区域使用渐变黑底，预览时按 **Tab** 可连同界面一起隐藏。

牧师配图采用简洁的暗蓝洞窟背景，移除浮石、符文、建筑与多余光源，突出角色及双手法术。

常规事件图沿用原版 `3440×1616` 画布（约 `2.13:1`）。10 张自制图已使用内置 imagegen 逐张重画构图、补画背景，保留原主题与画风，并为事件正文预留较暗区域。使用的[逐图提示词](../image_gen/event-art-redraw.json)已保存。

重画母版存放于 `image_gen/source/events/`，旧素材备份在其 `originals-before-redraw-20260910/` 子目录。运行 `uv run --project image_gen events`，通过等比缩放和极小边缘裁切，将已经重画为宽幅的母版规范到 `3440×1616`，输出到 `Sts2BalanceMod/images/events/`，预览同步至 `Assets/events/`。不使用透明留边修复构图，原版参考图不变。游戏内效果仍需重启游戏确认。

---

## 目录

- [原版事件调整 (Modified Vanilla Events)](#原版事件调整-modified-vanilla-events)
- [一代回归事件 (STS1 Classic Events Return)](#一代回归事件-sts1-classic-events-return)

---

## 原版事件调整 (Modified Vanilla Events)

对游戏原版已有事件选项、价格与逻辑进行的平衡调整。

| 事件配图 | 事件名称 | C# 类名 / ID | 调整内容 |
| :-: | :-- | :-- | :-- |
| <img src="../Assets/events/spiraling_whirlpool.png" width="120"> | **旋转漩涡 [Spiraling Whirlpool]** | `SpiralingWhirlpoolPatch` | **奖励附魔重构**：<br>• 选项 1【凝视漩涡】原版仅能为基础「打击」或「防御」附魔「涡旋」（重放 1 次），现替换为自选卡牌附魔 <img src="../Sts2BalanceMod/images/enchantments/EchoEnchantment.png" width="18" height="18" valign="middle"> **「回响」[Echo]**（攻击/技能/能力牌每回合能够重放 1 次，支持 X 费牌二次结算）。<br>• 事件前置遭遇条件同步放宽为牌组中存在可被回响附魔的卡牌。 |
| - | **显秘瀑布 [Waterfall of Obvious Secrets]** | `WaterfallOfObviousSecretsCursePatch` | **诅咒数量下调**：<br>• 选项【暴打】获取稀有卡/遗物时塞入的「内疚」诅咒数量由 2 张**减少至 1 张**。 |
| - | **诺奴佩普温泉 [Thermae Nonupeipe]** | `ThermaeNonupeipeCursePatch` | **诅咒数量下调**：<br>• 选项【痛饮泉水】扣除 31 生命获取先古遗物时塞入的「内疚」诅咒数量由 3 张**减少至 2 张**。 |
| <img src="../Assets/events/zen_weaver.png" width="120"> | **禅意织者 [Zen Weaver]** | `ZenWeaverCostPatch` | **删牌价格下调**：<br>• 删 1 张牌价格从 125 金币**下调至 100 金币**（事件触发门槛同步降至 100 金）。<br>• 删 2 张牌价格从 250 金币**下调至 200 金币**。 |
| <img src="../Assets/events/trash_heap.png" width="120"> | **旧日垃圾堆 [Trash Heap]** | `TrashHeapAddCustomRelicAndCard` | 遗物奖励池中加入 <img src="../Assets/relics/omamori.png" width="18" height="18"> **御守 [Omamori]**。 |
| <img src="../Assets/events/bugslayer.png" width="120"> | **除虫者 [Bugslayer]** | `EventLeaveOptionPatches` | 初始选项中**新增「离开」分支**，允许玩家直接走开而无须获取卡牌（可在 Mod 设置中开关）。 |
| <img src="../Assets/events/tinker_time.png" width="120"> | **科学怪人 [Tinker Time]** | `EventLeaveOptionPatches` | 初始选项中**新增「离开」分支**，允许玩家直接走开而不用强制接受突变卡（可在 Mod 设置中开关）。 |
| <img src="../Assets/events/the_future_of_potions.png" width="120"> | **药水的未来？ [The Future of Potions]** | `EventLeaveOptionPatches` | 初始选项中**新增「离开」分支**，允许玩家保留药水直接离开（可在 Mod 设置中开关）。 |
| - | **探克斯 [Tanx]** | `TanxPatch` | 可在 Mod 设置中开关（默认开启）。联动开关开启时，将先古遗物 <img src="../Sts2BalanceMod/images/relics/DelicateDoll.png" width="18" height="18"> **精致的玩偶 [Delicate Doll]** 加入随机候选池抽取。获得后失去 25% 最大生命值上限，将未升级先古卡 **女巫形态** 加入牌组，并选择 2 张牌蜕变为升级后的「巫术打击+」与「巫术防御+」，第 1 回合开始对所有敌人施加 2 层易伤与 2 层虚弱；关闭时从候选池中移除并仅提供原版先古遗物。 |

---

## 一代回归事件 (STS1 Classic Events Return)

从《杀戮尖塔 1》完整移植并重新制作的经典事件，包含全新交互、特殊逻辑与联动机制。

| 事件配图 | 事件名称 | 先行条件 | 详细选项与效果 |
| :-: | :-- | :-- | :-- |
| <img src="../Assets/events/old_beggar.png" width="120"> | **老乞丐 [Old Beggar]**<br>`OldBeggar` | 所有玩家金币 ≥ 75 | • **【给金币】**：失去 75 金币，乞丐脱下外套变身为[牧师]，从牌组中移除 1 张牌。<br>• **【离开】**：不给钱直接离开。 |
| <img src="../Assets/events/cursed_tome.png" width="120"> | **诅咒书本 [Cursed Tome]**<br>`CursedTome` | Act 2 | 初始可直接离开。继续阅读依次失去 **1 / 2 / 3** 点生命。<br>• **【拿走】**：再失去 **15** 点生命，随机获得 <img src="../Assets/relics/necronomicon.png" width="18" height="18" valign="middle"> **死灵之书**、<img src="../Assets/relics/nilrys_codex.png" width="18" height="18" valign="middle"> **尼利的宝典** 或 <img src="../Assets/relics/enchiridion.png" width="18" height="18" valign="middle"> **英雄宝典**。<br>• **【停止】**：再失去 **3** 点生命，合书离开。 |
| <img src="../Assets/events/mirror_mask3.png" width="120"> | **面具强盗 [Masked Bandits]**<br>`MaskedBandits` | Act 2，且无人持有红面具 | • **【交钱】**：失去所有金币。<br>• **【开战】**：与红面具三人帮（点点 Pointy, 罗密欧 Romeo, 熊 Bear）战斗，获胜获得 <img src="../Assets/relics/red_mask.png" width="18" height="18"> **红面具**。<br>*（强盗战斗归入事件战斗图鉴；熊 Bear 首回合【熊抱】改为施加 -2 敏捷）* |
| <img src="../Assets/events/augmenter.png" width="120"> | **增益研究者 [Augmenter]**<br>`Augmenter` | Act 2，且所有玩家牌组中可移除牌 ≥ 2 张 | • **【试一下 J.A.X.】**：将 J.A.X. 卡牌加入牌组。<br>• **【当实验对象】**：变化 2 张牌。<br>• **【喝突变剂】**：获得 <img src="../Assets/relics/mutagenic_strength.png" width="18" height="18"> **突变之力** 遗物。 |
| <img src="../Assets/events/the_divine_fountain.png" width="120"> | **神圣泉水 [The Divine Fountain]**<br>`TheDivineFountain` | 所有玩家牌组中存在可移除的诅咒牌 | • **【喝水】**：移除牌组中的**所有诅咒牌**（已删除了原版的伤害副作用）。<br>• **【离开】**：直接走开。 |
| <img src="../Assets/events/cleric.png" width="120"> | **牧师 [Cleric]**<br>`Cleric` | 所有玩家金币 ≥ 35 | • **【治疗】**：失去 35 金币，回复 25% 最大生命值。<br>• **【净化】**：失去 75 金币，移除 1 张牌。<br>• **【离开】**：不接受服务走开。 |
| <img src="../Assets/events/mind_bloom.png" width="120"> | **心灵绽放 [Mind Bloom]**<br>`MindBloom` | Act 3 | • **【我即战争】**：与第一幕 Boss 战斗，胜获得 50 金 + 稀有遗物；战胜后可选择 **【继续深入】** 接受随机二战遭遇（守护者/六火亡魂/史莱姆老大 + 随机强化），胜额外得 100 金 + 稀有遗物 + 罕见遗物。<br>• **【我即清醒】**：升级牌组中所有牌，并获得 <img src="../Assets/relics/mark_of_the_bloom.png" width="18" height="18"> **绽放印记**。<br>• **【我即富足】**：（层数 < 41，多人 < 38）获得 999 金币，牌组加入 2 张「凡庸」。<br>• **【我即健康】**：其余楼层替代「我即富足」，回满生命并加入 1 张「疑虑」。 |
| <img src="../Assets/events/wheel_of_change.png" width="120"> | **大转盘 [Wheel of Change]**<br>`WheelOfChange` | 无 | 旋转随机转盘：<br>• 金币 (+100~300)<br>• 随机遗物<br>• 恢复全部生命<br>• 获得诅咒「腐朽」<br>• 移除 1 张牌<br>• 受到伤害 |
| <img src="../Assets/events/tomb_of_lord_red_mask.png" width="120"> | **红面具大人之墓 [Tomb of Lord Red Mask]**<br>`TombOfLordRedMask` | Act 3，队伍中至少一人持有红面具 | • **【缅怀罗密欧】**：获得 222 金币。<br>• **【缅怀点点】**：获得 <img src="../Assets/relics/pointys_twin_blades.png" width="18" height="18" valign="middle"> **点点的双刺**（第 1 回合将 2 张具备保留且能施加虚弱的小刀+加入手牌）。<br>• **【缅怀熊】**：获得 <img src="../Assets/relics/bears_pelt.png" width="18" height="18" valign="middle"> **熊的皮甲**（拾起时获得 8 点最大生命；第 1 回合获得 10 点格挡，并对所有敌人施加 1 层虚弱）。<br>• **【离开】**：不打扰昔日同伴的安息。未持有红面具的玩家只能离开。 |
| <img src="../Assets/events/the_library.png" width="120"> | **大图书馆 [The Library]**<br>`TheLibrary` | Act 3 | • **【阅读】**：从 20 张跨职业卡牌中选择 1 张加入牌组。<br>• **【睡觉】**：回复 33% 最大生命值。 |
| <img src="../Sts2BalanceMod/images/events/Colosseum.png" width="120"> | **竞技场 [Colosseum]**<br>`Colosseum` | Act 3（荣耀境） | 跌入地下角斗场，面临两阶段残酷决斗：<br>• **第一阶段**：迎击**蓝奴隶贩子 + 红奴隶贩子**，获胜无战利品。<br>• **中场抉择**：<br>　- **【胜利】**：挑战二阶段（**奴隶贩子头目 + 地精大块头**），获胜斩获 100 金币 + 1 稀有遗物 + 1 罕见遗物 + 卡牌奖励。<br>　- **【懦弱】**：趁乱逃离竞技场（无奖励直接离开）。 |
| <img src="../Sts2BalanceMod/images/events/MatchAndKeep.png" width="120"> | **对对碰 [Match and Keep]**<br>`MatchAndKeep` | 全局共享神龛事件 | 4×3 翻牌配对，共 5 次机会。每配成一对可获得一张牌。未翻开和已配对的卡牌不会显示词条悬浮窗。可选的[随机数预测](#随机数预测)只显示牌面。 |
