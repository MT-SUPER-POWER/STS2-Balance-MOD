# STS2-Balance-MOD

《杀戮尖塔 2》平衡调整 Mod（Godot 4.5.1 / C# 12 / .NET 9 / Harmony 2.x / RitsuLib 最新稳定版）。

<!-- BUILD_START -->

## Build & Verify

```powershell
dotnet build                              # 编译 Mod 工程，检查 C# 语法与编译错误
```

运行时调试问题可在[调试](AGENTS.md#调试)中查阅 `godot.log` 日志。
<!-- BUILD_END -->

<!-- DOCUMENTATION_RULE_START -->

## 文档同步约定与知识库（重要！！！）

本项目以 **[docs/README.md](docs/README.md)** 作为中央**知识库总索引（Knowledge Base Hub）**。在进行任何架构设计、事件/能力/遗物改动或查阅参考规范时，优先阅读 `docs/README.md`。

每当你完成我发布给你的任务，记得更新对应的文档：

1. **知识库总索引**：若新增或重构了独立文档（如 `docs/powers.md` / `docs/events.md` 等），务必在 **[docs/README.md](docs/README.md)** 中登记索引。
2. **需求清单**：在 `docs/balance-changes.md` 中更新对应任务的完成状态。
3. **变更与说明**：

- 在 `CHANGELOG.md` 中按标准 Changelog 规范（Added / Changed / Fixed 等分类列表）记录改动条目，保持清晰精炼，无须冗余绘制表格或流程图。
- 在 `README.md` 的「调整内容」章节中持续维护好结构清晰的 Markdown 紧凑表格与跳转链接，保障玩家具备最佳的可读性。
- Markdown 格式规范：表格保持紧凑格式（刚好合适的大小，不填充多余空格平衡），强调语法保持使用星号（`*` / `**`），`skills/` 与 `docs/official-news/` 目录均纳入 Markdown 规范管理。

<!-- DOCUMENTATION_RULE_END -->

<!-- PATHS_START -->

## 关键路径

| 路径 | 用途 |
| --- | --- |
| `docs/README.md` | **知识库总索引（Knowledge Base Hub）** |
| `docs/powers.md` | 能力与效果手册（Buff / Debuff / Boss 机制） |
| `docs/events.md` | 事件与遭遇手册（原版调整 / 1 代回归事件） |
| `Sts2BalanceModCode/BalanceModEntry.cs` | Mod 入口：注册 RitsuLib 程序集、设置与 Harmony Patch |
| `Sts2BalanceModCode/Abstract/` | 共享模板：`BalanceCardTemplate`、`BalanceRelicTemplate`、`BalancePowerTemplate`、`BalanceMonsterTemplate`、`BalanceEncounterTemplate` |
| `Sts2BalanceModCode/Patches/` | Harmony Patch（子目录：Cards/ / Relics/ / Powers/ / Orbs/ / Merchant/ / Events/ / CardPools/ / Encounters/ / Monsters/） |
| `Sts2BalanceModCode/{Cards,Relics,Powers,Monsters,Encounters,Events,RestSite,Enchantments}/` | 按内容类别组织的 RitsuLib 模型 |
| `Sts2BalanceModCode/Runtime/` | 运行时视觉、音频与战斗状态辅助代码 |
| `Sts2BalanceModCode/{Extensions,Settings}/` | 路径约定与玩家可编辑设置 |
| `Sts2BalanceMod/localization/{eng,zhs,ita,rus}/` | 本地化 JSON（cards.json / powers.json / relics.json 等） |
| `D:\Game\Sts2Code\localization/{eng,zhs,ita,rus}/` | 游戏原版本地化 JSON（查阅原版卡牌、遗物、能力、事件等的文本与 LocKey 规则） |
| `Sts2BalanceMod/images/` | 图片资源（card_portraits/ / powers/ / relics/ / events/ / ui/） |
| `image_gen/` | Python 图片批处理脚本（需 `uv`） |
| `workshop/` | Steam 创意工坊主描述与发布配置（`WORKSHOP_DESCRIPTION.md` / `workshop.json` 等） |

<!-- PATHS_END -->

<!-- CHARACTER_NAMING_START -->

## 人物称呼

中文沟通中可使用下表的常用外号；外号、官方中文名和英文名均指向同一名可操作角色。涉及 C# 类型、卡池、资源 ID、本地化 key 或游戏 API 时，必须使用表中的英文标识符，不得将外号写入标识符。

| 常用外号 | 官方中文名 | 英文标识符 |
| --- | --- | --- |
| 战士 | 铁甲战士 | `Ironclad` |
| 猎人 | 静默猎手 | `Silent` |
| 骨妹 | 死灵缚者 | `Necrobinder` |
| 机宝 | 故障机器人 | `Defect` |
| 储君 | 储君 | `Regent` |
| 点点 | 点点 | `Pointy` |
| 熊 | 熊 | `Bear` |
| - | 先古之民 | `Ancients` |

- 面向玩家的文档和本地化优先使用官方中文名；首次出现时可附英文名以消除歧义。
- 新增可操作角色或约定新的外号时，必须在同一改动中更新此表。

<!-- CHARACTER_NAMING_END -->

<!-- TERMINOLOGY_START -->

## 游戏术语与约定

下表记录了项目中的通用游戏术语翻译约定。面向玩家的文档、代码注释及本地化中，必须统一使用表中的规范中文名。

| 英文名 / 概念 | 规范中文名 | 禁用/弃用旧称 | 备注 |
| --- | --- | --- | --- |
| `Focus` | 集中 | 聚焦 | 故障机器人 (`Defect`) 属性与能力词条 |

<!-- TERMINOLOGY_END -->

<!-- IMAGE_GEN_START -->

## 图片生成（需 [uv](https://docs.astral.sh/uv/)）

```bash
cd image_gen && uv sync && cd ..
uv run cards DeathReap.png                   # 普通卡牌立绘（1000×760 + 500×380）
uv run cards SorceryStrike.png --fullart     # 先古卡/满画幅立绘（606×852 + 303×426）
uv run relics Sundial.png                     # 遗物图标（256×256 + 94×94 + 轮廓图）
uv run powers                                 # 能力图标
uv run rest-site-options Smoke.png            # 火堆选项图标（256×169）
uv run events                                 # 事件背景图（3440×1616）
```

遗物 outline 固定由主图自动提取主题色，并生成白色主体与 3px 主题色外环；遗物生成器只接受母版输入与输出目录，不维护手工 outline、颜色或描边宽度覆盖配置。

图片路径自动解析：文件名 `{PascalCase}.png`（大驼峰命名，参考 `D:\Github\sts2-arknights-mod`），基类自动拼接完整路径。遗物轮廓图统一存放于 `images/relics/outlines/{PascalCase}.png` 目录下。

> [!warning]
> **!必须做的检查!**

如果你使用了 `image_gen` 里面生成了任意相关的图片之后，做一个检查：

1. 检查一下 `Sts2BalanceMod/images/` 下面是否有对应的生成
2. 用于 xxx 资源的图片名是否按照对应的 `xxx.cs` 文件的需求，否则图片无法使用
3. 先古卡 (`CardRarity.Ancient`) 或满画幅卡牌切图时必须附加 `--fullart` / `--ancient` 参数，输出 `606×852` 大图与 `303×426` 小图以匹配先古卡满画幅底图要求。

<!-- IMAGE_GEN_END -->

<!-- RELEASE_START -->

## 发布流程

1. 运行 `pnpm bump`（自增 patch）、`pnpm bump minor`、`pnpm bump major` 或 `pnpm bump vX.X.X`；如需打测试版预发布号，可运行 `pnpm bump beta`、`pnpm bump preminor`（或 `pnpm bump minor beta`）、`pnpm bump rc`、`pnpm bump release`（毕业转正式版）及 `--dry-run` 预览。脚本会自动同步更新 `Sts2BalanceMod.json` 及 `package.json`（预发布自动跳过 `workshop/workshop.json`），并核对 `CHANGELOG.md`。
2. 在 `CHANGELOG.md` 中以 `## vX.X.X` 的格式记录该版本的变更内容。
3. 提交改动并打上对应版本号的 Git Tag，然后推送至远程仓库：

   ```bash
   git add .
   git commit -m "chore: release vX.X.X"
   git tag vX.X.X
   git push origin <当前分支> vX.X.X
   ```

4. 推送后，GitHub Actions 会在云端自动拉取依赖、还原 API Stub DLL 编译、使用 Godot Mono Headless 导出 PCK，并最终将打包好的 ZIP 发布到 Release 页面中，无须本地手动打包上传。

<!-- RELEASE_END -->

<!-- HARMONY_PATCH_START -->

## Harmony Patch 约束

- 优先 Postfix > Prefix > Transpiler
- Patch 目标方法先用反编译源码验证（`D:\Game\Sts2Code`）
- 每个 Patch 必须注明目标类型、方法、修改原因和依赖反编译细节的警告
- **不要直接修改反编译源码**

<!-- HARMONY_PATCH_END -->

## 卡牌、遗物数值与预测兼容

- 能用原版动态变量表达的玩法数值，禁止在结算、预览、预测或本地化中写死。先查原版 `CanonicalVars`、`OnUpgrade` 和 `OnPlay`，复用含义相同的变量。新增数值只在变量定义或对应调整处指定初值和升级增量。
- 调整单项原版数值时优先在 `get_CanonicalVars` 的 Postfix 中用 `AdjustBase` 修改目标变量，保留其具体类型、其他变量与第三方附加字段。升级用 `UpgradeValueBy`，不要用 `IsUpgraded ? 数字 : 数字` 重算已有变量。
- 结算读取 `DynamicVars` 的 `BaseValue` 或 `IntValue`，显示使用对应本地化占位符并同步四语。抽牌用 `Cards`，攻击段数用 `HitCount`。区分抽牌、弃牌、生成牌等不同语义，不能只凭变量名推断效果。
- 卡牌自带关键词（`CardKeyword`：`Exhaust` 消耗、`Ethereal` 虚无、`Innate` 固有、`Retain` 保留、`Unplayable` 无法打出、`Sly` 狡黠、`Eternal` 永恒）只要通过 `CanonicalKeywords` 或 `AddKeyword` 赋予，游戏 `CardModel.GetDescriptionForPile` 会自动按 `CardKeywordOrder` 在卡面描述前后追加对应文本与 HoverTip；**禁止**在 `Sts2BalanceMod/localization/*/cards.json` 的 `.description` 中重复手写这些自身关键词（如 `消耗。`、`虚无。`、`固有。`、`保留。`），避免卡面词条重复显示。
- 随战斗变化的结果按当前状态计算，预览、可打出判断和实际结算共用公式。预测只读模拟状态，在模拟器内执行效果，不修改真实牌堆、能力、充能球或随机数。修改触发时机、选牌范围或增删结算步骤时，同时检查预测逻辑。
- 可选模组按实际接口与方法签名判断兼容性，禁止锁死单个版本号。缺少接口时只跳过依赖它的功能。至少检查基础、升级、临时改值与关闭调整的行为，相关变更按[随机数预测回归指南](docs/tests/foreseer/README.md)验证。
- 事件与小游戏同样遵守上述约定。悬停预览只在随机数与奖励池的副本上计算，复用实际抽取规则。棋盘提示读取已生成的布局，不能重发牌、替玩家操作或改变联机同步内容。新增或修改随机选项时验证反复悬停、开关切换及真实结算的一致性。
- 遗物的数值调整优先改动对应变量，让原版逻辑读取。仅调整确认或展示流程时保留原版随机流、抽取顺序与次数。涉及自选时不能提前随机代选，需在玩家确定选择后再推算后续随机部分。检查拾取模拟、卡牌奖励重掷、战斗连锁和跨回合计数中受影响的路径。

<!-- DEBUG_START -->

## 调试

日志分为两个阶段：

### 编译阶段

- `dotnet build` — 仅检查**编译错误**（C# 语法、类型找不到等）
- 编译通过不代表运行时能正常工作

### 运行时阶段

- **必须运行游戏后才会生成日志**
- 路径：`%AppData%/SlayTheSpire2/logs/godot.log`
- 查阅重点：Mod 加载、Harmony Patch 应用、类型/方法找不到、资源路径错误、C# 异常堆栈
- 注意事项：
  - 如果 Mod 有改动，**必须关闭游戏**再重新启动，否则可能不会重新加载
  - 日志是**累积写入**的，每次游戏启动会追加而非覆盖

<!-- DEBUG_END -->

<!-- CONSTRAINTS_START -->

## 约束

- **参考代码只读**（`docs/references/ActsFromThePast` 本地归档快照），不要修改或提交业务改动
- `.gitignore` 中的目录（`bin/`、`dist/`、`.godot/`、`*.uid`、`*.import`）不要提交
- 修改现有卡牌/遗物/能力/怪物 → 用 Harmony Patch，不要新建替代品（除非明确要求新增）
- 注释标签：`TODO` `FIXME` `WARNING` `NOTE` `BUG` 等用于标记非显而易见的决策

<!-- CONSTRAINTS_END -->

<!-- CODEGRAPH_START -->

## CodeGraph

在支持或需分析的代码库中（如 Mod 项目或游戏反编译项目 `D:\Game\Sts2Code`），在阅读文件或 grep 之前优先使用 CodeGraph 了解及定位代码：

- When `.codegraph/` exists, use CodeGraph before searching or reading implementation code. Query the relevant file or symbol with `codegraph_explore` or `codegraph explore`.
- **MCP 工具**（推荐）：`codegraph_explore` 可以在一次调用中回答代码结构、符号源码与调用链。查询游戏原版代码时务必显式指定 `projectPath: "D:\\Game\\Sts2Code"`。
- **兜底策略（自动建立索引）**：如果目标代码库（如 `D:\Game\Sts2Code` 或新项目）未生成 `.codegraph/` 索引或索引丢失，**允许且应当**直接通过 shell 运行 `codegraph init` 或 `codegraph index` 自动建立索引，建立完成后即可正常使用 `codegraph_explore` 进行深入分析，严禁回退到使用脚本/反射解包 DLL。

<!-- CODEGRAPH_END -->
