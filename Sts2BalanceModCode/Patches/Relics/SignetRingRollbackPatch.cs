using HarmonyLib;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// SignetRing.get_CanonicalVars — 图章戒指的金币增加 111，保留其他模组对金币的调整。
/// WARNING: 原版 SignetRing.cs 定义 Gold 为 888，AfterObtained 直接读取 Gold.BaseValue。
/// </summary>
[HarmonyPatch(typeof(SignetRing), "get_CanonicalVars")]
[BalancePatch("R08")]
public static class SignetRingRollbackPatch
{
  [HarmonyPostfix]
  public static void Postfix(ref IEnumerable<DynamicVar> __result) =>
      __result = __result.AdjustBase("Gold", 111m);
}
