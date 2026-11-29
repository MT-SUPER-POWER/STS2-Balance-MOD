using HarmonyLib;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-WAH-CHO-KI-01 — 哇 啾 叽 [Wah Cho Ki] 费用回调为 1，其余效果与数值保持原版。
/// Target: MegaCrit.Sts2.Core.Models.CardModel.get_CanonicalEnergyCost.
/// Reason: Revert v0.114 cost nerf (2 -> 1) while keeping v0.114 damage/block/draw values intact.
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Cards\WahChoKi.cs and CardModel.cs; game updates may change this decompiled implementation.
/// </summary>
[HarmonyPatch(typeof(CardModel), "get_CanonicalEnergyCost")]
[BalancePatch("C41")]
public static class WahChoKiCostPatch
{
  [HarmonyPrefix]
  public static bool Prefix(CardModel __instance, ref int __result)
  {
    if (__instance is not WahChoKi)
      return true;

    __result = 1;
    return false;
  }
}
