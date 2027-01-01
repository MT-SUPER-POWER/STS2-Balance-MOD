using System.Collections.Generic;
using System.Linq;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-OPTIMISM-01 — 愚者「乐观」[Optimism] 回调为 v0.114.0 设计：基础补回消耗词条，升级改为移除自身消耗（取消抽牌 1 -> 2）。
/// Target: MegaCrit.Sts2.Core.Models.CardModel.get_CanonicalKeywords, MegaCrit.Sts2.Core.Models.Cards.Optimism.OnUpgrade.
/// Reason: v0.115.0 将乐观改为基础无消耗且升级抽牌 1 -> 2；回调为未升级自带 Exhaust，升级移除 Exhaust 并保持每消耗 1 张悲伤抽 1 张牌。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Cards\Optimism.cs and CardModel.cs; game updates may change this decompiled implementation.
/// </summary>
[HarmonyPatch]
[BalancePatch("C44")]
public static class OptimismRollbackPatch
{
  [HarmonyPatch(typeof(CardModel), "get_CanonicalKeywords")]
  [HarmonyPostfix]
  public static void CanonicalKeywordsPostfix(CardModel __instance, ref IEnumerable<CardKeyword> __result)
  {
    if (__instance is not Optimism)
      return;

    if (!__result.Contains(CardKeyword.Exhaust))
      __result = [.. __result, CardKeyword.Exhaust];
  }

  [HarmonyPatch(typeof(Optimism), "OnUpgrade")]
  [HarmonyPrefix]
  public static bool OnUpgradePrefix(Optimism __instance)
  {
    __instance.RemoveKeyword(CardKeyword.Exhaust);
    return false; // 取消原版 v0.115.0 的 base.DynamicVars.Cards.UpgradeValueBy(1m)
  }
}
