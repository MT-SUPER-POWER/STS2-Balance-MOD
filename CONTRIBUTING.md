# 如何给项目做贡献

先配置本机路径，再运行 `dotnet build`。建议使用 .NET 9 SDK 和 Godot **4.5.1 .NET / Mono 版**；普通 Godot 不包含 C# 支持，较新的版本导出的 PCK 也可能无法被游戏加载。

## 配置路径

编辑仓库根目录的 `Directory.Build.props`，只需按自己的安装位置修改这两项：

```xml
<Project>
  <PropertyGroup>
    <GodotPath>D:/Tools/Godot/Godot_v4.5.1-stable_mono_win64.exe</GodotPath>
    <Sts2Path>D:/SteamLibrary/steamapps/common/Slay the Spire 2</Sts2Path>
  </PropertyGroup>
</Project>
```

- `GodotPath`：Godot .NET 版的可执行文件，不是文件夹。
- `Sts2Path`：游戏根目录，不是 `mods/` 或 `data_sts2_*` 目录。
- `Sts2PathDiscovery.props` 根据系统推导游戏数据目录与 Mod 输出目录，一般不需要修改。当前工程没有导入 `local.props`，不要只创建它就以为配置已生效。
- 本机绝对路径不要混入贡献提交。临时覆盖也可用 `dotnet build -p:Sts2Path="游戏路径" -p:GodotPath="Godot可执行文件路径"`。

## DLL 从哪里来，为什么需要 libs

C# 编译需要游戏 API 的类型和方法声明：本地构建优先引用游戏 `data_sts2_*` 中的 `sts2.dll`，以及 Harmony 补丁库 `0Harmony.dll`。RitsuLib 由 NuGet 自动还原，不用自己从其他 Mod 拷贝。

`libs/` 保存供没有安装游戏的 CI 使用的 **API Stub DLL**，即剥离实现后的编译引用，不是可运行的游戏本体。构建脚本会调用 `refasmer` 从本机游戏 DLL 更新这些引用，使 CI 与当前游戏 API 对齐：

```powershell
dotnet tool install --global Refasmer
# 已安装时可使用 dotnet tool update --global Refasmer
dotnet build
```

游戏更新后，旧 DLL 可能导致类型或方法找不到。应从匹配版本的本地游戏重新生成 Stub，不要随意下载、混用别人的 DLL，也不要把完整游戏 DLL 当成 Stub 提交。

## 构建与调试

日常开发、代码格式化、静态检查与发布打包均已收口到 `package.json` 的 `pnpm` 脚本（也可直接运行对应的 `dotnet` 命令）：

| 命令 | 底层动作 | 用途 |
| --- | --- | --- |
| `pnpm build` | `dotnet build` | 编译 Debug DLL、更新 `libs/` Stub、导出 PCK 并部署到游戏 `mods/`（RitsuLib 一并部署） |
| `pnpm build:fast` | `dotnet build -p:SkipGodotExport=true` | 跳过 Godot 资源导出，适合快速检查 C# 语法（不验证 PCK） |
| `pnpm build:release` | `dotnet publish -c Release` | 构建 Release 产物（`dll` / `pck` / `json`）到 `dist/Sts2BalanceMod/` |
| `pnpm format:all` | `dotnet format` + `prettier` + `markdownlint-cli2 --fix` | 一键格式化 C# 与 Markdown |
| `pnpm check` | `check:format` + `check:ec` + `check:md` | 运行与 CI 一致的代码格式与文档 lint 检查 |

- 修改后关闭并重新启动游戏。编译成功不等于运行正常，Windows 日志在 `%AppData%/SlayTheSpire2/logs/godot.log`。
- 处理图片时才需要安装 `uv`，在 `image_gen/` 运行 `uv sync`。

## GitHub 测试包与正式版

| 用途 | 触发方式 | 产物 |
| --- | --- | --- |
| 预发布测试包 | 推送 `vX.Y.Z-beta.1` / `vX.Y.Z-rc.1` 等 `v*-*` 预发布标签，或在 Actions 手动运行 `Prerelease Mod` | 独立 GitHub Pre-release（不设为 Latest），文件名 `Sts2BalanceMod-vX.Y.Z-*.zip` |
| 正式版 | 在 `main` 准备正式版本并推送 `vX.Y.Z` 标签（或在 Actions 手动运行 `Release Mod`） | 独立正式 Release（设为 Latest），文件名 `Sts2BalanceMod-vX.Y.Z.zip` |

日常推送 `dev` 仅运行代码检查，不再自动触发打包。推送预发布标签时，[prerelease.yml](.github/workflows/prerelease.yml) 会将对应标签写入构建产物的 `Sts2BalanceMod.json` 并附带 `.sha256` 校验文件，源码版本、正式版 Latest 和 Steam 工坊保持不变；[extract-changelog.js](.github/scripts/extract-changelog.js) 会优先匹配精确标签段落，未命中时回退至基础版本（如 `v0.6.0`）或 `Unreleased`。

两种构建共用 [build-mod](.github/actions/build-mod/action.yml)，从干净的资源目录导出 PCK，验证采珠棋盘、四语占位符、Spine、场景和 ZIP。运行 `node --test .github/scripts/release-tags.test.js` 可离线验证标签互斥规则与更新日志提取逻辑。如需在 GitHub 网页端使用 `workflow_dispatch` 手动触发，需先将工作流同步到默认分支；直接推送标签则对任意已打标签的提交立即生效。

