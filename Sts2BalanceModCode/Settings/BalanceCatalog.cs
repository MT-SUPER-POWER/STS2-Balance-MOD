using MegaCrit.Sts2.Core.Localization;

namespace Sts2BalanceMod.Sts2BalanceModCode.Settings;

internal sealed record BalanceChange(string Id, string Group, string Subgroup, string Label, string Description)
{
  public bool AffectsGameplay => Id != "C02";
  public string LabelKey => $"STS2BALANCEMOD.settings.change.{Id}.label";
  public string DescriptionKey => $"STS2BALANCEMOD.settings.change.{Id}.desc";
  public string LocalizedLabel => BalanceCatalog.Loc(LabelKey, Label);
  public string LocalizedDescription => BalanceCatalog.Loc(DescriptionKey, Description);
}

/// <summary>Stable IDs shared by settings, startup patch selection and the handshake.</summary>
internal static class BalanceCatalog
{
  internal const string IdPrefixes = "CREMG";

  // Keep each category in numeric order. Retired IDs C28 and C31 remain reserved.
  public static readonly IReadOnlyList<BalanceChange> All =
  [
    new("C01", "原版卡牌调整", "铁甲战士", "放血调整", "稀有度改为普通"),
    new("C02", "原版卡牌调整", "铁甲战士", "且战且退中文名", "将「跃跃欲试」改名；不改机制"),
    new("C03", "新增卡牌", "铁甲战士", "死亡收割", "卡牌及吸血效果"),
    new("C04", "新增卡牌", "铁甲战士", "硬撑", "卡牌"),
    new("C05", "新增卡牌", "铁甲战士", "进化", "卡牌及能力"),
    new("C06", "新增卡牌", "铁甲战士", "好友撞击", "卡牌，仍仅多人出现"),
    new("C07", "原版卡牌调整", "静默猎手", "刀舞调整", "移除消耗，改为罕见"),
    new("C08", "原版卡牌调整", "静默猎手", "杂技调整", "改为普通"),
    new("C09", "原版卡牌调整", "静默猎手", "计划妥当重做", "罕见、1 费，回合结束保留最多 1 / 2 张牌"),
    new("C10", "原版卡牌调整", "静默猎手", "幽魂形态调整", "移除减敏捷副作用及对应说明"),
    new("C11", "原版卡牌调整", "静默猎手", "华丽收场重做", "按抽牌堆张数扣能量；升级少扣 2，能量足够即可打出，保留剩余能量"),
    new("C12", "原版卡牌调整", "静默猎手", "移除袖里乾坤", "从卡池移除"),
    new("C13", "原版卡牌调整", "静默猎手", "移除精密", "从卡池移除；与内脏切除开关独立，允许两张同时存在；禁用内脏切除不自动恢复精密"),
    new("C14", "原版卡牌调整", "静默猎手", "移除侧步", "从卡池移除"),
    new("C15", "新增卡牌", "静默猎手", "全神贯注", "卡牌"),
    new("C16", "新增卡牌", "静默猎手", "内脏切除", "卡牌；与移除精密独立"),
    new("C17", "新增卡牌", "静默猎手", "步步为营", "卡牌及能力"),
    new("C18", "原版卡牌调整", "故障机器人", "认知偏差调整", "限制集中流失总量及配套能力逻辑"),
    new("C19", "原版卡牌调整", "故障机器人", "多重释放调整", "升级增加保留，取消 X+1 次释放"),
    new("C20", "原版卡牌调整", "故障机器人", "燃料调整", "调整为获得 1 能量并抽 1 / 2 张牌"),
    new("C21", "原版卡牌调整", "故障机器人", "冷却剂重做", "罕见，打出能力牌抽 1 / 2 张牌；卡牌与能力一起切换"),
    new("C22", "新增卡牌", "故障机器人", "电动力学", "卡牌、能力及闪电群攻"),
    new("C23", "原版卡牌调整", "故障机器人", "移除 ConsumingShadow", "从卡池移除；与电动力学开关独立，禁用电动力学不自动恢复此牌"),
    new("C24", "原版卡牌调整", "死灵缚者", "挽歌", "升级增加保留"),
    new("C25", "原版卡牌调整", "死灵缚者", "能量汲取", "伤害 6 / 8，升级弃牌堆 2 张 / 全部可升级牌"),
    new("C26", "原版卡牌调整", "死灵缚者", "吸引仇恨", "升级召唤 6，格挡 9"),
    new("C27", "原版卡牌调整", "死灵缚者", "巨镰", "初始伤害改为 16"),
    new("C29", "新增卡牌", "死灵缚者", "猛撞", "卡牌"),
    new("C30", "原版卡牌调整", "储君", "辉光", "当回合抽 2 张，升级额外获得 1 星尘"),
    new("C32", "原版卡牌调整", "其他", "魔球", "伤害成长改为 15 / 20"),
    new("C33", "原版卡牌调整", "故障机器人", "碎片整理调整", "稀有度改为罕见"),
    new("C34", "新增卡牌", "故障机器人", "耗尽", "卡牌"),
    new("C35", "原版卡牌调整", "故障机器人", "移除人工合成", "从卡池移除"),
    new("C36", "原版卡牌调整", "故障机器人", "移除同步", "从卡池移除"),
    new("C37", "新增卡牌", "故障机器人", "裂变", "卡牌及充能球激发/移除与能量抽牌"),
    new("C38", "新增卡牌", "故障机器人", "瞄准靶心", "卡牌及锁定 Debuff 与充能球增伤索敌"),
    new("C39", "新增卡牌", "故障机器人", "递归", "卡牌及充能球激发后重新生成"),
    new("C40", "原版卡牌调整", "铁甲战士", "被遗忘的仪式", "升级取消消耗（不再增加能量）"),
    new("C41", "原版卡牌调整", "愚者", "哇 啾 叽", "费用回调为 1，其余数值与效果保持原版"),
    new("C42", "原版卡牌调整", "愚者", "哇 交响乐", "伤害加成重新计入含“哇”的卡牌，并恢复对应提示"),
    new("C43", "原版卡牌调整", "愚者", "安可", "升级改为费用 +1 且本回合可再打出牌数 +1（取消抽牌 +1）"),

    new("R01", "先古之民调整", "奥罗波斯", "沙堡", "自选升级 3 张，再随机升级 3 张"),
    new("R02", "原版普通遗物调整", "", "坚固钳子", "保留格挡改为 15"),
    new("R03", "先古之民调整", "瓦库", "活雾", "删牌数量改为 4"),
    new("R04", "原版普通遗物调整", "", "红面具仅事件获取", "移出普通遗物池，改由两个红面具事件获取。两个事件都关闭时暂不生效，保留原版来源。"),
    new("R05", "原版普通遗物调整", "", "历史课", "重复上回合最后的攻击牌或技能牌"),
    new("R06", "先古之民调整", "诺努佩佩", "钻石王冠", "回调为一回合出牌不超过 2 张时敌人伤害减半"),
    new("R07", "先古之民调整", "提兹卡塔拉", "烘焙手套", "从手牌选择消耗，可跳过，成功消耗才加力量"),
    new("R08", "先古之民调整", "诺努佩佩", "图章戒指", "获得 999 金币"),
    new("R09", "先古之民调整", "诺努佩佩", "华美手镯", "自选 4 张牌附魔迅捷 2"),
    new("R10", "先古之民调整", "涅奥", "涅奥的护符重做", "前 3 场战斗敌人 1 生命，保留单人限制"),
    new("R11", "先古之民调整", "达尔夫", "潘多拉的魔盒确认流程", "变牌后等待确认再结束流程与存盘"),
    new("R12", "原版普通遗物调整", "", "王室印章", "允许能力牌附魔王室认证"),
    new("R13", "新增普通遗物", "", "日晷", "洗牌计数收益"),
    new("R14", "新增普通遗物", "", "橙色药丸", "清除负面效果"),
    new("R15", "新增普通遗物", "", "枯木树枝", "消耗生牌效果"),
    new("R16", "新增普通遗物", "", "御守", "遗物及旧日垃圾堆获取入口"),
    new("R17", "新增普通遗物", "", "宁静烟斗", "遗物及火堆删牌选项"),
    new("R18", "新增普通遗物", "", "微笑面具", "遗物及固定删牌价格"),
    new("R19", "先古之民调整", "达尔夫", "咖啡杯", "遗物、达尔夫获取入口及不能休息的代价"),
    new("R20", "先古之民调整", "达尔夫", "融合之锤", "遗物、达尔夫获取入口及不能锻造的代价"),
    new("R21", "先古之民调整", "达尔夫", "诅咒钥匙", "遗物、达尔夫获取入口、宝箱诅咒与单人限制"),
    new("R22", "新增普通遗物", "", "矮人铁砧", "遗物及锻造附魔"),
    new("R23", "新增普通遗物", "", "袖箭", "静默猎手专属遗物"),
    new("R24", "新增普通遗物", "", "悬浮风筝", "静默猎手专属遗物"),
    new("R25", "新增普通遗物", "", "灵魂契约", "遗物及去除消耗流程"),
    new("R26", "新增普通遗物", "", "奇怪的汤勺", "遗物、消耗转弃牌逻辑及凋萎例外"),
    new("R27", "新增普通遗物", "", "蓝蜡烛", "遗物、诅咒打出逻辑与生命流失消耗"),
    new("R28", "新增普通遗物", "", "机械臂", "故障机器人专属遗物，每 2 回合 +1 充能球栏位"),
    new("R29", "先古之民调整", "诺努佩佩", "艳丽围巾回退", "每打出的第 5 张牌耗能为 0（官方削弱为第 6 张）"),
    new("R30", "先古之民调整", "达尔夫", "星盘确认流程", "变牌升级后等待确认再结束流程与存盘"),
    new("R31", "新增普通遗物", "", "问号牌", "通用罕见遗物，未来的卡牌奖励额外增加 1 张可选牌"),

    new("E01", "原版事件调整", "", "禅意织者降价", "删牌 100 / 200 金币及进入条件"),
    new("E02", "原版事件调整", "", "除虫者离开选项", "仅控制除虫者"),
    new("E03", "回归事件", "", "老乞丐", "事件及付钱删牌流程"),
    new("E04", "回归事件", "", "牧师", "事件及治疗、净化；与老乞丐独立"),
    new("E05", "回归事件", "", "诅咒书本", "事件、死灵之书、尼利的宝典、英雄宝典及死灵诅咒"),
    new("E06", "回归事件", "", "面具强盗", "事件、三人帮遭遇及 Bear 熊抱减敏捷机制"),
    new("E07", "回归事件", "", "增益研究者", "事件、J.A.X.、突变之力与突变衰退"),
    new("E08", "回归事件", "", "神圣泉水", "事件及移除诅咒流程"),
    new("E09", "回归事件", "", "心灵绽放", "事件、绽放印记、继续深入二战、三个回归 Boss 及配套能力"),
    new("E10", "回归事件", "", "大转盘", "事件及转盘界面、奖励流程"),
    new("E11", "回归事件", "", "红面具大人之墓", "事件及红面具获取入口"),
    new("E12", "回归事件", "", "大图书馆", "事件及选牌、睡觉选项"),
    new("E13", "回归事件", "", "竞技场", "事件、两阶段战斗、配套怪物与奖励"),
    new("E14", "先古之民调整", "探克斯", "精致的玩偶（联动）", "探克斯候选池、精致的玩偶、女巫形态、巫术牌与配套能力"),
    new("E15", "原版事件调整", "", "科学怪人离开选项", "仅控制科学怪人"),
    new("E16", "原版事件调整", "", "药水的未来？离开选项", "仅控制药水的未来？"),
    new("E17", "原版事件调整", "", "旋转漩涡：回响附魔", "将选项 1 替换为自选卡牌回响附魔（每回合能够重放 1 次）"),
    new("E18", "原版事件调整", "", "显秘瀑布：诅咒减 1", "暴打选项获得的「内疚」诅咒由 2 张减少至 1 张"),
    new("E19", "原版事件调整", "", "诺奴佩普温泉：诅咒减 1", "痛饮泉水选项获得的「内疚」诅咒由 3 张减少至 2 张"),

    new("M01", "怪物调整", "", "永世沙漏：凋萎调整", "可打出、消耗及每 2 次升级费用 +1"),
    new("M02", "怪物调整", "", "感染棱柱重做", "新行动循环、移除活力火花及感染能力"),

    new("G01", "通用规则", "", "高进阶商店删牌价格", "A6+ 初始 75，后续每次 +25；微笑面具开启并持有时仍优先固定 50"),
    new("G02", "通用规则", "", "单人跳过宝箱", "单人持有诅咒钥匙时可跳过宝箱；关闭跳过不取消遗物的诅咒代价"),
  ];

