using HarmonyLib;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// PreservedFog.get_CanonicalVars — 腌制活雾多移除一张牌。
/// WARNING: 原版 PreservedFog.AfterObtained 从 Cards 读取删牌数。
/// </summary>
[HarmonyPatch(typeof(PreservedFog), "get_CanonicalVars")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("R03")]
public static class PreservedFogMoreDELPatch
{
  [HarmonyPostfix]
  public static void Postfix(ref IEnumerable<DynamicVar> __result) =>
      __result = __result.AdjustBase(CardsVar.defaultName, 1m);
}
