using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Hooks;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

internal static class GrandFinaleCost
{
  internal const string EnergySaved = "EnergySaved";

  internal static int GetSpend(CardModel card)
  {
    if (card.Owner?.PlayerCombatState == null)
      return 0;

    int drawPileCount = PileType.Draw.GetPile(card.Owner).Cards.Count;
    int xBonus = card.CombatState == null ? 0 : Hook.ModifyXValue(card.CombatState, card, 0);
    return Calculate(card, drawPileCount, xBonus);
  }

  internal static int Calculate(CardModel card, int drawPileCount, int xBonus) =>
      Math.Max(0, drawPileCount - card.DynamicVars[EnergySaved].IntValue - xBonus);
}

/// <summary>
/// <para>CARD-04 & CARD-10 — 华丽收场 (Grand Finale) X 费机制调整。</para>
/// WARNING: GrandFinale.cs 的 IsPlayable 只检查抽牌堆是否为空，需和 CardEnergyCost.GetAmountToSpend 共用减费计算。
/// <para>
/// 打出条件与能量扣除均按“抽牌堆卡牌数”计算：
/// - 基础能量需求 = 抽牌堆卡牌数；
/// - 升级提供 2 点减费；
/// - 化学 X (Chemical X) 等 X 额外增益通过 Hook.ModifyXValue 动态再减 2 点能量（可叠加）；
/// - 实际扣除能量 = Max(0, 抽牌堆卡牌数 - 升级减费 - 化学X等X增益)；
/// - 打出条件 = 当前能量 >= 实际扣除能量。
/// </para>
/// </summary>
[HarmonyPatch(typeof(GrandFinale), "get_IsPlayable")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C11")]
public static class GrandFinaleIsPlayablePatch
{
  [HarmonyPrefix]
  public static bool Prefix(GrandFinale __instance, ref bool __result)
  {
    if (__instance.Owner == null || __instance.Owner.PlayerCombatState == null)
    {
      return true;
    }

    __result = __instance.Owner.PlayerCombatState.Energy >= GrandFinaleCost.GetSpend(__instance);

    return false;
  }
}

/// <summary>
/// 目标类型: MegaCrit.Sts2.Core.Models.CardModel
/// 目标方法: get_HasEnergyCostX
/// 修改原因: 华丽收场原本是 0 费牌，我们需要让游戏认为它是 X 费牌。
/// </summary>
[HarmonyPatch(typeof(CardModel), "get_HasEnergyCostX")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C11")]
public static class GrandFinaleHasEnergyCostXPatch
{
  [HarmonyPrefix]
  public static bool Prefix(CardModel __instance, ref bool __result)
  {
    if (__instance is GrandFinale)
    {
      __result = true;
      return false;
    }
    return true;
  }
}

/// <summary>
/// GrandFinale 打出时扣除能量计算：按抽牌堆卡牌数扣除，结合升级减费与 Hook.ModifyXValue (如化学 X)。
/// WARNING: 原版 CardEnergyCost.GetAmountToSpend 对 X 费牌消耗全部能量，依赖私有字段 _card 来识别华丽收场。
/// </summary>
[HarmonyPatch(typeof(CardEnergyCost), nameof(CardEnergyCost.GetAmountToSpend))]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C11")]
public static class GrandFinaleEnergyToSpendPatch
{
  private static readonly FieldInfo _cardField = AccessTools.Field(typeof(CardEnergyCost), "_card");

  [HarmonyPrefix]
  public static bool Prefix(CardEnergyCost __instance, ref int __result)
  {
    if (_cardField?.GetValue(__instance) is GrandFinale grandFinale && grandFinale.Owner?.PlayerCombatState != null)
    {
      __result = GrandFinaleCost.GetSpend(grandFinale);
      return false;
    }
    return true;
  }
}

/// <summary>
/// GrandFinale.get_CanonicalVars — 暴露减费数值和本次实际消耗。
/// WARNING: 原版 GrandFinale.cs 仅提供 Damage，CalculatedVar 初始化时还需要两个计算变量。
/// - CalculationBase/CalculationExtra: 防止 CalculatedVar 在 SetOwner/UpdateValues 初始化时抛出 KeyNotFoundException('CalculationBase') 报错；
/// - EnergySaved: 用于非战斗/图鉴界面展示 {EnergySaved:diff()} 动态高亮数值；
/// - CalculatedSpend: 用于战斗中手牌实时计算并渲染具体的扣除能量（按抽牌堆卡牌数扣除）。
/// </summary>
[HarmonyPatch(typeof(GrandFinale), "get_CanonicalVars")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C11")]
public static class GrandFinaleCanonicalVarsPatch
{
  [HarmonyPostfix]
  public static void Postfix(ref IEnumerable<DynamicVar> __result)
  {
    var list = __result.ToList();
    list.Add(new CalculationBaseVar(0m));
    list.Add(new CalculationExtraVar(1m));
    list.Add(new EnergyVar(GrandFinaleCost.EnergySaved, 0));
    list.Add(new CalculatedVar("CalculatedSpend").WithMultiplier(static (card, _) => GrandFinaleCost.GetSpend(card)));
    __result = list;
  }
}

/// <summary>
/// CARD-10 — 华丽收场 (Grand Finale) 升级逻辑重写：对 EnergySaved 变量执行 UpgradeValueBy(2m)。
/// WARNING: GrandFinale.OnUpgrade 原本增加 15 点伤害，改为只提升减费。
/// </summary>
[HarmonyPatch(typeof(GrandFinale), "OnUpgrade")]
[Sts2BalanceMod.Sts2BalanceModCode.Settings.BalancePatch("C11")]
public static class GrandFinaleCanonicalUpgradePatch
{
  [HarmonyPrefix]
  public static bool Prefix(GrandFinale __instance)
  {
    __instance.DynamicVars[GrandFinaleCost.EnergySaved].UpgradeValueBy(2m);
    return false;
  }
}
