using HarmonyLib;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-ENCORE-01 — 愚者「安可」[Encore] 升级改为费用 +1（0 -> 1）且本回合可再打出牌数 +1（1 -> 2），取消原版抽牌 +1。
/// Target: MegaCrit.Sts2.Core.Models.Cards.Encore.OnUpgrade.
/// Reason: 原版升级仅将抽牌从 2 提升至 3，费用仍为 0，可再打出牌数仍为 1；调整为费用 +1 且 EncorePower 层数 +1，抽牌保持 2。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Cards\Encore.cs; game updates may change this decompiled implementation.
/// </summary>
[HarmonyPatch(typeof(Encore), "OnUpgrade")]
[BalancePatch("C43")]
public static class EncoreUpgradePatch
{
  [HarmonyPrefix]
  public static bool Prefix(Encore __instance)
  {
    __instance.EnergyCost.UpgradeBy(1);
    __instance.DynamicVars["EncorePower"].UpgradeValueBy(1m);
    return false; // 取消原版的 base.DynamicVars.Cards.UpgradeValueBy(1m)
  }
}
