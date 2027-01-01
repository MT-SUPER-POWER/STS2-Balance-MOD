using HarmonyLib;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-ENCORE-02 — 愚者「安可」[Encore] 升级保持 0 费与抽 2 张牌，改为本回合可再打出牌数 +1（1 -> 2），取消原版抽牌 +1。
/// Target: MegaCrit.Sts2.Core.Models.Cards.Encore.OnUpgrade.
/// Reason: 原版升级仅将抽牌从 2 提升至 3，可再打出牌数仍为 1；调整为保持 0 费、回 1 费与抽 2 张，将 EncorePower 层数由 1 提升至 2。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Cards\Encore.cs; game updates may change this decompiled implementation.
/// </summary>
[HarmonyPatch(typeof(Encore), "OnUpgrade")]
[BalancePatch("C45")]
public static class EncoreUpgradePatch
{
  [HarmonyPrefix]
  public static bool Prefix(Encore __instance)
  {
    __instance.DynamicVars["EncorePower"].UpgradeValueBy(1m);
    return false; // 取消原版的 base.DynamicVars.Cards.UpgradeValueBy(1m)，费用保持 0 费
  }
}
