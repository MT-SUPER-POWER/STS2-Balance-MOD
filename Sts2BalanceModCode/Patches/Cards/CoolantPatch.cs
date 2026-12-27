using System;
using System.Collections.Generic;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Powers;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-COOLANT-01 — 故障机器人金卡能力牌「冷却剂」重做并降级为蓝卡
/// Target: CardModel.get_Rarity, Coolant.get_CanonicalVars, Coolant.get_ExtraHoverTips
/// Reason: 稀有度从 Rare 降为 Uncommon，重做为能力抽牌引擎（打出能力牌时抽 1/2 张牌）。
/// WARNING: 原版 Coolant.cs 的 CoolantPower 为 2 层，OnUpgrade 已增加 1 层。
/// </summary>
[HarmonyPatch]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C21")]
public static class CoolantPatch
{
  [HarmonyPatch(typeof(CardModel), "get_Rarity")]
  [HarmonyPrefix]
  public static bool RarityPrefix(CardModel __instance, ref CardRarity __result)
  {
    if (__instance is not Coolant)
      return true;

    __result = CardRarity.Uncommon;
    return false;
  }

  [HarmonyPatch(typeof(Coolant), "get_CanonicalVars")]
  [HarmonyPostfix]
  public static void CanonicalVarsPostfix(ref IEnumerable<DynamicVar> __result)
    => __result = __result.AdjustBase(nameof(CoolantPower), -1m);

  [HarmonyPatch(typeof(Coolant), "get_ExtraHoverTips")]
  [HarmonyPrefix]
  public static bool ExtraHoverTipsPrefix(ref IEnumerable<IHoverTip> __result)
  {
    __result = Array.Empty<IHoverTip>();
    return false;
  }
}
