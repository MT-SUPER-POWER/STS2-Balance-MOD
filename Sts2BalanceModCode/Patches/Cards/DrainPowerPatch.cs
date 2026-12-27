using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Extensions;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Random;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// DrainPower.get_CanonicalVars / OnUpgrade / OnPlay — 伤害 6/8，升级后强化弃牌堆中所有可升级牌。
/// WARNING: 原版 DrainPower.cs 同时提升 Damage 和 Cards，且始终随机选牌。升级后必须跳过洗牌。
/// </summary>
[HarmonyPatch(typeof(DrainPower))]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C25")]
public static class DrainPowerPatch
{
  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPostfix]
  public static void AdjustDamage(ref IEnumerable<DynamicVar> __result)
    => __result = __result.AdjustBase("Damage", -4m);

  [HarmonyPatch("OnUpgrade")]
  [HarmonyPrefix]
  public static bool OnUpgradePrefix(DrainPower __instance)
  {
    __instance.DynamicVars.Damage.UpgradeValueBy(2m);
    // 不升级 Cards 变量，保持基础值 2
    return false;
  }

  [HarmonyPatch("OnPlay")]
  [HarmonyPrefix]
  public static bool OnPlayPrefix(DrainPower __instance, PlayerChoiceContext choiceContext, CardPlay cardPlay, ref Task __result)
  {
    __result = OnPlayAsync(__instance, choiceContext, cardPlay);
    return false;
  }

  private static async Task OnPlayAsync(DrainPower __instance, PlayerChoiceContext choiceContext, CardPlay cardPlay)
  {
    System.ArgumentNullException.ThrowIfNull(cardPlay.Target, "cardPlay.Target");

    // 1. 造成伤害
    await DamageCmd.Attack(__instance.DynamicVars.Damage.BaseValue)
        .FromCard(__instance, cardPlay)
        .Targeting(cardPlay.Target)
        .WithHitFx("vfx/vfx_attack_slash")
        .Execute(choiceContext);

    // 2. 升级弃牌堆中的卡牌
    var candidates = PileType.Discard.GetPile(__instance.Owner).Cards.Where(c => c.IsUpgradable);
    var upgradableCards = SelectUpgrades(candidates, __instance.DynamicVars.Cards.IntValue,
        __instance.Owner.RunState.Rng.CombatCardSelection, __instance).ToList();

    foreach (var card in upgradableCards)
    {
      CardCmd.Upgrade(card);
      CardCmd.Preview(card);
    }
  }

  internal static IEnumerable<T> SelectUpgrades<T>(IEnumerable<T> candidates, int count, Rng rng, DrainPower card) =>
      card.IsUpgraded ? candidates : candidates.TakeRandom(count, rng);
}
