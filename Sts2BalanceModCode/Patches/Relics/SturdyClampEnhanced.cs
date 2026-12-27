using HarmonyLib;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

/// <summary>
/// SturdyClamp.get_CanonicalVars / AfterPreventingBlockClear — 坚固钳子的保留上限增加 5。
/// WARNING: 原版 SturdyClamp.cs 的结算写死为 10，须同时改用 Block 的当前值。
/// </summary>
[HarmonyPatch(typeof(SturdyClamp))]
[BalancePatch("R02")]
public static class SturdyClampEnhancedPatch
{
  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPostfix]
  public static void Postfix(ref IEnumerable<DynamicVar> __result) =>
      __result = __result.AdjustBase("Block", 5m);

  [HarmonyPatch(nameof(SturdyClamp.AfterPreventingBlockClear))]
  [HarmonyPrefix]
  public static bool Prefix(SturdyClamp __instance, AbstractModel preventer, Creature creature, ref Task __result)
  {
    if (__instance != preventer || creature != __instance.Owner?.Creature)
      return true;

    int excess = creature.Block - Math.Max(0, __instance.DynamicVars.Block.IntValue);
    __result = excess > 0
        ? CreatureCmd.LoseBlock(new ThrowingPlayerChoiceContext(), creature, excess, null)
        : Task.CompletedTask;
    return false;
  }
}
