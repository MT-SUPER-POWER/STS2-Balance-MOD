using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// Fuel.get_CanonicalVars / OnPlay / OnUpgrade — 获得原版能量后抽 1 张，升级改为多抽 1 张。
/// WARNING: 原版 Fuel.cs 只提供 Energy，OnPlay 只回能，OnUpgrade 提升能量。
/// </summary>
[HarmonyPatch(typeof(Fuel))]
[BalancePatch("C20")]
public static class FuelDrawPatch
{
  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPostfix]
  public static void AddDrawCount(ref IEnumerable<DynamicVar> __result)
  {
    var variables = __result.ToList();
    if (!variables.Any(v => v.Name == CardsVar.defaultName))
      variables.Add(new CardsVar(1));
    __result = variables;
  }

  [HarmonyPatch("OnPlay")]
  [HarmonyPostfix]
  public static void AfterPlay(Fuel __instance, PlayerChoiceContext choiceContext, ref Task __result)
    => __result = DrawAfterEnergy(__result, __instance, choiceContext);

  private static async Task DrawAfterEnergy(Task original, Fuel card, PlayerChoiceContext choiceContext)
  {
    await original;
    await CardPileCmd.Draw(choiceContext, card.DynamicVars.Cards.BaseValue, card.Owner);
  }

  [HarmonyPatch("OnUpgrade")]
  [HarmonyPrefix]
  public static bool Upgrade(Fuel __instance)
  {
    __instance.DynamicVars.Cards.UpgradeValueBy(1m);
    return false;
  }
}