  internal static bool IsValidId(string id) =>
    id.Length == 3 && IdPrefixes.Contains(id[0]) && char.IsAsciiDigit(id[1]) && char.IsAsciiDigit(id[2]);

  internal static IReadOnlyDictionary<string, BalanceChange> ValidateIds(IEnumerable<BalanceChange> changes)
  {
    var byId = new Dictionary<string, BalanceChange>(StringComparer.Ordinal);
    foreach (var change in changes)
    {
      if (!IsValidId(change.Id))
        throw new InvalidOperationException($"Invalid balance setting ID '{change.Id}' for '{change.Label}'.");
      if (!byId.TryAdd(change.Id, change))
        throw new InvalidOperationException($"Duplicate balance setting ID '{change.Id}' for '{byId[change.Id].Label}' and '{change.Label}'.");
    }
    return byId;
  }

  internal static void RequireKnownId(IReadOnlyDictionary<string, BalanceChange> catalog, string id, string binding)
  {
    if (!catalog.ContainsKey(id))
      throw new InvalidOperationException($"{binding} references unknown balance setting ID '{id}'.");
  }

  internal static void Migrate(Dictionary<string, bool> choices, bool leave, bool prism, bool doll)
  {
    foreach (BalanceChange c in All)
      choices.TryAdd(c.Id, c.Id switch
      {
        "E02" or "E15" or "E16" => leave,
        "M02" => prism,
        "E14" => doll,
        _ => true
      });
  }

