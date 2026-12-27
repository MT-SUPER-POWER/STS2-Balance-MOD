using System.Linq.Expressions;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.Powers;
using Sts2BalanceMod.Sts2BalanceModCode.Patches.Powers;

namespace Sts2BalanceMod.Sts2BalanceModCode.Patches.Cards;

internal sealed partial class RandomForeseerCardPatch
{
  private static Func<TSimulator, Player, int, bool, object> BindDraw<TSimulator>() =>
      RequireMethod(typeof(TSimulator), "Draw", typeof(Player), typeof(int), typeof(bool))
          .CreateDelegate<Func<TSimulator, Player, int, bool, object>>();

  private void InstallCoolant()
  {
    var context = RequireType(Mirrors + "Hooks.Card.AfterCardPlayedMirrorContext");
    InstallTyped(typeof(CoolantListener<,>), context, RequireGetter(context, "Simulator").ReturnType);
  }

  /// <summary>
  /// AfterCardPlayedMirrors.Invoke — draw at CoolantPower's position in the normal listener pass.
  /// WARNING: AfterCardPlayed runs again in a late pass. Only intercept the regular dispatch.
  /// </summary>
  private static class CoolantListener<TContext, TSimulator>
  {
    private static Func<TContext, TSimulator> _simulator = null!;
    private static Func<TContext, CardPlay> _play = null!;
    private static Func<TContext, PowerModel, int> _amount = null!;
    private static Func<TSimulator, Player, int, bool, object> _draw = null!;

    public static void Install(RandomForeseerCardPatch api)
    {
      var invoke = RequireStatic(api.RequireType(Mirrors + "Hooks.Card.AfterCardPlayedMirrors"),
          "Invoke", typeof(void), typeof(AbstractModel), typeof(TContext));
      _simulator = RequireGetter(typeof(TContext), "Simulator").CreateDelegate<Func<TContext, TSimulator>>();
      _play = RequireGetter(typeof(TContext), "CardPlay").CreateDelegate<Func<TContext, CardPlay>>();
      var context = Expression.Parameter(typeof(TContext));
      var power = Expression.Parameter(typeof(PowerModel));
      _amount = Expression.Lambda<Func<TContext, PowerModel, int>>(
          Expression.Call(Expression.Property(context, "State"), "GetPowerAmount", null, power), context, power).Compile();
      _draw = BindDraw<TSimulator>();
      api.Patcher.Patch(invoke, prefix: new HarmonyMethod(typeof(CoolantListener<TContext, TSimulator>), nameof(Prefix)));
    }

    private static bool Prefix(AbstractModel __0, TContext __1)
    {
      if (__0 is not CoolantPower power)
        return true;

      var play = _play(__1);
      if (CoolantPowerPatch.ShouldDraw(power, play))
        _draw(_simulator(__1), play.Player, _amount(__1, power), false);
      return false;
    }
  }

  /// <summary>
  /// CardIsPlayableMirrors.Invoke and CombatPredictedCardExtensions.GetEnergyAmountToSpend —
  /// use the same discount as the live card, including simulated X modifiers.
  /// WARNING: Preview.Owner still points at the live player. Read pile and energy from the simulator.
  /// </summary>
  private static class Finale<TCard, TSimulator>
  {
    private static Func<TCard, CardModel> _preview = null!;
    private static Func<TSimulator, Player, int> _energy = null!;
    private static Func<TSimulator, Player, IReadOnlyCollection<TCard>> _pile = null!;
    private static Func<TSimulator, CardModel, int, int> _modifyX = null!;

    public static void Install(RandomForeseerCardPatch api)
    {
      var playable = RequireStatic(api.RequireType(Mirrors + "Cards.CardIsPlayableMirrors"), "Invoke",
          typeof(bool), typeof(TSimulator), typeof(TCard));
      var spend = RequireStatic(api.RequireType("RandomForeseer.InCombat.Simulation.CombatPredictedCardExtensions"),
          "GetEnergyAmountToSpend", typeof(int), typeof(TCard), typeof(TSimulator));
      _preview = RequireGetter(typeof(TCard), "Preview").CreateDelegate<Func<TCard, CardModel>>();
      _modifyX = RequireMethod(api.RequireType(Mirrors + "HookMirrors"), "ModifyXValue",
          typeof(TSimulator), typeof(CardModel), typeof(int)).CreateDelegate<Func<TSimulator, CardModel, int, int>>();

      var sim = Expression.Parameter(typeof(TSimulator));
      var player = Expression.Parameter(typeof(Player));
      var state = Expression.Call(Expression.Property(sim, "State"), "GetPlayerCombatState", null, player);
      _energy = Expression.Lambda<Func<TSimulator, Player, int>>(Expression.Property(state, "Energy"), sim, player).Compile();
      _pile = Expression.Lambda<Func<TSimulator, Player, IReadOnlyCollection<TCard>>>(
          Expression.Property(Expression.Property(state, "DrawPile"), "Cards"), sim, player).Compile();

      var patch = typeof(Finale<TCard, TSimulator>);
      api.Patcher.Patch(playable, postfix: new HarmonyMethod(patch, nameof(Playable)));
      try
      {
        api.Patcher.Patch(spend, postfix: new HarmonyMethod(patch, nameof(Spend)));
      }
      catch
      {
        api.Patcher.Unpatch(playable, HarmonyPatchType.Postfix, api.Patcher.Id);
        throw;
      }
    }

    private static int Cost(TSimulator simulator, GrandFinale card) =>
        GrandFinaleCost.Calculate(card, _pile(simulator, card.Owner).Count, _modifyX(simulator, card, 0));

    private static void Playable(TSimulator __0, TCard __1, ref bool __result)
    {
      if (_preview(__1) is GrandFinale card)
        __result = _energy(__0, card.Owner) >= Cost(__0, card);
    }

    private static void Spend(TCard __0, TSimulator __1, ref int __result)
    {
      if (_preview(__0) is GrandFinale card)
        __result = Cost(__1, card);
    }
  }
}
