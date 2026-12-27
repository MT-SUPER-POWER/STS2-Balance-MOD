using System.Linq;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Random;
using Sts2BalanceMod.Sts2BalanceModCode.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// RELIC-STRANGE-SPOON-01 — 商店遗物「奇怪的汤勺」：打出应消耗的牌有 50% 几率进入弃牌堆，【凋萎】必定消耗。
/// Target: MegaCrit.Sts2.Core.Models.CardModel.GetResultLocationForCardPlay
/// Reason: 当卡牌在打出后原定进入消耗堆（PileType.Exhaust）时，检查玩家是否持有 StrangeSpoon。若是 Wither（凋萎）则必定消耗；否则 50% 几率改为进入弃牌堆（PileType.Discard）。
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models\CardModel.cs; game updates may change this decompiled implementation.
/// </summary>
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("R26")]
[HarmonyPatch(typeof(CardModel), "GetResultLocationForCardPlay")]
public static class StrangeSpoonPatch
{
  [HarmonyPostfix]
  public static void Postfix(CardModel __instance, ref CardLocation __result)
  {
    if (EligibleSpoon(__instance, __result) is { } spoon &&
        TryDiscard(spoon, __instance.Owner.RunState.Rng.CombatCardSelection, ref __result))
      spoon.Flash();
  }

  internal static StrangeSpoon? EligibleSpoon(CardModel card, CardLocation location) =>
      location.pileType == PileType.Exhaust && card is not Wither
          ? card.Owner?.Relics.OfType<StrangeSpoon>().FirstOrDefault() : null;

  internal static bool TryDiscard(StrangeSpoon spoon, Rng rng, ref CardLocation location)
  {
    if (!spoon.Roll(rng))
      return false;
    location = new CardLocation(location.player, PileType.Discard, location.position);
    return true;
  }
}
