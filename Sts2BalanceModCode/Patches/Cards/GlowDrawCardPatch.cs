using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// Glow.get_CanonicalVars / OnPlay — 把下回合的抽牌提前，牌面、预测和结算共用 Cards。
/// WARNING: 原版 Glow.cs 的两次抽牌共用 Cards，升级只增加 Stars。只改变量会同时增加下回合抽牌。
/// </summary>
[HarmonyPatch(typeof(Glow))]
[BalancePatch("C30")]
public static class GlowDrawCardPatch
{
  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPostfix]
  public static void AddImmediateDraw(ref IEnumerable<DynamicVar> __result)
    => __result = __result.AdjustBase(CardsVar.defaultName, 1m);

  [HarmonyPatch("OnPlay")]
  [HarmonyPrefix]
  public static bool Prefix(Glow __instance, PlayerChoiceContext choiceContext, ref Task __result)
  {
    __result = OnPlay(__instance, choiceContext);
    return false;
  }

  private static async Task OnPlay(Glow card, PlayerChoiceContext choiceContext)
  {
    await CreatureCmd.TriggerAnim(card.Owner.Creature, "Cast", card.Owner.Character.CastAnimDelay);
    await PlayerCmd.GainStars(card.DynamicVars.Stars.BaseValue, card.Owner);
    await CardPileCmd.Draw(choiceContext, card.DynamicVars.Cards.BaseValue, card.Owner);
  }
}
