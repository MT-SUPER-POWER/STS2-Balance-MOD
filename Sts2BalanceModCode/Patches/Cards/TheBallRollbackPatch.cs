using System.Collections.Generic;
using HarmonyLib;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Cards;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// Target: TheBall.get_CanonicalVars.
/// Reason: CARD-01 restores The Ball's per-play growth from 10/15 to 15/20.
/// WARNING: Target and values are based on decompiled game source; do not modify that source directly.
/// </summary>
[HarmonyPatch(typeof(TheBall), "get_CanonicalVars")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C32")]
public static class TheBallRollbackPatch
{
  [HarmonyPostfix]
  public static void Postfix(ref IEnumerable<DynamicVar> __result)
    => __result = __result.AdjustBase("Increase", 5m);
}
