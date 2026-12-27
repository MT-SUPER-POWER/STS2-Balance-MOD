using HarmonyLib;
using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Relics;

namespace Sts2BalanceMod.Sts2BalanceModCode.Runtime;

internal sealed partial class RandomForeseerRelics
{
  private const string BeforeEnd = Hooks + "TurnEnd.BeforeSideTurnEndMirrors";
  private const string Damage = Hooks + "Damage.ModifyDamageMirrors";
  private static Action<DiamondDiadem, object> _remember = null!;
  private static Func<DiamondDiadem, object, decimal> _multiplier = null!;

  /// <summary>
  /// BeforeSideTurnEndMirrors.Invoke / ModifyDamageMirrors.InvokeMultiplicative.
  /// WARNING: DiamondDiadem inherits both slots from AbstractModel. RF only registers overrides.
  /// The real combat is still on the player's turn while the simulator processes enemy attacks.
  /// </summary>
  private void InstallDiadem()
  {
    var endType = Require(Hooks + "TurnEnd.SideTurnEndMirrorContext");
    var damageType = Require(Hooks + "Damage.ModifyDamageMirrorContext");
    var end = Method(Require(BeforeEnd), "Invoke", typeof(AbstractModel), endType);
    var damage = Method(Require(Damage), "InvokeMultiplicative", typeof(AbstractModel), damageType);
    if (end.ReturnType != typeof(void) || damage.ReturnType != typeof(decimal))
      throw new MissingMethodException("Diamond Diadem dispatch");

    var side = Read<CombatSide>(endType, "Side");
    var participants = Read<IReadOnlyList<Creature>>(endType, "Participants");
    var plays = Read<IEnumerable<CardPlay>>(endType, "History.CardPlaysFinishedThisTurn");
    var turnState = StateFor(endType);
    _remember = (relic, ctx) =>
    {
      if (side(ctx) == CombatSide.Player && participants(ctx).Contains(relic.Owner.Creature))
        turnState(ctx, relic).ReduceDamage =
            plays(ctx).Count(p => p.Player == relic.Owner) <= relic.DynamicVars.Cards.IntValue;
    };

    var target = Read<Creature?>(damageType, "Target");
    var dealer = Read<Creature?>(damageType, "Dealer");
    var current = Read<CombatSide>(damageType, "State.CurrentSide");
    var damageState = StateFor(damageType);
    _multiplier = (relic, ctx) =>
        target(ctx) == relic.Owner.Creature && dealer(ctx)?.Side == CombatSide.Enemy &&
        current(ctx) == CombatSide.Enemy && damageState(ctx, relic).ReduceDamage
            ? DiamondDiademRollbackPatch.Multiplier(relic) : 1m;

    harmony.Patch(end, postfix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(EndPostfix)));
    try
    {
      harmony.Patch(damage, prefix: new HarmonyMethod(typeof(RandomForeseerRelics), nameof(DamagePrefix)));
    }
    catch
    {
      harmony.Unpatch(end, HarmonyPatchType.Postfix, harmony.Id);
      throw;
    }
  }

  private static void EndPostfix(AbstractModel __0, object __1)
  {
    if (__0 is DiamondDiadem relic)
      _remember(relic, __1);
  }

  private static bool DamagePrefix(AbstractModel __0, object __1, ref decimal __result)
  {
    if (__0 is not DiamondDiadem relic)
      return true;
    __result = _multiplier(relic, __1);
    return false;
  }
}