  internal static bool Pending(IReadOnlyDictionary<string, bool> selected, IReadOnlyDictionary<string, bool> active, string id) =>
    selected.GetValueOrDefault(id, true) != active.GetValueOrDefault(id, true) || Effective(selected, id) != Effective(active, id);

  public static bool Effective(IReadOnlyDictionary<string, bool> values, string id) =>
    (!values.TryGetValue(id, out bool value) || value) &&
    (id != "R04" || Effective(values, "E06") || Effective(values, "E11"));

  internal static string GroupKey(string group) => group switch
  {
    "新增卡牌" => "STS2BALANCEMOD.settings.group.new_cards",
    "新增普通遗物" => "STS2BALANCEMOD.settings.group.new_relics",
    "回归事件" => "STS2BALANCEMOD.settings.group.returning_events",
    "原版卡牌调整" => "STS2BALANCEMOD.settings.group.vanilla_cards",
    "原版普通遗物调整" => "STS2BALANCEMOD.settings.group.vanilla_relics",
    "先古之民调整" => "STS2BALANCEMOD.settings.group.ancients",
    "原版事件调整" => "STS2BALANCEMOD.settings.group.vanilla_events",
    "怪物调整" => "STS2BALANCEMOD.settings.group.monsters",
    "通用规则" => "STS2BALANCEMOD.settings.group.general",
    _ => string.Empty
  };