## 用 Node.js 更新 Steam 创意工坊

上传需要 Windows x64、x64 版 Node.js 22.18+（推荐 24+，原生支持直接运行 `.mts`）和已登录的 Steam 客户端，且 Steam 账号须有权更新 `workshop/mod_id.txt` 指向的条目。脚本通过仓库已有的 Steamworks DLL 提交。

> [!note]
> `pnpm workshop:publish` 仅负责校验并提交 `workshop/content/` 与工坊配置，**不会自动编译 DLL 或导出 PCK**。上传前必须先执行 Release 构建并拷贝产物。

### 发布前准备与打包

1. 确认游戏进程（`SlayTheSpire2.exe`）已关闭，且 Steam 客户端已登录（首次运行或依赖变更时先执行 `pnpm install`）。
2. 如需递增版本号，先运行 `pnpm bump`（自增 patch；或 `pnpm bump minor` / `pnpm bump major` / `pnpm bump vX.X.X`），或在发布测试包时使用 `pnpm bump beta` / `rc` / `preminor` / `release`（支持 `--dry-run` 预览）；正式版会同步更新 `Sts2BalanceMod.json`、`workshop/workshop.json` 与 `package.json`，预发布版会自动跳过工坊配置以免污染 Steam 商店信息，并在 `CHANGELOG.md` 中核对对应或回退版本记录。
3. 执行一站式 Release 构建与工坊打包（自动运行 `dotnet publish -c Release`、校验版本号，并清空重建 `workshop/content/`）：

```powershell
pnpm workshop:stage
```

如已运行过 `pnpm build:release`，可加 `-- --skip-build` 跳过重复编译，直接校验并拷贝 `dist/Sts2BalanceMod/` 到 `workshop/content/`：

```powershell
pnpm workshop:stage -- --skip-build
```

### 上传命令与模式说明

| 模式 | 预览（不提交 Steam） | 正式上传 | 说明 |
| --- | --- | --- | --- |
| 仅内容包（默认） | `pnpm workshop:publish --dry-run` | `pnpm workshop:publish --publish` | 上传 `workshop/content/` 与 `changeNote`，保留 Steam 网页现有排版文案 |
| 完整发布 | `pnpm workshop:publish --full --dry-run` | `pnpm workshop:publish --full --publish` | 上传内容包并同步标题、封面、标签、可见性与中/英文主页描述（`WORKSHOP_DESCRIPTION.md` / `WORKSHOP_DESCRIPTION_EN.md`） |
| 仅元数据（只改文案/标题） | `pnpm workshop:publish --meta-only --dry-run` | `pnpm workshop:publish --meta-only --publish` | 仅更新标题、介绍、封面、标签或可见性；**无需构建或上传 `workshop/content/`** |

常用附加参数与细节：

- `--lang schinese` / `--lang english`：在 `--meta-only` 或 `--full` 模式下仅更新单语元数据（省略时默认依次更新中英文）。
- `--workspace <路径>`：指定其他工坊工作目录（默认为仓库根目录下的 `workshop/`）。
- 英文标题支持在 `workshop/workshop.json` 中单独配置 `"title_en"`（未配置时回退到 `"title"`），英文主页描述读取 `workshop/WORKSHOP_DESCRIPTION_EN.md`。

示例：

```powershell
# 日常更新：仅预览并上传内容包与 changeNote
pnpm workshop:publish --dry-run
pnpm workshop:publish --publish

# 同步主页文案与内容包
pnpm workshop:publish --full --dry-run
pnpm workshop:publish --full --publish

# 仅更新中/英文标题或描述（无需构建内容包）
pnpm workshop:publish --meta-only --dry-run
pnpm workshop:publish --meta-only --publish
pnpm workshop:publish --meta-only --lang english --dry-run
```

预览输出会校验 `workshop/content/Sts2BalanceMod.json` 与根目录 `Sts2BalanceMod.json` 的版本一致，并显示清单版本与游戏分支范围；上传内容包时，脚本会自动向 Steam 提交 `workshop/workshop.json` 中的 `minBranch` 与 `maxBranch`。工坊依赖关系在 Steam 创意工坊管理页维护。

## 目录速览

| 目录 | 内容 |
| --- | --- |
| `Sts2BalanceModCode/` | C# 源码：`Cards/`、`Relics/`、`Events/` 等放新增内容，`Patches/` 修改原版行为 |
| `Sts2BalanceModCode/Abstract/` | 内容共享模板 |
| `Sts2BalanceModCode/Settings/`、`Runtime/` | 设置与运行时辅助代码 |
| `Sts2BalanceMod/` | 打包进游戏的图片、本地化与其他资源 |
| `Assets/` | 文档预览及参考资源 |
| `libs/` | CI 编译使用的 API Stub DLL 及创意工坊上传用 `steam_api64.dll` |
| `image_gen/` | 图片批处理脚本与母版 |
| `docs/` | 需求、玩法说明及开发参考；入口是 [知识库索引](docs/README.md) |

改动后补充对应需求、README 和 CHANGELOG。不要提交构建缓存、个人路径或无关文件；更多约定见根目录 `AGENTS.md`。
