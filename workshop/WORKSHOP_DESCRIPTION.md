[h1]《杀戮尖塔 2》平衡调整 Mod (Sts2BalanceMod)[/h1]

旨在改善《杀戮尖塔 2》的平衡性与游玩体验，包含卡牌重做、一代经典内容回归、遗物与商店调整、随机事件及怪物机制优化。

[b]支持语言[/b]：简体中文、English、Italiano、Русский
[b]前置需求[/b]：在创意工坊中订阅并启用 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3747602295]RitsuLib[/url]
[b]详细文档与改动清单[/b]：[url=https://github.com/MT-SUPER-POWER/STS2-Balance-MOD]GitHub 仓库与完整 README[/url]

[hr][/hr]
[h2]Mod 内容介绍[/h2]

• [b]全模块自主可控[/b]：在游戏内 RitsuLib 菜单中提供 80+ 项独立开关，所有卡牌、遗物、事件和机制改动均可单独启闭；关闭的内容会自动从图鉴与卡池中移除，并完全兼容已有存档。
• [b]一代经典内容回归[/b]：精选移植一代热门卡牌、经典遗物、随机事件以及经典精英与 Boss。
• [b]原版痛点重做与平衡[/b]：平滑高进阶商店删牌价格曲线、优化部分过度限制的卡牌机制、移除原版卡池中的陷阱牌、重构部分 Boss 与怪物机制。
• [b]体验与联机优化[/b]：多人联机自动校验配置一致性，支持宝箱跳过选项，完整适配手柄与全语言本地化。

[hr][/hr]
[h2]完整改动与数据查阅[/h2]

[b]v0.6.1[/b]
• 修复「辉光」立即抽 2 张、预测只显示 1 张的问题。感谢 ainsky 的反馈！
• 可选搭配 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3747531952]随机数预测[/url]，查看卡牌和遗物效果、事件结果、对对碰暗牌、采珠危险蚌及大转盘落点。可在预测模组中按事件开关。
• 潘多拉魔盒恢复原版变牌结果，保留确认流程。图章戒指等遗物的数值与描述同步。

[b]v0.6.0[/b]
• 暗港新增「请勿敲击」。拾荒可得 60 金币，也可以下水扫雷采珠。全清后可选 200 金币，或 145 金币、移除 1 张牌并额外获得 4 层中毒。联机时需全员清盘才能选择奖励，事件选项须全员一致。
• 新遗物「问号牌」让每次卡牌奖励多 1 张可选牌。
• 「女巫形态」加入幽灵战斗特效，多场事件更新演出，修复联机「对对碰」的奖励结算。

由于改动条目众多且持续迭代，完整详尽的数值对比、卡牌/遗物清单及更新日志请前往：
[url=https://github.com/MT-SUPER-POWER/STS2-Balance-MOD]https://github.com/MT-SUPER-POWER/STS2-Balance-MOD[/url]

也可以直接在游戏主界面的【Mod 设置】中查阅每项调整的详细说明。

[hr][/hr]
[h2]问题反馈与日志提交[/h2]

游玩过程中如遇到报错、卡死或效果异常，欢迎前往 GitHub 提交 Issue 并附上日志文件 [b]godot.log[/b]，便于我们快速定位修复：

[b]日志文件所在路径[/b]：
• [b]Windows[/b]：%AppData%\SlayTheSpire2\logs\godot.log（按 Win + R 或在文件资源管理器地址栏输入 %AppData%\SlayTheSpire2\logs 回车即可打开）
• [b]macOS[/b]：~/Library/Application Support/SlayTheSpire2/logs/godot.log
• [b]Linux[/b]：~/.local/share/SlayTheSpire2/logs/godot.log

[b]如何在 GitHub 提交日志 Issue[/b]：
• 打开提交页面：[url=https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/issues/new]GitHub Issues (新建问题)[/url]
• 填写标题并简要描述：触发场景（涉及的卡牌/遗物/事件、单人或联机）、复现步骤，以及当前游戏版本与 Mod 版本。
• 将上述路径中的 [b]godot.log[/b] 文件直接拖拽到 Issue 输入框作为附件上传（或截取末尾的报错堆栈贴入），点击 [b]Create[/b] 提交即可。