  internal static string SubgroupKey(string subgroup) => subgroup switch
  {
    "铁甲战士" => "STS2BALANCEMOD.settings.subgroup.ironclad",
    "静默猎手" => "STS2BALANCEMOD.settings.subgroup.silent",
    "故障机器人" => "STS2BALANCEMOD.settings.subgroup.defect",
    "死灵缚者" => "STS2BALANCEMOD.settings.subgroup.necrobinder",
    "储君" => "STS2BALANCEMOD.settings.subgroup.regent",
    "愚者" => "STS2BALANCEMOD.settings.subgroup.fool",
    "其他" => "STS2BALANCEMOD.settings.subgroup.other",
    "探克斯" => "STS2BALANCEMOD.settings.subgroup.tanx",
    "达尔夫" => "STS2BALANCEMOD.settings.subgroup.darf",
    "瓦库" => "STS2BALANCEMOD.settings.subgroup.vaku",
    "诺努佩佩" => "STS2BALANCEMOD.settings.subgroup.nonupeipe",
    "奥罗波斯" => "STS2BALANCEMOD.settings.subgroup.orobas",
    "提兹卡塔拉" => "STS2BALANCEMOD.settings.subgroup.tezcatara",
    "涅奥" => "STS2BALANCEMOD.settings.subgroup.neow",
    _ => string.Empty
  };

  internal static string Loc(string key, string fallback)
  {
    if (string.IsNullOrEmpty(key)) return fallback;
    try
    {
      if (LocManager.Instance == null) return fallback;
      var loc = new LocString("settings_ui", key);
      return loc.Exists() ? loc.GetFormattedText() : fallback;
    }
    catch
    {
      return fallback;
    }
  }
}
