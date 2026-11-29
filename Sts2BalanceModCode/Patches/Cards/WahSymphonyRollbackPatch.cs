using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.ValueProps;
using Sts2BalanceMod.Sts2BalanceModCode.Settings;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

/// <summary>
/// CARD-WAH-SYMPHONY-01 — 哇 交响乐 [Wah Symphony] 回调为计入含“哇”“啾”“叽”的卡牌。
/// Targets: MegaCrit.Sts2.Core.Models.Cards.WahSymphony.get_CanonicalVars and get_ExtraHoverTips.
/// Reason: Revert v0.114 nerf that excluded CardTag.Wah from damage scaling and hover tips.
/// WARNING: Verified against D:\Game\Sts2Code\src\MegaCrit.Sts2.Core.Models.Cards\WahSymphony.cs; game updates may change this decompiled implementation.
/// </summary>
[HarmonyPatch(typeof(WahSymphony))]
[BalancePatch("C42")]
public static class WahSymphonyRollbackPatch
{
  [HarmonyPatch("get_CanonicalVars")]
  [HarmonyPrefix]
  public static bool CanonicalVarsPrefix(ref IEnumerable<DynamicVar> __result)
  {
    __result = new DynamicVar[]
    {
      new CalculationBaseVar(6m),
      new ExtraDamageVar(4m),
      new CalculatedDamageVar(ValueProp.Move).WithMultiplier(
        (CardModel card, Creature? _) => card.Owner.PlayerCombatState?.AllCards.Count(
          (CardModel c) => c.Tags.Contains(CardTag.Wah) || c.Tags.Contains(CardTag.Cho) || c.Tags.Contains(CardTag.Ki)) ?? 0)
    };
    return false;
  }

  [HarmonyPatch("get_ExtraHoverTips")]
  [HarmonyPrefix]
  public static bool ExtraHoverTipsPrefix(ref IEnumerable<IHoverTip> __result)
  {
    __result = new IHoverTip[]
    {
      HoverTipFactory.Static(StaticHoverTip.WahMelody),
      HoverTipFactory.Static(StaticHoverTip.ChoMelody),
      HoverTipFactory.Static(StaticHoverTip.KiMelody)
    };
    return false;
  }
}
